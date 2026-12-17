#!/usr/bin/env python3
"""Verify the recorded DOSBox transitions and regenerate the two coverage tables."""

import argparse
import csv
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct

from check_transitions import CLEAN_EXIT, HERE, HOOKS, TRACE_NAMES, inspect, live, loaded_tracks, race_cases
from verify_recorded_cases import check_image

HANDOFF_PATH = HERE.parent / "2026-12-06-road-c-entry/comparison.json"


def read_report(directory, case, tiles, table, handoff, *, inspect_case=inspect, trace_names=TRACE_NAMES):
    report = json.loads((directory / "report.json").read_text())
    if report["case"] != case:
        raise ValueError(f"{directory.name}: case configuration differs from the replay")
    state = bytearray(handoff)
    cup, leg = map(int, case["course"])
    struct.pack_into("<I", state, 0xC7, ~(cup * 256 + leg) & 0xFFFFFFFF)
    if sha256(state).hexdigest() != report["handoff_sha256"]:
        raise ValueError(f"{directory.name}: handoff digest mismatch")

    blobs = {}
    for name, record in report["trace"].items():
        data = gzip.decompress((directory / f"{name}.gz").read_bytes())
        if {"bytes": len(data), "sha256": sha256(data).hexdigest()} != record:
            raise ValueError(f"{directory.name}: {name} trace digest mismatch")
        blobs[name] = data

    result, _ = inspect_case(case, blobs, tiles, table)
    if result != report["result"]:
        raise ValueError(f"{directory.name}: regenerated result does not match report")
    if report["run"] != CLEAN_EXIT or result["problems"] or not report["passed"]:
        raise ValueError(f"{directory.name}: DOSBox test failed: {result['problems']}")
    expected_frames = result.get("capture_frames", {})
    if {name: item["frame"] for name, item in report["captures"].items()} != expected_frames:
        raise ValueError(f"{directory.name}: missing or incorrect frame checkpoint")
    if set(blobs) != {*trace_names, *(name.upper() + ".VGA" for name in expected_frames)}:
        raise ValueError(f"{directory.name}: unexpected set of raw traces")
    for name, item in report["captures"].items():
        check_image(directory, name, item)
    return result


def case_row(case_id, case, result):
    name, course = case["case"], case["course"]
    mode = case["mode"]
    prefix = f"recorded/{name}"
    if mode != 2:
        lane = "right" if mode == 0 else "left"
        action = f"accelerate, steer {lane} until abs(x)>={case['turn_at']}, steer back, then straighten"
        expected = "center → grounded shoulder → center, rate 1536/960/1536, limit 458752/286720/458752"
        observed = [{key: row[key] for key in ("frame", "distance", "lateral", "id", "rate", "limit")}
                    for row in result["crossings"].values()]
    else:
        lane = case["lane"]
        if case["jump_timing"] == "early" and "ramp" not in case:
            action = "one jump command on flat road"
        else:
            action = {"charged": "one jump command once ramp height reaches 14",
                      "off": "no jump command", "early": "one jump command on ramp entry"}[case["jump_timing"]]
        action = "accelerate and steer toward initial lateral coordinate, " + action
        if case["jump_timing"] == "charged" or case["jump_timing"] == "early" and "ramp" not in case:
            first = "reach ramp height 14" if "ramp" in case else "select ground with ramp height 0"
            expected = first + ", take off, ascend, use air descriptor, descend, land, settle"
            observed = {key: result[key]["frame"] for key in ("launch", "ascending", "descending", "landing", "settled")}
            observed["max_height_above_map_16_16"] = result["apex_gap"]
        else:
            expected = "select the target ground descriptor, no launch in the test section"
            observed = {key: result[key] for key in ("matching_ground_frames", "command_frames", "arc_entries_in_zone")}
            if "ramp" in case:
                observed["full_ramp_frames"] = result["full_ramp_frames"]
    return (case_id, name, "PASS", course, lane, case["start"], case["lateral"], case["speed"], action,
            expected, json.dumps(observed, separators=(",", ":")), f"{prefix}/report.json",
            f"{prefix}/TRANS.OUT.gz", f"{prefix}/LAND.OUT.gz")


def write_catalog(output, case_rows, ramp_rows):
    output.mkdir(exist_ok=True, parents=True)
    with (output / "case-catalog.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(("case_id", "case", "status", "course", "lane", "start_distance", "start_lateral",
                         "start_speed", "input", "expected", "observed", "report", "frames", "events"))
        writer.writerows(case_rows)
    with (output / "ramp-coverage.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(("course", "lane", "first_row", "last_row", "height", "raw_codes", "status", "case_id"))
        writer.writerows(ramp_rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recorded", nargs="?", default=HERE / "recorded", type=Path)
    parser.add_argument("--catalog", type=Path)
    args = parser.parse_args()
    grid, tables, inventory = loaded_tracks()
    handoff = bytes.fromhex(json.loads(HANDOFF_PATH.read_text())["rebuilt"]["road_in_hex"])
    archived = json.loads((args.recorded / "ramp-inventory.json").read_text())
    if inventory != archived:
        raise ValueError("recorded ramp inventory differs from the 16 loaded tracks")
    binary = json.loads((args.recorded / "probe-binary.json").read_text())
    hooks = {item["object_offset"]: item["before"] for item in binary["hooks"]}
    if binary["reference_sha256"] != live.ROAD_SHA256 or any(
        hooks.get(hex(address)) != expected for address, expected, _ in HOOKS
    ):
        raise ValueError("unexpected binary hook manifest")

    case_rows, covered = [], {}
    for number, case in enumerate(race_cases(inventory), 1):
        name, course = case["case"], case["course"]
        result = read_report(args.recorded / name, case, grid[course], tables[course], handoff)
        case_id = f"TRN-{number:03d}"
        case_rows.append(case_row(case_id, case, result))
        if case.get("jump_timing") == "charged":
            covered[course, case["lane"], case["ramp"]["first"]] = case_id
    ramp_rows = []
    for track in inventory:
        for lane, runs in track["ramps"].items():
            for run in runs:
                case_id = covered.get((track["course"], lane, run["first"]), "")
                ramp_rows.append((track["course"], lane, run["first"], run["last"], run["height"],
                                  "|".join(map(str, run["codes"])), "PASS" if case_id else "UNTESTED", case_id))
    if args.catalog:
        write_catalog(args.catalog, case_rows, ramp_rows)
    print(f"Verified {len(case_rows)} DOSBox races, {len(inventory)} loaded tracks, "
          f"and {len(covered)}/{len(ramp_rows)} ramp lane sections.")


if __name__ == "__main__":
    main()
