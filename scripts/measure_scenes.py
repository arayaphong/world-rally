#!/usr/bin/env python3
"""Compare the time, heap and module size of the scenes of two game folders.

Time is wall time inside the scenes, without the host. The two games take turns on one core at a time and
the fastest run counts. Heap is the most that one scene holds after it starts. Example:

    python3 -B scripts/measure_scenes.py build/scenes-before build/native-game --part races

On a computer that other programs use too, the time can differ by 15% between equal games. --instructions counts
the instructions of the processor under valgrind instead, which gives nearly the same number each time.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx
from verify_scenes_match import ROOT

RUNS = 3
PARTS = {"menus": ("intro", "setup", "selection", "results"), "races": ("race-1", "race-6", "race-11")}


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("old", type=Path)
    parser.add_argument("new", type=Path)
    parser.add_argument("--part", choices=PARTS, help="measure only the menus or only the races")
    parser.add_argument("--instructions", action="store_true", help="count instructions instead of time and heap")
    args = parser.parse_args()
    games = (args.old, args.new)
    print(f"{'':24}{'old':>12}{'new':>12}{'change':>9}")

    def row(name, old, new, unit):
        print(f"{name:24}{old:12.3f}{new:12.3f}{(new / old - 1) * 100:+8.1f}%  {unit}")

    with TemporaryDirectory(prefix="scenes-measure-") as directory:
        program = Path(directory) / "scene_trace"
        subprocess.run([cxx(), CXX_STANDARD, "-O2", "-Isrc/abi", "tests/native/scene_trace.cpp", "-ldl", "-lz",
                        "-o", program], cwd=ROOT, check=True)
        groups = [group for part, names in PARTS.items() if args.part in (None, part) for group in names]
        if args.instructions:
            def count(run):
                game, group = run
                report = subprocess.run(["valgrind", "--tool=cachegrind", "--cache-sim=no", "--cachegrind-out-file=/dev/null",
                                         program, game, group, "/dev/null"], check=True, stdout=subprocess.DEVNULL,
                                        stderr=subprocess.PIPE, text=True).stderr
                return int(re.search(r"I\s+refs:\s+([\d,]+)", report)[1].replace(",", "")) / 1e6

            with ThreadPoolExecutor(3) as pool:
                found = list(pool.map(count, [(game, group) for group in groups for game in games]))
            for i, group in enumerate(groups):
                row(group, *found[2 * i:2 * i + 2], "million instructions")
            return
        for group in groups:
            times, heaps = ([], []), ([], [])
            for _ in range(RUNS):
                for side, game in enumerate(games):
                    run = subprocess.run([program, game, group, "/dev/null", "measure"], check=True,
                                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
                    seconds, heap = run.stdout.split()[-2:]
                    times[side].append(float(seconds))
                    heaps[side].append(int(heap))
            row(f"{group} time", *map(min, times), "s")
            row(f"{group} heap", *(max(heap) / 1024 for heap in heaps), "KB")
    for name in ("front", "selection", "road"):
        row(f"{name}.so", *((game / f"modules/{name}.so").stat().st_size / 1024 for game in games), "KB")


if __name__ == "__main__":
    main()
