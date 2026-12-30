#!/usr/bin/env python3
"""Compare the straight course of the 3D renderers with the road in the DOS pictures, step 1 of WIREFRAME_3D_PLAN.md.

Flies and drives one lap on each course, measures the edges of the road in pixels of the 320x200 picture, and
saves pictures with the computed edges in red. Scotland alone, or some courses:

    python3 -B scripts/verify_3d_flight.py build/native-game build/3d-flight
    python3 -B scripts/verify_3d_flight.py build/native-game build/3d-flight 1 5 16
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image

from run_native_tests import TESTS, build_road_harness


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("game", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("courses", type=int, nargs="*", default=[1], help="from 1 to 16")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="3d-flight-") as work, ThreadPoolExecutor(os.cpu_count()) as pool:
        program = build_road_harness(Path(work), "flight", TESTS / "verify_3d_flight.cpp")
        runs = list(pool.map(lambda course: subprocess.run([program, args.game.resolve(), out, str(course)], text=True,
                                                           capture_output=True), args.courses))
    for path in out.glob("*.ppm"):
        Image.open(path).save(path.with_suffix(".png"))
        path.unlink()
    for run in runs:
        print(run.stdout + run.stderr, end="")
    if any(run.returncode for run in runs):
        sys.exit("FAIL: see the errors above")
    print(f"PASS: {len(runs)} courses, pictures in {out}")


if __name__ == "__main__":
    main()
