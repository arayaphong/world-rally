#!/usr/bin/env python3
"""Verify the archived terrain branch traces and export coverage tables."""

import argparse
import csv
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct

from check_terrain import HERE, CLEAN_EXIT, TERRAIN_HOOKS, TRACE_NAMES, deck_inventory, inventory, observe, scenarios, track
from verify_recorded_cases import check_image

HANDOFF_PATH = HERE.parent / "2026-12-06-road-c-entry/comparison.json"
COLUMNS = ("id", "status", "case", "course", "kind", "start_distance", "start_lateral", "start_speed",
           "window_start", "window_end", "input", "expected", "observed", "report", "observations")


def read_report(directory, case, handoff, tiles, table, samples):
    report = json.loads((directory / "report.json").read_text())
    if report["case"] != case:
        raise ValueError(f"{directory.name}: wrong scenario")
    cup, leg = map(int, case["course"])
    state = bytearray(handoff)
    struct.pack_into("<I", state, 0xC7, ~(cup * 256 + leg) & 0xFFFFFFFF)
    if sha256(state).hexdigest() != report["handoff_sha256"]:
        raise ValueError(f"{directory.name}: wrong handoff digest")
    raw = {}
    for name, info in report["trace"].items():
        data = gzip.decompress((directory / (name + ".gz")).read_bytes())
        if {"bytes": len(data), "sha256": sha256(data).hexdigest()} != info:
            raise ValueError(f"{directory.name}: digest mismatch for {name}")
        raw[name] = data
    result, _ = observe(case, raw, tiles, table, samples)
    if json.loads(json.dumps(result)) != report["result"]:
        raise ValueError(f"{directory.name}: result does not match raw bytes")
    frames = result.get("capture_frames", {})
    if {name: picture["frame"] for name, picture in report["captures"].items()} != frames:
        raise ValueError(f"{directory.name}: frame checkpoints do not match")
    if set(raw) != {*TRACE_NAMES, *(name.upper() + ".VGA" for name in frames)}:
        raise ValueError(f"{directory.name}: wrong trace set")
    for name, picture in report["captures"].items():
        check_image(directory, name, picture)
    if report["run"] != CLEAN_EXIT or result["problems"] or not report["passed"]:
        raise ValueError(f"{directory.name}: accepted race failed: {result['problems']}")
    return result


def row_for(number, case, result):
    kind = case["kind"]
    expected = {
        "bridge-deck": "object supports the car across the bridge, then MAP floor supports it at exit",
        "bridge-bypass": "pass the same section beside the object-supported surface",
        "crest-fast": "reach the speed gate, start descending with two bounces, contact floor and settle",
        "crest-slow": "reach the speed gate below 458752 without starting a fall",
        "crest-long": "at ≥458752 reach the five-row scan, keep descending in the MAP, give no speed gate or fall",
    }[kind]
    if "first_gate_speed" in case:
        expected += f", with speed {case['first_gate_speed']} at the first gate"
    observed = {}
    for event in ("scan", "gate", "fall", "touch", "landing_callback", "settled", "first_elevated_support", "clear"):
        if result.get(event):
            observed[event] = result[event]["frame"]
    for field in ("gate_speeds", "elevated_support_frames", "air_descriptor_on_deck", "max_elevation"):
        if field in result:
            observed[field] = result[field]
    name = case["case"]
    return (f"TER-{number:03d}", "PASS", name, case["course"], kind, case["start"], case["lateral"], case["speed"],
            *case["window"], "accelerate and steer toward the starting lateral coordinate without jump input",
            expected, json.dumps(observed, separators=(",", ":")), f"recorded/{name}/report.json",
            f"recorded/{name}/TERRAIN.OUT.gz")


def write_rows(path, fields, rows):
    with path.open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(fields)
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recorded", type=Path, nargs="?", default=HERE / "recorded")
    parser.add_argument("--catalog", type=Path)
    args = parser.parse_args()
    grid, tables, _ = track.loaded_tracks()
    crests, deck = inventory(grid), deck_inventory(grid)
    for name, current in (("crest-inventory.json", crests), ("deck-inventory.json", deck)):
        previous = json.loads((args.recorded / name).read_text())
        if previous != json.loads(json.dumps(current)):
            raise ValueError(f"{name}: inventory differs from loaded course snapshots")
    binary = json.loads((args.recorded / "probe-binary.json").read_text())
    hooks = {item["object_offset"]: item["before"] for item in binary["hooks"]}
    if binary["reference_sha256"] != track.live.ROAD_SHA256 or any(
        hooks.get(hex(offset)) != expected for offset, expected, _ in (*track.HOOKS, *TERRAIN_HOOKS)
    ):
        raise ValueError("unexpected binary manifest")
    handoff = bytes.fromhex(json.loads(HANDOFF_PATH.read_text())["rebuilt"]["road_in_hex"])
    rows, ids = [], {}
    for number, case in enumerate(scenarios(crests), 1):
        course, name = case["course"], case["case"]
        directory = args.recorded / name
        result = read_report(directory, case, handoff, grid[course], tables[course], deck.get(course, {}))
        row = row_for(number, case, result)
        rows.append(row)
        ids[name] = row[0]
    archived = json.loads((args.recorded / "summary.json").read_text())["cases"]
    if archived != dict.fromkeys(ids, True):
        raise ValueError("archived cases differ from the verified set")

    coverage = []
    for entry in crests:
        course = entry["course"]
        for candidate in entry["candidates"]:
            row = candidate["row"]
            name = f"crest-{course}-{row}"
            coverage.append((course, row, "|".join(map(str, candidate["heights"])), candidate["first_non_drop"],
                             "scan without speed gate" if candidate["first_non_drop"] is None else "speed gate",
                             ids[name], ids.get(name + "-slow", "")))
    if args.catalog:
        args.catalog.mkdir(parents=True, exist_ok=True)
        write_rows(args.catalog / "case-catalog.csv", COLUMNS, rows)
        write_rows(args.catalog / "crest-coverage.csv", ("course", "row", "heights_from_row_minus_2",
                                                        "first_non_drop_offset", "expected_path", "fast", "slow"),
                   coverage)
    print(f"Verified {len(rows)} DOSBox races, {len(coverage)} crest candidates, and bridge object support.")


if __name__ == "__main__":
    main()
