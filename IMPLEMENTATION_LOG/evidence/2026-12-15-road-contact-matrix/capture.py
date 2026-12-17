#!/usr/bin/env python3
"""Capture the special descriptors and early fixed contacts on all 16 DOS grids."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-grid-reachability"))
import check_grid as grid
import verify_grid as verify


def inputs():
    tracks, _, inventory = grid.track.loaded_tracks()
    targets = grid.targets(tracks, inventory)
    state = bytes.fromhex(verify.read_json(verify.HANDOFF_PATH)["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != grid.HANDOFF:
        raise ValueError("unexpected starting handoff")
    return tracks, {k: [t for t in targets if t["course"] == k] for k in tracks}, state


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "output"):
        parser.add_argument(name, type=lambda p: Path(p).resolve())
    parser.add_argument("--jobs", type=int, default=6)
    parser.add_argument("--bump-mark", type=int, help="focus on LEVEL00 and capture at this distance")
    args = parser.parse_args()
    tracks, targets, state = inputs()
    if args.bump_mark is not None:
        tracks = {"00": tracks["00"]}
    args.output.mkdir(parents=True)
    binary, patch = grid.build_binary(args.game, args.output, capacity=2200,
                                      fixed_contacts=True, special_descriptors=94)
    grid.track.write_json(args.output / "probe-binary.json", patch)
    setup, _ = grid.live.build([grid.live.TESTS / "road_replay_probe.c"])
    archive = args.output / "grids"
    archive.mkdir()
    shutil.copyfile(args.output / "probe-binary.json", archive / "probe-binary.json")

    def drive(course):
        cfg = dict(name=course + "-center", course=course, profile="center", shoulder=490,
                   goal=1056, mark=args.bump_mark or 640, max_frame=2100, capacity=2200, fixed_contacts=True,
                   special_descriptors=94, biases=[[6, 18, 620]], speed_cap=0x7fffffff,
                   corner_speed=0x46000, corner_heading=56)
        report = grid.run_case(args, cfg, binary, setup, state, tracks[course], targets[course])
        folder = args.output / cfg["name"]
        dest = archive / cfg["name"]
        shutil.copytree(folder, dest, ignore=shutil.ignore_patterns("dosbox"))
        (dest / "dosbox.log.gz").write_bytes(gzip.compress((folder / "dosbox/dosbox.log").read_bytes(), mtime=0))
        return report["valid"] and report["result"]["line_frame"] is not None

    with ThreadPoolExecutor(args.jobs) as pool:
        status = dict(zip(tracks, pool.map(drive, tracks)))
    grid.track.write_json(args.output / "runs.json", status)
    if not all(status.values()):
        raise SystemExit(f"Check {status}")


if __name__ == "__main__":
    main()
