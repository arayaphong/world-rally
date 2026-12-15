#!/usr/bin/env python3
"""Extract the LEVEL23 speed comparisons and in-race boost timeline from verified reports."""

import argparse
import gzip
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-grid-reachability"))
from check_grid import terrain, track
from verify_grid import read_json, write_table


def inspect_reports(recorded):
    gates, items = [], []
    for path in sorted(recorded.glob("*/*/report.json")):
        report = read_json(path)
        case, result = report["case"], report["result"]
        source = path.relative_to(recorded).as_posix()
        line = result.get("target_line_frame", result["line_frame"])
        if case["course"] == "23" and line is not None:
            raw = gzip.decompress((path.parent / "TERRAIN.OUT.gz").read_bytes())
            events = track.decode(terrain.TERRAIN, terrain.TERRAIN_FIELDS, raw)
            fall = {event["frame"] for event in events if event["kind"] == terrain.CREST_FALL}
            for event in events:
                if event["frame"] <= line or event["kind"] != terrain.GATE or event["distance"] >> 6 != 69:
                    continue
                gates.append((source, event["frame"], event["distance"], event["lateral"], event["speed"],
                              event["speed"] - terrain.CREST_SPEED, event["frame"] in fall))
        for recorded_key, event_kind in (("pickups", "pickup"), ("boost_presses", "press")):
            for event in result.get(recorded_key, ()):
                items.append((source, case["course"], event_kind, event["frame"], event["lap"], event["distance"],
                              event["lateral"], event["selector"], event.get("draw_index", ""),
                              event.get("boost_before", ""), event.get("boost_after", "")))
    return gates, items


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--recorded", type=Path, default=HERE / "recorded")
    parser.add_argument("--output", type=Path, default=HERE)
    args = parser.parse_args()
    gates, items = inspect_reports(args.recorded)
    args.output.mkdir(parents=True, exist_ok=True)
    write_table(args.output / "gate-samples.csv",
                ("recorded_report", "frame", "distance", "lateral", "speed", "difference_from_cutoff", "fall"), gates)
    write_table(args.output / "boost-timeline.csv",
                ("recorded_report", "course", "kind", "frame", "lap", "distance", "lateral", "selector",
                 "draw_index", "boost_before", "boost_after"), items)


if __name__ == "__main__":
    main()
