#!/usr/bin/env python3
"""Replay one recorded grid route with its DOSBox core and require the requested result."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
GRID = HERE.parent / "2026-12-15-road-grid-reachability"
sys.path.insert(0, str(GRID))
import verify_grid as verify
import check_grid


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="directory containing WorldRal and wrf")
    parser.add_argument("dosbox", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("group", help="trial name from trials.json")
    parser.add_argument("--attempts", type=int, default=1)
    args = parser.parse_args()
    trial = json.loads((HERE / "trials.json").read_text())[args.group]
    cfg = trial["case"]
    target = {"12": "crest-12-236", "31": "ramp-31-right-180"}[cfg["course"]]
    core = trial["core"]
    if core not in ("normal", "dynamic") or args.attempts < 1:
        parser.error("bad DOSBox core or attempt count")
    check_grid.live.SOUND_CONFIG = tuple("core=" + core if s.startswith("core=") else s
                                         for s in check_grid.live.SOUND_CONFIG)
    args.output.mkdir(parents=True)
    settings = args.output / "settings.json"
    settings.write_text(json.dumps({"case": cfg}, indent=2) + "\n")
    grid, _, inventory = verify.track.loaded_tracks()
    state = bytes.fromhex(verify.read_json(verify.HANDOFF_PATH)["rebuilt"]["road_in_hex"])
    items = [i for i in verify.targets(grid, inventory) if i["course"] == cfg["course"]]
    for attempt in range(1, args.attempts + 1):
        out = args.output / str(attempt)
        sys.argv = [str(GRID / "check_grid.py"), str(args.game), str(args.dosbox),
                    str(verify.HANDOFF_PATH), str(out), "--replay", str(settings)]
        try:
            if check_grid.main():
                continue
        except subprocess.TimeoutExpired as error:
            print(f"Attempt {attempt} timed out after {error.timeout}s", file=sys.stderr)
            continue
        verify.verify_binary(out, cfg.get("fixed_contacts"), cfg.get("pace_trace"))
        report = verify.read_report(out / cfg["name"], state, grid[cfg["course"]], items)
        observed = report["result"]["targets"][target]
        print(target, observed)
        if observed["status"] == "PASS":
            return 0
    return 1


if __name__ == "__main__":
    sys.exit(main())
