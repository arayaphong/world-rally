#!/usr/bin/env python3
"""Verify item 17 (Native): SETUP key rebinding, cold restart persistence, cancel paths, and ROAD driving."""
import argparse
from contextlib import contextmanager
import csv
import ctypes as C
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import time

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from runner_x11 import RunnerWindow  # noqa: E402

CFG_PATH = "data/SETUP/SETUP.CFG"
DEFAULT_CFG_SHA256 = "a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076"
SAVED_C_CFG_SHA256 = "bd70b63f6dfef273553904b5c294a6bb18e74524eb6098359f55b8fb845e8df0"

WRF_KEY_UP = 1
WRF_KEY_C = 38
WRF_KEY_COUNT = 55


def require(ok, message):
    if not ok:
        raise AssertionError(message)


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def ensure_display():
    if not os.environ.get("DISPLAY") and Path("/tmp/.X11-unix/X0").exists():
        os.environ["DISPLAY"] = ":0"


def check_frame(path):
    with Image.open(path) as img:
        require(img.size == (320, 200), f"{path.name}: expected 320x200, got {img.size}")
        rgb = img.convert("RGB").tobytes()
    require(len(set(rgb)) >= 10, f"{path.name}: blank or unreadable frame")
    return {"file": path.name, "sha256": hashlib.sha256(rgb).hexdigest(), "unique_bytes": len(set(rgb))}


def check_road_module(install):
    lib = C.CDLL(str(install / "modules/road.so"))
    u32 = C.c_uint32
    u8 = C.c_uint8
    lib.wrf_get_scene.restype = C.POINTER(u32)
    require(lib.wrf_get_scene()[0] == 3, "expected road.so ABI v3")
    lib.road_input.restype = u32
    lib.road_input.argtypes = [C.POINTER(u8), C.POINTER(u8)]

    c_bindings = (u8 * 6)(WRF_KEY_C, 2, 3, 4, 5, 8)
    keys_c = (u8 * WRF_KEY_COUNT)()
    keys_c[WRF_KEY_C] = 1
    keys_up = (u8 * WRF_KEY_COUNT)()
    keys_up[WRF_KEY_UP] = 1
    got_c = lib.road_input(c_bindings, keys_c)
    got_up = lib.road_input(c_bindings, keys_up)
    require(got_c == 0x20000003, f"road_input with C bound and C pressed returned {got_c:#x}")
    require(got_up == 0x00000003, f"road_input with C bound and Up pressed returned {got_up:#x}")
    return {"road_input_c_pressed": hex(got_c), "road_input_up_pressed": hex(got_up)}


class Game:
    def __init__(self, proc, trace, install):
        self.proc, self.trace, self.install = proc, trace, install
        self.offset = 0
        self.window = RunnerWindow(int(self.wait(r"^x11_window=([a-fA-F0-9]+)$")[1], 16))
        self.window.wait_mapped()
        require(Path("/proc", str(proc.pid), "exe").resolve() == install / "rally", "wrong executable")

    def wait(self, pattern, timeout=25):
        deadline = time.monotonic() + timeout
        compiled = re.compile(pattern, re.M)
        while True:
            data = self.trace.read_text(errors="replace")
            match = compiled.search(data, self.offset)
            if match:
                self.offset = match.end()
                return match
            if self.proc.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError(f"waiting for {pattern} in {self.trace}, exit={self.proc.poll()}\n{data[-1500:]}")
            time.sleep(0.02)

    def tap(self, key, hold=0.055, pause=0.065):
        self.window.key(key, True)
        time.sleep(hold)
        self.window.key(key, False)
        time.sleep(pause)

    def frame(self, path):
        self.window.save_frame(path)
        return check_frame(path)

    def exit_menu(self):
        self.tap("Up", pause=0.10)
        self.wait(r"^native_start_selection=3$")
        self.tap("Return", pause=0.10)
        rc = self.proc.wait(timeout=8)
        require(rc == 0, f"rally did not exit cleanly: {rc}")


@contextmanager
def launch(install, work, log_path):
    (install / "data/profile.ini").unlink(missing_ok=True)  # so that the game asks for the name
    with log_path.open("wb") as log:
        child = subprocess.Popen(
            [install / "rally"],
            cwd=work,
            env={**os.environ, "LC_ALL": "C", "WRF_TRACE": "1"},
            stdout=log,
            stderr=subprocess.STDOUT,
        )
        try:
            game = Game(child, log_path, install)
            with game.window:
                yield game
        finally:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)


def boot_to_start(g):
    g.wait(r"^module_load=front scene=3$")
    g.wait(r"^native_track=19 ")
    time.sleep(0.16)
    g.tap("Return")
    g.wait(r"^native_start_selection=0$")


def open_define_keyboard(g):
    g.tap("Down")
    g.wait(r"^native_start_selection=1$")
    g.tap("Return")
    g.wait(r"^module_load=front scene=0$")
    time.sleep(0.25)
    g.tap("Down")
    g.tap("Return")
    time.sleep(0.15)
    g.tap("Return")
    time.sleep(0.15)


def configure_accelerate_c(g, *, action, shot_path=None):
    open_define_keyboard(g)
    g.tap("Return")  # Start rebinding Accelerate (row 0)
    time.sleep(0.15)
    g.tap("c")
    time.sleep(0.15)
    shot = g.frame(shot_path) if shot_path else None
    if action == "save":
        for _ in range(6):
            g.tap("Down")
        g.tap("Return")  # Accept Define Keyboard -> Controls
        time.sleep(0.12)
        for _ in range(2):
            g.tap("Down")
        g.tap("Return")  # Accept Controls -> Root
        time.sleep(0.12)
        for _ in range(4):
            g.tap("Down")
        g.tap("Return")  # Save Root -> START
    elif action == "cancel-submenu":
        g.tap("Escape")  # Cancel Define Keyboard -> Controls
        time.sleep(0.12)
        for _ in range(2):
            g.tap("Down")
        g.tap("Return")  # Accept Controls -> Root
        time.sleep(0.12)
        for _ in range(4):
            g.tap("Down")
        g.tap("Return")  # Save Root -> START
    elif action == "cancel-root":
        for _ in range(6):
            g.tap("Down")
        g.tap("Return")  # Accept Define Keyboard -> Controls
        time.sleep(0.12)
        for _ in range(2):
            g.tap("Down")
        g.tap("Return")  # Accept Controls -> Root
        time.sleep(0.12)
        g.tap("Escape")  # Escape Root -> START without saving
    else:
        raise ValueError(f"unknown action: {action}")
    g.wait(r"^native_start_selection=0$")
    return shot


def enter_scotland(g, held=None):
    g.tap("Return")
    for scene in (6, 7, 8):
        g.wait(fr"^module_load=selection scene={scene}$")
        time.sleep(0.24)
        g.tap("Return")
    g.tap("Return")
    g.tap("Return")
    if held:
        key, code = held
        g.wait(r"^native_track=15 ")
        g.window.key(key, True)
        g.wait(rf"^native_key={code} pressed=1$")
        g.wait(r"^native_prerace_final=1$")
    bind_match = g.wait(r"^road_bindings cfg=([0-9a-f,]+) keys=([0-9,]+)$")
    g.wait(r"^road_ready\b")
    g.wait(r"^road_green$")
    return {"cfg": bind_match[1], "keys": bind_match[2]}


def verify_held_start(inst, work, out_dir, key, code):
    # Press only once during PRERACE, then remove focus without a physical key-up.
    with launch(inst, work, out_dir / f"held-{key}.log") as g:
        boot_to_start(g)
        bindings = enter_scotland(g, held=(key, code))
        first = g.wait(r"^road_first_response tick=(\d+) .*throttle=1 speed_fp=(\d+)", timeout=4)
        require(int(first[1]) == 1 and int(first[2]) > 0, f"held {key} failed at green: {first[0]}")
        g.wait(r"^road_state tick=70 .*throttle=1 ")
        shot = g.frame(out_dir / f"held-{key}.png")
        g.window.focus_out()
        g.wait(rf"^native_key={code} pressed=0$")
        g.wait(r"^road_state .*throttle=0 ")
        g.wait(r"^road_state tick=140 .*throttle=0 ")
        g.window.key(key, True)
        g.wait(rf"^native_key={code} pressed=1$")
        g.wait(r"^road_state .*throttle=1 ")
        g.window.key(key, False)
        g.wait(rf"^native_key={code} pressed=0$")
        g.wait(r"^road_state .*throttle=0 ")
        return {"key": key, "bindings": bindings, "first_tick": int(first[1]),
                "speed_fp": int(first[2]), "focus_release": True, "shot": shot}


def drive_and_verify(g, *, inactive_key, inactive_code, active_key, active_code,
                     idle_shot=None, driving_shot=None):
    # Test the non-bound key alone after green light: host sees key press/release, car stays still.
    mark_before_inactive = len(g.trace.read_text(errors="replace"))
    g.window.key(inactive_key, True)
    time.sleep(0.55)
    idle_info = g.frame(idle_shot) if idle_shot else None
    g.window.key(inactive_key, False)
    time.sleep(0.20)
    inactive_log = g.trace.read_text(errors="replace")[mark_before_inactive:]
    require(re.search(rf"^native_key={inactive_code} pressed=1$", inactive_log, re.M),
            f"missing press event for inactive key {inactive_key} ({inactive_code})")
    require(re.search(rf"^native_key={inactive_code} pressed=0$", inactive_log, re.M),
            f"missing release event for inactive key {inactive_key} ({inactive_code})")
    require("road_first_response" not in inactive_log,
            f"unexpected road response to inactive key {inactive_key}:\n{inactive_log}")
    for m in re.finditer(r"^road_state .*speed=(\d+) .*throttle=(\d+)", inactive_log, re.M):
        require(m[1] == "0" and m[2] == "0", f"car moved on inactive key {inactive_key}: {m[0]}")

    # Test the bound accelerate key alone: must trigger road_first_response and cross start line (lap=1).
    mark_before_active = len(g.trace.read_text(errors="replace"))
    g.window.key(active_key, True)
    try:
        resp = g.wait(
            r"^road_first_response tick=(\d+) frame=(\d+) input=(0x[0-9a-fA-F]+) "
            r"throttle=(\d+) speed_fp=(\d+) speed=(\d+) distance=([0-9.-]+)$",
            timeout=10,
        )
        g.wait(r"^road_state .*lap=1\b", timeout=15)
        time.sleep(0.35)
        driving_info = g.frame(driving_shot) if driving_shot else None
    finally:
        g.window.key(active_key, False)
    time.sleep(0.20)
    active_log = g.trace.read_text(errors="replace")[mark_before_active:]
    require(re.search(rf"^native_key={active_code} pressed=1$", active_log, re.M),
            f"missing press event for active key {active_key} ({active_code})")
    require(resp[4] == "1" and int(resp[5]) > 0, f"unexpected first response: {resp[0]}")

    g.tap("Escape")
    g.wait(r"^road_pause active=1$")
    g.tap("Up")
    g.tap("Return")
    g.wait(r"^road_quit transition=1$")
    g.wait(r"^native_start_selection=0$")
    g.exit_menu()

    return {
        "inactive_key": inactive_key,
        "inactive_moved": False,
        "active_key": active_key,
        "first_response": {
            "tick": int(resp[1]),
            "frame": int(resp[2]),
            "input": resp[3],
            "throttle": int(resp[4]),
            "speed_fp": int(resp[5]),
            "speed": int(resp[6]),
            "distance": float(resp[7]),
        },
        "idle_shot": idle_info,
        "driving_shot": driving_info,
    }


def stage_install(source_install, tmp_dir, name):
    dest = Path(tmp_dir) / name
    shutil.copytree(source_install, dest, symlinks=True)
    work = Path(tmp_dir) / f"{name}-cwd"
    work.mkdir()
    return dest, work


def run_suite(source_install, out_dir):
    ensure_display()
    out_dir.mkdir(parents=True, exist_ok=True)
    shots = {}
    results = []
    held_starts = []

    with TemporaryDirectory(prefix="wrf-keybind-") as tmp:
        # 1. default (Up=0x48): C must do nothing, Up must accelerate
        inst, work = stage_install(source_install, tmp, "default")
        cfg = inst / CFG_PATH
        require(sha256(cfg) == DEFAULT_CFG_SHA256, "source install SETUP.CFG is not default")
        with launch(inst, work, Path(tmp) / "default.log") as g:
            pid = g.proc.pid
            boot_to_start(g)
            bindings = enter_scotland(g)
            require(bindings["cfg"] == "48,50,4b,4d,1c,36", f"unexpected default bindings: {bindings}")
            drive = drive_and_verify(
                g, inactive_key="c", inactive_code=WRF_KEY_C,
                active_key="Up", active_code=WRF_KEY_UP,
            )
        results.append({
            "case": "default",
            "visit1_pid": pid,
            "visit2_pid": None,
            "cfg_sha256": sha256(cfg),
            "cfg_0x0d": f"{cfg.read_bytes()[0x0d]:02x}",
            "cfg_0x15": f"{cfg.read_bytes()[0x15]:02x}",
            "road_bindings": bindings,
            **drive,
        })

        held_starts.append(verify_held_start(inst, work, out_dir, "Up", WRF_KEY_UP))

        # 2. save-c: bind Accelerate=C -> Save -> cold restart -> verify UI + Up idle + C drives
        inst, work = stage_install(source_install, tmp, "save-c")
        cfg = inst / CFG_PATH
        with launch(inst, work, Path(tmp) / "save-c-1.log") as g:
            pid1 = g.proc.pid
            boot_to_start(g)
            shots["setup-accelerate-c"] = configure_accelerate_c(
                g, action="save", shot_path=out_dir / "setup-accelerate-c.png"
            )
            g.exit_menu()
        cfg_bytes = cfg.read_bytes()
        require(len(cfg_bytes) == 68, "saved SETUP.CFG size != 68")
        require(cfg_bytes[0x0d] == 0x2e and cfg_bytes[0x15] == 0x2e,
                f"expected 0x0d=0x2e,0x15=0x2e got {cfg_bytes[0x0d]:02x},{cfg_bytes[0x15]:02x}")
        require(sha256(cfg) == SAVED_C_CFG_SHA256,
                f"saved SETUP.CFG SHA-256 mismatch: {sha256(cfg)}")

        with launch(inst, work, Path(tmp) / "save-c-2.log") as g:
            pid2 = g.proc.pid
            require(pid2 != pid1, "cold restart reused PID")
            boot_to_start(g)
            open_define_keyboard(g)
            shots["setup-reopened-c"] = g.frame(out_dir / "setup-reopened-c.png")
            g.tap("Escape")
            time.sleep(0.10)
            g.tap("Escape")
            time.sleep(0.10)
            g.tap("Escape")
            g.wait(r"^native_start_selection=0$")
            bindings = enter_scotland(g)
            require(bindings["cfg"] == "2e,50,4b,4d,1c,36", f"unexpected saved bindings: {bindings}")
            drive = drive_and_verify(
                g, inactive_key="Up", inactive_code=WRF_KEY_UP,
                active_key="c", active_code=WRF_KEY_C,
                idle_shot=out_dir / "saved-c-up-idle.png",
                driving_shot=out_dir / "saved-c-driving.png",
            )
        if drive["idle_shot"]:
            shots["saved-c-up-idle"] = drive["idle_shot"]
        if drive["driving_shot"]:
            shots["saved-c-driving"] = drive["driving_shot"]
        results.append({
            "case": "save-c",
            "visit1_pid": pid1,
            "visit2_pid": pid2,
            "cfg_sha256": sha256(cfg),
            "cfg_0x0d": f"{cfg.read_bytes()[0x0d]:02x}",
            "cfg_0x15": f"{cfg.read_bytes()[0x15]:02x}",
            "road_bindings": bindings,
            **drive,
        })

        held_starts.append(verify_held_start(inst, work, out_dir, "c", WRF_KEY_C))

        # 3 & 4. cancel-submenu and cancel-root: bind C then cancel -> cold restart -> Up still drives
        for case in ("cancel-submenu", "cancel-root"):
            inst, work = stage_install(source_install, tmp, case)
            cfg = inst / CFG_PATH
            with launch(inst, work, Path(tmp) / f"{case}-1.log") as g:
                pid1 = g.proc.pid
                boot_to_start(g)
                configure_accelerate_c(g, action=case)
                g.exit_menu()
            require(sha256(cfg) == DEFAULT_CFG_SHA256, f"{case}: SETUP.CFG changed unexpectedly")
            with launch(inst, work, Path(tmp) / f"{case}-2.log") as g:
                pid2 = g.proc.pid
                require(pid2 != pid1, "cold restart reused PID")
                boot_to_start(g)
                bindings = enter_scotland(g)
                require(bindings["cfg"] == "48,50,4b,4d,1c,36", f"{case}: unexpected bindings {bindings}")
                drive = drive_and_verify(
                    g, inactive_key="c", inactive_code=WRF_KEY_C,
                    active_key="Up", active_code=WRF_KEY_UP,
                )
            results.append({
                "case": case,
                "visit1_pid": pid1,
                "visit2_pid": pid2,
                "cfg_sha256": sha256(cfg),
                "cfg_0x0d": f"{cfg.read_bytes()[0x0d]:02x}",
                "cfg_0x15": f"{cfg.read_bytes()[0x15]:02x}",
                "road_bindings": bindings,
                **drive,
            })

    with (out_dir / "summary.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=[
            "case", "visit1_pid", "visit2_pid", "cfg_sha256", "cfg_0x0d", "cfg_0x15",
            "road_cfg", "inactive_key", "inactive_moved", "active_key",
            "first_tick", "first_frame", "first_input", "first_speed_fp", "first_speed", "first_distance", "status",
        ])
        writer.writeheader()
        for r in results:
            fr = r["first_response"]
            writer.writerow({
                "case": r["case"],
                "visit1_pid": r["visit1_pid"],
                "visit2_pid": r["visit2_pid"] or "-",
                "cfg_sha256": r["cfg_sha256"],
                "cfg_0x0d": r["cfg_0x0d"],
                "cfg_0x15": r["cfg_0x15"],
                "road_cfg": r["road_bindings"]["cfg"],
                "inactive_key": r["inactive_key"],
                "inactive_moved": r["inactive_moved"],
                "active_key": r["active_key"],
                "first_tick": fr["tick"],
                "first_frame": fr["frame"],
                "first_input": fr["input"],
                "first_speed_fp": fr["speed_fp"],
                "first_speed": fr["speed"],
                "first_distance": fr["distance"],
                "status": "PASS",
            })

    report = {
        "pass": True,
        "module_check": check_road_module(source_install),
        "cases": results,
        "held_starts": held_starts,
        "screenshots": shots,
    }
    (out_dir / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path, help="built native-game directory")
    parser.add_argument("output", type=Path, help="evidence output directory")
    args = parser.parse_args()
    report = run_suite(args.install.resolve(), args.output.resolve())
    print(json.dumps({"pass": report["pass"], "cases": [c["case"] for c in report["cases"]]}))


if __name__ == "__main__":
    main()
