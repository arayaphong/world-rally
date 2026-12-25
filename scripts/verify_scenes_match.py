#!/usr/bin/env python3
"""Compare the front and selection scenes of two game folders, tick by tick.

Both games get the same keys, saves and damaged files. Every picture, sound command, saved file,
scene change, error code and log line must match. Example, with the last build in C as OLD:

    python3 -B scripts/verify_scenes_match.py build/scenes-c build/native-game
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
WALKS = [str(seed) for seed in range(1, 21)]
GROUPS = ["results", "intro", "faults", "selection", "setup", *WALKS]


def record(program, game, group, out, *spoil):
    """Return the ticks and the log of one game."""
    trace = out / "trace"
    out.mkdir(parents=True)
    log = subprocess.run([program, game, group, trace, *spoil], env={**os.environ, "WRF_TRACE": "1"},
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if log.returncode:
        raise SystemExit(f"FAIL: {game} stops in {group} with {log.returncode}: {log.stderr[-300:].decode(errors='replace')}")
    return trace.read_text().splitlines(), (log.stdout + b"\n" + log.stderr).decode(errors="replace").splitlines()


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
    args = parser.parse_args()
    with TemporaryDirectory(prefix="scenes-match-") as directory, ThreadPoolExecutor(os.cpu_count()) as pool:
        work = Path(directory)
        program = work / "scene_trace"
        subprocess.run(["c++", "-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic", "-Isrc/abi",
                        "tests/native/scene_trace.cpp", "-ldl", "-lz", "-o", program], cwd=ROOT, check=True)
        # The comparison itself must notice one pixel and one saved byte.
        spoilt = {kind: pool.submit(record, program, args.old, GROUPS[0], work / kind, kind) for kind in ("pixel", "save")}
        runs = {(side, group): pool.submit(record, program, game, group, work / side / group)
                for group in GROUPS for side, game in (("old", args.old), ("new", args.new))}
        clean = runs["old", GROUPS[0]].result()
        for kind, run in spoilt.items():
            if not difference(kind, clean, run.result()):
                raise SystemExit(f"FAIL: the comparison misses a changed {kind}")
        failures, pictures, ticks = [], set(), 0
        for group in GROUPS:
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
