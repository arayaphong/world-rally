#!/usr/bin/env python3
"""Project the loaded fixed-object overlaps at selected LEVEL31 positions."""

import argparse
import csv
import gzip
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-object-cases"))
from probe_course_contacts import course, read_courses, signed_word

SPRITE_BASE = 0x1000
BOX = struct.Struct("<4h")
OBJECT = struct.Struct("<HH16h")


def floor(loaded, row, fraction):
    current = struct.unpack_from("<h", loaded.rows, row * 14 + 2)[0]
    following = struct.unpack_from("<h", loaded.rows, (row + 1) * 14 + 2)[0]
    return current + ((following - current) * fraction >> 6)


def placements(loaded, special, first, last):
    groups = {}
    for row in range(first, last + 2):
        group = struct.unpack_from("<H", loaded.rows, row * 14)[0]
        start = struct.unpack_from("<I", loaded.groups, group * 4)[0]
        entries = []
        for _offset, (sprite, x, z, local) in course.group_objects(loaded.objects, start):
            if sprite < SPRITE_BASE:
                descriptor = loaded.descriptor(sprite)
            else:
                offset = (sprite - SPRITE_BASE) * OBJECT.size
                descriptor = special[offset:offset + OBJECT.size]
            flags, depth = struct.unpack_from("<HH", descriptor)
            if flags >> 12 not in (0, 1):
                continue
            x = signed_word(x) - 400
            elevation = signed_word(z) - floor(loaded, row, local)
            for left, bottom, right, top in BOX.iter_unpack(descriptor[4:]):
                if (left, bottom) == (-32768, -32768):
                    break
                center = row * 64 + local
                half_depth = depth // 2
                entries.append((center - half_depth - 20, center + half_depth,
                                x + left - 41, x + right + 41, elevation + bottom, elevation + top, sprite))
        groups[row] = entries
    return groups


def blocked(loaded, entries, distance, altitude):
    row, fraction = divmod(distance, 64)
    height = -floor(loaded, row, fraction) - altitude
    for first, last, left, right, bottom, top, sprite in (*entries[row], *entries[row + 1]):
        if first <= distance <= last and bottom <= height and height - 46 <= top:
            yield left, right, sprite


def clearance_at_any_height(loaded, entries, distance, ceiling):
    row, fraction = divmod(distance, 64)
    ground = floor(loaded, row, fraction)
    heights = (1 << (ceiling + 1)) - 1
    spans = []
    cuts = {-800, 801}
    for first, last, left, right, bottom, top, _ in (*entries[row], *entries[row + 1]):
        low = max(0, -ground - top - 46)
        high = min(ceiling, -ground - bottom)
        left, right = max(left, -800), min(right, 800)
        if first <= distance <= last and low <= high and left <= right:
            spans.append((left, right, ((1 << (high - low + 1)) - 1) << low))
            cuts.update((left, right + 1))
    cuts = sorted(cuts)
    closed = []
    for left, right in zip(cuts, cuts[1:]):
        covered = 0
        for start, end, mask in spans:
            if start <= left <= end:
                covered |= mask
        if covered == heights:
            closed.append((left, right - 1, 0))
    return list(allowed_intervals(closed))


def connect(loaded, entries, first, last, ceiling):
    # Allow any shift within one open interval at fixed forward distance.
    # This is a geometric relaxation and does not simulate steering or flight.
    reachable = [(-200, 200)]
    last_right = None
    for distance in range(first, last + 1):
        intervals = clearance_at_any_height(loaded, entries, distance, ceiling)
        reachable = [(left, right) for left, right in intervals
                     if any(left <= end and right >= start for start, end in reachable)]
        farther = [(max(401, left), right) for left, right in reachable if right >= 401]
        if farther:
            last_right = {"distance": distance, "intervals": farther}
    return {"maximum_altitude": ceiling, "last_right": last_right,
            "right_at_goal": any(right >= 401 for left, right in reachable)}


def lane_mask(intervals):
    mask = 0
    for left, right in intervals:
        mask |= ((1 << (right - left + 1)) - 1) << (left + 800)
    return mask


def connect_with_step(masks, maximum_lateral_step):
    reachable = lane_mask([(-200, 200)]) & masks[0]
    for allowed in masks[1:]:
        next_positions = reachable
        for shift in range(1, maximum_lateral_step + 1):
            next_positions |= reachable << shift | reachable >> shift
        reachable = next_positions & allowed
    return bool(reachable >> (401 + 800))



def allowed_intervals(blocks):
    left = -800
    for low, high, _ in sorted(blocks):
        if high < left:
            continue
        if low > 800:
            break
        if low > left:
            yield left, low - 1
        left = high + 1
    if left <= 800:
        yield left, 800


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("special", type=Path, help="archived SPECIAL.OUT.gz")
    parser.add_argument("output", type=Path)
    parser.add_argument("--first", type=int, default=125)
    parser.add_argument("--last", type=int, default=205)
    parser.add_argument("--altitude", type=int, nargs="+", default=[0, 64, 165])
    parser.add_argument("--step", type=int, default=4)
    parser.add_argument("--connectivity", type=Path, help="also test geometric connectivity to the ramp")
    args = parser.parse_args()
    loaded = read_courses()["LEVEL31"]
    special = gzip.decompress(args.special.read_bytes())
    groups = placements(loaded, special, args.first, args.last)
    with args.output.open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(("distance", "row", "altitude", "clear_intervals", "blocked_by"))
        for d in range(64 * args.first, 64 * (args.last + 1), args.step):
            for altitude in args.altitude:
                obstacles = list(blocked(loaded, groups, d, altitude))
                ranges = " ".join(f"{left}:{right}" for left, right in allowed_intervals(obstacles))
                sprites = " ".join(map(str, sorted({obstacle[-1] for obstacle in obstacles})))
                writer.writerow((d, d // 64, altitude, ranges, sprites))
    if args.connectivity:
        if not args.first <= 180 <= args.last:
            raise ValueError("connectivity requires data through row 180")
        first, last = args.first * 64, 180 * 64
        result = []
        for height in (0, 64, 75, 76, 77, 90, 120, 164, 165):
            outcome = connect(loaded, groups, first, last, height)
            masks = [lane_mask(clearance_at_any_height(loaded, groups, distance, height))
                     for distance in range(first, last + 1)]
            outcome["with_lateral_step_limit"] = {limit: connect_with_step(masks, limit)
                                                   for limit in (8, 16, 32, 48, 64)}
            result.append(outcome)
        args.connectivity.write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
