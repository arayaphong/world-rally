#!/usr/bin/env python3
"""Compare all scenes of two game folders, tick by tick.

Both games get the same keys, saves and damaged files. Every picture, sound command, saved file,
scene change, failure and log line must match. The words of an error may differ. The races run on all
16 courses to the finish.
Example, about one minute, with a build from before the change as OLD:

    python3 -B scripts/verify_scenes_match.py build/scenes-cpp17 build/native-game
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
import re
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx

ROOT = Path(__file__).resolve().parents[1]
WALKS = [str(seed) for seed in range(1, 21)]
RACES = ["road-faults", "course-files", "course-json", "demonstrations", "good-races", "full-lock", "quiet", "races", "timeout", *(f"race-{course}" for course in range(1, 17))]
PARTS = {"races": RACES, "menus": ["results", "intro", "faults", "selection", "setup", *WALKS]}
# What a scene prints when it fails.
ERROR = re.compile(r"(front|selection|road|road render|data/SETUP/SETUP\.CFG): ")
# One small change of the output or the input, and the group that must show it.
SPOILT = {"pixel": "results", "save": "results", "effect": "race-1", "wheel": "race-1"}


def record(program, game, group, out, *spoil):
    """Return the ticks and the log of one game."""
    trace = out / "trace"
    out.mkdir(parents=True)
    log = subprocess.run([program, game, group, trace, *spoil], env={**os.environ, "WRF_TRACE": "1"},
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    text = log.stdout.decode(errors="replace")
    if log.returncode:
        raise SystemExit(f"FAIL: {game} stops in {group} with {log.returncode}: {text[-300:]}")
    return trace.read_text().splitlines(), [line for line in text.splitlines() if not ERROR.match(line)]


def difference(group, old, new):
    """Describe the first line that differs, or return None."""
    for kind, a, b in (("tick", old[0], new[0]), ("log", old[1], new[1])):
        if a == b:
            continue
        at = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        scenario = next((line for line in reversed(a[:at + 1]) if line.startswith("== ")), "")
        lines = [side[at] if at < len(side) else "(ends)" for side in (a, b)]
        return f"{group} {kind} line {at + 1} {scenario}\n  old: {lines[0]}\n  new: {lines[1]}"
    return None


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("old", type=Path)
    parser.add_argument("new", type=Path)
    parser.add_argument("--part", choices=PARTS, help="compare only the menus or only the races")
    args = parser.parse_args()
    groups = [group for part, names in PARTS.items() if args.part in (None, part) for group in names]
    if "course-json" in groups and not (args.old / "assets/MAP/LEVEL21.json").is_file():
        groups.remove("course-json")
        print(f"{args.old} has binary course files, so damaged JSON files are not compared")
    with TemporaryDirectory(prefix="scenes-match-") as directory, ThreadPoolExecutor(os.cpu_count()) as pool:
        work = Path(directory)
        program = work / "scene_trace"
        subprocess.run([cxx(), CXX_STANDARD, "-O2", "-Wall", "-Wextra", "-Wpedantic", "-Isrc/abi",
                        "tests/native/scene_trace.cpp", "-ldl", "-lz", "-o", program], cwd=ROOT, check=True)
        # The comparison itself must notice one pixel, one saved byte, one sound and a wheel turned 1% less.
        spoilt = {kind: pool.submit(record, program, args.old, group, work / kind, kind) for kind, group in SPOILT.items() if group in groups}
        runs = {(side, group): pool.submit(record, program, game, group, work / side / group)
                for group in groups for side, game in (("old", args.old), ("new", args.new))}
        for kind, run in spoilt.items():
            if not difference(kind, runs["old", SPOILT[kind]].result(), run.result()):
                raise SystemExit(f"FAIL: the comparison misses a changed {kind}")
        failures, pictures, ticks = [], set(), 0
        for group in groups:
            old, new = runs["old", group].result(), runs["new", group].result()
            ticks += len(old[0])
            pictures.update(word for line in old[0] for word in line.split() if word.startswith("picture="))
            if found := difference(group, old, new):
                failures.append(found)
    if failures:
        print("FAIL:", *failures, sep="\n")
        return 1
    print(f"PASS: {ticks} lines and {len(pictures)} different pictures match")
    return 0


if __name__ == "__main__":
    sys.exit(main())
