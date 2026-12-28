#!/usr/bin/env python3
"""Walk all scenes under AddressSanitizer and UndefinedBehaviorSanitizer.

Uses the inputs of verify_scenes_match.py, and also makes every allocation fail in turn. A leak, a use
after free, an access outside a buffer or a crash fails the check. Example, about two minutes for the
menus and 80 for the races:

    python3 -B scripts/verify_scenes_memory.py build/native-game --part menus
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from compiler import CXX_STANDARD, cxx
from verify_scenes_match import PARTS, ROOT

FLAGS = [CXX_STANDARD, "-O1", "-g", "-fsanitize=address,undefined", "-fno-sanitize-recover=all", "-fPIC",
         "-D_GLIBCXX_ASSERTIONS", "-DHWY_SHARED_DEFINE", "-Isrc/abi", "-Isrc/compat", "-Isrc/scenes/common"]


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("game", type=Path, help="installed game; only its assets and data are used")
    parser.add_argument("--part", choices=PARTS, help="walk only the menus or only the races")
    args = parser.parse_args()
    groups = [f"{'road-' if part == 'races' else ''}memory" for part in PARTS if args.part in (None, part)]
    groups += [group for part, names in PARTS.items() if args.part in (None, part) for group in names]
    scenes = ROOT / "src/scenes"
    shared = [*sorted((scenes / "common").glob("*.cpp")), ROOT / "src/compat/setup_config.cpp"]
    with TemporaryDirectory(prefix="scenes-memory-") as directory, ThreadPoolExecutor(os.cpu_count()) as pool:
        work = Path(directory)
        (work / "modules").mkdir()
        for name in ("assets", "data"):
            (work / name).symlink_to((args.game / name).resolve())
        program = work / "scene_trace"
        def compile_shared(source):
            target = work / f"{source.stem}.o"
            subprocess.run([cxx(), *FLAGS, "-c", source, "-o", target], cwd=ROOT, check=True)
            return target

        objects = list(pool.map(compile_shared, shared))
        commands = [[cxx(), *FLAGS, "-shared", *sorted((scenes / name).rglob("*.cpp")), *objects,
                     "-lpng", "-lhwy", "-lm", "-o", work / f"modules/{name}.so"] for name in ("front", "selection", "road")]
        commands.append([cxx(), *FLAGS, "-rdynamic", "tests/native/scene_trace.cpp", "-ldl", "-lz", "-o", program])
        list(pool.map(lambda command: subprocess.run(command, cwd=ROOT, check=True), commands))

        def walk(group):
            return group, subprocess.run([program, work, group, work / f"{group}.txt"], capture_output=True, text=True)

        failed = False
        for group, run in pool.map(walk, groups):
            if run.returncode:
                failed = True
                print(f"FAIL {group}: exit {run.returncode}\n{run.stderr[-3000:]}")
            elif group.endswith("memory"):
                print(run.stdout, end="")
    if failed:
        raise SystemExit(1)
    print(f"PASS: {len(groups)} groups without memory errors or leaks")


if __name__ == "__main__":
    main()
