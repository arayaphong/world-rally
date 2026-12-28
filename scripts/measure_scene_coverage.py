#!/usr/bin/env python3
"""List the lines and branches of one scene that verify_scenes_match.py and verify_race_values.py never reach.

What the walks never reach, the comparison cannot check. Look here before rewriting a scene, and add a
walk to tests/native/scene_trace.cpp for what is missing. Example, about two minutes for ROAD:

    python3 -B scripts/measure_scene_coverage.py build/native-game road
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx
from verify_scenes_match import PARTS, ROOT

FLAGS = [CXX_STANDARD, "-fPIC", "-DHWY_SHARED_DEFINE",
         "-Isrc/abi", "-Isrc/compat", "-Isrc/scenes/common"]
COUNTED = ["-Og", "--coverage"]


def gcov():
    """The gcov of the compiler, which must have the same version."""
    path = subprocess.run([cxx(), "-print-prog-name=gcov"], check=True, capture_output=True, text=True).stdout.strip()
    beside = sorted((Path(cxx()).resolve().parent / "bin").glob("gcov"))
    return path if os.path.isabs(path) or not beside else str(beside[0])


def ranges(numbers):
    """Write 3, 4, 5, 9 as 3-5 9."""
    runs = []
    for number in sorted(numbers):
        if runs and number == runs[-1][1] + 1:
            runs[-1][1] = number
        else:
            runs.append([number, number])
    return " ".join(str(a) if a == b else f"{a}-{b}" for a, b in runs)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("game", type=Path, help="installed game; the other scenes, assets and data come from it")
    parser.add_argument("scene", choices=("front", "selection", "road"))
    args = parser.parse_args()
    groups = PARTS["races" if args.scene == "road" else "menus"]
    with TemporaryDirectory(prefix="scene-coverage-") as directory, ThreadPoolExecutor(os.cpu_count()) as pool:
        work = Path(directory)
        (work / "modules").mkdir()
        for name in ("assets", "data", *(f"modules/{name}.so" for name in ("front", "selection", "road") if name != args.scene)):
            (work / name).symlink_to((args.game / name).resolve())
        program = work / "scene_trace"
        shared = [*sorted((ROOT / "src/scenes/common").glob("*.cpp")), ROOT / "src/compat/setup_config.cpp"]
        scene = sorted((ROOT / "src/scenes" / args.scene).rglob("*.cpp"))

        def compile_one(source):
            target = work / f"{source.stem}.o"
            subprocess.run([cxx(), *FLAGS, *(COUNTED if source in scene else ["-O2"]), "-c", source, "-o", target], cwd=ROOT, check=True)
            return target

        player = pool.submit(subprocess.run, [cxx(), CXX_STANDARD, "-O2", "-Isrc/abi", "tests/native/scene_trace.cpp",
                                              "-ldl", "-lz", "-o", program], cwd=ROOT, check=True)
        objects = list(pool.map(compile_one, [*scene, *shared]))
        subprocess.run([cxx(), "--coverage", "-shared", *objects, "-lpng", "-lhwy", "-lm", "-o",
                        work / f"modules/{args.scene}.so"], check=True)
        player.result()
        # ROAD has a second check, which compares the values of the cars.
        drives = []
        if args.scene == "road":
            drives = [(course, mode) for course in range(1, 17) for mode in ([], ["stunts"])]
            subprocess.run([cxx(), "--coverage", CXX_STANDARD, "-O2", *FLAGS[1:], "-Isrc/scenes/road", "tests/android/race_trace.cpp",
                            *objects, "-lpng", "-lhwy", "-lm", "-o", work / "race_trace"], cwd=ROOT, check=True)
        list(pool.map(lambda group: subprocess.run([program, work, group, work / f"{group}.txt"], check=True,
                                                   env={**os.environ, "WRF_TRACE": "1"},
                                                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL), groups))
        list(pool.map(lambda drive: subprocess.run([work / "race_trace", args.game, str(drive[0]), "2100",
                                                    work / "-".join(["drive", str(drive[0]), *drive[1]]), *drive[1]],
                                                   check=True, stdout=subprocess.DEVNULL), drives))
        subprocess.run([gcov(), "--json-format", "--branch-probabilities", *objects[:len(scene)]], cwd=work, check=True,
                       stdout=subprocess.DEVNULL)
        lines, branches = {}, {}
        for report in work.glob("*.gcov.json.gz"):
            for file in json.loads(gzip.decompress(report.read_bytes()))["files"]:
                for line in file["lines"]:
                    at = file["file"], line["line_number"]
                    lines[at] = lines.get(at, 0) + line["count"]
                    # An instance of a template, or an inline function in each file, has its own branches.
                    for i, branch in enumerate(line["branches"]):
                        if not branch["throw"]:
                            branches[(*at, i)] = branches.get((*at, i), 0) + branch["count"]
    print(f"{'file':26} {'lines':>11} {'branches':>11}")
    for file in sorted({file for file, _ in lines if f"scenes/{args.scene}/" in file}):
        here = {line: count for (name, line), count in lines.items() if name == file}
        ways = {(line, i): count for (name, line, i), count in branches.items() if name == file}
        missed = {line for line, count in here.items() if not count}
        half = {line for (line, _), count in ways.items() if not count} - missed
        name = Path(file).name
        print(f"{name:26} {len(here) - len(missed):5}/{len(here):<5} {sum(map(bool, ways.values())):5}/{len(ways):<5}")
        if missed:
            print("    lines never reached:", ranges(missed))
        if half:
            print("    a branch never taken:", ranges(half))


if __name__ == "__main__":
    main()
