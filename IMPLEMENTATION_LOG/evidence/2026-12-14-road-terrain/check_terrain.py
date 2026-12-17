#!/usr/bin/env python3
"""Drive stock bridge and crest sections in DOSBox, with branch-level height observations."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from itertools import pairwise
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
TRANSITIONS = HERE.parent / "2026-12-14-road-transitions"
sys.path.insert(0, str(TRANSITIONS))
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-object-cases"))
import check_transitions as track
from check_transitions import CLEAN_EXIT, DOWN, HANDOFF, RECOVERY, UP, live
from probe_course_contacts import course as course_tables, read_courses, signed_word

TERRAIN = struct.Struct("<IIIiI5iI")
TERRAIN_FIELDS = ("frame", "kind", "distance", "lateral", "speed", "map_floor", "object_floor",
                  "effective_height", "object_slope", "vertical_effect", "flags")
DECK, GATE, CREST_FALL, OTHER_FALL, MAP_TOUCH, OBJECT_TOUCH, CREST_SCAN = range(1, 8)
NO_OBJECT, CREST_SPEED, BRIDGE_RISE = 0x7fffffff, 0x70000, 0x180000
TERRAIN_HOOKS = (
    (0x50455, "8b86ec000000894660", "observe_deck"),
    (0x5051D, "817e2c00000700", "observe_crest_gate"),
    (0x50526, "66c7869c0000000200", "observe_crest_fall"),
    (0x50544, "66c7869c0000000400", "observe_other_fall"),
    (0x50395, "897e60c7467800000000", "observe_map_touch"),
    (0x5030D, "8b86ec000000894660", "observe_object_touch"),
    (0x504EB, "8b6e24c1ed06", "observe_crest_scan"),
)
TRACE_NAMES = (*track.TRACE_NAMES, "TERRAIN.OUT")
IMAGES = ("DECK", "SCAN", "GATE", "FALL", "TOUCH", "CLEAR")


def inventory(grid):
    result = []
    for course, tiles in grid.items():
        result.append({"course": course, "rows": len(tiles), "candidates": []})
        h = [tile[0] for tile in tiles]
        for row, current in enumerate(h):
            if h[row - 1] <= h[row - 2] or h[row - 1] <= current:
                continue
            forward = [h[(row + offset) % len(h)] for offset in range(1, 6)]
            compared = [current, *forward]
            first_non_drop = next((i for i in range(1, 6) if compared[i] >= compared[i - 1]), None)
            result[-1]["candidates"].append({"row": row, "heights": [h[row - 2], h[row - 1], *compared],
                                             "first_non_drop": first_non_drop})
    return result


def scenarios(crest_inventory):
    cases = []
    for course in crest_inventory:
        number = course["course"]
        for candidate in course["candidates"]:
            row = candidate["row"]
            start, end = row * 64, (row + 1) * 64
            kind = "crest-long" if candidate["first_non_drop"] is None else "crest-fast"
            cases.append({"case": f"crest-{number}-{row}", "kind": kind, "mode": 2,
                          "course": number, "start": start - 3, "lateral": 0, "speed": 0x76000,
                          "window": [start, end], "max_frame": 610 if kind == "crest-fast" else 555,
                          "candidate": candidate})
    cases += [{**case, "case": case["case"] + "-slow", "kind": "crest-slow", "speed": 0x60000}
              for case in cases if case["kind"] == "crest-fast"]
    base = next(case for case in cases if case["case"] == "crest-23-69")
    cases += [{**base, "case": f"crest-23-69-{name}", "speed": seed, "first_gate_speed": measured}
              for name, seed, measured in (("at-cutoff", 0x71200, CREST_SPEED),
                                            ("below-cutoff", 0x711ff, CREST_SPEED - 1))]
    cases += [{"case": f"bridge-21-{name}", "kind": f"bridge-{name}", "mode": 2, "course": "21",
               "start": 204 * 64 - 2, "lateral": lane, "speed": 0x50000, "window": [204 * 64, 220 * 64],
               "max_frame": 925}
              for name, lane in (("deck", 0), ("bypass", 240))]
    return cases


def deck_inventory(grid):
    samples = {}
    loaded = read_courses()
    for level, tiles in grid.items():
        course = loaded["LEVEL" + level]
        rows = {}
        for row in range(len(tiles)):
            group = course_tables.WORD.unpack_from(course.rows, 14 * row)[0]
            start = struct.unpack_from("<I", course.groups, 4 * group)[0]
            for offset, (sprite, x, height, distance) in course_tables.group_objects(course.objects, start):
                data = course.descriptor(sprite)
                if not data or struct.unpack_from("<H", data)[0] >> 12 != 3:
                    continue
                left, _, right, _ = struct.unpack_from("<4h", data, 4)
                floor, next_floor = tiles[row][0], tiles[(row + 1) % len(tiles)][0]
                level_at_object = floor + (next_floor - floor) * distance // 64 - signed_word(height)
                rows.setdefault(row, []).append({"sprite": sprite, "offset": offset, "distance": distance,
                                                "lateral": x - 400, "left": left, "right": right,
                                                "height": level_at_object})
        if rows:
            samples[level] = rows
    return samples


def deck_height(samples, row_count, distance, lateral):
    row, fraction = divmod(distance, 64)
    ahead, behind = None, None
    for index in (row + 1, row, row - 1):
        for sample in samples.get(index % row_count, ()):
            delta = (index - row) * 64 + sample["distance"] - fraction
            if delta >= 0 and (ahead is None or delta < ahead[0]):
                ahead = delta, sample
            if delta < 0 and (behind is None or delta >= behind[0]):
                behind = delta, sample
    if ahead is None or behind is None:
        return None
    ahead_at, front = ahead
    behind_at, rear = behind
    gap = ahead_at - behind_at
    if gap >= 32 or front["lateral"] + front["left"] > lateral + 41 or front["lateral"] + front["right"] < lateral - 41:
        return None
    signed_rise = (front["height"] - rear["height"]) << 16
    slope = abs(signed_rise) // gap
    if signed_rise < 0:
        slope = -slope
    return (rear["height"] << 16) - slope * behind_at, slope


def observe(case, blobs, tiles, table, samples):
    summary, rows = track.inspect_trace(case, blobs, tiles, table)
    events = track.decode(TERRAIN, TERRAIN_FIELDS, blobs["TERRAIN.OUT"])
    if not rows:
        return summary, rows
    by_frame = {item["frame"]: item for item in rows}
    summary["terrain_event_counts"] = {str(kind): sum(e["kind"] == kind for e in events)
                                       for kind in range(DECK, CREST_SCAN + 1)}
    start, end = case["window"]
    section = [e for e in events if start <= e["distance"] < end]
    if any(row["keys"] & (16 | 32) for row in rows):
        summary["problems"].append("jump or item input appeared")
    for event in events:
        distance = event["distance"]
        tile, fraction = divmod(distance, 64)
        if event["frame"] not in by_frame or tile >= len(tiles):
            summary["problems"].append("height hook outside the player timeline")
            continue
        floor, next_floor = tiles[tile][0], tiles[(tile + 1) % len(tiles)][0]
        if event["map_floor"] != (floor << 16) + (next_floor - floor) * fraction * 1024:
            summary["problems"].append((event["frame"], "MAP floor sample mismatch"))
        if event["kind"] in (DECK, OBJECT_TOUCH):
            previous = by_frame[event["frame"]]
            expected = deck_height(samples, len(tiles), previous["distance"], previous["lateral"])
            if expected != (event["object_floor"], event["object_slope"]):
                summary["problems"].append((event["frame"], "object height or slope differs from loaded points"))

    checkpoints = {}
    scan = next((e for e in section if e["kind"] == CREST_SCAN), None)
    gate = next((e for e in section if e["kind"] == GATE), None)
    fall = next((e for e in section if e["kind"] in (CREST_FALL, OTHER_FALL)), None)
    touch = next((e for e in events if fall and e["frame"] > fall["frame"]
                  and e["kind"] in (MAP_TOUCH, OBJECT_TOUCH)), None)
    gate_picture = gate if gate and (not fall or gate["frame"] != fall["frame"]) else None
    for name, event in (("gate", gate_picture), ("fall", fall), ("touch", touch)):
        if event:
            checkpoints[name] = event["frame"]
    if scan and case["kind"] == "crest-long":
        checkpoints["scan"] = scan["frame"]
    summary.update({"scan": scan, "gate": gate, "fall": fall, "touch": touch, "capture_frames": checkpoints})

    if case["kind"].startswith("bridge-"):
        summarize_bridge(case, rows, section, summary, by_frame)
    else:
        summarize_crest(case, rows, section, summary, by_frame)
    return summary, rows


def summarize_bridge(case, rows, section, summary, by_frame):
    deck = [event for event in section if event["kind"] == DECK]
    support = [e for e in deck if e["object_floor"] - e["map_floor"] >= BRIDGE_RISE]
    first = support[0] if support else None
    clear = next((r for r in rows if r["distance_after"] >= case["window"][1]), None)
    summary.update({"first_elevated_support": first, "elevated_support_frames": len(support), "clear": clear,
                    "max_elevation": max((e["object_floor"] - e["map_floor"] for e in support), default=0)})
    summary["support_span"] = [deck[0], deck[-1]] if deck else []
    if first:
        summary["capture_frames"]["deck"] = first["frame"]
    if clear:
        summary["capture_frames"]["clear"] = clear["frame"]
    if not clear:
        summary["problems"].append("did not reach the far side of the bridge section")
    elif not any(r["frame"] >= clear["frame"] and r["grounded"] and not r["flags_after"] & (UP | DOWN | RECOVERY)
                 for r in rows):
        summary["problems"].append("missing ground contact beyond the bridge")
    if case["kind"] == "bridge-deck":
        grounded_on_object = [e for e in support if by_frame[e["frame"]]["descriptor"] == track.AIR
                              and not by_frame[e["frame"]]["flags_after"] & (UP | DOWN)]
        summary["air_descriptor_on_deck"] = len(grounded_on_object)
        if (len(support) < 10 or not grounded_on_object or deck[0]["distance"] >> 6 != 204
                or not 217 <= deck[-1]["distance"] >> 6 <= 218):
            summary["problems"].append("no sustained elevated object support with air descriptor")
    elif deck:
        summary["problems"].append("bypass used object support")
    if summary["fall"] or any(e["kind"] in (MAP_TOUCH, OBJECT_TOUCH) for e in section):
        summary["problems"].append("fall or touchdown branch in the bridge section")


def summarize_crest(case, rows, section, summary, by_frame):
    gates = [e for e in section if e["kind"] == GATE]
    summary["gate_speeds"] = [e["speed"] for e in gates]
    fall = summary["fall"]
    if case["kind"] == "crest-long":
        if not summary["scan"] or summary["scan"]["speed"] < CREST_SPEED or gates or fall:
            summary["problems"].append("expected high-speed scan but no speed gate on a strictly descending slope")
        return
    if case["kind"] == "crest-slow":
        if not gates or any(e["speed"] >= CREST_SPEED for e in gates) or fall:
            summary["problems"].append("low-speed control did not stay below the crest gate")
        return
    if not fall or fall["kind"] != CREST_FALL or not any(
        e["frame"] == fall["frame"] and e["speed"] == fall["speed"] >= CREST_SPEED for e in gates
    ):
        summary["problems"].append("high-speed crest fall branch not observed")
        return
    if "first_gate_speed" in case:
        first = gates[0]
        if first["speed"] != case["first_gate_speed"] or (
            (first["speed"] >= CREST_SPEED) != (fall["frame"] == first["frame"])
        ):
            summary["problems"].append("first observed speed did not match the cutoff case")
    state = by_frame[fall["frame"]]
    summary["fall_state"] = state
    if not state["flags_after"] & DOWN or state["bounces"] != 2 or state["flags_after"] & UP:
        summary["problems"].append("missing the two-bounce descending state")
    touch = summary["touch"]
    landing = next((e for e in summary["events"] if touch and e["kind"] == 2
                    and e["frame"] == touch["frame"] + 1 and e["distance"] == touch["distance"]), None)
    summary["landing_callback"] = landing
    if landing is None:
        summary["problems"].append("missing contact followed by next-frame landing callback")
    else:
        settled = next((row for row, following in pairwise(rows) if row["frame"] > landing["frame"]
                        and all(step["grounded"] and not step["flags_after"] & (UP | DOWN | RECOVERY)
                                for step in (row, following))), None)
        summary["settled"] = settled
        if settled is None:
            summary["problems"].append("missing return to steady ground")


def build_probe(game, output):
    combined = output / "terrain-extension.S"
    combined.write_text((TRANSITIONS / "transition_probe.S").read_text() + "\n" + (HERE / "terrain_probe.S").read_text())
    return live.make_experiment(
        game, output, extension=combined, defines=("ROAD_TRANSITIONS=1", "TERRAIN_EVENTS=1"),
        extra_targets={"original_takeoff": 0x23B84, "original_landing": 0x23AFE},
        extra_hooks=(*track.HOOKS, *TERRAIN_HOOKS),
    )


def run_case(args, case, binary, setup, state, tiles, table, samples):
    out = args.output / case["case"]
    out.mkdir()
    handoff = bytearray(state)
    cup, leg = map(int, case["course"])
    struct.pack_into("<I", handoff, 0xC7, ~(cup * 256 + leg) & 0xFFFFFFFF)
    start, end = case["window"]
    work = out / "dosbox"
    marker = 1 if case["kind"].startswith("bridge-") else 2 if case["kind"] == "crest-long" else 0
    config = (2, 0, case["start"], start, case["lateral"], case["speed"], 0, 0,
              case["max_frame"], marker, 0, 0, 1, end)
    status = live.run(args.game, args.dosbox, work, binary, setup, handoff, config, timeout=100)
    blobs = {}
    for name in (*TRACE_NAMES, *(image + ".VGA" for image in IMAGES)):
        file = work / name
        if file.exists():
            raw = file.read_bytes()
            blobs[name] = raw
            (out / (name + ".gz")).write_bytes(gzip.compress(raw, mtime=0))
    report = {"case": case, "run": status, "handoff_sha256": sha256(handoff).hexdigest(),
              "trace": {name: {"bytes": len(data), "sha256": sha256(data).hexdigest()} for name, data in blobs.items()},
              "captures": live.save_frames(work, out, IMAGES)}
    if all(name in blobs for name in TRACE_NAMES):
        result, _ = observe(case, blobs, tiles, table, samples)
        expected = result.get("capture_frames", {})
        if expected.keys() != report["captures"].keys():
            result["problems"].append("capture list differs from observed checkpoints")
        for name, info in report["captures"].items():
            info["frame"] = expected.get(name)
    else:
        result = {"problems": ["missing DOSBox trace"]}
    report["result"] = result
    report["passed"] = status == CLEAN_EXIT and not result["problems"]
    track.write_json(out / "report.json", report)
    print(f"{case['case']}: {'PASS' if report['passed'] else result['problems'][:3]}", flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(key, type=lambda path: Path(path).resolve())
    parser.add_argument("--cases", nargs="+")
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--speed", type=lambda value: int(value, 0))
    parser.add_argument("--start-offset", type=int, default=0)
    parser.add_argument("--lateral", type=int)
    parser.add_argument("--max-frame", type=int)
    args = parser.parse_args()
    state = bytes.fromhex(json.loads(args.handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected the recorded Scotland handoff")
    grid, tables, _ = track.loaded_tracks()
    crests = inventory(grid)
    deck = deck_inventory(grid)
    cases = [case for case in scenarios(crests) if not args.cases or case["case"] in args.cases]
    if args.cases and set(args.cases) != {case["case"] for case in cases}:
        parser.error("unknown case name")
    for case in cases:
        case["start"] += args.start_offset
        for key in ("speed", "lateral", "max_frame"):
            if getattr(args, key) is not None:
                case[key] = getattr(args, key)
    args.output.mkdir(parents=True)
    track.write_json(args.output / "crest-inventory.json", crests)
    track.write_json(args.output / "deck-inventory.json", deck)
    binary, patch = build_probe(args.game, args.output)
    track.write_json(args.output / "probe-binary.json", patch)
    setup, _ = live.build([live.TESTS / "road_replay_probe.c"])
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(run_case, args, case, binary, setup, state, grid[case["course"]], tables[case["course"]],
                             deck.get(case["course"], {}))
                 for case in cases]
        reports = [task.result() for task in tasks]
    track.write_json(args.output / "summary.json", {"cases": {r["case"]["case"]: r["passed"] for r in reports}})
    return 0 if all(r["passed"] for r in reports) else 1


if __name__ == "__main__":
    raise SystemExit(main())
