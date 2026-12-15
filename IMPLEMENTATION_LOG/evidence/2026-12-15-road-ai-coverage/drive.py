"""DOS grid inputs only. Record selector tables, queue state and moving IDs."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-contact-matrix"))
from capture import grid, inputs, verify

grid.IMAGES += ("USE", "AICUE")
CAP = 4300


def build(args):
    original = grid.live.HERE
    code = (original / "live_bonus_probe.S").read_text()
    for hook, extra in [(".Lkeys:", ".Lauto_use"), ("    call .Ltransition_present", ".Laudit_present"),
                        ("    call .Ltransition_flush", ".Laudit_flush")]:
        if code.count(hook) != 1:
            raise ValueError(hook)
        code = code.replace(hook, hook + "\n    call " + extra)
    marker = "    inc dword ptr [ebx + written]"
    if code.count(marker) != 1:
        raise ValueError(marker)
    code = code.replace(marker, "    call .Laudit_row\n" + marker)
    (args.output / "live_bonus_probe.S").write_text(code + "\n" + (HERE / "observe.S").read_text())
    grid.live.HERE = args.output
    try:
        return grid.build_binary(args.game, args.output, capacity=CAP, fixed_contacts=True)
    finally:
        grid.live.HERE = original


def options():
    parser = argparse.ArgumentParser()
    for key in ("game", "dosbox", "output"):
        parser.add_argument(key, type=lambda s: Path(s).resolve())
    parser.add_argument("--courses", nargs="+")
    parser.add_argument("--cycles", type=int, default=24000)
    parser.add_argument("--jobs", type=int, default=8)
    return parser


def start(state, option):
    return state[:0xcf] + (~option & 0xffffffff).to_bytes(4, "little") + state[0xd3:]


def main():
    parser = options()
    parser.add_argument("--option", type=int, choices=(0, 1), default=1)
    parser.add_argument("--lane", type=int, default=0)
    args = parser.parse_args()
    tracks, targets, state = inputs()
    state = start(state, args.option)
    args.output.mkdir(parents=True)
    binary, manifest = build(args)
    setup, _ = grid.live.build([grid.live.TESTS / "road_replay_probe.c"])
    archive = args.output / "grids"
    archive.mkdir()
    grid.track.write_json(archive / "probe-binary.json", manifest)

    def drive(n):
        cfg = dict(name=n, course=n, profile="fast", aim=[], shoulder=490, goal=len(tracks[n])*64-512,
                   mark=900, max_frame=CAP-50, capacity=CAP, fixed_contacts=True, option=args.option,
                   biases=[[0, len(tracks[n])-1, args.lane]] if args.lane else [],
                   speed_cap=0x7fffffff, corner_speed=0x46000, corner_heading=10000, protected_cycles=args.cycles)
        report = grid.run_case(args, cfg, binary, setup, state, tracks[n], targets[n])
        folder = args.output / n
        dest = archive / n
        shutil.copytree(folder, dest, ignore=shutil.ignore_patterns("dosbox"))
        info = {}
        for name in ("AUDIT.OUT", "dosbox.log", "DRIVE.IN", "STATE.BIN"):
            source = folder / "dosbox" / name
            if source.is_file():
                data = source.read_bytes()
                (dest / (name+".gz")).write_bytes(gzip.compress(data, mtime=0))
                info[name] = sha256(data).hexdigest()
        grid.track.write_json(dest / "extra.json", info)
        return report["valid"] and "AUDIT.OUT" in info

    with ThreadPoolExecutor(args.jobs) as pool:
        status = list(pool.map(drive, args.courses or sorted(tracks)))
    if not all(status):
        raise SystemExit("inspect incomplete drives")


if __name__ == "__main__":
    main()
