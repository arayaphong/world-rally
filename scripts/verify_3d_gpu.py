#!/usr/bin/env python3
"""Measure the road that a graphics card draws against the DOS pictures, phase 2 of WIREFRAME_3D_PLAN.md.

Builds tests/web/world_flight.cpp for WebGL 2 and runs it in Chromium, and again for OpenGL ES 3 on this computer.
Both fly and drive around Scotland like verify_3d_flight.py, find the edges of the road in the pixels at 320x200, and
save larger pictures. The builds take a minute the first time. --only runs one of them:

    python3 -B scripts/verify_3d_gpu.py build/native-game build/3d-gpu
    python3 -B scripts/verify_3d_gpu.py build/native-game build/3d-gpu --only pc --course 7
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image

from run_native_tests import ROOT, build_road_harness

SOURCE = ROOT / "tests/web/world_flight.cpp"
PAGE = """<!DOCTYPE html>
<canvas id="world" width="320" height="200"></canvas>
<script>var Module = { arguments: ['/', '/out', '%d'], preRun: [() => Module.FS.mkdir('/out')], print: text => console.log(text) };</script>
<script src="flight.js"></script>
"""


def pc(game, out, course, work):
    program = build_road_harness(work, "world_flight", SOURCE, extra_srcs=[ROOT / "src/host/gl_world.cpp"],
                                 extra_inc=["-Isrc/host", "-Itests/native"], extra_libs=["-lEGL", "-lGLESv2"])
    return subprocess.run([program, game, out, str(course)], text=True, stdout=subprocess.PIPE)


def web(game, out, course, work):
    subprocess.run([ROOT / "scripts/setup_emsdk.sh"], check=True, stdout=subprocess.DEVNULL)
    site = work / "site"
    site.mkdir()
    files = work / "files"
    for file in (*(game / "assets/MAP").glob("*.json"), *(game / "assets/OBJS").glob("*_contacts.txt"), *(game / "data").rglob("*")):
        if file.is_file():
            target = files / file.relative_to(game)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(file, target)
    scenes = ROOT / "src/scenes"
    sources = [SOURCE, ROOT / "src/host/gl_world.cpp", *scenes.glob("road/**/*.cpp"), *scenes.glob("common/*.cpp"),
               *(ROOT / "src/compat").glob("*.cpp")]
    flags = ["-std=c++23", "-O2", "-msimd128", "-fwasm-exceptions", "-DHWY_SHARED_DEFINE", "--use-port=libpng",
             *(f"-I{ROOT / folder}" for folder in ("src/abi", "src/compat", "src/host", "src/scenes/common", "src/scenes/road", "tests/native")),
             "-isystem", str(ROOT / "build/highway")]
    env = shlex.quote(str(Path(os.environ.get("EMSDK_DIR", ROOT / "build/emsdk")) / "emsdk_env.sh"))

    def em(*command):
        subprocess.run(["bash", "-c", f"EMSDK_QUIET=1 source {env} && exec em++ \"$@\"", "em++", *map(str, command)], check=True)

    em(*flags, "-c", sources[0], "-o", work / "0.o") # also prepares the port
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        list(pool.map(lambda i: em(*flags, "-c", sources[i], "-o", work / f"{i}.o"), range(1, len(sources))))
    em(*flags, *(work / f"{i}.o" for i in range(len(sources))), "-sMIN_WEBGL_VERSION=2", "-sMAX_WEBGL_VERSION=2", "-sALLOW_MEMORY_GROWTH",
       "-sSTACK_SIZE=1048576", "-sENVIRONMENT=web", "-sFORCE_FILESYSTEM", "-sEXPORTED_RUNTIME_METHODS=FS",
       "--preload-file", f"{files}@/", "-o", site / "flight.js")
    (site / "flight.html").write_text(PAGE % course)
    return subprocess.run(["node", ROOT / "tests/web/run_world_flight.js", site, out], text=True, stdout=subprocess.PIPE)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("game", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--only", choices=("web", "pc"))
    parser.add_argument("--course", type=int, default=1, help="from 1 to 16")
    args = parser.parse_args()
    good = True
    for name, run in (("web", web), ("pc", pc)):
        if args.only not in (None, name):
            continue
        out = args.out.resolve() / name
        out.mkdir(parents=True, exist_ok=True)
        with TemporaryDirectory(prefix="3d-gpu-") as work:
            result = run(args.game.resolve(), out, args.course, Path(work))
        for path in out.glob("*.ppm"):
            Image.open(path).save(path.with_suffix(".png"))
            path.unlink()
        print(f"== {name}\n{result.stdout}", end="", flush=True)
        good &= result.returncode == 0
    if not good:
        sys.exit("FAIL: see above")
    print(f"PASS: pictures in {args.out.resolve()}")


if __name__ == "__main__":
    main()
