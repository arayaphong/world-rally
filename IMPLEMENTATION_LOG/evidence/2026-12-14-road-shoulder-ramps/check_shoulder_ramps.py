#!/usr/bin/env python3
"""Replay the 15 shoulder ramp sections left open by the center-lane DOSBox catalog."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from itertools import pairwise
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
TRANSITIONS = HERE.parent / "2026-12-14-road-transitions"
sys.path.insert(0, str(TRANSITIONS))
import check_transitions as track
from check_transitions import HANDOFF, live

MAP_TRACE = "ROWSURF.OUT"
MAP_ROW = struct.Struct("<5I")
WRITE_TRACE = "SURFWR.OUT"
MAP_WRITE = struct.Struct("<6I")
WRITE_HOOK = (0x648D6, "668946046640", "observe_shoulder_write")


def match_writes(raw, sensed):
    writes = {}
    for frame, cell, before, after, odd_before, odd_after in MAP_WRITE.iter_unpack(raw):
        writes[frame, cell] = before, after
        writes[frame, cell + 14] = odd_before, odd_after
    adjacent = 0
    missing = []
    witnesses = []
    for previous, current in pairwise(sensed):
        frame, distance, *codes = previous
        following, next_distance, *next_codes = current
        row = distance >> 6
        if row != next_distance >> 6:
            continue
        for lane, (before, after) in enumerate(zip(codes, next_codes, strict=True)):
            if before == after:
                continue
            adjacent += 1
            offset = row * 14 + 4 + 2 * lane
            if writes.get((frame, offset)) != (before, after):
                missing.append([frame, row, lane, before, after])
            elif len(witnesses) < 8:
                witnesses.append({"row": row, "lane": ("left", "center", "right")[lane], "from": before,
                                  "to": after, "frame_before_store": frame, "next_frame": following})
    return {"writes": len(raw) // MAP_WRITE.size, "same_row_changes": adjacent, "missing_writes": missing,
            "examples": witnesses}


def inspect_shoulder(case, raw, tiles, table):
    sensed = list(MAP_ROW.iter_unpack(raw[MAP_TRACE]))
    sampled_positions = [(values[0], values[3]) for values in track.ROW.iter_unpack(raw["TRANS.OUT"])]
    if [(frame, distance) for frame, distance, *_ in sensed] != sampled_positions:
        return {"problems": ["live track row is not aligned with the player trace"]}, []
    map_by_frame = {frame: (left, center, right) for frame, _, left, center, right in sensed}
    result, rows = track.inspect_trace(case, raw, tiles, table, live_codes=map_by_frame)
    changed = {}
    for frame, distance, *codes in sensed:
        saved = tiles[distance >> 6][1:]
        for lane, (earlier, current) in enumerate(zip(saved, codes, strict=True)):
            if earlier != current:
                key = f"{lane}:{earlier}->{current}"
                changed.setdefault(key, {"lane": ("left", "center", "right")[lane], "earlier": earlier,
                                         "current": current, "first_frame": frame, "distance": distance,
                                         "frames": 0})["frames"] += 1
    result["live_surface_changes"] = list(changed.values())
    if WRITE_TRACE in raw:
        comparison = match_writes(raw[WRITE_TRACE], sensed)
        result["live_writes"] = comparison
        if comparison["missing_writes"] or not comparison["same_row_changes"] or comparison["writes"] >= 4096:
            result["problems"].append("live code changes are missing an observed write or trace capacity was reached")
    if not rows:
        return result, rows
    track.summarize_jump(case, rows, result["events"], result)
    if not case.get("uses_air_descriptor", True) and not 0 < result.get("apex_gap", 0) < 0x20000:
        result["problems"].append("brief jump did not stay below the ground-selector height threshold")
    launch = result["launch"]
    if launch is not None:
        sign = -1 if case["lane"] == "left" else 1
        before = [r for r in rows if r["frame"] < launch["frame"]]
        buildup = []
        for row in reversed(before):
            if not row["ramp_height_after"] or not row["ramp_target"]:
                break
            buildup.append(row)
        result["buildup_frames"] = len(buildup)
        if not buildup or any(sign * row["lateral"] <= 400 for row in buildup):
            result["problems"].append("ramp buildup was not sustained in the requested shoulder")
    return result, rows


def cases_for(inventory, lateral, percent, speed):
    covered = {(case["course"], case["lane"], case["ramp"]["first"])
               for case in track.race_cases(inventory) if case.get("jump_timing") == "charged"}
    cases = []
    for section in inventory:
        course = section["course"]
        for lane, sign in (("left", -1), ("right", 1)):
            for ramp in section["ramps"][lane]:
                first, last = ramp["first"], ramp["last"]
                if (course, lane, first) in covered:
                    continue
                anchor = max(2, first + (last - first) * percent // 100)
                start = anchor * 64 - 2
                cases.append({"case": f"shoulder-{course}-{lane}-{first}", "course": course, "mode": 2, "lane": lane,
                              "start": start, "lateral": sign * lateral, "speed": speed, "turn_at": first * 64,
                              "straighten_at": (last + 1) * 64, "ramp": ramp, "jump_timing": "charged",
                              "max_frame": 680})
    return cases


def brief_case(inventory):
    base = next(case for case in cases_for(inventory, 490, 0, 0x50000) if case["case"] == "shoulder-12-right-240")
    return {**base, "case": base["case"] + "-brief", "uses_air_descriptor": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(key, type=lambda value: Path(value).resolve())
    parser.add_argument("--jobs", type=int, default=5)
    parser.add_argument("--lateral", type=int, default=490)
    parser.add_argument("--percent", type=int, default=0)
    parser.add_argument("--speed", type=lambda value: int(value, 0), default=0x50000)
    parser.add_argument("--max-frame", type=int)
    parser.add_argument("--cases", nargs="+")
    parser.add_argument("--poses", type=Path)
    parser.add_argument("--writes", action="store_true", help="trace the animation writes on LEVEL13 and LEVEL22")
    parser.add_argument("--brief-flight", action="store_true", help="run the separate low-height LEVEL12 jump")
    args = parser.parse_args()
    state = bytes.fromhex(json.loads(args.handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected the captured Scotland handoff")
    grid, tables, inventory = track.loaded_tracks()
    cases = cases_for(inventory, args.lateral, args.percent, args.speed)
    if args.poses:
        chosen = json.loads(args.poses.read_text())
        for case in cases:
            case.update(chosen[case["case"]])
    if args.brief_flight:
        cases = [brief_case(inventory)]
    cases = [case for case in cases if not args.cases or case["case"] in args.cases]
    if not cases or args.cases and set(args.cases) != {case["case"] for case in cases}:
        parser.error("unknown case name")
    if args.max_frame is not None:
        for case in cases:
            case["max_frame"] = args.max_frame
    args.output.mkdir(parents=True)
    extension = args.output / "shoulder-extension.S"
    extension.write_text((TRANSITIONS / "transition_probe.S").read_text() + "\n" +
                         (HERE / "shoulder_map_probe.S").read_text())
    defines = ("ROAD_TRANSITIONS=1", "SHOULDER_MAP=1")
    hooks, extra_traces = track.HOOKS, (MAP_TRACE,)
    if args.writes:
        defines += ("SURFACE_WRITES=1",)
        hooks += (WRITE_HOOK,)
        extra_traces += (WRITE_TRACE,)
    binary, patch = live.make_experiment(
        args.game, args.output, extension=extension, defines=defines,
        extra_targets={"original_takeoff": 0x23B84, "original_landing": 0x23AFE}, extra_hooks=hooks,
    )
    track.write_json(args.output / "probe-binary.json", patch)
    setup, _ = live.build([live.TESTS / "road_replay_probe.c"])
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(track.run_case, args, args.output, case, binary, setup, state,
                             grid[case["course"]], tables[case["course"]], extra_traces=extra_traces,
                             inspect_case=inspect_shoulder) for case in cases]
        results = [task.result() for task in tasks]
    track.write_json(args.output / "summary.json", {"cases": {r["case"]["case"]: r["passed"] for r in results}})
    return 0 if all(r["passed"] for r in results) else 1


if __name__ == "__main__":
    raise SystemExit(main())
