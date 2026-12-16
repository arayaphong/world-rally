"""Repeat the three input patterns, retrying in fresh DOSBox sessions."""
import csv
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import sys
from timeout_run import HERE, launch
from record_timeout import package


def attempt(root, dosbox, coast):
    with (HERE / "catalog/summary.csv").open() as f:
        cycles = [int(r["cycles"]) for r in csv.DictReader(f) if int(r["release_at_lap"]) == coast]
    for rate in dict.fromkeys(cycles + [22000, 23000, 24000, 25000, 22500, 26500]):
        out = root / f"c{coast}-{rate}"
        try:
            launch(root / "game", dosbox, out, coast, rate)
        except SystemExit as exc:
            print(out.name, exc, flush=True)
            continue
        return True
    return False


if __name__ == "__main__":
    root, exe = map(Path, sys.argv[1:])
    with ThreadPoolExecutor(3) as pool:
        passed = list(pool.map(lambda coast: attempt(root, exe, coast), range(3)))
    if not all(passed):
        raise SystemExit("Missing clean run, see per-run recorded/00/report.json")
    package(root, root / "audit")
