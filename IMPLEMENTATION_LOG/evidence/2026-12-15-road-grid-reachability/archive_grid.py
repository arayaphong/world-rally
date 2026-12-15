#!/usr/bin/env python3
"""Archive completed grid experiments and regenerate the reachability table."""

import argparse
import gzip
import json
from pathlib import Path
import re
import shutil

from check_grid import CLEAN_EXIT, inspect, targets, trace_names, track
from verify_grid import HANDOFF_PATH, read_json, verify_binary, write_catalog


def failure_log(directory):
    path = directory / "dosbox/dosbox.log"
    if not path.is_file():
        return []
    pattern = re.compile(r"Illegal (?:read|write)|error|exception|E_Exit", re.IGNORECASE)
    return [line.rstrip() for line in path.read_text(errors="replace").splitlines() if pattern.search(line)][:12]


def archive(source, root, grid, catalog, rejected):
    group = source.name.removeprefix("road-grid-")
    output = root / group
    accepted = 0
    for path in sorted(source.glob("*/report.json")):
        report = read_json(path)
        cfg = report["case"]
        verify_binary(source, cfg.get("fixed_contacts", False), cfg.get("pace_trace"))
        if report["status"] != CLEAN_EXIT or not report["valid"]:
            rejected.append({"group": group, "case": cfg, "status": report["status"],
                             "problems": report["result"]["problems"], "log": failure_log(path.parent)})
            continue
        raw = {key: gzip.decompress((path.parent / (key + ".gz")).read_bytes()) for key in trace_names(cfg)}
        items = [item for item in catalog if item["course"] == cfg["course"]]
        normalized = inspect(cfg, raw, items, len(grid[cfg["course"]]) * 64)
        if normalized["problems"]:
            rejected.append({"group": group, "case": cfg, "status": report["status"],
                             "problems": normalized["problems"], "log": failure_log(path.parent)})
            continue
        if accepted == 0:
            output.mkdir()
            shutil.copy2(source / "probe-binary.json", output / "probe-binary.json")
        dest = output / path.parent.name
        dest.mkdir()
        for name in report["trace"]:
            shutil.copy2(path.parent / (name + ".gz"), dest / (name + ".gz"))
        for img in report["captures"].values():
            shutil.copy2(path.parent / img["file"], dest / img["file"])
        report["result"] = normalized
        track.write_json(dest / "report.json", report)
        accepted += 1
    return accepted


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("trials", nargs="+", type=Path)
    args = parser.parse_args()
    root = args.output / "recorded"
    root.mkdir(parents=True)
    grid, _, inventory = track.loaded_tracks()
    catalog = targets(grid, inventory)
    discarded = []
    accepted = sum(archive(source, root, grid, catalog, discarded) for source in sorted(args.trials))
    print(f"Archived {accepted} observations across completed grid races and collected {len(discarded)} rejected runs.")
    handoff = bytes.fromhex(json.loads(HANDOFF_PATH.read_text())["rebuilt"]["road_in_hex"])
    write_catalog(root, args.output, grid, catalog, handoff)
    track.write_json(args.output / "targets.json", catalog)
    track.write_json(args.output / "rejected-runs.json", discarded)


if __name__ == "__main__":
    main()
