#!/usr/bin/env python3
"""Propose timed brake and coast inputs near the LEVEL23 crest from an existing race trace."""

import argparse
import gzip
import json
from hashlib import sha256
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-grid-reachability"))
from check_grid import pace_intervals, track

CREST_START = 69 * 64
BASE_RATE = 1536


def speed_update(speed, limit, slope_adjustment, delta, keys):
    rate = BASE_RATE - slope_adjustment if keys == 1 else BASE_RATE + slope_adjustment
    if speed > limit:
        speed -= rate
        keys &= ~1
    if keys == 1:
        return min(speed + rate * delta, limit)
    return max(0, speed - rate * delta * (4 if keys == 2 else 1))


def search(rows, wanted):
    # Keep the least predicted distance drift for each speed and number of input edits.
    states = {(rows[0]["surface_speed"], 0): (0, ())}
    witnesses = []
    for row in rows:
        before, after = row["distance"], row["distance_after"]
        observed, delta = row["speed_after"], row["delta"]
        original = row["keys"] & 3
        slope = BASE_RATE - row["rate"] if original == 1 else row["rate"] - BASE_RATE
        following = {}
        for (speed, edits), (error, changes) in states.items():
            for keys in (1, 0, 2):
                new_speed = speed_update(speed, row["limit"], slope, delta, keys)
                new_edits = edits + (keys != original)
                new_error = error + (new_speed - observed) * delta
                if new_edits > 6 or abs(new_speed - observed) > 26000 or abs(new_error) > 4 * 65536:
                    continue
                new_changes = changes if keys == original else (*changes, (before, after - 1, keys))
                if CREST_START <= after < CREST_START + 64 and new_speed == wanted and new_changes:
                    witnesses.append((new_edits, abs(new_error), after, new_changes))
                if after >= CREST_START and new_speed >= 458752:
                    continue
                index = new_speed, new_edits
                existing = following.get(index)
                if existing is None or abs(new_error) < abs(existing[0]):
                    following[index] = new_error, new_changes
        states = following
        if not states or after >= CREST_START + 64:
            break
    return sorted(set(witnesses))


def windows(positions, keys):
    spans = []
    for distance in sorted(distance for distance, value in positions.items() if value == keys):
        if spans and spans[-1][1] + 1 == distance:
            spans[-1][1] = distance
        else:
            spans.append([distance, distance])
    return spans


def propose(report_path, limit):
    report = json.loads(report_path.read_text())
    case = report["case"]
    if case["course"] != "23" or not report["valid"]:
        raise ValueError("a clean archived LEVEL23 report is required")
    raw = gzip.decompress((report_path.parent / "TRANS.OUT.gz").read_bytes())
    if sha256(raw).hexdigest() != report["trace"]["TRANS.OUT"]["sha256"]:
        raise ValueError("race trace hash differs from the report")
    rows = [row for row in track.decode(track.ROW, track.ROW_FIELDS, raw)
            if 4335 <= row["distance"] < 4481]
    if not rows:
        raise ValueError("the race did not reach the approach to the LEVEL23 comparison")
    baseline = {distance: keys for first, last, keys in pace_intervals(case.get("coast"), case.get("brake"))
                for distance in range(first, last + 1)}
    for speed in (458751, 458752):
        for edited, error, distance, changes in search(rows, speed)[:limit]:
            keys = baseline.copy()
            for first, last, command in changes:
                keys.update((position, command) for position in range(first, last + 1))
            yield {"predicted_speed": speed, "comparison_distance": distance, "edited_updates": edited,
                   "travel_error_in_fixed_units": error,
                   "case": {**case, "coast": windows(keys, 0), "brake": windows(keys, 2)}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--limit", type=int, default=2)
    args = parser.parse_args()
    args.output.write_text(json.dumps(list(propose(args.report, args.limit)), indent=2) + "\n")


if __name__ == "__main__":
    main()
