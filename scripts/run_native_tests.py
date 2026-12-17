#!/usr/bin/env python3
"""Unified repeatable regression test runner for native World Rally Fever."""
import argparse
import csv
import os
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import time

ROOT = Path(__file__).resolve().parent.parent
CODEX_PYTHON = Path("/home/arme/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3")


def run_cmd(cmd, env=None):
    subprocess.run(cmd, cwd=ROOT, env=env, check=True)


def check_cases_csv():
    csv_path = ROOT / "IMPLEMENTATION_LOG/evidence/native-parity-status/cases.csv"
    with csv_path.open(newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))
    if not rows:
        raise AssertionError("cases.csv is empty")
    missing = []
    for row in rows:
        if None in row or not row["id"]:
            raise AssertionError(f"malformed row in cases.csv: {row}")
        raw = (row.get("native_test") or "").strip()
        if not raw or raw == "-":
            continue
        for entry in raw.split(";"):
            p = ROOT / entry.strip()
            if not p.exists():
                missing.append(f"{row['id']}:{entry.strip()}")
    if missing:
        raise AssertionError(f"missing test_files referenced by cases.csv: {missing}")
    print(f"  verified {len(rows)} rows and test_files paths in cases.csv")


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
    cfg[0x39] = 0x00  # Stock cup unlock mask
    cfg_path.write_bytes(cfg)
    hiscore = dst_install / "data/HISCORE/HISCORE.DAT"
    if hiscore.exists():
        hiscore.unlink()


def compile_and_run_road_headless(install: Path, tmp: Path):
    src = ROOT / "src"
    scenes = src / "scenes"
    common = scenes / "common"
    road = scenes / "road"
    includes = [f"-I{src / 'abi'}", f"-I{src / 'compat'}", f"-I{common}", f"-I{road}"]
    c_flags = ["-std=c11", "-D_POSIX_C_SOURCE=200809L", "-O2", "-Wall", "-Wextra", "-Wpedantic", *includes]
    cxx_flags = ["-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic", "-DHWY_SHARED_DEFINE", *includes]

    objs = []
    for c_src in (common / "indexed_png.c", common / "front_font.c", road / "road_physics.c"):
        obj = tmp / f"hl_{c_src.stem}.o"
        run_cmd(["cc", *c_flags, "-c", str(c_src), "-o", str(obj)])
        objs.append(str(obj))

    road_cpps = sorted(str(p) for p in road.glob("road*.cpp"))
    exe = tmp / "verify_road_lifecycle_headless"
    test_cpp = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle/verify_road_lifecycle_headless.cpp"
    run_cmd([
        "c++", *cxx_flags,
        str(test_cpp), str(common / "simd_blit.cpp"), *road_cpps, *objs,
        "-lpng", "-lhwy", "-ldl", "-lm", "-o", str(exe),
    ])
    out = tmp / "out_road_headless"
    out.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(out)])


def compile_and_run_post_race_headless(install: Path, tmp: Path):
    exe = tmp / "verify_post_race_headless"
    test_c = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-post-race-gov/verify_post_race_headless.c"
    run_cmd([
        "cc", "-O2", "-Wall", "-Wextra", "-Wpedantic",
        f"-I{ROOT / 'src/abi'}", str(test_c), "-ldl", "-lz", "-o", str(exe),
    ])
    saves = tmp / "post_race_saves"
    out = tmp / "out_post_race_headless"
    saves.mkdir(parents=True, exist_ok=True)
    out.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(saves), str(out)])


def compile_and_run_credits_rolling_headless(install: Path, tmp: Path):
    exe = tmp / "verify_credits_rolling_headless"
    test_c = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-credits-rolling-attract/verify_credits_rolling_headless.c"
    run_cmd([
        "cc", "-O2", "-Wall", "-Wextra", "-Wpedantic",
        f"-I{ROOT / 'src/abi'}", str(test_c), "-ldl", "-lz", "-o", str(exe),
    ])
    saves = tmp / "credits_rolling_saves"
    out = tmp / "out_credits_rolling_headless"
    saves.mkdir(parents=True, exist_ok=True)
    out.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(saves), str(out)])


def compile_and_run_road_hud_ai_rare_headless(install: Path, tmp: Path):
    src = ROOT / "src"
    scenes = src / "scenes"
    common = scenes / "common"
    road = scenes / "road"
    includes = [f"-I{src / 'abi'}", f"-I{src / 'compat'}", f"-I{common}", f"-I{road}"]
    c_flags = ["-std=c11", "-D_POSIX_C_SOURCE=200809L", "-O2", "-Wall", "-Wextra", "-Wpedantic", *includes]
    cxx_flags = ["-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic", "-DHWY_SHARED_DEFINE", *includes]

    objs = []
    for c_src in (common / "indexed_png.c", common / "front_font.c", road / "road_physics.c"):
        obj = tmp / f"hr_{c_src.stem}.o"
        run_cmd(["cc", *c_flags, "-c", str(c_src), "-o", str(obj)])
        objs.append(str(obj))

    road_cpps = sorted(str(p) for p in road.glob("road*.cpp"))
    exe = tmp / "verify_road_hud_ai_rare"
    test_cpp = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-road-hud-ai-rare/verify_road_hud_ai_rare.cpp"
    run_cmd([
        "c++", *cxx_flags,
        str(test_cpp), str(common / "simd_blit.cpp"), *road_cpps, *objs,
        "-lpng", "-lhwy", "-lm", "-o", str(exe),
    ])
    out = tmp / "out_road_hud_ai_rare"
    out.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(out)])


def compile_and_run_front_full_headless(install: Path, tmp: Path):
    exe = tmp / "verify_front_full_headless"
    test_c = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-parity-expansion-1/verify_front_full_headless.c"
    run_cmd([
        "cc", "-O2", "-Wall", "-Wextra", "-Wpedantic",
        f"-I{ROOT / 'src/abi'}", str(test_c), "-ldl", "-o", str(exe),
    ])
    saves = tmp / "front_full_saves"
    saves.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(saves)])


def compile_and_run_16courses_cups_audio(install: Path, tmp: Path):
    src = ROOT / "src"
    scenes = src / "scenes"
    common = scenes / "common"
    road = scenes / "road"
    includes = [f"-I{src / 'abi'}", f"-I{src / 'compat'}", f"-I{common}", f"-I{road}"]
    c_flags = ["-std=c11", "-D_POSIX_C_SOURCE=200809L", "-O2", "-Wall", "-Wextra", "-Wpedantic", *includes]
    cxx_flags = ["-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic", "-DHWY_SHARED_DEFINE", *includes]

    objs = []
    for c_src in (common / "indexed_png.c", common / "front_font.c", road / "road_physics.c"):
        obj = tmp / f"pe1_{c_src.stem}.o"
        run_cmd(["cc", *c_flags, "-c", str(c_src), "-o", str(obj)])
        objs.append(str(obj))

    road_cpps = sorted(str(p) for p in road.glob("road*.cpp"))
    exe = tmp / "verify_16courses_cups_audio"
    test_cpp = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-parity-expansion-1/verify_16courses_cups_audio.cpp"
    run_cmd([
        "c++", *cxx_flags,
        str(test_cpp), str(common / "simd_blit.cpp"), *road_cpps, *objs,
        "-lpng", "-lhwy", "-ldl", "-lm", "-o", str(exe),
    ])
    saves = tmp / "pe1_saves"
    saves.mkdir(parents=True, exist_ok=True)
    run_cmd([str(exe), str(install), str(saves)])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", nargs="?", type=Path, default=ROOT / "build/native-game",
                        help="native game install directory (default: build/native-game)")
    parser.add_argument("--fast", action="store_true",
                        help="run only cases.csv integrity and headless suites (no X11)")
    parser.add_argument("--with-hiscore", action="store_true",
                        help="also run the high-scores route in verify_native_routes.py")
    parser.add_argument("--skip-gameplay", action="store_true",
                        help="skip the 5-course verify_native_gameplay.py suite")
    parser.add_argument("--heady", action="store_true",
                        help="run frontend/audio suites on real X11 + ALSA speakers instead of headless silent mode")
    args = parser.parse_args()

    src_install = args.install.resolve()
    if not (src_install / "rally").is_file() or not (src_install / "modules/selection.so").is_file():
        raise SystemExit(f"Invalid native install (missing rally or modules/selection.so): {src_install}")

    routes_py = str(CODEX_PYTHON) if CODEX_PYTHON.is_file() else sys.executable
    env = os.environ.copy()
    if args.heady:
        env.pop("WRF_HEADLESS", None)
        env.pop("WRF_AUDIO_DEVICE", None)
        if not env.get("DISPLAY") and Path("/tmp/.X11-unix/X0").exists():
            env["DISPLAY"] = ":0"
    elif not args.fast:
        env["WRF_HEADLESS"] = "1"
        env["WRF_AUDIO_DEVICE"] = "null"

    results = []
    with TemporaryDirectory(prefix="wrf-tests-") as tmp_str:
        tmp = Path(tmp_str)
        clean_install = tmp / "game"
        prepare_clean_install(src_install, clean_install)

        suites = [
            ("cases_csv_check", check_cases_csv),
            ("road_lifecycle_headless", lambda: compile_and_run_road_headless(clean_install, tmp)),
            ("post_race_headless", lambda: compile_and_run_post_race_headless(clean_install, tmp)),
            ("credits_rolling_headless", lambda: compile_and_run_credits_rolling_headless(clean_install, tmp)),
            ("road_hud_ai_rare_headless", lambda: compile_and_run_road_hud_ai_rare_headless(clean_install, tmp)),
            ("front_full_headless", lambda: compile_and_run_front_full_headless(clean_install, tmp)),
            ("courses_cups_audio_headless", lambda: compile_and_run_16courses_cups_audio(clean_install, tmp)),
        ]
        if not args.fast:
            suites.append((
                "keybind_x11",
                lambda: run_cmd([
                    sys.executable, "-B",
                    str(ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-native-setup-keybind/verify_keybind.py"),
                    str(clean_install), str(tmp / "out_keybind"),
                ], env=env),
            ))
            suites.append((
                "road_lifecycle_x11",
                lambda: run_cmd([
                    sys.executable, "-B",
                    str(ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-road-lifecycle/verify_road_lifecycle_x11.py"),
                    str(clean_install), str(tmp / "out_road_x11"),
                ], env=env),
            ))
            suites.append((
                "post_race_x11",
                lambda: run_cmd([
                    sys.executable, "-B",
                    str(ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-post-race-gov/verify_post_race_x11.py"),
                    str(clean_install), str(tmp / "out_post_race_x11"),
                ], env=env),
            ))
            routes_cmd = [
                routes_py, "-B", str(ROOT / "scripts/verify_native_routes.py"),
                str(clean_install), str(tmp / "out_routes"),
            ]
            if args.with_hiscore:
                routes_cmd.append("--with-hiscore")
            suites.append(("native_routes_x11", lambda cmd=routes_cmd: run_cmd(cmd, env=env)))
            suites.append((
                "attract_cycle_headless",
                lambda: run_cmd([
                    sys.executable, "-B",
                    str(ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-17-credits-rolling-attract/verify_attract_end2end.py"),
                    str(clean_install), str(tmp / "out_attract"),
                ], env=env),
            ))
            if not args.skip_gameplay:
                suites.append((
                    "native_gameplay_x11",
                    lambda: run_cmd([
                        sys.executable, "-B", str(ROOT / "scripts/verify_native_gameplay.py"),
                        str(clean_install), str(tmp / "out_gameplay"),
                    ], env=env),
                ))

        for name, fn in suites:
            print(f"==> Running {name} ...")
            t0 = time.monotonic()
            try:
                fn()
            except Exception as exc:
                dt = time.monotonic() - t0
                results.append((name, False, dt, str(exc)))
                print(f"[FAIL] {name} ({dt:.2f}s): {exc}", file=sys.stderr)
                break
            dt = time.monotonic() - t0
            results.append((name, True, dt, ""))
            print(f"[PASS] {name} ({dt:.2f}s)")

    print("\n=== Summary ===")
    failed = 0
    for name, ok, dt, err in results:
        tag = "PASS" if ok else "FAIL"
        print(f"  {tag:4s} {name:24s} {dt:6.2f}s" + (f" ({err})" if err else ""))
        if not ok:
            failed += 1
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
