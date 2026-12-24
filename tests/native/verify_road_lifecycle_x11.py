#!/usr/bin/env python3
"""Verify ROAD pause 3-options (CONTINUE / LOSE / QUIT) and race_result trace on real X11 + ALSA."""
import argparse
from contextlib import contextmanager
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


def require(ok, msg):
    if not ok:
        raise AssertionError(msg)


def ensure_display():
    if not os.environ.get("DISPLAY") and Path("/tmp/.X11-unix/X0").exists():
        os.environ["DISPLAY"] = ":0"


def check_frame(path):
    with Image.open(path) as img:
        require(img.size == (320, 200), f"{path.name}: expected 320x200, got {img.size}")
        rgb = img.convert("RGB").tobytes()
    require(len(set(rgb)) >= 15, f"{path.name}: blank or unreadable capture")
    return {"file": path.name, "sha256": hashlib.sha256(rgb).hexdigest(), "unique_bytes": len(set(rgb))}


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

    def tap(self, key, hold=0.055, pause=0.075):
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


def enter_scotland(g, scenes):
    g.wait(r"^module_load=front scene=3$")
    g.wait(r"^native_track=19 ")
    time.sleep(0.16)
    g.tap("Return")
    g.wait(r"^native_start_selection=0$")
    g.tap("Return")
    for scene in scenes:
        g.wait(fr"^module_load=selection scene={scene}$")
        time.sleep(0.24)
        g.tap("Return")
        if scene == 8:
            g.tap("Return")
            g.tap("Return")
    g.wait(r"^road_ready\b")
    g.wait(r"^road_green$")


def run_suite(source_install, out_dir):
    ensure_display()
    out_dir.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="wrf-road-life-") as tmp:
        install = Path(tmp) / "game"
        work = Path(tmp) / "work"
        work.mkdir()
        shutil.copytree(source_install, install, symlinks=True)
        (install / "data/profile.ini").unlink(missing_ok=True)

        # Run 1: Drive past tick 70, pause, Esc again stays paused (distance frozen),
        # CONTINUE resumes driving, then pause -> Down -> LOSE -> Enter returns to START.
        log1 = Path(tmp) / "continue_lose.log"
        with launch(install, work, log1) as g:
            enter_scotland(g, (6, 7, 8))
            g.window.key("Up", True)
            g.wait(r"^road_state tick=140\b")
            g.window.key("Up", False)
            time.sleep(0.08)

            g.tap("Escape")
            g.wait(r"^road_pause active=1$")
            pause_shot = g.frame(out_dir / "x11-pause.png")

            # The race must not advance in the pause menu.
            mark = len(log1.read_text(errors="replace"))
            time.sleep(1.1)
            during_pause = log1.read_text(errors="replace")[mark:]
            require("road_state " not in during_pause, "simulation advanced while paused")

            # Escape goes back to the race, and pauses again.
            g.tap("Escape")
            g.wait(r"^road_pause active=0$")
            g.tap("Escape")
            g.wait(r"^road_pause active=1$")

            # Return confirms CONTINUE (row 0) and car accelerates again.
            g.tap("Return")
            g.wait(r"^road_pause active=0$")
            g.window.key("Up", True)
            g.wait(r"^road_state tick=210\b")
            g.window.key("Up", False)
            time.sleep(0.08)

            # Pause -> Down -> LOSE -> Return triggers YOU LOSE! and race_result.
            g.tap("Escape")
            g.wait(r"^road_pause active=1$")
            g.tap("Down")
            g.tap("Return")
            g.wait(r"^road_lose tick=\d+$")
            res_match = g.wait(
                r"^road_result finish_status=(\d+) player_rank=(-?\d+) total_ticks=(\d+) "
                r"best_lap=(\d+) finished_cars=(\d+) race_clock=(\d+)$"
            )
            require(res_match[1] == "2" and res_match[2] == "-1" and res_match[3] == "0",
                    f"unexpected LOSE result: {res_match[0]}")
            time.sleep(0.10)
            lose_shot = g.frame(out_dir / "x11-lose.png")
            g.tap("Return")
            g.wait(r"^road_hisort transition=1$")
            g.wait(r"^gov_enter course=1 player_rank=-1 credits=1 mode=rank$")
            time.sleep(0.08)
            g.tap("Return")
            g.wait(r"^gov_mode=continue$")
            time.sleep(0.08)
            g.tap("Escape")
            g.wait(r"^gov_mode=gameover$")
            time.sleep(0.08)
            g.tap("Return")
            g.wait(r"^gov_exit next_scene=4$")
            g.wait(r"^native_start_selection=0$")
            g.exit_menu()

        # Run 2: Pause -> Up wraps from CONTINUE to QUIT -> Return quits cleanly.
        log2 = Path(tmp) / "quit.log"
        with launch(install, work, log2) as g:
            enter_scotland(g, (6, 7))  # the name is known now
            g.window.key("Up", True)
            g.wait(r"^road_state tick=140\b")
            g.window.key("Up", False)
            g.tap("Escape")
            g.wait(r"^road_pause active=1$")
            g.tap("Up")
            g.tap("Return")
            g.wait(r"^road_quit transition=1$")
            g.wait(r"^native_start_selection=0$")
            g.exit_menu()

        log1_text = log1.read_text(errors="replace")
        log2_text = log2.read_text(errors="replace")
        for label, txt in (("continue_lose", log1_text), ("quit", log2_text)):
            m = re.search(r"^alsa_output=.+ underruns=(\d+) dropped=(\d+)$", txt, re.M)
            require(m and int(m[1]) == 0 and int(m[2]) == 0, f"{label}: ALSA issue: {m}")

    report = {
        "pass": True,
        "lose_result": {
            "finish_status": int(res_match[1]),
            "player_rank": int(res_match[2]),
            "total_ticks": int(res_match[3]),
            "best_lap": int(res_match[4]),
            "finished_cars": int(res_match[5]),
            "race_clock": int(res_match[6]),
        },
        "screenshots": {
            "x11-pause": pause_shot,
            "x11-lose": lose_shot,
        },
    }
    (out_dir / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(json.dumps(run_suite(args.install.resolve(), args.output.resolve()), indent=2))


if __name__ == "__main__":
    main()
