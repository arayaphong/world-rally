#!/usr/bin/env python3
"""Unified repeatable regression test runner for native World Rally Fever."""
import argparse
import csv
from collections import Counter, defaultdict
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from functools import partial
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import time

from check_native_boundary import check_renderers
from compiler import CXX_STANDARD, cxx
from exception_tables import functions_without_table, require_tables

ROOT = Path(__file__).resolve().parent.parent
TESTS = ROOT / "tests/native"


def run_cmd(cmd, env=None):
    subprocess.run(cmd, cwd=ROOT, env=env, check=True)


@dataclass(frozen=True)
class Suite:
    category: str
    name: str
    source: Path
    run: Callable[[], None]
    needs_install: bool = True


def case_index(suites):
    csv_path = TESTS / "cases.csv"
    with csv_path.open(newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))
    if not rows:
        raise AssertionError("cases.csv is empty")
    coverage = defaultdict(list)
    ids = set()
    missing = []
    for row in rows:
        if None in row or not all(row.get(k) for k in ("id", "title", "native_code", "native_test")):
            raise AssertionError(f"malformed row in cases.csv: {row}")
        if row["id"] in ids:
            raise AssertionError(f"duplicate case ID: {row['id']}")
        ids.add(row["id"])
        for field in ("native_code", "native_test"):
            for entry in row[field].split(";"):
                p = (ROOT / entry.strip()).resolve()
                if not p.is_relative_to(ROOT) or not p.is_file():
                    missing.append(f"{row['id']}:{entry.strip()}")
                if field == "native_test":
                    coverage[p].append(row["id"])
    if missing:
        raise AssertionError(f"invalid source or test paths in cases.csv: {missing}")
    sources = [s.source for s in suites if s.category != "check"]
    if len(set(sources)) != len(sources) or len({s.name for s in suites}) != len(suites):
        raise AssertionError("duplicate suite name or test source")
    mismatch = set(sources) ^ coverage.keys()
    if mismatch:
        raise AssertionError(f"suite registry and cases.csv disagree: {sorted(map(str, mismatch))}")
    return coverage, len(ids)


def check_cases_csv(suites):
    coverage, count = case_index(suites)
    print(f"  verified {count} case IDs and {len(coverage)} test sources in cases.csv")


def prepare_clean_install(src_install: Path, dst_install: Path):
    shutil.copytree(src_install, dst_install, symlinks=True)
    cfg_path = dst_install / "data/SETUP/SETUP.CFG"
    if not cfg_path.is_file():
        raise FileNotFoundError(f"missing SETUP.CFG in {dst_install}")
    cfg = bytearray(cfg_path.read_bytes())
    if len(cfg) != 68 or cfg[0] != 11:
        raise AssertionError(f"invalid SETUP.CFG header/size in {cfg_path}")
    cfg[0x11] = 0x1C  # Key Set 1 Jump = Return
    cfg[0x12] = 0x36  # Key Set 1 Fire = RShift
    cfg[0x19] = 0x1C  # Key Set 2 Jump = Return
    cfg[0x1A] = 0x36  # Key Set 2 Fire = RShift
    cfg[0x1D:0x21] = bytes(4)  # Default joystick bindings
    cfg[0x2C] = 0  # Rumble on
    cfg[0x39] = 0x00  # Stock cup unlock mask
    cfg_path.write_bytes(cfg)
    hiscore = dst_install / "data/HISCORE/HISCORE.DAT"
    if hiscore.exists():
        hiscore.unlink()
    (dst_install / "data/profile.ini").unlink(missing_ok=True)


def road_compile_env():
    src = ROOT / "src"
    scenes = src / "scenes"
    common = scenes / "common"
    road = scenes / "road"
    includes = [f"-I{src / 'abi'}", f"-I{src / 'compat'}", f"-I{common}", f"-I{road}"]
    # The assertions stop a test that leaves a span, an array or a picture.
    cxx_flags = [CXX_STANDARD, "-O2", "-D_GLIBCXX_ASSERTIONS", "-Wall", "-Wextra", "-Wpedantic", "-DHWY_SHARED_DEFINE", *includes]
    return common, road, cxx_flags


def link_test(exe: Path, command, objects, libraries):
    """Build a test program, in another object order when the linker loses an exception table."""
    for first in range(max(1, len(objects))):
        run_cmd([cxx(), *command, *objects[first:], *objects[:first], *libraries, "-o", str(exe)])
        if not functions_without_table(exe):
            return
    require_tables(exe)


def compile_once(obj_dir: Path, sources, *extra_flags) -> list[str]:
    _, _, cxx_flags = road_compile_env()
    marker = obj_dir / ".ready"
    if marker.exists():
        return sorted(str(p) for p in obj_dir.glob("*.o"))
    obj_dir.mkdir(parents=True, exist_ok=True)
    commands = [[cxx(), *cxx_flags, *extra_flags, "-c", str(source), "-o", str(obj_dir / f"{source.stem}.o")] for source in sources]
    with ThreadPoolExecutor(os.cpu_count()) as pool:
        list(pool.map(run_cmd, commands))
    marker.write_text("ok\n", encoding="utf-8")
    return sorted(str(p) for p in obj_dir.glob("*.o"))


def shared_sources():
    common, _, _ = road_compile_env()
    return *sorted(common.glob("*.cpp")), ROOT / "src/compat/setup_config.cpp"


def ensure_road_objs(tmp: Path) -> list[str]:
    _, road, _ = road_compile_env()
    return compile_once(tmp / "road_objs", (*shared_sources(), *sorted(road.rglob("*.cpp"))))


def build_road_harness(tmp: Path, name: str, test_cpp: Path, extra_srcs=(), extra_inc=(), extra_libs=()) -> Path:
    _, _, cxx_flags = road_compile_env()
    objs = ensure_road_objs(tmp)
    exe = tmp / name
    link_test(exe, [*cxx_flags, *extra_inc, str(test_cpp), *map(str, extra_srcs)], objs,
              ["-lpng", "-lhwy", "-ldl", "-lm", *extra_libs])
    return exe


def run_unit(tmp: Path, source: Path, *link_args, objects=(), libraries=()):
    # Only link the code under test. No game installation or scene harness is needed.
    _, _, cxx_flags = road_compile_env()
    exe = tmp / source.stem
    link_test(exe, [*cxx_flags, "-Isrc/host", str(source), *link_args], objects, libraries)
    run_cmd([str(exe)])


def run_shared_unit(tmp: Path, source: Path, *link_args):
    sanitize = "-fsanitize=address,undefined"
    run_unit(tmp, source, sanitize, *link_args, objects=compile_once(tmp / "shared_objs", shared_sources(), sanitize),
             libraries=["-lpng", "-lhwy"])


def simulation_objects(tmp, sanitize):
    names = ("road_ai", "road_ai_fire", "road_ai_steering", "road_camera", "road_collision", "road_controller",
             "road_crossing", "road_height", "road_impact", "road_moving", "road_moving_contact", "road_progress",
             "road_recovery", "road_sim", "road_sim_physics", "road_steering", "road_track", "road_rival_weapon",
             "road_weapons", "road_weapon_specs", "world_view")
    return compile_once(tmp / "simulation_objs", [ROOT / f"src/scenes/road/{name}.cpp" for name in names], sanitize)


def run_simulation_unit(tmp: Path, source: Path, *link_args):
    sanitize = "-fsanitize=address,undefined"
    run_unit(tmp, source, sanitize, *link_args, objects=simulation_objects(tmp, sanitize))


def run_renderer_unit(tmp: Path, source: Path, *link_args):
    """A renderer needs the shared files to load its pictures, and the simulation for the world that it shows."""
    sanitize = "-fsanitize=address,undefined"
    run_unit(tmp, source, sanitize, *link_args, libraries=["-lpng", "-lhwy"],
             objects=[*compile_once(tmp / "shared_objs", shared_sources(), sanitize), *simulation_objects(tmp, sanitize)])


def run_c_scene(install: Path, tmp: Path, source: Path, *, capture=True):
    exe = tmp / source.stem
    run_cmd([
        "cc", "-O2", "-Wall", "-Wextra", "-Wpedantic", f"-I{ROOT / 'src/abi'}",
        str(source), "-ldl", *(["-lz"] if capture else []), "-o", str(exe),
    ])
    saves = tmp / f"{source.stem}_saves"
    saves.mkdir()
    cmd = [str(exe), str(install), str(saves)]
    if capture:
        out = tmp / f"{source.stem}_out"
        out.mkdir()
        cmd.append(str(out))
    run_cmd(cmd)


def run_resource_cache(tmp: Path, source: Path):
    exe = tmp / "verify_resource_cache"
    run_cmd([
        cxx(), CXX_STANDARD, "-O2", "-D_GLIBCXX_ASSERTIONS", "-Wall", "-Wextra", "-Wpedantic", "-pthread",
        "-DHWY_SHARED_DEFINE", "-Isrc/host", "-Isrc/abi", "-Isrc/compat", "-Isrc/scenes/common",
        str(source), "src/host/module_services.cpp",
        "src/host/game_files.cpp", "src/host/native_mixer.cpp", "src/host/native_frontend.cpp", "src/host/audio_output.cpp",
        "src/scenes/common/simd_blit.cpp", "-lX11", "-lXext", "-lasound", "-lvorbisfile", "-lhwy", "-ldl",
        "-o", str(exe),
    ])
    run_cmd([str(exe), str(tmp / "cache")])


def run_road(install: Path, tmp: Path, source: Path, *, shot="", mixer=False):
    host = ROOT / "src/host"
    exe = build_road_harness(
        tmp, source.stem, source,
        extra_inc=[f"-I{host}"],
        extra_srcs=[host / "game_files.cpp", host / "native_mixer.cpp", host / "audio_output.cpp"] if mixer else [],
        extra_libs=["-lasound", "-lvorbisfile"] if mixer else [],
    )
    out = tmp / f"{source.stem}_out"
    out.mkdir()
    run_cmd([str(exe), str(install), str(out / shot)])


def collect_suites(tmp, install, env, with_hiscore):
    suites = []
    suites.append(Suite("check", "cases_csv_check", TESTS / "cases.csv",
                        partial(check_cases_csv, suites), needs_install=False))

    suites.append(Suite("check", "renderer_boundary", ROOT / "scripts/check_native_boundary.py",
                        partial(check_renderers, ROOT / "src/scenes/road"), needs_install=False))

    def unit(name, *link_args, runner=run_unit):
        path = TESTS / "unit" / f"{name}.cpp"
        suites.append(Suite("unit", name, path, partial(runner, tmp, path, *link_args),
                            needs_install=False))

    unit("resource_cache")
    unit("race_progress", "src/scenes/road/road_progress.cpp")
    unit("weapon_specs", "src/scenes/road/road_weapon_specs.cpp")
    unit("audio_queue", "src/host/audio_output.cpp", "src/host/native_mixer.cpp",
         "src/host/game_files.cpp", "-lvorbisfile")
    unit("controller_input", "src/host/controller_input.cpp")
    unit("touch_layout", "src/host/touch_layout.cpp", "src/host/controller_input.cpp")
    # A damaged PNG must fail without a leak or an access outside its buffers.
    unit("indexed_png", "-fsanitize=address,undefined", "src/scenes/common/indexed_png.cpp", "-lpng")
    unit("simd_blit", "src/scenes/common/simd_blit.cpp", "-lhwy")
    for name in ("image", "json_reader", "scene_host", "scene_module", "setup"):
        unit(name, runner=run_shared_unit)
    unit("road_input", "src/scenes/road/road_input.cpp", runner=run_shared_unit)
    unit("road_pause", "src/scenes/road/road_pause.cpp", runner=run_shared_unit)
    unit("road_picture", "src/scenes/road/road_sky.cpp", *(f"src/scenes/road/sprites/{name}.cpp" for name in ("road_canvas", "road_ground", "road_view")),
         runner=run_shared_unit)
    unit("world_view", runner=run_simulation_unit)
    unit("course_strip", "src/scenes/road/3d/course_strip.cpp", "src/scenes/road/3d/strip_camera.cpp",
         "src/scenes/road/3d/strip_parts.cpp", "src/scenes/road/3d/car_shape.cpp", runner=run_simulation_unit)
    unit("strip_renderer", "src/scenes/road/road_sky.cpp", *(f"src/scenes/road/3d/{name}.cpp" for name in (
             "car_shape", "course_strip", "detailed_car", "effects", "ground", "light", "model", "solid", "strip_camera", "strip_mesh", "strip_parts",
             "strip_renderer", "strip_style", "thing_sizes", "wireframe")),
         runner=run_renderer_unit)
    unit("car_shape", "src/scenes/road/3d/car_shape.cpp")
    unit("light", "src/scenes/road/3d/light.cpp", "src/scenes/road/3d/strip_mesh.cpp")
    unit("model", "src/scenes/road/3d/model.cpp", runner=run_shared_unit)
    unit("road_ai", runner=run_simulation_unit)
    unit("road_collision", runner=run_simulation_unit)
    unit("road_driving", runner=run_simulation_unit)
    unit("road_height", runner=run_simulation_unit)
    unit("road_weapons", runner=run_simulation_unit)
    unit("track_files", "src/scenes/road/track_files.cpp", runner=run_shared_unit)

    def integration(name, filename, runner=run_road, **kwargs):
        path = TESTS / filename
        suites.append(Suite("integration", name, path, partial(runner, install, tmp, path, **kwargs)))

    cache = TESTS / "verify_resource_cache.cpp"
    suites.append(Suite("integration", "resource_cache_headless", cache,
                        partial(run_resource_cache, tmp, cache), needs_install=False))
    integration("road_lifecycle_headless", "verify_road_lifecycle_headless.cpp")
    integration("post_race_headless", "verify_post_race_headless.c", run_c_scene)
    integration("credits_rolling_headless", "verify_credits_rolling_headless.c", run_c_scene)
    integration("road_hud_ai_rare_headless", "verify_road_hud_ai_rare.cpp")
    integration("front_full_headless", "verify_front_full_headless.c", run_c_scene, capture=False)
    integration("courses_cups_audio_headless", "verify_16courses_cups_audio.cpp")
    integration("road_steering_headless", "verify_steering_rocket_headless.cpp", shot="driver3_skid_turn.png")
    integration("road_terrain_headless", "verify_terrain_headless.cpp")
    integration("road_moving_headless", "verify_moving_collision_headless.cpp")
    integration("road_weapons_headless", "verify_weapons_bonus_headless.cpp")
    integration("road_weapon_table_owner_headless", "verify_weapon_table_owner.cpp")
    integration("road_symmetric_controller_headless", "verify_symmetric_controller.cpp")
    integration("road_camera_feedback_headless", "verify_camera_combat_feedback.cpp")
    integration("world_renderer_headless", "verify_world_renderer.cpp")
    integration("3d_flight_headless", "verify_3d_flight.cpp")
    integration("road_ai_pace_headless", "verify_ai_pace_headless.cpp", shot="tokyo_ai_pack.png")
    integration("contact_render_audio_headless", "verify_contact_render_audio.cpp", mixer=True)

    def e2e(name, path, *extra):
        cmd = [sys.executable, "-B", str(path), str(install), str(tmp / f"out_{name}"), *extra]
        suites.append(Suite("e2e", name, path, partial(run_cmd, cmd, env=env)))

    e2e("keybind_x11", TESTS / "verify_keybind.py")
    e2e("road_lifecycle_x11", TESTS / "verify_road_lifecycle_x11.py")
    e2e("post_race_x11", TESTS / "verify_post_race_x11.py")
    e2e("native_routes_x11", ROOT / "scripts/verify_native_routes.py",
        *(["--with-hiscore"] if with_hiscore else []))
    e2e("attract_cycle_headless", TESTS / "verify_attract_end2end.py")
    e2e("native_gameplay_x11", ROOT / "scripts/verify_native_gameplay.py")
    return suites


def select_suites(suites, args):
    return [s for s in suites
            if (not args.fast or s.category != "e2e")
            and (not args.skip_gameplay or s.name != "native_gameplay_x11")
            and (not args.category or s.category in args.category)
            and (not args.suite or s.name == args.suite)]


def counts(suites):
    return ", ".join(f"{name}={n}" for name, n in Counter(s.category for s in suites).items())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", nargs="?", type=Path, default=ROOT / "build/native-game",
                        help="native game install directory (default: build/native-game)")
    parser.add_argument("--list", action="store_true", help="list selected suites and case IDs without a build")
    parser.add_argument("--category", choices=("check", "unit", "integration", "e2e"), action="append",
                        help="select a test category (repeatable)")
    parser.add_argument("--suite", help="select one suite by name from --list")
    parser.add_argument("--fast", action="store_true", help="run checks, unit and integration suites only")
    parser.add_argument("--with-hiscore", action="store_true",
                        help="also run the high-scores route in verify_native_routes.py")
    parser.add_argument("--skip-gameplay", action="store_true",
                        help="skip the 5-course verify_native_gameplay.py suite")
    parser.add_argument("--heady", action="store_true",
                        help="run frontend/audio suites on real X11 + ALSA speakers instead of headless silent mode")
    args = parser.parse_args()

    env = os.environ.copy()
    if args.heady:
        env.pop("WRF_HEADLESS", None)
        env.pop("WRF_AUDIO_DEVICE", None)
        if not env.get("DISPLAY") and Path("/tmp/.X11-unix/X0").exists():
            env["DISPLAY"] = ":0"
    else:
        env["WRF_HEADLESS"] = "1"
        env["WRF_AUDIO_DEVICE"] = "null"

    with TemporaryDirectory(prefix="wrf-tests-") as tmp_str:
        tmp = Path(tmp_str)
        clean_install = tmp / "game"
        registry = collect_suites(tmp, clean_install, env, args.with_hiscore)
        suites = select_suites(registry, args)
        if not suites:
            parser.error("no suites match the selection (see --list)")
        print(f"Selected {len(suites)} suites ({counts(suites)})", flush=True)
        if args.list:
            coverage, _ = case_index(registry)
            print(f"{'CATEGORY':12} {'SUITE':40} {'CASE IDs':32} SOURCE")
            for s in suites:
                ids = ",".join(coverage.get(s.source, [])) or "-"
                print(f"{s.category:12} {s.name:40} {ids:32} {s.source.relative_to(ROOT)}")
            return

        if any(s.needs_install for s in suites):
            src = args.install.resolve()
            if not (src / "rally").is_file() or not (src / "modules/selection.so").is_file():
                parser.error(f"invalid native install: {src} (run ./run_native.py --build all --version)")
            prepare_clean_install(src, clean_install)

        results = []
        for suite in suites:
            label = f"[{suite.category}] {suite.name}"
            print(f"==> Running {label} ...", flush=True)
            t0 = time.monotonic()
            try:
                suite.run()
            except Exception as exc:
                results.append((suite, False, time.monotonic() - t0))
                print(f"[FAIL] {label}: {exc}", file=sys.stderr)
                break
            results.append((suite, True, time.monotonic() - t0))

    print("\n=== Summary ===")
    for suite, ok, dt in results:
        print(f"  {'PASS' if ok else 'FAIL'} {suite.category:12} {suite.name:40} {dt:6.2f}s")
    passed = sum(ok for _, ok, _ in results)
    print(f"{passed}/{len(suites)} passed, {len(suites) - len(results)} not run")
    sys.exit(0 if passed == len(suites) else 1)


if __name__ == "__main__":
    main()
