#!/usr/bin/env python3
"""Race the ARM64 game against the PC game: verify_arm64.py GAME_ROOT OUTPUT_DIR

Builds both, drives Scotland for 60 seconds and the other courses for 15 seconds with
the same driver, drives all courses again with the stunts of race_trace.cpp, and compares every value and picture of every tick. The ARM64 programs run in
qemu-aarch64-static. GAME_ROOT holds assets/ and data/. Writes report.json and scotland.png.
"""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import subprocess
import sys
import time

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from compiler import CXX_STANDARD, cxx

SDK = Path(os.environ.get("ANDROID_SDK_DIR", ROOT / "build/android-sdk"))
CMAKE = SDK / "cmake/3.31.6/bin"
QEMU = "qemu-aarch64-static"
UNIT_TESTS = ("simd_blit", "race_progress", "road_input", "road_pause", "controller_input", "resource_cache", "touch_layout", "image",
              "scene_host", "scene_module", "setup", "json_reader", "track_files", "road_picture", "world_view",
              "road_ai", "road_collision", "road_driving", "road_height", "road_weapons", "sound_queue", "android_audio", "saves", "frame_stats")
SCOTLAND, COURSES, HZ = 1, range(1, 17), 70


def run(*command, **options):
    subprocess.run([str(part) for part in command], check=True, cwd=ROOT, **options)


def build_arm64(work):
    run(CMAKE / "cmake", "-S", "tests/android", "-B", work, "-G", "Ninja", f"-DCMAKE_MAKE_PROGRAM={CMAKE / 'ninja'}",
        f"-DCMAKE_TOOLCHAIN_FILE={SDK / 'ndk/30.0.16248370/build/cmake/android.toolchain.cmake'}",
        "-DANDROID_ABI=arm64-v8a", "-DANDROID_PLATFORM=android-29", "-DANDROID_STL=c++_static",
        "-DCMAKE_BUILD_TYPE=RelWithDebInfo", stdout=subprocess.DEVNULL)
    run(CMAKE / "ninja", "-C", work, "--quiet")
    return work / "race_trace"


def build_pc(work):
    # The compiler and flags of scripts/build_native_game.sh.
    work.mkdir(parents=True, exist_ok=True)
    scenes = ROOT / "src/scenes"
    flags = ["-O2", "-Wall", "-Wextra", "-DHWY_SHARED_DEFINE", "-Isrc/abi", "-Isrc/compat", "-Isrc/scenes/common", f"-I{scenes / 'road'}"]
    sources = [*sorted((scenes / "road").rglob("*.cpp")), *sorted((scenes / "common").glob("*.cpp")),
               ROOT / "src/compat/setup_config.cpp", ROOT / "tests/android/race_trace.cpp"]

    def compile_one(source):
        target = work / f"{source.stem}.o"
        run(cxx(), CXX_STANDARD, *flags, "-c", source, "-o", target)
        return target

    with ThreadPoolExecutor(os.cpu_count()) as pool:
        objects = list(pool.map(compile_one, sources))
    run(cxx(), *objects, "-lpng", "-lhwy", "-lm", "-o", work / "race_trace")
    return work / "race_trace"


def load(path):
    names = path.with_suffix(".names").read_text().split()
    return names, np.fromfile(path.with_suffix(".bin"), dtype="<u8").reshape(-1, len(names))


def compare(course, seconds, pc, arm, out, *mode):
    paths = []
    for name, command in (("pc", [pc]), ("arm64", [QEMU, arm])):
        paths.append(out / "-".join([name, str(course), *mode]))
        run(*command, args.game, course, seconds * HZ, paths[-1], *mode)
    (names, a), (arm_names, b) = map(load, paths)
    assert names == arm_names and a.shape == b.shape and len(a) == seconds * HZ
    result = {"ticks": len(a), "values_per_tick": len(names), "pictures": len(np.unique(a[:, names.index("picture")]))}
    player = names.index("car7.progress")
    distance = a[:, player].copy().view("<f8")
    result["driven"] = round(float(distance[-1] - distance[0]))
    result["events"] = int(a[:, names.index("events.count")].sum())
    result["laps_finished"] = int(a[-1, names.index("car7.timing.lap")])
    different = a != b
    if different.any():
        tick = int(np.argmax(different.any(axis=1)))
        result["first_difference"] = {"tick": tick, "values": {
            names[i]: [hex(int(a[tick, i])), hex(int(b[tick, i]))] for i in np.flatnonzero(different[tick])[:12]}}
    frames = [path.with_suffix(".frame").read_bytes() for path in paths]
    result["same"] = not different.any() and frames[0] == frames[1]
    if course == SCOTLAND and not mode:
        image = Image.frombytes("P", (320, 200), frames[1][:64000])
        image.putpalette(frames[1][64000:])
        image.save(out / "scotland.png")
    return result


parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("game", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
args.game, out = args.game.resolve(), args.output.resolve()
out.mkdir(parents=True, exist_ok=True)
start = time.monotonic()
arm, pc = build_arm64(ROOT / "build/android-tests"), build_pc(ROOT / "build/android-tests-pc")
report = {"unit_tests": {}, "courses": {}}
# ThreadSanitizer watches the queue between the game and the audio callback. It needs the PC build.
race_check = ROOT / "build/android-tests-pc/sound_queue"
run(cxx(), CXX_STANDARD, "-O1", "-g", "-fsanitize=thread", "-Wall", "-Wextra", "-Isrc/android", "-Itests/native/unit",
    "tests/android/sound_queue.cpp", "-o", race_check)
run("setarch", "-R", race_check)
report["unit_tests"]["sound_queue_threads"] = "pass"
for test in UNIT_TESTS:
    run(QEMU, arm.with_name(test))
    report["unit_tests"][test] = "pass"
with ThreadPoolExecutor(os.cpu_count()) as pool:
    jobs = {c: pool.submit(compare, c, 60 if c == SCOTLAND else 15, pc, arm, out) for c in COURSES}
    stunts = {c: pool.submit(compare, c, 15, pc, arm, out, "stunts") for c in COURSES}
report["courses"] = {course: job.result() for course, job in jobs.items()}
report["stunts"] = {course: job.result() for course, job in stunts.items()}
report["seconds"] = round(time.monotonic() - start, 1)
report["pass"] = all(course["same"] for course in [*report["courses"].values(), *report["stunts"].values()])
(out / "report.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
raise SystemExit(not report["pass"])
