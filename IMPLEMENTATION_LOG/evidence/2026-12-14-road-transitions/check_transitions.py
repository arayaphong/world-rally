#!/usr/bin/env python3
"""Replay continuous stock ROAD surface and ramp transitions in DOSBox."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import csv
import gzip
from hashlib import sha256
from itertools import groupby, pairwise
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
LIVE = HERE.parent / "2026-12-14-road-live-bonus"
LOADED = HERE.parent / "2026-12-14-road-control-cases"
sys.path[:0] = [str(LIVE), str(LOADED)]
import check_live_bonus as live
from check_loaded_surfaces import AIR, CAPTURE, COURSES, FIELD_BYTES, GROUND_BASE, HANDOFF, HEADER, TABLE_BYTES

ROW_FIELDS = (
    "frame", "delta", "keys", "distance", "lateral", "surface_speed",
    "descriptor", "factor", "id", "ramp_target", "grounded", "rate", "limit",
    "height", "ground", "offset", "correction", "surface_flags",
    "distance_after", "lateral_after", "speed_after", "flags_after",
    "height_after", "ground_after", "offset_after", "correction_after",
    "ramp_height_after", "arc_after", "bounces", "id_after",
)
ROW = struct.Struct("<4IiIIi5I4iIIiII6iII")
EVENT_FIELDS = ("frame", "kind", "distance", "lateral", "speed", "bounces", "flags")
EVENT = struct.Struct("<IIIiIII")
RAMP, UP, DOWN, RECOVERY = 0x08000000, 0x04000000, 0x02000000, 0x00800000
HOOKS = (
    (0x50739, "8b462cc1c810", "observe_transition_surface"),
    (0x50FBE, "e8c12bfdff", "observe_transition_takeoff"),
    (0x50ECB, "e82e2cfdff", "observe_transition_landing"),
    (0x50FCD, "66c786a40000000000", "observe_arc_entry"),
)
TRACE_NAMES = ("TRANS.OUT", "LAND.OUT", "BONUS.OUT", "HITS.OUT")
IMAGE_NAMES = ("EDGE", "RETURN", "APEX", "LAND")
CLEAN_EXIT = {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}
TIMING = {"off": 0, "charged": 1, "early": 2}


def loaded_tracks():
    tiles = gzip.decompress((CAPTURE / "tables.bin.gz").read_bytes())
    catalog = json.loads((CAPTURE / "table-comparison.json").read_text())
    surfaces = json.loads((LOADED / "loaded-surfaces/report.json").read_text())
    if sha256(tiles).hexdigest() != catalog["sha256"]:
        raise ValueError("track-loader evidence hash mismatch")
    snapshots = {item["case"]: item for item in catalog["snapshots"]}
    grid, tables, inventory = {}, {}, []
    for course in COURSES:
        name = "LEVEL" + course
        item = snapshots[name]
        raw = tiles[item["start"]:item["start"] + item["bytes"]]
        map_start = HEADER.size + sum(FIELD_BYTES[:4])
        if sha256(raw).hexdigest() != item["sha256"]:
            raise ValueError(f"{name}: track snapshot hash mismatch")
        count = HEADER.unpack_from(raw)[1]
        grid[course] = [struct.unpack_from("<h3H", raw, map_start + 14 * row + 2) for row in range(count)]
        table = gzip.decompress((LOADED / "loaded-surfaces" / name / "SURFTAB.OUT.gz").read_bytes())
        table_hash = surfaces["runs"][course]["trace_sha256"]["SURFTAB.OUT"]
        if len(table) != TABLE_BYTES or sha256(table).hexdigest() != table_hash:
            raise ValueError(f"{name}: surface snapshot hash mismatch")
        tables[course] = table
        ramp_runs = {}
        for lane, column in (("left", 1), ("center", 2), ("right", 3)):
            ramp_runs[lane] = []
            for height, indexed in groupby(enumerate(grid[course]),
                                           key=lambda row: descriptor(table, row[1][column])[3]):
                part = list(indexed)
                if height:
                    ramp_runs[lane].append({"first": part[0][0], "last": part[-1][0], "height": height,
                                            "codes": sorted({tile[column] for _, tile in part})})
        inventory.append({"course": course, "rows": count, "ramps": ramp_runs,
                          "map_sha256": item["sha256"], "surface_sha256": table_hash})
    return grid, tables, inventory


def descriptor(table, code):
    address = AIR if code is None else GROUND_BASE + 32 * (code >> 1)
    position = address - AIR
    return (address, struct.unpack_from("<i", table, position)[0],
            struct.unpack_from("<H", table, position + 8)[0], struct.unpack_from("<H", table, position + 0x12)[0])


def race_cases(inventory):
    cases = [{"case": f"edge-{side}", "course": "00", "mode": mode, "start": row * 64,
              "lateral": lateral, "speed": speed, "turn_at": 401, "straighten_at": 350, "max_frame": 310}
             for side, mode, row, lateral, speed in (("left", 1, 101, -396, 0x14000),
                                                    ("right", 0, 91, 375, 0x18000))]
    preferred_pose = {("00", 112): (-128, 35), ("21", 204): (-2, 240)}
    for track in inventory:
        for ramp in track["ramps"]["center"]:
            first = ramp["first"]
            course = track["course"]
            before, lateral = preferred_pose.get((course, first), (-128, 0))
            cases.append({"case": f"ramp-{course}-{first}", "course": course,
                          "mode": 2, "start": first * 64 + before, "lateral": lateral,
                          "speed": 0x50000, "turn_at": first * 64, "straighten_at": (ramp["last"] + 1) * 64,
                          "max_frame": 640, "ramp": ramp, "jump_timing": "charged", "lane": "center"})
    source = next(case for case in cases if case["case"] == "ramp-12-172")
    cases += [{**source, "case": f"ramp-12-172-{variant}", "jump_timing": variant} for variant in ("off", "early")]
    source = next(case for case in cases if case["case"] == "ramp-21-204")
    cases += [{**source, "case": f"ramp-21-204-{lane}", "lateral": lateral, "lane": lane}
              for lane, lateral in (("left", -555), ("right", 555))]
    cases += [{"case": f"flat-00-{variant}", "course": "00", "mode": 2, "lane": "center",
               "start": 96 * 64, "lateral": 0, "speed": 0x42000, "turn_at": 97 * 64, "straighten_at": 101 * 64,
               "max_frame": 370, "jump_timing": timing}
              for variant, timing in (("jump", "early"), ("off", "off"))]
    return cases


def vertical_gap(row, suffix=""):
    return row["height" + suffix] + row["offset" + suffix] - row["correction" + suffix] - row["ground" + suffix]


def decode(layout, keys, raw):
    return [dict(zip(keys, values, strict=True)) for values in layout.iter_unpack(raw)]


def inspect(case, blobs, tiles, table):
    summary, rows = inspect_trace(case, blobs, tiles, table)
    if not rows:
        return summary, rows
    if case["mode"] == 2:
        summarize_jump(case, rows, summary["events"], summary)
    else:
        summarize_edge(case, rows, summary)
    return summary, rows


def inspect_trace(case, blobs, tiles, table, *, live_codes=None):
    rows = decode(ROW, ROW_FIELDS, blobs["TRANS.OUT"])
    events = decode(EVENT, EVENT_FIELDS, blobs["LAND.OUT"])
    race = {row["frame"]: row for row in live.parse(blobs["BONUS.OUT"])}
    problems = []
    if not rows:
        return {"problems": ["no player rows"], "events": events}, rows

    if rows[-1]["frame"] != case["max_frame"]:
        problems.append("trace stopped before its configured last frame")

    for row in rows:
        index = row["distance"] >> 6
        if index >= len(tiles):
            problems.append((row["frame"], "track row outside map", index))
            continue
        tile = tiles[index]
        codes = tile[1:] if live_codes is None else live_codes[row["frame"]]
        side = 1 if row["lateral"] < -400 else 3 if row["lateral"] > 400 else 2
        is_grounded = vertical_gap(row) < 0x20000
        expected = (*descriptor(table, codes[side - 1] if is_grounded else None), is_grounded)
        actual = tuple(row[key] for key in ("descriptor", "factor", "id", "ramp_target", "grounded"))
        if expected != actual:
            problems.append((row["frame"], "surface selection", expected, actual))
        shared = race[row["frame"]]
        car = shared["cars"][shared["player"]]
        if shared["player"] != 0 or shared["buttons"] != row["keys"] or (
            tuple(row[key] for key in ("distance_after", "lateral_after", "speed_after", "flags_after"))
            != tuple(car[key] for key in ("distance", "lateral", "speed", "flags"))
        ):
            problems.append((row["frame"], "race/transition trace mismatch"))
        if shared["seeded_frame"] != rows[0]["frame"]:
            problems.append((row["frame"], "initial pose marker changed"))
    for previous, row in pairwise(rows):
        if row["frame"] != previous["frame"] + 1 or (
            row["distance"], row["lateral"]) != (previous["distance_after"], previous["lateral_after"]):
            problems.append((row["frame"], "trace discontinuity"))

    summary = {"frames": len(rows), "first_frame": rows[0]["frame"], "last_frame": rows[-1]["frame"],
               "start_pose": [rows[0]["distance"], rows[0]["lateral"]], "end_pose": [rows[-1]["distance_after"],
               rows[-1]["lateral_after"]], "problems": problems, "events": events}
    if summary["start_pose"] != [case["start"], case["lateral"]]:
        problems.append("initial pose differs from configuration")
    return summary, rows


def summarize_edge(case, rows, summary):
    sign = 1 if case["mode"] == 0 else -1
    reverse_keys = 5 if sign == 1 else 9
    edge = next((i for i, row in enumerate(rows) if sign * row["lateral"] > 400), None)
    reverse = next((i for i, row in enumerate(rows) if row["keys"] == reverse_keys
                    and sign * row["lateral"] > 400), None)
    returned = next((i for i, row in enumerate(rows) if reverse is not None and i > reverse
                     and abs(row["lateral"]) <= 400), None)
    summary["lateral_extrema"] = [min(r["lateral"] for r in rows), max(r["lateral"] for r in rows)]
    if edge is None or returned is None or edge == 0:
        summary["problems"].append("missing center → shoulder → center")
        return
    before, outside, inside = (rows[i] for i in (edge - 1, edge, returned))
    summary["crossings"] = {"before": before, "outside": outside, "reverse": rows[reverse], "inside": inside}
    straight = next((r for r in rows[returned:] if r["keys"] == 1), None)
    summary["capture_frames"] = {"edge": before["frame"]}
    if straight is not None:
        summary["capture_frames"]["return"] = straight["frame"]
    window = rows[:returned + 1]
    if not ((before["rate"], before["limit"]) == (1536, 458752)
            and (outside["rate"], outside["limit"]) == (960, 286720)
            and (inside["rate"], inside["limit"]) == (1536, 458752)
            and all(r["grounded"] and not r["flags_after"] & RECOVERY for r in window)):
        summary["problems"].append("failed shoulder rate/limit and grounded recovery check")


def summarize_jump(case, rows, events, summary):
    ramp = case.get("ramp")
    height = ramp["height"] if ramp else 0
    start, end = case["turn_at"], case["straighten_at"]
    acquired = [r for r in rows if start <= r["distance"] < end and r["ramp_target"] == height and r["grounded"]]
    zone_launches = [e for e in events if e["kind"] == 3 and start <= e["distance"] < end]
    sound_frames = {e["frame"] for e in events if e["kind"] == 1}
    launch = next((e for e in zone_launches if e["frame"] in sound_frames), None)
    landing = next((e for e in events if launch and e["kind"] == 2 and e["frame"] > launch["frame"]), None)
    summary["matching_ground_frames"] = len(acquired)
    if ramp:
        summary["full_ramp_frames"] = sum(r["ramp_height_after"] == height << 16 for r in acquired)
    command = [r for r in rows if r["keys"] & 16]
    summary["command_frames"] = [r["frame"] for r in command]
    summary["command"] = command[0] if command else None
    summary["arc_entries_in_zone"] = zone_launches
    summary["launch"] = launch
    summary["landing"] = landing
    timing = case["jump_timing"]
    if timing == "off" or (timing == "early" and ramp):
        if not acquired or launch is not None or zone_launches:
            summary["problems"].append("expected passage without a launch in the test section")
        if (timing == "off" and command) or (timing == "early" and (
            len(command) != 1 or command[0]["ramp_height_after"] >= height << 16
            or not command[0]["surface_flags"] & RAMP or command[0]["flags_after"] & (UP | DOWN)
        )):
            summary["problems"].append("jump command did not match the negative control")
        return
    if not acquired or launch is None or landing is None:
        summary["problems"].append("missing selected ground section, launch, or landing")
        return
    flight = [r for r in rows if launch["frame"] <= r["frame"] <= landing["frame"]]
    up = next((r for r in flight if r["flags_after"] & UP), None)
    down = next((r for r in flight if r["flags_after"] & DOWN), None)
    apex = max(flight, key=lambda r: vertical_gap(r, "_after"))
    settled = next((r for r, next_row in pairwise(rows) if r["frame"] > landing["frame"]
                    and all(value["grounded"] and not value["flags_after"] & (RAMP | UP | DOWN | RECOVERY)
                            for value in (r, next_row))), None)
    summary.update({"section_entry": acquired[0], "ascending": up, "descending": down, "apex": apex,
                    "apex_gap": vertical_gap(apex, "_after"), "settled": settled})
    summary["capture_frames"] = {"land": landing["frame"]}
    if down is not None:
        summary["capture_frames"]["apex"] = down["frame"]
    if summary["command_frames"] != [launch["frame"]] or not launch["flags"] & RAMP:
        summary["problems"].append("jump command and takeoff did not coincide")
    if not ramp and command and (command[0]["ramp_target"] or command[0]["ramp_height_after"]):
        summary["problems"].append("flat-road jump used a ramp surface")
    side = "left" if launch["lateral"] < -400 else "right" if launch["lateral"] > 400 else "center"
    if side != case["lane"]:
        summary["problems"].append(f"launch outside intended {case['lane']} lane")
    used_air_descriptor = any(not row["grounded"] for row in flight)
    if (up is None or down is None or up["frame"] >= down["frame"] or settled is None
            or used_air_descriptor != case.get("uses_air_descriptor", True)):
        summary["problems"].append("missing ascending, descending, air descriptor, or settled state")


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def run_case(args, parent, case, binary, setup, state, tiles, table, *, extra_traces=(), inspect_case=inspect):
    output = parent / case["case"]
    output.mkdir()
    ready = bytearray(state)
    cup, leg = map(int, case["course"])
    struct.pack_into("<I", ready, 0xC7, ~(cup * 256 + leg) & 0xFFFFFFFF)
    config = (case["mode"], 0, case["start"], case["turn_at"], case["lateral"], case["speed"], 0, 0,
              case["max_frame"], 0, TIMING[case.get("jump_timing", "off")], 0, 1, case["straighten_at"])
    work = output / "dosbox"
    status = live.run(args.game, args.dosbox, work, binary, setup, ready, config)
    report = {"case": case, "run": status, "handoff_sha256": sha256(ready).hexdigest(),
              "trace": {}, "captures": {}}
    trace_names = (*TRACE_NAMES, *extra_traces)
    raw = {name: (work / name).read_bytes() for name in trace_names if (work / name).is_file()}
    for name in IMAGE_NAMES:
        picture = work / (name + ".VGA")
        if picture.is_file():
            raw[picture.name] = picture.read_bytes()
    for name, data in raw.items():
        (output / f"{name}.gz").write_bytes(gzip.compress(data, mtime=0))
        report["trace"][name] = {"sha256": sha256(data).hexdigest(), "bytes": len(data)}
    if all(filename in raw for filename in trace_names):
        report["result"], rows = inspect_case(case, raw, tiles, table)
        report["captures"] = live.save_frames(work, output, IMAGE_NAMES)
        expected = report["result"].get("capture_frames", {})
        if expected.keys() != report["captures"].keys():
            report["result"]["problems"].append("capture list differs from observed checkpoints")
        for name, capture in report["captures"].items():
            capture["frame"] = expected.get(name)
        with (output / "timeline.csv").open("w", newline="") as stream:
            writer = csv.DictWriter(stream, ROW_FIELDS, lineterminator="\n")
            writer.writeheader()
            writer.writerows(rows)
    else:
        report["result"] = {"problems": ["DOSBox run did not write all traces"]}
    report["passed"] = status == CLEAN_EXIT and not report["result"]["problems"]
    write_json(output / "report.json", report)
    print(f"{case['case']}: {'pass' if report['passed'] else 'FAIL'}", flush=True)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=lambda value: Path(value).resolve())
    parser.add_argument("--cases", nargs="+")
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--speed", type=lambda value: int(value, 0))
    parser.add_argument("--start-offset", type=int, default=0)
    parser.add_argument("--lateral", type=int)
    parser.add_argument("--max-frame", type=int)
    parser.add_argument("--jump-timing", choices=TIMING, help="override the selected ramp cases' jump input")
    args = parser.parse_args()
    grid, tables, inventory = loaded_tracks()
    state = bytes.fromhex(json.loads(args.handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected the captured Scotland handoff")
    cases = [case for case in race_cases(inventory) if not args.cases or case["case"] in args.cases]
    if not cases or args.cases and set(args.cases) != {case["case"] for case in cases}:
        parser.error("unknown case name")
    for case in cases:
        case["start"] += args.start_offset
        if case["mode"] == 2 and args.jump_timing is not None:
            case["jump_timing"] = args.jump_timing
        for option in ("speed", "lateral", "max_frame"):
            value = getattr(args, option)
            if value is not None:
                case[option] = value
    args.output.mkdir(parents=True)
    write_json(args.output / "ramp-inventory.json", inventory)
    binary, patch = live.make_experiment(
        args.game, args.output, extension=HERE / "transition_probe.S", defines=("ROAD_TRANSITIONS=1",),
        extra_targets={"original_takeoff": 0x23B84, "original_landing": 0x23AFE}, extra_hooks=HOOKS,
    )
    write_json(args.output / "probe-binary.json", patch)
    setup, _ = live.build([live.TESTS / "road_replay_probe.c"])
    with ThreadPoolExecutor(args.jobs) as pool:
        jobs = [pool.submit(run_case, args, args.output, case, binary, setup, state,
                            grid[case["course"]], tables[case["course"]]) for case in cases]
        reports = [job.result() for job in jobs]
    write_json(args.output / "summary.json", {"passed": sum(r["passed"] for r in reports),
                                             "cases": [r["case"]["case"] for r in reports]})
    return 0 if all(r["passed"] for r in reports) else 1


if __name__ == "__main__":
    raise SystemExit(main())
