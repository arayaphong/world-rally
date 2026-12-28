#!/usr/bin/env python3
"""Compare every value of every car between two versions of the race, tick by tick and bit by bit.

Builds tests/android/race_trace.cpp from the Git revision OLD and from the working tree with the same
compiler, and drives all 16 courses for 30 seconds twice: once near the racing line, and once with every
weapon, falls, crowds and full lock. verify_scenes_match.py sees what the host sees. This check also finds
a difference that has not reached the picture yet. Example, about half a minute, with a revision from
before the change as OLD, which must have the stunts too:

    python3 -B scripts/verify_race_values.py HEAD build/native-game

If the change also altered the files of the game, give the old version its own with --old-game.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx

ROOT = Path(__file__).resolve().parents[1]
FLAGS = ["-O2", "-DHWY_SHARED_DEFINE", "-Isrc/abi", "-Isrc/compat", "-Isrc/scenes/common", "-Isrc/scenes/road"]
SOURCES = ("src/scenes/road/**/*.cpp", "src/scenes/common/*.cpp", "src/compat/*.cpp", "tests/android/race_trace.cpp")
DRIVES, TICKS = [(course, mode) for course in range(1, 17) for mode in ("race", "stunts")], 2100


def build(pool, tree, out):
    """Start to compile one version and return a function that finishes it."""
    out.mkdir()
    objects = []
    for source in sorted(file for pattern in SOURCES for file in tree.glob(pattern)):
        objects.append((out / f"{source.stem}.o", source))
    jobs = [pool.submit(subprocess.run, [cxx(), CXX_STANDARD, *FLAGS, "-c", source, "-o", target],
                        cwd=tree, check=True) for target, source in objects]

    def link():
        for job in jobs:
            job.result()
        program = out / "race_trace"
        subprocess.run([cxx(), *(target for target, _ in objects), "-lpng", "-lhwy", "-lm", "-o", program],
                       check=True)
        return program
    return link


def drive(program, game, course, mode, out):
    subprocess.run([program, game, str(course), str(TICKS), out, *([mode] if mode != "race" else [])], check=True)
    return Path(f"{out}.names").read_text().split("\n")[:-1], Path(f"{out}.bin").read_bytes(), Path(f"{out}.frame").read_bytes()


def pick(run, names):
    """The values with these names, in their order."""
    places, size = {name: i * 8 for i, name in enumerate(run[0])}, len(run[0]) * 8
    chosen = [places[name] for name in names]
    return b"".join(run[1][tick + at:tick + at + 8] for tick in range(0, len(run[1]), size) for at in chosen)


def difference(old, new):
    """Name the first value that differs, or return None. Values that one version no longer has don't count."""
    if old[0] != new[0]:
        names = [name for name in old[0] if name in set(new[0])]
        old, new = ((names, pick(run, names), run[2]) for run in (old, new))
    if old[1] == new[1]:
        return None if old[2] == new[2] else "the last picture differs"
    at = next(i for i in range(0, max(len(old[1]), len(new[1])), 8) if old[1][i:i + 8] != new[1][i:i + 8]) // 8
    tick, value = divmod(at, len(old[0]))
    return f"tick {tick + 1}: {old[0][value]} differs"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("old", help="Git revision to compare with")
    parser.add_argument("game", type=Path, help="folder with assets/ and data/, such as an installed game")
    parser.add_argument("--old-game", type=Path, help="the same for OLD (default: game)")
    args = parser.parse_args()
    games = [(args.old_game or args.game).resolve(), args.game.resolve()]
    with TemporaryDirectory(prefix="race-values-") as directory, ThreadPoolExecutor(os.cpu_count()) as pool:
        work = Path(directory)
        (work / "tree").mkdir()
        archive = subprocess.run(["git", "archive", args.old, "src", "tests"], cwd=ROOT, check=True,
                                 stdout=subprocess.PIPE).stdout
        subprocess.run(["tar", "-x", "-C", work / "tree"], input=archive, check=True)
        if '"stunts"' not in (work / "tree/tests/android/race_trace.cpp").read_text():
            raise SystemExit(f"FAIL: race_trace.cpp of {args.old} has no stunts yet, choose a later revision")
        links = [build(pool, tree, work / side) for side, tree in (("old", work / "tree"), ("new", ROOT))]
        programs = [link() for link in links]
        runs = [[pool.submit(drive, program, games[side], course, mode, work / f"{side}-{course}-{mode}") for course, mode in DRIVES]
                for side, program in enumerate(programs)]
        failures = []
        for (course, mode), old, new in zip(DRIVES, *runs):
            if found := difference(old.result(), new.result()):
                failures.append(f"  {mode} on course {course}, {found}")
        recorded = [run[0].result()[0] for run in runs]
        values = len(set(recorded[0]) & set(recorded[1]))
        lost = sorted({name.split(".", 1)[-1] for name in set(recorded[0]) ^ set(recorded[1])})
        # The comparison itself must notice one changed bit.
        names, words, frame = runs[0][0].result()
        spoilt = bytearray(words)
        spoilt[len(spoilt) // 2] ^= 1
        if not difference((names, words, frame), (names, bytes(spoilt), frame)):
            raise SystemExit("FAIL: the comparison misses a changed bit")
    if failures:
        print("FAIL:", *failures, sep="\n")
        return 1
    print(f"PASS: {values} values match in {TICKS} ticks of {len(DRIVES)} drives on 16 courses")
    if lost:
        print("Only one of the versions has these values:", ", ".join(lost))
    return 0


if __name__ == "__main__":
    sys.exit(main())
