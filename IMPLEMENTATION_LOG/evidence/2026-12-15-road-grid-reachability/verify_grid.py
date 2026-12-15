#!/usr/bin/env python3
"""Verify the grid traces and write the outcome matrix from the recorded DOSBox observations."""

import argparse
from collections import Counter
import csv
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct

from check_grid import CLEAN_EXIT, FIXED_HOOK, HERE, inspect, live, route, targets, terrain, trace_names, track
from verify_recorded_cases import check_image

HANDOFF_PATH = HERE.parent / "2026-12-06-road-c-entry/comparison.json"
RANK = {"NOT_REACHED": 0, "SECTION_ONLY": 1, "GEOMETRY_ONLY": 2, "SPEED_GATE": 3, "RAMP_SURFACE_ONLY": 3,
        "ENTERED_CONDITION": 4, "LOW_FLIGHT": 5, "PASS": 6}


def read_json(path):
    return json.loads(path.read_text())


def verify_binary(directory, fixed_contacts=False):
    manifest = read_json(directory / "probe-binary.json")
    binary_hooks = {item["object_offset"]: item["before"] for item in manifest["hooks"]}
    hooks = (*track.HOOKS, *terrain.TERRAIN_HOOKS)
    if fixed_contacts:
        hooks += (FIXED_HOOK,)
    if manifest["reference_sha256"] != live.ROAD_SHA256 or any(
        binary_hooks.get(hex(offset)) != original for offset, original, _ in hooks
    ):
        raise ValueError("unexpected original instructions in " + str(directory))


def read_report(directory, handoff, tiles, items):
    report = read_json(directory / "report.json")
    cfg = report["case"]
    state = bytearray(handoff)
    cup, leg = map(int, cfg["course"])
    struct.pack_into("<I", state, 0xC7, ~(cup * 256 + leg) & 0xFFFFFFFF)
    if sha256(state).hexdigest() != report["handoff_sha256"]:
        raise ValueError(str(directory) + ": handoff differs from the recorded race")
    raw = {}
    for name, entry in report["trace"].items():
        data = gzip.decompress((directory / (name + ".gz")).read_bytes())
        if {"bytes": len(data), "sha256": sha256(data).hexdigest()} != entry:
            raise ValueError(str(directory) + ": trace digest mismatch")
        raw[name] = data
    expected = {*trace_names(cfg), *(key.upper() + ".VGA" for key in report["captures"])}
    if set(raw) != expected:
        raise ValueError("incomplete observation set " + str(directory))
    if raw["ROUTE.IN"] != route(tiles, items, cfg["profile"], cfg["shoulder"], aim=cfg.get("aim"),
                                biases=cfg.get("biases", ()), zones=cfg.get("zones", ()), leaps=cfg.get("leaps", ()),
                                split=cfg.get("split")):
        raise ValueError("route mismatch " + str(directory))
    for name, image in report["captures"].items():
        check_image(directory, name, image)

    result = inspect(cfg, raw, items, len(tiles) * 64)
    if result != report["result"] or result["problems"] or not report["valid"] or report["status"] != CLEAN_EXIT:
        raise ValueError(f"{directory}: normalized report failed: {result['problems']}")
    return report


def write_table(path, columns, rows):
    with path.open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(columns)
        writer.writerows(rows)


def write_catalog(archive, output, grid, catalog, handoff):
    by_course = {course: [item for item in catalog if item["course"] == course] for course in grid}
    best = {item["id"]: ("NOT_REACHED", "", {}) for item in catalog}
    runs, all_observations, repeats = [], [], Counter()
    for group in sorted(archive.iterdir()):
        if not group.is_dir():
            continue
        for path in sorted(group.glob("*/report.json")):
            case = read_json(path)["case"]
            verify_binary(group, case.get("fixed_contacts", False))
            course = case["course"]
            report = read_report(path.parent, handoff, grid[course], by_course[course])
            cfg, observed = report["case"], report["result"]
            source = "recorded/" + path.relative_to(archive).as_posix()
            runs.append((group.name, course, cfg["profile"], cfg["shoulder"], cfg["goal"], cfg["max_frame"],
                         cfg["corner_speed"], cfg["corner_heading"], observed["green_frame"], observed["line_frame"],
                         observed["max_distance"], observed["max_speed"], observed["recovery_frames"], source))
            for name, item in observed["targets"].items():
                status = item["status"]
                all_observations.append((name, group.name, source, status, json.dumps(item, separators=(",", ":"))))
                repeats[name, status] += 1
                if RANK[status] > RANK[best[name][0]]:
                    best[name] = (status, source, item)
    if not runs:
        raise ValueError("no archived races")
    outcomes = Counter()
    rows = []
    for item in catalog:
        name = item["id"]
        status, source, result = best[name]
        outcomes[status] += 1
        rows.append((name, item["course"], item["kind"], item.get("lane", ""), *item["rows"], status,
                     repeats[name, "PASS"], source, json.dumps(result, separators=(",", ":"))))
    if output:
        output.mkdir(exist_ok=True, parents=True)
        write_table(output / "case-reachability.csv",
                    ("id", "course", "kind", "lane", "first_row", "last_row", "status", "pass_runs", "report", "observed"),
                    rows)
        write_table(output / "grid-runs.csv", ("group", "course", "profile", "shoulder_x", "goal", "last_frame_limit",
                    "corner_speed", "corner_heading", "green_frame", "line_frame", "max_distance", "max_speed",
                    "recovery_frames", "report"), runs)
        write_table(output / "all-observations.csv", ("id", "run_group", "report", "status", "observed"), all_observations)
        track.write_json(output / "coverage-summary.json", {"clean_runs": len(runs), "courses": len({r[1] for r in runs}),
                                                             "targets": len(catalog), "best_status": dict(outcomes)})
    print(f"Verified {len(runs)} clean grid races and {len(catalog)} target conditions. {dict(outcomes)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("recorded", type=Path, nargs="?", default=HERE / "recorded")
    parser.add_argument("--catalog", type=Path)
    args = parser.parse_args()
    grid, _, inventory = track.loaded_tracks()
    handoff = bytes.fromhex(read_json(HANDOFF_PATH)["rebuilt"]["road_in_hex"])
    write_catalog(args.recorded, args.catalog, grid, targets(grid, inventory), handoff)


if __name__ == "__main__":
    main()
