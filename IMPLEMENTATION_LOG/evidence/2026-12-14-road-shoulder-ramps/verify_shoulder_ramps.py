#!/usr/bin/env python3
"""Check recorded shoulder jumps and merge their covered sections into the ramp inventory."""

import argparse
import csv
import json
from pathlib import Path

from check_shoulder_ramps import (HERE, MAP_TRACE, TRANSITIONS, WRITE_HOOK, WRITE_TRACE, brief_case, cases_for,
                                 inspect_shoulder, track)
from verify_transitions import HANDOFF_PATH, case_row, read_report

FIELDS = ("case_id", "case", "status", "course", "lane", "start_distance", "start_lateral", "start_speed",
          "input", "expected", "observed", "report", "frames", "events", "live_map", "buildup_frames")
WRITER_CASES = {"shoulder-13-left-0", "shoulder-22-left-0"}


def write_table(path, columns, rows):
    with path.open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(columns)
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recorded", nargs="?", default=HERE / "recorded", type=Path)
    parser.add_argument("--catalog", type=Path)
    parser.add_argument("--writers", type=Path)
    parser.add_argument("--brief", type=Path)
    args = parser.parse_args()
    grid, tables, inventory = track.loaded_tracks()
    handoff = bytes.fromhex(json.loads(HANDOFF_PATH.read_text())["rebuilt"]["road_in_hex"])
    chosen = json.loads((HERE / "poses.json").read_text())
    manifest = json.loads((args.recorded / "probe-binary.json").read_text())
    if manifest["reference_sha256"] != track.live.ROAD_SHA256:
        raise ValueError("unexpected reference binary")
    hooks = {item["object_offset"]: item["before"] for item in manifest["hooks"]}
    if any(hooks.get(hex(addr)) != hex_bytes for addr, hex_bytes, _ in track.HOOKS):
        raise ValueError("unexpected observation hooks")
    if args.writers:
        writer_binary = json.loads((args.writers / "probe-binary.json").read_text())
        address, displaced, _ = WRITE_HOOK
        if writer_binary["reference_sha256"] != manifest["reference_sha256"] or not any(
            h["object_offset"] == hex(address) and h["before"] == displaced for h in writer_binary["hooks"]
        ):
            raise ValueError("unexpected surface writer hook")

    rows, ids, cases, writers = [], {}, {}, {}
    for index, case in enumerate(cases_for(inventory, 490, 0, 0x50000), 1):
        name, course = case["case"], case["course"]
        case.update(chosen[name])
        result = read_report(args.recorded / name, case, grid[course], tables[course], handoff,
                             inspect_case=inspect_shoulder, trace_names=(*track.TRACE_NAMES, MAP_TRACE))
        case_id = f"SHL-{index:03d}"
        rows.append((*case_row(case_id, case, result), f"recorded/{name}/{MAP_TRACE}.gz", result["buildup_frames"]))
        ids[course, case["lane"], str(case["ramp"]["first"])] = (case_id, f"recorded/{name}/report.json")
        cases[name] = True
        if args.writers and name in WRITER_CASES:
            writer = read_report(args.writers / name, case, grid[course], tables[course], handoff,
                                 inspect_case=inspect_shoulder, trace_names=(*track.TRACE_NAMES, MAP_TRACE, WRITE_TRACE))
            writers[name] = writer["live_writes"]
    recorded = json.loads((args.recorded / "summary.json").read_text())
    if recorded["cases"] != cases:
        raise ValueError("archived cases differ from the verified set")

    with (TRANSITIONS / "ramp-coverage.csv").open(newline="") as stream:
        previous = list(csv.DictReader(stream))
    merged = []
    for row in previous:
        key = row["course"], row["lane"], row["first_row"]
        if key in ids:
            case_id, report = ids[key]
            row.update(status="PASS", case_id=case_id, evidence_table="case-catalog.csv", report=report)
        else:
            row.update(evidence_table="../2026-12-14-road-transitions/case-catalog.csv", report="")
        merged.append(row)
    if any(row["status"] != "PASS" for row in merged):
        raise ValueError("a known ramp section lacks a qualifying replay")
    if args.catalog:
        args.catalog.mkdir(exist_ok=True, parents=True)
        write_table(args.catalog / "case-catalog.csv", FIELDS, rows)
        write_table(args.catalog / "ramp-coverage.csv", tuple(merged[0]), [tuple(row.values()) for row in merged])
        if writers:
            track.write_json(args.catalog / "observed-writes.json", writers)
    print(f"Verified {len(rows)} shoulder cases and coverage for all {len(merged)} loaded ramp lane sections.")
    if writers:
        print(f"Matched {sum(item['same_row_changes'] for item in writers.values())} adjacent-frame changes to ROAD stores.")
    if args.brief:
        case = brief_case(inventory)
        course = case["course"]
        data = read_report(args.brief / case["case"], case, grid[course], tables[course], handoff,
                           inspect_case=inspect_shoulder, trace_names=(*track.TRACE_NAMES, MAP_TRACE))
        print(f"Verified brief jump with maximum above-MAP height {data['apex_gap']} in 16.16 units.")


if __name__ == "__main__":
    main()
