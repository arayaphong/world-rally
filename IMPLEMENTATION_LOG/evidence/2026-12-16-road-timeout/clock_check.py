"""Calibrate frame clock consistency against unseeded lap traces from 15 December."""
from collections import Counter
import csv
from pathlib import Path
from tempfile import TemporaryDirectory
import sys
from verify_timeout import BASE, HERE, check_clock, lap, raw, require, write


def baseline(out):
    rows = []
    total = Counter()
    with (BASE / "catalog/summary.csv").open() as f:
        for entry in csv.DictReader(f):
            if entry["prepared"] != "0":
                continue
            key = entry["id"]
            samples = list(lap.RACE.iter_unpack(raw(BASE / "recorded" / key, "RACE.OUT")[12:]))
            elapsed = 0
            gaps = Counter()
            for row in samples:
                elapsed += row[1]
                gaps[row[11] - elapsed] += 1
            total.update(gaps)
            rows.append([*check_clock(samples, key), gaps[-1], gaps[0], gaps[1]])
    require(len(rows) == 25 and total == {-1: 14850, 0: 118913, 1: 44269}, "clock baseline")
    write(out, "baseline", "id frames first_clock last_clock min_gap max_gap min_step max_step "
          "minus_one equal plus_one".split(), rows)
    print("PASS", len(rows), "prior races,", sum(total.values()), "clock samples")


if __name__ == "__main__":
    if sys.argv[1:] == ["--write"]:
        baseline(HERE)
    else:
        with TemporaryDirectory() as tmp:
            baseline(Path(tmp))
            require((Path(tmp) / "baseline.csv").read_bytes() == (HERE / "baseline.csv").read_bytes(),
                    "baseline table")
