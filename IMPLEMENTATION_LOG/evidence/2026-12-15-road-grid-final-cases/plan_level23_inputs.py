#!/usr/bin/env python3
"""Find throttle, coast and brake sequences for the exact LEVEL23 crest comparison."""

import argparse
from collections import defaultdict
import gzip
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-grid-reachability"))
from check_grid import PACE_FIELDS, PACE_ROW, pace_intervals, track

COMPARISON_START = 69 * 64
COMPARISON_END = COMPARISON_START + 64
THRESHOLD = 458752
FIXED_UNIT = 1 << 16
MASK = (1 << 32) - 1


def trace(report_path, report, name, layout, fields):
    raw = gzip.decompress((report_path.parent / (name + ".OUT.gz")).read_bytes())
    if sha256(raw).hexdigest() != report["trace"][name + ".OUT"]["sha256"]:
        raise ValueError(f"{name} observation hash differs from the report")
    return track.decode(layout, fields, raw)


def signed(value):
    return (value + (1 << 31)) % (1 << 32) - (1 << 31)


def slope_at(heights, distance):
    row, fraction = divmod(distance, 64)
    before = heights[row] - heights[row - 1]
    after = heights[row + 1] - heights[row]
    return before * 1024 + (after - before) * fraction * 16


def sorted_samples(path, report, heights):
    samples = trace(path, report, "PACE", PACE_ROW, PACE_FIELDS)
    transition = {row["frame"]: row for row in trace(path, report, "TRANS", track.ROW, track.ROW_FIELDS)}
    for a, b in zip(samples, samples[1:]):
        if a["frame"] + 1 != b["frame"] or a["delta"] != 1:
            continue
        distance = a["distance"]
        if a["fraction"] % FIXED_UNIT or b["fraction"] % FIXED_UNIT:
            raise ValueError("unexpected distance fraction encoding")
        motion = ((b["distance"] - distance) * FIXED_UNIT +
                  ((b["fraction"] - a["fraction"]) >> 16))
        steering = a["steering"] + a["turn_force"] + a["lateral_adjustment"]
        drift = abs(signed(a["curve"] - steering))
        observed = transition[a["frame"]]
        slope = slope_at(heights, distance)
        limit = THRESHOLD - (slope >> 1)
        if not observed["grounded"] or slope != signed(a["slope"]) or limit != observed["limit"]:
            continue
        net = a["speed"] - a["drag"]
        normal = net - (((drift * (net >> 16)) & MASK) >> 5)
        bonus = motion - normal
        gap = (bonus * limit + a["speed"] * 32 - 1) // (a["speed"] * 32) if a["tail_bonus"] else 0
        if not 0 <= gap <= 1664 or gap * 32 * a["speed"] // limit != bonus:
            raise ValueError(f"distance model cannot reproduce observed advance in frame {a['frame']}")
        yield (a["frame"], distance, a["fraction"] >> 16, a["speed"], observed["keys"] & 3,
               a["drag"], drift, gap)


def drive(speed, limit, slope, key):
    adjustment = slope >> 8
    rate = 1536 - adjustment if key == 1 else 1536 + adjustment
    if speed > limit:
        speed -= rate
        key &= ~1
    if key == 1:
        return min(limit, speed + rate)
    return max(0, speed - rate * (4 if key == 2 else 1))


def find_sequences(samples, heights, first, max_edits, width):
    start = next(i for i, sample in enumerate(samples) if sample[1] >= first)
    if start == 0 or samples[start][0] != samples[start - 1][0] + 1:
        raise ValueError("a contiguous pace sample is required before the first planned input")
    frame, distance, fraction, *_ = samples[start]
    states = [(samples[start - 1][3], distance * FIXED_UNIT + fraction, ())]
    winners = defaultdict(list)
    slopes = {d: slope_at(heights, d) for d in range(first - 20, COMPARISON_END)}
    for expected_frame, sample in enumerate(samples[start:], frame):
        update, observed_distance, observed_fraction, observed_speed, original, drag, drift, gap = sample
        if update != expected_frame or update > frame + 32 or observed_distance > COMPARISON_END + 20:
            break
        observed_position = observed_distance * FIXED_UNIT + observed_fraction
        following = {}
        for speed, position, changes in states:
            distance = position >> 16
            slope = slopes.get(distance)
            if slope is None:
                continue
            limit = THRESHOLD - (slope >> 1)
            for key in (1, 0, 2):
                new_changes = (*changes, (distance, key)) if key != original else changes
                if len(new_changes) > max_edits:
                    continue
                velocity = drive(speed, limit, slope, key)
                net = velocity - drag
                motion = max(0, net - (((drift * (net >> 16)) & MASK) >> 5))
                motion += gap * 32 * velocity // limit
                new_position = position + motion
                end = new_position >> 16
                if COMPARISON_START <= end < COMPARISON_END:
                    margin = min(new_position & 0xffff, FIXED_UNIT - (new_position & 0xffff))
                    if velocity in (THRESHOLD - 1, THRESHOLD) and new_changes:
                        winners[velocity].append((len(new_changes), -margin, update, end, new_changes))
                    if velocity >= THRESHOLD:
                        continue
                velocity_error = abs(velocity - observed_speed)
                distance_error = abs(position - observed_position)
                if end >= COMPARISON_END or distance_error > 8 * FIXED_UNIT or velocity_error > 30000:
                    continue
                cell = (velocity, end, (new_position & 0xffff) >> 13)
                pace_error = min(velocity_error, abs(velocity - THRESHOLD))
                cost = len(new_changes) * 12000 + distance_error + 5 * pace_error
                previous = following.get(cell)
                if previous is None or cost < previous[0]:
                    following[cell] = cost, velocity, new_position, new_changes
        states = [(v, p, ev) for _, v, p, ev in sorted(following.values())[:width]]
        if not states:
            break
    return winners


def replay_case(report, edits, radius):
    case = report["case"]
    overrides = {d: button for first, last, button in pace_intervals(case.get("coast"), case.get("brake"))
                 for d in range(first, last + 1)}
    for position, button in edits:
        overrides.update((d, button) for d in range(position - radius, position + radius + 1))
    replay = case.copy()
    for key, name in ((0, "coast"), (2, "brake")):
        intervals = []
        for d in sorted(d for d, button in overrides.items() if button == key):
            if intervals and intervals[-1][-1] + 1 == d:
                intervals[-1][-1] = d
            else:
                intervals.append([d, d])
        replay[name] = intervals
    return replay


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--start", type=int, nargs="+", default=[4340, 4358, 4370, 4382, 4394, 4405])
    parser.add_argument("--edits", type=int, default=7)
    parser.add_argument("--width", type=int, default=15000)
    parser.add_argument("--limit", type=int, default=12)
    args = parser.parse_args()
    report = json.loads(args.report.read_text())
    if report["case"]["course"] != "23" or not report["valid"]:
        raise ValueError("a clean LEVEL23 report with PACE.OUT is required")
    grid, _, _ = track.loaded_tracks()
    heights = [row[0] for row in grid["23"]]
    samples = list(sorted_samples(args.report, report, heights))
    outcomes = defaultdict(set)
    for start in args.start:
        found = find_sequences(samples, heights, start, args.edits, args.width)
        for speed, candidates in found.items():
            outcomes[speed].update(candidates)
    proposals = []
    for speed, candidates in sorted(outcomes.items()):
        for edits, negative_margin, frame, distance, changes in sorted(candidates)[:args.limit]:
            proposals.append({"speed": speed, "edits": edits, "distance": distance, "frame": frame,
                              "fraction_margin": -negative_margin, "changes": changes,
                              "case": replay_case(report, changes, radius=2)})
    args.output.write_text(json.dumps(proposals, indent=2) + "\n")
    print(f"{len(samples)} usable pace samples, {len(proposals)} proposed input sequences")


if __name__ == "__main__":
    main()
