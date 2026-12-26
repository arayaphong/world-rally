#!/usr/bin/env python3
"""Compare the time, heap and module size of the front and selection scenes of two game folders.

Time is wall time inside the scenes, without the host. The two games take turns on one core at a time and
the fastest run counts. Heap is the most that one scene holds after it starts. Example:

    python3 -B scripts/measure_scenes.py build/scenes-c build/native-game
"""
import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx
from verify_scenes_match import ROOT

RUNS = 3


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("old", type=Path)
    parser.add_argument("new", type=Path)
    args = parser.parse_args()
    games = (args.old, args.new)
    print(f"{'':24}{'old':>12}{'new':>12}{'change':>9}")

    def row(name, old, new, unit):
        print(f"{name:24}{old:12.3f}{new:12.3f}{(new / old - 1) * 100:+8.1f}%  {unit}")

    with TemporaryDirectory(prefix="scenes-measure-") as directory:
        program = Path(directory) / "scene_trace"
        subprocess.run([cxx(), CXX_STANDARD, "-O2", "-Isrc/abi", "tests/native/scene_trace.cpp", "-ldl", "-lz",
                        "-o", program], cwd=ROOT, check=True)
        for group in ("intro", "setup", "selection", "results"):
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
