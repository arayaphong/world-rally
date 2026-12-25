#!/usr/bin/env python3
"""Drive real X11 sessions across multiple newly unlocked courses and verify live terrain/jump and moving-collision gameplay."""
import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
import time

from PIL import Image
from runner_x11 import RunnerWindow


def require(ok, message):
    if not ok:
        raise ValueError(message)


def check_frame(path):
    with Image.open(path) as img:
        require(img.size == (320, 200), f"{path.name}: unexpected size {img.size}")
        rgb = img.convert("RGB").tobytes()
    require(len(set(rgb)) >= 20, f"{path.name}: blank or low-contrast capture")
    return {"file": path.name, "unique_bytes": len(set(rgb))}


class Game:
    def __init__(self, proc, trace, install):
        self.proc, self.trace, self.install = proc, trace, install
        self.offset = 0
        self.window = RunnerWindow(int(self.wait(r"^x11_window=([a-fA-F0-9]+)$")[1], 16))
        self.window.wait_mapped()
        require(Path("/proc", str(proc.pid), "exe").resolve() == install / "rally", "wrong process launched")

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
                raise RuntimeError(f"waiting for {pattern} in {self.trace}, exit={self.proc.poll()}\n{data[-1200:]}")
            time.sleep(.02)

    def wait_while_holding(self, key, pattern, timeout=35, refresh=.25):
        deadline = time.monotonic() + timeout
        compiled = re.compile(pattern, re.M)
        next_press = 0.0
        while True:
            now = time.monotonic()
            if now >= next_press:
                self.window.key(key, True)
                next_press = now + refresh
            data = self.trace.read_text(errors="replace")
            match = compiled.search(data, self.offset)
            if match:
                self.offset = match.end()
                return match
            if self.proc.poll() is not None or now > deadline:
                raise RuntimeError(f"waiting for {pattern} in {self.trace}, exit={self.proc.poll()}\n{data[-1200:]}")
            time.sleep(.02)

    def tap(self, key, pause=.10):
        self.window.key(key, True)
        time.sleep(.055)
        self.window.key(key, False)
        time.sleep(pause)

    def frame(self, path):
        self.window.save_frame(path)
        return check_frame(path)

    def exit_menu(self):
        self.tap("Up", pause=.12)
        self.wait(r"^native_start_selection=3$")
        self.tap("Return", pause=.12)
        require(self.proc.wait(timeout=5) == 0, "menu quit did not exit successfully")


@contextmanager
def launch(root, work, out, label):
    # Every stage is open, but the game still asks for the name.
    profile = root / "data/profile.ini"
    profile.parent.mkdir(parents=True, exist_ok=True)
    profile.write_text("[player]\n" + "".join(f"{cup}=3 3 3 3\n" for cup in ("rookie", "amateur", "pro-am", "pro")))
    trace = out / f"{label}.log"
    with trace.open("wb") as log:
        child = subprocess.Popen(
            [root / "rally"], cwd=work,
            env={**os.environ, "LC_ALL": "C", "WRF_TRACE": "1"},
            stdout=log, stderr=subprocess.STDOUT,
        )
        try:
            game = Game(child, trace, root)
            with game.window:
                yield game
        finally:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)


def run_course(root, work, out, *, slug, cup_keys, expected_course, expected_name,
               expected_laps, expected_track, mode="jump"):
    shots = {}
    with launch(root, work, out, slug) as g:
        # Boot -> Front menu -> Selection Cup
        g.wait(r"^module_load=front scene=3$")
        g.wait(r"^native_track=19 ")
        time.sleep(.16)
        g.tap("Return")
        g.wait(r"^native_start_selection=0$")
        g.tap("Return")
        g.wait(r"^module_load=selection scene=6$")
        time.sleep(.22)

        for key in cup_keys:
            g.tap(key, pause=.16)
        time.sleep(.18)
        shots["cup"] = g.frame(out / f"{slug}_cup.png")

        # Cup -> Driver -> Name (3 chars) -> Prerace
        g.tap("Return")
        g.wait(r"^module_load=selection scene=7$")
        time.sleep(.20)
        g.tap("Return")
        g.wait(r"^module_load=selection scene=8$")
        time.sleep(.20)
        g.tap("Return")
        g.tap("Return")
        g.tap("Return")

        handoff = g.wait(r"^native_handoff=enter scene=9 (.+)$")[1]
        fields = dict(item.split("=") for item in handoff.split())
        require(fields.get("course") == str(expected_course),
                f"{slug}: expected course={expected_course}, got {fields}")
        require(fields.get("lap_limit") == str(expected_laps),
                f"{slug}: expected lap_limit={expected_laps}, got {fields}")
        g.wait(r"^native_track=15 ")
        g.wait(r"^native_prerace_final=1$")
        shots["prerace"] = g.frame(out / f"{slug}_prerace.png")

        # Road Ready -> Green -> Accelerate -> Exercise target mechanic -> Quit
        g.wait(rf"^native_track={expected_track}\b")
        g.wait(rf"^road_ready course={re.escape(expected_name)} lap_limit={expected_laps}\b")
        g.wait(r"^road_green$")

        if mode == "moving":
            g.wait_while_holding("Up", r"^road_moving_contact\b", timeout=35)
            time.sleep(.08)
            shots["moving_contact"] = g.frame(out / f"{slug}_moving_contact.png")
        elif mode == "bonus":
            g.wait_while_holding("Up", r"^road_weapon_pickup\b", timeout=20)
            shots["bonus_pickup"] = g.frame(out / f"{slug}_pickup.png")
            g.tap("Shift_R", pause=.05)
            g.wait(r"^road_weapon_use\b", timeout=10)
            time.sleep(.15)
            shots["bonus_use"] = g.frame(out / f"{slug}_use.png")
        else:
            g.window.key("Up", True)
            time.sleep(2.2)
            g.tap("Return", pause=.05)
            g.wait(r"^road_jump_takeoff\b")
            time.sleep(.34)
            shots["jump"] = g.frame(out / f"{slug}_jump.png")
            g.wait(r"^road_jump_land\b")
            g.window.key("Up", False)
            g.window.key("Down", True)
            g.wait(r"^native_effect=41\b", timeout=5)
            time.sleep(.10)
            g.window.key("Down", False)
        g.window.key("Up", False)
        time.sleep(.20)

        g.tap("Escape")
        g.wait(r"^road_pause active=1$")
        g.tap("Up")
        g.tap("Return")
        g.wait(r"^road_quit transition=1$")
        g.wait(r"^native_start_selection=0$")
        g.exit_menu()

    log = (out / f"{slug}.log").read_text()
    speeds = [int(m[1]) for m in re.finditer(r"^road_state .*speed=(\d+)", log, re.M)]
    require(speeds and max(speeds) > 30, f"{slug}: car did not accelerate sufficiently ({speeds})")
    alsa = re.search(
        r"^alsa_output=.+ submitted=(\d+) accepted=(\d+) sample_hash=(\w+) underruns=(\d+) dropped=(\d+)$",
        log, re.M,
    )
    require(alsa and int(alsa[1]) > 0 and alsa[1] == alsa[2] and int(alsa[4]) == 0 and int(alsa[5]) == 0,
            f"{slug}: ALSA audio issue in log")
    lat = re.search(
        r"^alsa_latency=buffer_frames=(\d+) period_frames=(\d+) start_threshold=(\d+) avg_delay_ms=([\d.]+)$",
        log, re.M,
    )
    require(lat is not None, f"{slug}: ALSA latency trace missing")
    effects = [int(m[1]) for m in re.finditer(r"^native_effect=(\d+)\b", log, re.M)]
    jumps_taken = len(re.findall(r"^road_jump_takeoff\b", log, re.M))
    jumps_landed = len(re.findall(r"^road_jump_land\b", log, re.M))
    moving_contacts = len(re.findall(r"^road_moving_contact\b", log, re.M))
    weapon_pickups = len(re.findall(r"^road_weapon_pickup\b", log, re.M))
    weapon_uses = len(re.findall(r"^road_weapon_use\b", log, re.M))
    if mode == "moving":
        require(moving_contacts >= 1, f"{slug}: no moving-object contact recorded")
        require(any(44 <= e <= 54 for e in effects), f"{slug}: missing moving obstacle SFX in {effects}")
    elif mode == "bonus":
        require(weapon_pickups >= 1 and weapon_uses >= 1,
                f"{slug}: expected bonus pickup and weapon use ({weapon_pickups}/{weapon_uses})")
        require(55 in effects and 51 in effects,
                f"{slug}: expected collect_weapon(55) and use_weapon(51) in {effects}")
    else:
        require(jumps_taken >= 1 and jumps_landed >= 1,
                f"{slug}: expected jump takeoff and land ({jumps_taken}/{jumps_landed})")
        require({38, 39, 41}.issubset(effects),
                f"{slug}: expected jump_up(38), landing(39), skid_brake(41) in {effects}")
    return {
        "course": expected_course,
        "name": expected_name,
        "lap_limit": expected_laps,
        "music_track": expected_track,
        "max_speed_kmh": max(speeds),
        "jumps_taken": jumps_taken,
        "jumps_landed": jumps_landed,
        "moving_contacts": moving_contacts,
        "weapon_pickups": weapon_pickups,
        "weapon_uses": weapon_uses,
        "road_effects": sorted(set(effects)),
        "alsa_samples_accepted": int(alsa[2]),
        "alsa_latency": {
            "buffer_frames": int(lat[1]),
            "period_frames": int(lat[2]),
            "start_threshold": int(lat[3]),
            "avg_delay_ms": float(lat[4]),
        },
        "screenshots": shots,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()

    out = args.output.resolve()
    out.mkdir(parents=True)
    report = {"pass": False, "routes": {}}
    routes = (
        ("kyoto",          ("Right", "Right", "Down"), 10, "Kyoto",     5, 8,  "jump"),
        ("new_york",       ("Down", "Down", "Down"),   4,  "New York",  5, 4,  "jump"),
        ("himalayas",      ("Left", "Up"),             16, "Himalayas", 5, 10, "jump"),
        ("hawaii",         ("Right", "Up"),            8,  "Hawaii",    5, 6,  "moving"),
        ("scotland_bonus", (),                         1,  "Scotland",  4, 5,  "bonus"),
    )
    try:
        with TemporaryDirectory(prefix="native-gameplay-") as tmp:
            work = Path(tmp) / "work"
            work.mkdir()
            install = Path(tmp) / "game"
            shutil.copytree(args.install.resolve(), install, symlinks=True)
            cfg_path = install / "data/SETUP/SETUP.CFG"
            if cfg_path.exists():
                cfg = bytearray(cfg_path.read_bytes())
                if len(cfg) == 68:
                    cfg[0x39] |= 0x07
                    cfg_path.write_bytes(cfg)
            for slug, keys, cid, name, laps, track, mode in routes:
                report["routes"][slug] = run_course(
                    install, work, out,
                    slug=slug, cup_keys=keys, expected_course=cid,
                    expected_name=name, expected_laps=laps, expected_track=track,
                    mode=mode,
                )
            report["pass"] = True
    finally:
        (out / "report.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
