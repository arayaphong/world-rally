#!/usr/bin/env python3
"""Drive ROAD from its own starting grid and classify which recorded test conditions occur."""

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
LOG = HERE.parent
EVIDENCE = [
    LOG / "2026-12-14-road-transitions", LOG / "2026-12-14-road-terrain",
    LOG / "2026-12-14-road-live-bonus",
]
sys.path[:0] = [str(path) for path in EVIDENCE]
import check_terrain as terrain
import check_transitions as track
from check_transitions import CLEAN_EXIT, DOWN, HANDOFF, RECOVERY, UP, live

ROUTE_CELL = struct.Struct("<hH")
ROUTE_ROWS = 1024
CAPACITY = 4200
IMAGES = ("GRID", "LINE", "MARK", "GOAL", "JUMP", "DECK", "SCAN", "GATE", "FALL", "TOUCH", "CLEAR")
TRACE_NAMES = (*terrain.TRACE_NAMES, "ROUTE.IN")
FIXED_HOOK = (0x4CA34, "0fbaa5cc00000001", "observe_grid_fixed")
FIXED_ROW = struct.Struct("<IIIiIIIiiIii")
FIXED_FIELDS = ("frame", "descriptor_flags", "distance", "lateral", "speed", "flags_before", "object_distance",
                "object_lateral", "object_z", "sprite", "box_left", "box_right")
PACE_HOOK = (0x51A20, "8b467403868c000000", "observe_grid_pace")
PACE_ROW = struct.Struct("<13I")
PACE_FIELDS = ("frame", "delta", "distance", "fraction", "speed", "drag", "curve", "steering", "turn_force",
               "lateral_adjustment", "slope", "flags", "tail_bonus")


def trace_names(case):
    names = (*TRACE_NAMES, "FIXED.OUT") if case.get("fixed_contacts") else TRACE_NAMES
    if case.get("special_descriptors"):
        names += ("SPECIAL.OUT",)
    return (*names, "PACE.OUT") if case.get("pace_trace") else names


def targets(grid, inventory):
    result = []
    for info in inventory:
        course = info["course"]
        for lane, spans in info["ramps"].items():
            for ramp in spans:
                first = ramp["first"]
                result.append({"id": f"ramp-{course}-{lane}-{first}", "course": course, "kind": "ramp",
                               "lane": lane, "rows": [first, ramp["last"]], "height": ramp["height"]})
    for info in terrain.inventory(grid):
        course = info["course"]
        for crest in info["candidates"]:
            row = crest["row"]
            fast = "crest-fast" if crest["first_non_drop"] is not None else "crest-long"
            result.append({"id": f"crest-{course}-{row}", "course": course, "kind": fast, "rows": [row, row]})
            if fast == "crest-fast":
                result.append({"id": f"crest-{course}-{row}-slow", "course": course, "kind": "crest-slow",
                               "rows": [row, row]})
    for label in ("deck", "bypass"):
        result.append({"id": f"bridge-21-{label}", "course": "21", "kind": "bridge-" + label, "rows": [204, 219]})
    for speed in (458751, 458752):
        result.append({"id": f"crest-23-69-{speed}", "course": "23", "kind": "crest-exact", "speed": speed,
                       "rows": [69, 69]})
    return result


def lane_at(x):
    return "left" if x < -400 else "right" if x > 400 else "center"


def steady_ground(rows_by_frame, after):
    for frame, row in rows_by_frame.items():
        following = rows_by_frame.get(frame + 1)
        if frame > after and following and all(sample["grounded"] and not sample["flags_after"] & (UP | DOWN | RECOVERY)
                                                for sample in (row, following)):
            return frame
    return None


def route(tiles, targets, profile, shoulder, *, aim=None, biases=(), zones=(), leaps=(), split=None):
    cells = [[0, 0] for _ in range(ROUTE_ROWS)]
    lane = {"center": "center", "left": "left", "right": "right", "fast": "center", "slow": "center",
            "bridge-bypass": "center"}[profile]
    ramps = [(n, case) for n, case in enumerate(targets, 1) if case["kind"] == "ramp" and case["lane"] == lane
             and (aim is None or case["id"] in aim)]
    for number, case in ramps:
        first, last = case["rows"]
        if lane == "center":
            for row in range(first, last + 1):
                cells[row][1] = number
            continue
        sign = -1 if lane == "left" else 1
        # For long sectors, travel normally until close to a selected portion.
        anchor = first if last - first < 24 else first + (last - first) // 6
        lead = max(0, anchor - 7)
        leave = min(last, anchor + 14)
        for row in range(lead, min(len(tiles), leave + 8)):
            ramp_in = min(row - lead + 1, 7)
            ramp_out = min(leave + 8 - row, 7)
            cells[row][0] = sign * shoulder * min(ramp_in, ramp_out) // 7
            if first <= row <= last and abs(cells[row][0]) > 400:
                cells[row][1] = number
    if profile == "bridge-bypass":
        for row in range(195, 226):
            cells[row][0] = 245 * min(row - 194, 226 - row, 7) // 7
    for first, last, lateral in biases:
        for row in range(max(0, first - 6), min(len(tiles), last + 7)):
            cells[row][0] = lateral * min(row - first + 7, last + 7 - row, 7) // 7
    for first, last in leaps:
        for row in range(first, min(last + 1, len(tiles))):
            cells[row][1] = 0x4000 | first
    if split is not None:
        for cell in cells[split:len(tiles)]:
            if 0 < cell[1] < 0x2000:
                cell[1] |= 0x2000
    for first, last in zones:
        for row in range(first, min(last + 1, len(tiles))):
            cells[row][1] |= 0x8000
    return b"".join(ROUTE_CELL.pack(*cell) for cell in cells)


def route_input(tiles, items, case):
    options = {"aim": case.get("aim"), "zones": case.get("zones", ()),
               "leaps": case.get("leaps", ()), "split": case.get("split")}
    base = case.get("biases", ())
    packed = route(tiles, items, case["profile"], case["shoulder"], biases=base, **options)
    target_biases = case.get("target_biases", ())
    target_zones = case.get("target_zones")
    if target_biases or target_zones is not None:
        if target_zones is not None:
            options["zones"] = target_zones
        packed += route(tiles, items, case["profile"], case["shoulder"], biases=(*base, *target_biases), **options)
    return packed


def pace_intervals(coast, brake):
    windows = []
    for keys, value in ((0, coast), (2, brake)):
        if value:
            intervals = [value] if isinstance(value[0], int) else value
            windows.extend((first, last, keys) for first, last in intervals)
    windows.sort()
    previous_end = -1
    for first, last, _keys in windows:
        if not previous_end < first <= last < ROUTE_ROWS * 64:
            raise ValueError("pace intervals must be disjoint and use valid raw distances")
        previous_end = last
    return windows


def optional_ramp(rows_by_frame, race_events, window, item):
    presses = {row["frame"] for row in window if row["keys"] & 16}
    takeoff_effects = {e["frame"] for e in race_events if e["kind"] == 1}
    partial = None
    for launch in race_events:
        frame = launch["frame"]
        if launch["kind"] != 3 or frame not in presses or frame not in takeoff_effects:
            continue
        if lane_at(launch["lateral"]) != item["lane"]:
            continue
        state = rows_by_frame[frame]
        if state["ramp_target"] != item["height"] or not state["flags_after"] & UP:
            continue
        buildup = []
        for frame_id in range(frame - 1, min(rows_by_frame) - 1, -1):
            previous = rows_by_frame.get(frame_id)
            if not previous or not previous["ramp_height_after"] or previous["ramp_target"] != item["height"]:
                break
            buildup.append(lane_at(previous["lateral"]))
        lanes = sorted(set(buildup))
        landing = next((event for event in race_events if event["kind"] == 2 and event["frame"] > frame), None)
        if landing is None:
            partial = partial or ("ENTERED_CONDITION", {"launch": launch})
            continue
        flight = [row for frame_id, row in rows_by_frame.items() if frame <= frame_id <= landing["frame"]]
        if not any(row["flags_after"] & DOWN for row in flight):
            partial = partial or ("ENTERED_CONDITION", {"launch": launch, "landing": landing})
            continue
        air_descriptor = any(not row["grounded"] for row in flight)
        settled = steady_ground(rows_by_frame, landing["frame"])
        status = ("PASS" if air_descriptor else "LOW_FLIGHT") if settled and lanes == [item["lane"]] else "ENTERED_CONDITION"
        observation = {"launch": launch, "landing": landing, "settled_frame": settled,
                       "air_descriptor": air_descriptor, "buildup_frames": len(buildup), "buildup_lanes": lanes,
                       "peak_above_map": max(track.vertical_gap(row, "_after") for row in flight)}
        if status == "PASS":
            return status, observation
        if partial is None or status == "LOW_FLIGHT":
            partial = status, observation
    if partial:
        return partial
    live_lane = [row for row in window if lane_at(row["lateral"]) == item["lane"] and
                 row["ramp_target"] == item["height"] and row["grounded"]]
    if live_lane:
        return "RAMP_SURFACE_ONLY", {"first": live_lane[0]["frame"], "samples": len(live_lane),
                                     "max_charge": max(r["ramp_height_after"] for r in live_lane)}
    return "SECTION_ONLY", {}


def observations(items, rows, jump_events, terrain_events):
    by_frame = {r["frame"]: r for r in rows}
    results = {}
    for item in items:
        first, last = item["rows"]
        window = [row for row in rows if first <= row["distance"] >> 6 <= last]
        branch = [e for e in terrain_events if first <= e["distance"] >> 6 <= last]
        if not (window or branch):
            results[item["id"]] = {"status": "NOT_REACHED"}
            continue
        kind = item["kind"]
        status, obs = "SECTION_ONLY", {}
        if kind == "ramp":
            status, obs = optional_ramp(by_frame, jump_events, window, item)
        elif kind.startswith("bridge-"):
            deck_events = [e for e in branch if e["kind"] == terrain.DECK]
            support = [e for e in deck_events if e["object_floor"] - e["map_floor"] >= 0x180000]
            exit_frame = next((row["frame"] for row in rows if row["distance_after"] >= (last + 1) * 64), None)
            if kind == "bridge-deck" and support:
                settled = steady_ground(by_frame, exit_frame) if exit_frame is not None else None
                full_support = deck_events[0]["distance"] >> 6 == 204 and deck_events[-1]["distance"] >> 6 >= 217
                no_fall = not any(e["kind"] in (terrain.CREST_FALL, terrain.OTHER_FALL) for e in branch)
                status = "PASS" if settled and full_support and no_fall else "ENTERED_CONDITION"
                obs = {"support_count": len(support), "first_support": support[0], "last_support": support[-1],
                       "exit_frame": exit_frame, "settled_frame": settled}
            if kind == "bridge-bypass" and not deck_events and exit_frame is not None:
                deck_window = [row for row in window if row["distance"] >> 6 <= 217]
                if deck_window and all(row["lateral"] >= 170 and row["grounded"] and not row["keys"] & 16
                                       for row in deck_window):
                    status, obs = "PASS", {"exit_frame": exit_frame}
        else:
            gate = [e for e in branch if e["kind"] == terrain.GATE]
            scan = [e for e in branch if e["kind"] == terrain.CREST_SCAN]
            fall = [e for e in branch if e["kind"] == terrain.CREST_FALL]
            if gate:
                status, obs = "SPEED_GATE", {"first_gate": gate[0], "max_speed": max(e["speed"] for e in gate)}
            elif scan:
                status, obs = "GEOMETRY_ONLY", {"first_scan": scan[0], "max_speed": max(e["speed"] for e in scan)}
            if kind == "crest-fast" and fall:
                landing = next((e for e in terrain_events if e["frame"] > fall[0]["frame"] and
                                e["kind"] in (terrain.MAP_TOUCH, terrain.OBJECT_TOUCH)), None)
                callback = next((e for e in jump_events if landing and e["kind"] == 2
                                 and e["frame"] == landing["frame"] + 1), None)
                end = by_frame[fall[0]["frame"]]
                settled = steady_ground(by_frame, callback["frame"]) if callback else None
                confirmed = settled and end["bounces"] == 2 and end["flags_after"] & DOWN
                status, obs = ("PASS" if confirmed else "ENTERED_CONDITION"), {
                    **obs, "fall": fall[0], "landing": landing, "landing_callback": callback, "settled_frame": settled}
            if kind == "crest-slow" and gate and not fall and max(e["speed"] for e in gate) < terrain.CREST_SPEED:
                status = "PASS"
            if kind == "crest-long" and scan and not gate and max(e["speed"] for e in scan) >= terrain.CREST_SPEED and not any(
                e["kind"] in (terrain.CREST_FALL, terrain.OTHER_FALL) for e in branch
            ):
                status = "PASS"
            if kind == "crest-exact":
                fall_frames = {e["frame"] for e in fall}
                expected = item["speed"] == terrain.CREST_SPEED
                exact = next((e for e in gate if e["speed"] == item["speed"]
                              and (e["frame"] in fall_frames) == expected), None)
                if exact:
                    status = "PASS"
                    obs["exact_gate"] = exact
                    obs["fall_on_exact_frame"] = expected
        results[item["id"]] = {"status": status, "rows": item["rows"], "samples": len(window), **obs}
    return results


def inspect(case, blobs, items, course_length):
    race = live.parse(blobs["BONUS.OUT"])
    rows = track.decode(track.ROW, track.ROW_FIELDS, blobs["TRANS.OUT"])
    jump = track.decode(track.EVENT, track.EVENT_FIELDS, blobs["LAND.OUT"])
    height = track.decode(terrain.TERRAIN, terrain.TERRAIN_FIELDS, blobs["TERRAIN.OUT"])
    problems = []
    if not rows or race[0]["frame"] > 1 or race[0]["countdown"] <= 0:
        problems.append("missing original grid or post-green trace")
    if any(r["player"] != 0 or r["seeded_frame"] != live.MISSING or r["arranged_frame"] != live.MISSING for r in race):
        problems.append("grid race showed an unsupported slot or a staged vehicle")
    if any(r["buttons"] for r in race if r["countdown"] > 0):
        problems.append("input before green")
    if any(a["frame"] + 1 != b["frame"] for a, b in zip(race, race[1:])):
        problems.append("scene frames are discontinuous")
    first = race[0]["cars"][0]
    green = next((r for r in race if r["countdown"] <= 0), None)
    indexed = {r["frame"]: r for r in race}
    if first["speed"] or not green or not rows or rows[0]["frame"] != green["frame"] or rows[0]["surface_speed"]:
        problems.append("start does not match a stationary grid departure")
    for row in rows:
        same = indexed[row["frame"]]
        player = same["cars"][0]
        if row["keys"] != same["buttons"] or (row["distance_after"], row["lateral_after"], row["speed_after"]) != (
            player["distance"], player["lateral"], player["speed"]
        ):
            problems.append(f"race and player observations differ at {row['frame']}")
            break
    for a, b in zip(rows, rows[1:]):
        if a["frame"] + 1 != b["frame"] or (a["distance_after"], a["lateral_after"]) != (b["distance"], b["lateral"]):
            problems.append(f"player observations are discontinuous at {b['frame']}")
            break
    line = next((row["frame"] for row in rows if row["distance_after"] + 1024 < first["distance"]), None)
    if line is not None and (indexed[line - 1]["cars"][0]["lap"], indexed[line]["cars"][0]["lap"]) != (0, 1):
        problems.append("distance wrap did not coincide with lap counter 0 → 1")
    target_lap = case.get("target_lap", 1)
    target_line = line
    if target_lap > 1:
        crossings = [b["frame"] for a, b in zip(race, race[1:])
                     if a["cars"][0]["lap"] != b["cars"][0]["lap"]]
        for frame in crossings:
            previous, current = (indexed[number]["cars"][0] for number in (frame - 1, frame))
            if current["lap"] != previous["lap"] + 1 or current["distance"] + 1024 >= previous["distance"]:
                problems.append(f"lap counter advanced without the course wrapping at frame {frame}")
                break
        target_line = next((frame for frame in crossings if indexed[frame]["cars"][0]["lap"] == target_lap), None)
    lap_rows = [row for row in rows if target_line is not None and row["frame"] > target_line
                and indexed[row["frame"]]["cars"][0]["lap"] == target_lap]
    lap_frames = {row["frame"] for row in lap_rows}
    max_distance = max((row["distance_after"] for row in lap_rows), default=0)
    result = {"problems": problems, "first_frame": race[0]["frame"], "last_frame": race[-1]["frame"],
            "green_frame": green["frame"] if green else None, "grid_distance": first["distance"],
            "grid_lateral": first["lateral"], "line_frame": line, "max_distance": max_distance,
            "course_length": course_length, "max_speed": max((r["speed_after"] for r in lap_rows), default=0),
            "tail": [{key: row[key] for key in ("frame", "distance_after", "lateral_after", "speed_after", "flags_after")}
                     for row in rows[-8:]],
            "gate_count": sum(e["kind"] == terrain.GATE for e in height),
            "recovery_frames": sum(bool(r["flags_after"] & RECOVERY) for r in rows),
            "targets": observations(items, lap_rows, [e for e in jump if e["frame"] in lap_frames],
                                    [e for e in height if e["frame"] in lap_frames])}
    if target_lap > 1:
        result["target_lap"] = target_lap
        result["target_line_frame"] = target_line
    if case.get("start_delay") and green:
        first_input = next((row["frame"] for row in race if row["buttons"]), None)
        if first_input is not None and first_input < green["frame"] + case["start_delay"]:
            problems.append("input before the configured green-light delay")
        result["first_input_frame"] = first_input
    pacing = pace_intervals(case.get("coast"), case.get("brake"))
    for pace_name, key in (("coast", 0), ("brake", 2)):
        intervals = [(first, last) for first, last, keys in pacing if keys == key]
        if intervals:
            samples = [row for row in lap_rows if any(first <= row["distance"] <= last for first, last in intervals)]
            if any(row["keys"] & 3 != key for row in samples):
                problems.append(f"wrong longitudinal input in the {pace_name} interval")
            result[f"{pace_name}_frames"] = len(samples)
    if case.get("boost") is not None:
        first_boost, last_boost = case["boost"]
        result["pickups"] = []
        result["boost_presses"] = []
        for row in rows:
            frame = row["frame"]
            before = indexed[frame - 1]["cars"][0]
            after = indexed[frame]["cars"][0]
            if after["selector"] >= 0 and before["selector"] != after["selector"]:
                result["pickups"].append({key: after[key] for key in ("distance", "lateral", "lap", "selector")}
                                         | {"frame": frame, "draw_index": indexed[frame]["bonus_index"]})
            if row["keys"] & 32:
                if before["selector"] != 2 or before["lap"] != target_lap or not (
                    first_boost <= row["distance"] <= last_boost
                ):
                    problems.append(f"boost pressed without the acquired item or outside the interval at {frame}")
                result["boost_presses"].append({key: before[key] for key in ("distance", "lateral", "lap", "selector")}
                                               | {"frame": frame, "boost_before": before["boost"],
                                                  "boost_after": after["boost"]})
    if "FIXED.OUT" in blobs:
        fixed = track.decode(FIXED_ROW, FIXED_FIELDS, blobs["FIXED.OUT"])
        if len(fixed) >= case.get("capacity", CAPACITY):
            problems.append("fixed-object trace filled its buffer")
        for contact in fixed:
            scene = indexed.get(contact["frame"])
            if not scene or scene["cars"][0]["distance"] != contact["distance"] or (
                not 0 <= contact["object_distance"] - (contact["distance"] & ~63) <= 127
            ):
                problems.append(f"fixed-object observation differs at frame {contact['frame']}")
                break
        result["fixed_contacts"] = len(fixed)
        result["fixed_near_targets"] = {}
        for item in items:
            first, last = item["rows"]
            nearby = [e for e in fixed if e["frame"] in lap_frames and first - 2 <= e["distance"] >> 6 <= last]
            if nearby:
                result["fixed_near_targets"][item["id"]] = {
                    "sprites": dict(sorted(Counter(str(e["sprite"]) for e in nearby).items())),
                    "first": nearby[0], "last": nearby[-1],
                }
    if "SPECIAL.OUT" in blobs:
        special = blobs["SPECIAL.OUT"]
        if len(special) != case["special_descriptors"] * 36 or not any(special):
            problems.append("missing initialized special-object descriptors")
        else:
            for contact in fixed:
                start = (contact["sprite"] - 0x1000) * 36
                if not 0 <= start < len(special):
                    continue
                descriptor = special[start:start + 36]
                bounds = [(box[0], box[2]) for box in struct.iter_unpack("<4h", descriptor[4:])]
                if struct.unpack_from("<H", descriptor)[0] != contact["descriptor_flags"] or (
                    contact["box_left"], contact["box_right"]
                ) not in bounds:
                    problems.append(f"special-object descriptor differs at frame {contact['frame']}")
                    break
    if "PACE.OUT" in blobs:
        first, last = case["pace_trace"]
        pace = track.decode(PACE_ROW, PACE_FIELDS, blobs["PACE.OUT"])
        expected = {r["frame"]: r for r in rows if first <= r["distance"] <= last}
        result["pace_samples"] = len(pace)
        if len(pace) != len(expected) or not 0 < len(pace) < case.get("capacity", CAPACITY):
            problems.append("incomplete longitudinal distance inputs")
        elif any((sample["frame"], sample["delta"], sample["distance"]) !=
                 (frame, r["delta"], r["distance"]) for sample, (frame, r) in zip(pace, expected.items())):
            problems.append("distance-input samples disagree with the main race trace")
    return result


def build_binary(game, output, *, strict_lane=False, capacity=CAPACITY, route_limit=False, retry_jump=False,
                 flat_leap=False, split_jump=False, fixed_contacts=False, coast=None, boost=None, target_lap=1,
                 start_delay=0, leap_distance=None, target_route=False, special_descriptors=0, brake=None,
                 pickup_hold=None, pace_trace=None, target_speed_window=None):
    source = output / "grid-extension.S"
    pieces = (EVIDENCE[0] / "transition_probe.S", EVIDENCE[1] / "terrain_probe.S", HERE / "grid_drive.S")
    defines = ("ROAD_TRANSITIONS=1", "TERRAIN_EVENTS=1", "GRID_DRIVE=1", f"CAPACITY={capacity}", "TRANS_EVENT_CAP=384")
    hooks = (*track.HOOKS, *terrain.TERRAIN_HOOKS)
    if fixed_contacts:
        pieces += (HERE / "grid_fixed_probe.S",)
        defines += ("GRID_FIXED_CONTACTS=1",)
        hooks += (FIXED_HOOK,)
    if special_descriptors:
        if not fixed_contacts or not 1 <= special_descriptors <= 96:
            raise ValueError("special descriptors require the fixed-object observer and a count from 1 to 96")
        defines += (f"GRID_SPECIAL_DESCRIPTORS={special_descriptors}",)
    if pace_trace is not None:
        first, last = pace_trace
        if not 0 <= first <= last < ROUTE_ROWS * 64:
            raise ValueError("invalid longitudinal observation interval")
        pieces += (HERE / "grid_pace_probe.S",)
        defines += (f"GRID_PACE_TRACE_FIRST={first}", f"GRID_PACE_TRACE_LAST={last}")
        hooks += (PACE_HOOK,)
    assembly = "\n".join(path.read_text() for path in pieces)
    pacing = pace_intervals(coast, brake)
    if len(pacing) == 1 and pacing[0][2] == 0:
        first, last, _ = pacing[0]
        defines += (f"GRID_COAST_FIRST={first}", f"GRID_COAST_LAST={last}")
    elif pacing:
        defines += (f"GRID_PACE_WINDOWS={len(pacing)}",)
        values = ", ".join(str(value) for interval in pacing for value in interval)
        assembly += f"\n.balign 4\ngrid_pace_windows: .long {values}\n"
    source.write_text(assembly)
    if strict_lane:
        defines += ("STRICT_LANE=1",)
    if route_limit:
        defines += ("ROUTE_LIMIT=1",)
    if retry_jump:
        defines += ("RETRY_JUMP=1",)
    if flat_leap:
        defines += ("FLAT_LEAP=1",)
    if split_jump:
        defines += ("SPLIT_JUMP=1",)
    if target_lap not in (1, 2):
        raise ValueError("grid observations support lap 1 or 2")
    if target_lap > 1:
        defines += (f"GRID_TARGET_LAP={target_lap}",)
    if target_route:
        if target_lap != 2:
            raise ValueError("target-lap steering overrides require lap 2")
        defines += ("GRID_TARGET_ROUTE=1",)
    if not 0 <= start_delay < capacity:
        raise ValueError("invalid start delay")
    if start_delay:
        defines += (f"GRID_START_DELAY={start_delay}",)
    if pickup_hold is not None:
        distance, phase = pickup_hold
        if not 0 <= distance < ROUTE_ROWS * 64 or not 0 <= phase <= 255:
            raise ValueError("invalid position or clock phase for the pickup hold")
        defines += (f"GRID_PICKUP_HOLD={distance}", f"GRID_PICKUP_PHASE={phase}")
    if target_speed_window is not None:
        first, last, speed = target_speed_window
        if not 0 <= first <= last < ROUTE_ROWS * 64 or not 0 < speed <= 0x7fffffff:
            raise ValueError("invalid target-lap speed window")
        defines += (f"GRID_WINDOW_FIRST={first}", f"GRID_WINDOW_LAST={last}", f"GRID_WINDOW_SPEED={speed}")
    for name, interval in (("BOOST", boost), ("LEAP", leap_distance)):
        if interval is None:
            continue
        first, last = interval
        if not 0 <= first <= last < ROUTE_ROWS * 64:
            raise ValueError(f"invalid raw-distance interval for {name.lower()}")
        defines += (f"GRID_{name}_FIRST={first}", f"GRID_{name}_LAST={last}")
    return live.make_experiment(
        game, output, extension=source, defines=defines,
        extra_targets={"original_takeoff": 0x23B84, "original_landing": 0x23AFE},
        extra_hooks=hooks,
    )


def run_case(args, case, binary, setup, handoff, tiles, inventory):
    output = args.output / case["name"]
    output.mkdir()
    ready = bytearray(handoff)
    cup, leg = map(int, case["course"])
    struct.pack_into("<I", ready, 0xC7, ~(cup * 256 + leg) & 0xffffffff)
    packed = route_input(tiles, inventory, case)
    config = (2, 0, case["goal"], case["mark"], 0, case["speed_cap"], case["corner_speed"], case["corner_heading"],
              case["max_frame"], 0, 0, case.get("zone_speed", 0), 1, len(tiles) * 64)
    work = output / "dosbox"
    cycles = case.get("protected_cycles")
    if cycles is not None and (not isinstance(cycles, int) or cycles <= 0):
        raise ValueError("DOSBox protected-mode cycles must be positive")
    status = live.run(args.game, args.dosbox, work, binary, setup, ready, config, timeout=300, memory=32,
                      fixture_files=(("ROUTE.IN", packed),), protected_cycles=cycles)
    names = trace_names(case)
    files = [*names, *(name + ".VGA" for name in IMAGES)]
    blobs = {name: (work / name).read_bytes() for name in files if (work / name).is_file()}
    for name, data in blobs.items():
        (output / (name + ".gz")).write_bytes(gzip.compress(data, mtime=0))
    report = {"case": case, "status": status, "handoff_sha256": sha256(ready).hexdigest(),
              "captures": live.save_frames(work, output, IMAGES),
              "trace": {name: {"bytes": len(data), "sha256": sha256(data).hexdigest()} for name, data in blobs.items()}}
    if all(name in blobs for name in names):
        report["result"] = inspect(case, blobs, inventory, len(tiles) * 64)
    else:
        report["result"] = {"problems": ["missing trace"]}
    report["valid"] = status == CLEAN_EXIT and not report["result"]["problems"]
    track.write_json(output / "report.json", report)
    result = report["result"]
    count = sum(t["status"] == "PASS" for t in result.get("targets", {}).values())
    print(f"{case['name']}: {result.get('max_distance')}/{case['goal']}, {count} passed targets, "
          f"{'clean' if report['valid'] else (status, result['problems'][:2])}", flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=lambda value: Path(value).resolve())
    parser.add_argument("--courses", nargs="+")
    parser.add_argument("--profile", choices=("center", "left", "right", "fast", "slow", "bridge-bypass"), default="center")
    parser.add_argument("--shoulder", type=int, default=490)
    parser.add_argument("--jobs", type=int, default=5)
    parser.add_argument("--max-frame", type=int, default=3300)
    parser.add_argument("--capacity", type=int, default=CAPACITY)
    parser.add_argument("--corner-speed", type=lambda x: int(x, 0), default=0x46000)
    parser.add_argument("--corner-heading", type=int, default=56)
    parser.add_argument("--speed-cap", type=lambda x: int(x, 0))
    parser.add_argument("--goal", type=int)
    parser.add_argument("--aim", nargs="*")
    parser.add_argument("--bias", action="append", nargs=3, type=int, default=[])
    parser.add_argument("--target-bias", action="append", nargs=3, type=int, default=[],
                        help="apply this steering override only in lap 2")
    parser.add_argument("--zone", action="append", nargs=2, type=int, default=[])
    parser.add_argument("--target-zone", action="append", nargs=2, type=int,
                        help="replace the speed-limit zones in lap 2")
    parser.add_argument("--no-target-zones", action="store_const", const=[], dest="target_zone",
                        help="clear the speed-limit zones in lap 2")
    parser.add_argument("--coast", action="append", nargs=2, type=int, metavar=("FROM", "TO"),
                        help="release throttle and brake in this inclusive raw-distance interval")
    parser.add_argument("--brake", action="append", nargs=2, type=int, metavar=("FROM", "TO"),
                        help="hold only the brake in this inclusive raw-distance interval")
    parser.add_argument("--boost", nargs=2, type=int, metavar=("FROM", "TO"),
                        help="use an acquired boost in this inclusive raw-distance interval")
    parser.add_argument("--target-lap", type=int, choices=(1, 2), default=1,
                        help="lap in which to evaluate the targets and stop")
    parser.add_argument("--start-delay", type=int, default=0, help="updates to wait after green before sending inputs")
    parser.add_argument("--pickup-hold", nargs=2, type=int, metavar=("DISTANCE", "PHASE"),
                        help="in lap 1 brake before a box and resume from rest at this stock clock phase")
    parser.add_argument("--pace-trace", nargs=2, type=int, metavar=("FROM", "TO"),
                        help="record stock distance-update inputs in this inclusive raw-distance interval")
    parser.add_argument("--target-speed-window", nargs=3, type=int, metavar=("FROM", "TO", "SPEED"),
                        help="use the brake above this speed in a distance window of the target lap")
    parser.add_argument("--protected-cycles", type=int, help="set DOSBox's protected-mode cycle budget for this trial")
    parser.add_argument("--leap", action="append", nargs=2, type=int, default=[])
    parser.add_argument("--leap-distance", nargs=2, type=int, metavar=("FROM", "TO"),
                        help="restrict uncharged jumps to this inclusive raw-distance interval")
    parser.add_argument("--split", type=int, help="allow another charged jump from this row onward")
    parser.add_argument("--fixed-contacts", action="store_true", help="record stock fixed-object overlaps")
    parser.add_argument("--special-descriptors", type=int, default=0,
                        help="record this many initialized descriptors from sprite 0x1000 onward")
    parser.add_argument("--zone-speed", type=lambda value: int(value, 0), default=0x35000)
    parser.add_argument("--strict-lane", action="store_true")
    parser.add_argument("--retry-jump", action="store_true")
    parser.add_argument("--replay", type=Path, help="replay the configuration saved in a run's report.json")
    args = parser.parse_args()
    if not 0 < args.max_frame < args.capacity:
        parser.error("frame limit must be below trace capacity")
    grid, _, inventory = track.loaded_tracks()
    state = bytes.fromhex(json.loads(args.handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected the captured Scotland handoff")
    all_targets = targets(grid, inventory)
    suites = {}
    for item in all_targets:
        suites.setdefault(item["course"], []).append(item)
    saved = json.loads(args.replay.read_text())["case"] if args.replay else None
    courses = [saved["course"]] if saved else args.courses or sorted(suites)
    args.output.mkdir(parents=True)
    track.write_json(args.output / "targets.json", all_targets)
    binary, patch = build_binary(args.game, args.output,
                                 strict_lane=saved.get("strict_lane", False) if saved else args.strict_lane,
                                 capacity=saved.get("capacity", CAPACITY) if saved else args.capacity,
                                 route_limit=bool(saved.get("zones") or saved.get("target_zones")) if saved else
                                 bool(args.zone or args.target_zone),
                                 retry_jump=saved.get("retry_jump", False) if saved else args.retry_jump,
                                 flat_leap=bool(saved.get("leaps")) if saved else bool(args.leap),
                                 split_jump=(saved.get("split") if saved else args.split) is not None,
                                 fixed_contacts=saved.get("fixed_contacts", False) if saved else args.fixed_contacts,
                                 coast=saved.get("coast") if saved else args.coast,
                                 boost=saved.get("boost") if saved else args.boost,
                                 target_lap=saved.get("target_lap", 1) if saved else args.target_lap,
                                 start_delay=saved.get("start_delay", 0) if saved else args.start_delay,
                                 leap_distance=saved.get("leap_distance") if saved else args.leap_distance,
                                 target_route=bool(saved.get("target_biases") or saved.get("target_zones") is not None)
                                 if saved else bool(args.target_bias or args.target_zone is not None),
                                 special_descriptors=saved.get("special_descriptors", 0) if saved else
                                 args.special_descriptors, brake=saved.get("brake") if saved else args.brake,
                                 pickup_hold=saved.get("pickup_hold") if saved else args.pickup_hold,
                                 pace_trace=saved.get("pace_trace") if saved else args.pace_trace,
                                 target_speed_window=saved.get("target_speed_window") if saved else args.target_speed_window)
    track.write_json(args.output / "probe-binary.json", patch)
    setup, _ = live.build([live.TESTS / "road_replay_probe.c"])
    cases = []
    for course in courses:
        if saved:
            cases.append(saved)
            continue
        relevant = suites[course]
        goal = min(len(grid[course]) * 64 - 16, (max(item["rows"][1] for item in relevant) + 9) * 64)
        mark = 206 * 64 if course == "21" else min(item["rows"][0] for item in relevant) * 64
        cases.append({"name": course + "-" + args.profile, "course": course, "profile": args.profile,
                      "shoulder": args.shoulder, "goal": min(args.goal, len(grid[course]) * 64 - 16) if args.goal else goal,
                      "mark": mark, "max_frame": args.max_frame, "capacity": args.capacity,
                      "aim": args.aim, "biases": args.bias, "strict_lane": args.strict_lane,
                      "target_biases": args.target_bias,
                      "retry_jump": args.retry_jump,
                      "zones": args.zone, "zone_speed": args.zone_speed,
                      "target_zones": args.target_zone,
                      "leaps": args.leap,
                      "leap_distance": args.leap_distance,
                      "split": args.split,
                      "fixed_contacts": args.fixed_contacts,
                      "special_descriptors": args.special_descriptors,
                      "coast": args.coast,
                      "brake": args.brake,
                      "boost": args.boost,
                      "target_lap": args.target_lap,
                      "start_delay": args.start_delay,
                      "pickup_hold": args.pickup_hold,
                      "protected_cycles": args.protected_cycles,
                      **({"pace_trace": args.pace_trace} if args.pace_trace else {}),
                      **({"target_speed_window": args.target_speed_window} if args.target_speed_window else {}),
                      "speed_cap": args.speed_cap or (0x62000 if args.profile == "slow" else 0x7fffffff),
                      "corner_speed": args.corner_speed, "corner_heading": 10000 if args.profile == "fast" else
                      args.corner_heading})
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(run_case, args, case, binary, setup, state, grid[case["course"]], suites[case["course"]])
                 for case in cases]
        reports = [task.result() for task in tasks]
    track.write_json(args.output / "summary.json", {"cases": {r["case"]["name"]: r["valid"] for r in reports}})
    return 0 if all(r["valid"] for r in reports) else 1


if __name__ == "__main__":
    raise SystemExit(main())
