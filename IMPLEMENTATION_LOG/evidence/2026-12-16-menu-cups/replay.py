"""Retry full runs only. Each attempt has its own private DOS drive."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import sys

from capture_cups import HERE, CUPS, run
from check_cups import verify, check_run, COLUMNS
import attempts


def replay(root, dosbox, cup):
    name = CUPS[cup]
    success = [int(p.parent.name.rsplit("-", 1)[1])
               for p in sorted((HERE / "recorded").glob("*/report.json"))
               if p.parent.name.rsplit("-", 1)[0] == name]
    for cycles in dict.fromkeys(success + [24000, 23000, 41000, 24500, 22500, 27000]):
        key = f"{name}-{cycles}"
        recording = root / "recorded" / key
        try:
            run(root, dosbox, cup, cycles)
            check_run(recording, {k: [] for k in COLUMNS})
            return True
        except (SystemExit, ValueError, FileNotFoundError) as exc:
            if recording.exists():
                recording.rename(root / key / "rejected")
            (root / key / "rejection.txt").write_text(str(exc) + "\n")
            print("Rejected", key, exc, flush=True)
    return False


if __name__ == "__main__":
    output, exe = map(Path, sys.argv[1:])
    with ThreadPoolExecutor(3) as pool:
        results = list(pool.map(lambda n: replay(output, exe, n), CUPS))
    attempts.main(output, output / "diagnostics", output / "recorded")
    if not all(results):
        raise SystemExit("Incomplete coverage. See diagnostics/attempts.csv")
    verify(output, output / "catalog")
