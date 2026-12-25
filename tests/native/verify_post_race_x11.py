#!/usr/bin/env python3
"""Verify end-to-end ROAD -> HISORT -> GOV -> CONTINUE -> PRERACE -> ROAD -> GAME OVER -> START on X11 + ALSA."""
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
    require(len(set(rgb)) >= 6, f"{path.name}: blank or unreadable capture (bytes={len(set(rgb))})")
    return {"file": path.name, "sha256": hashlib.sha256(rgb).hexdigest(), "unique_bytes": len(set(rgb))}


class Game:
    def __init__(self, proc, trace, install):
        self.proc, self.trace, self.install = proc, trace, install
        self.offset = 0
        self.window = RunnerWindow(int(self.wait(r"^x11_window=([a-fA-F0-9]+)$")[1], 16))
        self.window.wait_mapped()
        require(Path("/proc", str(proc.pid), "exe").resolve() == install / "rally", "wrong executable")

    def wait(self, pattern, timeout=30):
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

    def tap(self, key, hold=0.055, pause=0.085):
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


def lose_current_race(g):
    g.wait(r"^road_ready\b")
    g.wait(r"^road_green$")
    g.window.key("Up", True)
    g.wait(r"^road_state tick=140\b")
    g.window.key("Up", False)
    time.sleep(0.08)

    g.tap("Escape")
    g.wait(r"^road_pause active=1$")
    g.tap("Down")
    g.tap("Return")
    g.wait(r"^road_lose tick=\d+$")
    g.wait(r"^road_result finish_status=2 player_rank=-1\b")
    time.sleep(0.08)
    g.tap("Return")
    g.wait(r"^road_hisort transition=1$")


def run_suite(source_install, out_dir):
    ensure_display()
    out_dir.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="wrf-post-race-") as tmp:
        install = Path(tmp) / "game"
        work = Path(tmp) / "work"
        work.mkdir()
        shutil.copytree(source_install, install, symlinks=True)

        log_path = Path(tmp) / "post_race.log"
        with launch(install, work, log_path) as g:
            # BIGI -> START -> CUP -> DRIVER -> NAME -> PRERACE -> ROAD
            g.wait(r"^module_load=front scene=3$")
            g.wait(r"^native_track=19 ")
            time.sleep(0.16)
            g.tap("Return")
            g.wait(r"^native_start_selection=0$")
            g.tap("Return")
            for scene in (6, 7, 8):
                g.wait(fr"^module_load=selection scene={scene}$")
                time.sleep(0.24)
                g.tap("Return")
            g.tap("Return")
            g.tap("Return")

            # Attempt 1: Rookie Scotland -> Pause -> LOSE -> HISORT -> GOV RANK
            lose_current_race(g)
            g.wait(r"^module_load=selection scene=11$")
            g.wait(r"^hisort_done course=1\b")
            g.wait(r"^module_load=selection scene=12$")
            g.wait(r"^gov_enter course=1 player_rank=-1 stars=0 next=2$")
            time.sleep(0.12)
            shot_rank = g.frame(out_dir / "x11-gov-rank.png")

            # GOV RANK -> SELECT CUP; the locked next stage refuses, then the same stage starts again
            g.tap("Return")
            g.wait(r"^gov_exit next_scene=6$")
            time.sleep(0.24)
            g.tap("Down")
            time.sleep(0.12)
            shot_locked = g.frame(out_dir / "x11-cup-locked.png")
            g.tap("Return")
            g.wait(r"^cup_locked course=2$")
            g.tap("Up")
            g.tap("Return")
            g.wait(r"^module_load=selection scene=7$")
            time.sleep(0.24)
            g.tap("Return")

            # Attempt 2: Scotland again -> Pause -> LOSE -> HISORT -> GOV RANK -> SELECT CUP -> START
            lose_current_race(g)
            g.wait(r"^module_load=selection scene=11$")
            g.wait(r"^hisort_done course=1\b")
            g.wait(r"^module_load=selection scene=12$")
            g.wait(r"^gov_enter course=1 player_rank=-1 stars=0 next=2$")
            time.sleep(0.08)
            g.tap("Return")
            g.wait(r"^gov_exit next_scene=6$")
            time.sleep(0.24)
            g.tap("Escape")
            g.wait(r"^native_start_selection=0$")
            g.exit_menu()

        txt = log_path.read_text(errors="replace")
        m = re.search(r"^alsa_output=.+ underruns=(\d+) dropped=(\d+)$", txt, re.M)
        require(m and int(m[1]) == 0 and int(m[2]) == 0, f"ALSA issue: {m}")
        require((install / "data/HISCORE/HISCORE.DAT").exists(), "HISCORE.DAT not created after HISORT")

    report = {
        "pass": True,
        "alsa": {"underruns": int(m[1]), "dropped": int(m[2])},
        "screenshots": {
            "x11-gov-rank": shot_rank,
            "x11-cup-locked": shot_locked,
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
