"""Package finished attempts, keeping noisy or incomplete trials out of the reference set."""
import argparse
import gzip
import json
from pathlib import Path
import shutil
from timeout_run import HERE, collect, race
from verify_timeout import raw, read, require, verify, write


def trials(table_root, output=None):
    info = read_details(table_root)
    accepted = {f.parents[1].name for f in table_root.glob("recorded/*/00/report.json")}
    rows = []
    for key, data in sorted(info.items()):
        report, log = data["report"], data["log"]
        require(race.digest(log.encode()) == report["sha256"]["dosbox.log"], (key, "log"))
        binary = bytes.fromhex(data["stages_hex"])
        if binary:
            require(race.digest(binary) == report["sha256"]["STAGES.OUT"], key)
        warnings = [s.split("Illegal ", 1)[1] for s in log.splitlines() if "Illegal " in s]
        require(bool(warnings) == report["illegal"], (key, "warnings"))
        ok = key in accepted
        require(ok == report["complete"], (key, "archive"))
        if ok:
            folder = table_root / "recorded" / key
            require(report == read(folder / "00/report.json") and
                    data["manifest"] == read(folder / "patch.json"), key)
        rows.append([key, int(key[1]), report["cycles"], report["status"], data["dos_status"],
                     int.from_bytes(binary[:2], "little") if binary else "", binary.hex(),
                     len(warnings), warnings[0].strip() if warnings else "",
                     sum(n.startswith("clk") for n in report["frames"]), int(ok)])
    require(accepted == {x[0] for x in rows if x[-1]}, "missing trial")
    if output is not None:
        write(output, "attempts", "id release_at_lap cycles host_exit dos_status road_exit stages_hex "
              "warnings first_warning clock_images accepted".split(), rows)
    print("PASS", len(rows), "attempts,", len(accepted), "accepted,", len(rows)-len(accepted), "excluded")


def read_details(root):
    return json.loads(gzip.decompress((root / "diagnostics/runs.json.gz").read_bytes()))


def package(source, dest):
    details = {}
    diag = dest / "diagnostics"
    diag.mkdir(exist_ok=True, parents=True)
    for attempt in sorted(source.glob("c[012]-*")):
        if not attempt.is_dir():
            continue
        recorded = attempt / "recorded"
        run = recorded / "00"
        # Also supports the first collection, where the drive-relative files
        # were still under wrf/ when the general lap collector exited.
        ok = collect(attempt)
        report = read(run / "report.json")
        files = report["sha256"]
        details[attempt.name] = dict(
            manifest=read(recorded / "patch.json"), report=report,
            log=raw(run, "dosbox.log").decode(),
            stages_hex=raw(run, "STAGES.OUT").hex() if "STAGES.OUT" in files else "",
            dos_status=raw(run, "STATUS.TXT").decode().strip() if "STATUS.TXT" in files else "")
        if ok:
            shutil.copytree(recorded, dest / "recorded" / attempt.name)
    (diag / "runs.json.gz").write_bytes(gzip.compress(json.dumps(details, sort_keys=True).encode(), mtime=0))
    trials(dest, diag)
    verify(dest, dest / "catalog")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    package(args.source, args.destination)
