"""Run a fresh Scotland grid to the natural time limit. One work tree per session."""
from pathlib import Path
import argparse
import gzip
import json
from tempfile import TemporaryDirectory
import sys

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / "2026-12-15-road-lap-finish"
sys.path.insert(0, str(BASE))
import run as race


def collect(output):
    """Index the drive-relative files saved from ROAD before returning to RALLY."""
    archive = output / "recorded/00"
    report = json.loads((archive / "report.json").read_text())
    source = output / "00/wrf"
    names = {f"CLK0{i}VGA": f"CLK{i}.VGA" for i in range(7)}
    names["GATE.OUT"] = "GATE.OUT"
    with TemporaryDirectory() as tmp:
        shots = []
        for key, name in names.items():
            f = source / key
            if not f.is_file():
                continue
            data = f.read_bytes()
            report["sha256"][name] = race.digest(data)
            (archive / (name + ".gz")).write_bytes(gzip.compress(data, mtime=0))
            if name.endswith(".VGA"):
                (Path(tmp) / name).write_bytes(data)
                shots.append(Path(name).stem)
        report["frames"].update(race.grid.live.save_frames(Path(tmp), archive, shots))
    report["complete"] &= len(shots) == 7 and "GATE.OUT" in report["sha256"]
    race.grid.track.write_json(archive / "report.json", report)
    return report["complete"]


def launch(game, dosbox, output, coast, cycles):
    race.require(race.digest(dosbox.read_bytes()) ==
                 "95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24", "DOSBox")
    race.require(race.digest((game/"WorldRal/SETUP/SETUP.CFG").read_bytes()) ==
                 "a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076", "SETUP")
    args = argparse.Namespace(game=game, dosbox=dosbox, output=output, lane=0, wait=0, option=1,
                              screen=True, prepared=0, windows=False, gov_input=None,
                              timeout=1060, cycles=cycles)
    output.mkdir(parents=True)
    bins, manifest = {}, {}
    for key, expected in race.HASHES.items():
        src = (game / "WorldRal" / key).read_bytes()
        race.require(race.digest(src) == expected, key)
        if key == "RALLY.EXE":
            binary, changes = race.rally(src, output)
        else:
            binary, changes = race.le_binary(src, output, Path(key).stem, 0, 0, screen=True,
                                            timeout_probe=(HERE / "timeout.S", coast))
        bins[key] = binary
        manifest[key] = dict(reference=expected, experiment=race.digest(binary), patch=changes)
    archive = output / "recorded"
    archive.mkdir()
    race.grid.track.write_json(archive / "patch.json", manifest)
    _, _, state = race.inputs()
    ok = race.run(args, bins, archive, "00", state)
    if not collect(output) or not ok:
        raise SystemExit("Incomplete or noisy run")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("game", "dosbox", "output"):
        parser.add_argument(arg, type=lambda path: Path(path).resolve())
    parser.add_argument("coast", type=int, choices=(0, 1, 2))
    parser.add_argument("cycles", type=int)
    launch(**vars(parser.parse_args()))
