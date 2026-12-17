#!/usr/bin/env python3
"""Verify silent end-to-end START -> ROLLING -> HISCORE -> BIGI -> START attract cycle via WRF_HEADLESS."""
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


def check_frame(path):
    with Image.open(path) as img:
        require(img.size == (320, 200), f"{path.name}: expected 320x200, got {img.size}")
        rgb = img.convert("RGB").tobytes()
    require(len(set(rgb)) >= 12, f"{path.name}: blank capture")
    return {"file": path.name, "sha256": hashlib.sha256(rgb).hexdigest(), "unique_bytes": len(set(rgb))}


class Game:
    def __init__(self, proc, trace, install):
        self.proc, self.trace, self.install = proc, trace, install
        self.offset = 0
        self.window = RunnerWindow(int(self.wait(r"^x11_window=([a-fA-F0-9]+)$")[1], 16))
        self.window.wait_mapped()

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

    def tap(self, key, hold=0.05, pause=0.08):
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
    env = {**os.environ, "LC_ALL": "C", "WRF_TRACE": "1"}
    if not env.get("WRF_HEADLESS") and not env.get("DISPLAY") and Path("/tmp/.X11-unix/X0").exists():
        env["DISPLAY"] = ":0"
    elif "WRF_HEADLESS" not in env:
        env["WRF_HEADLESS"] = "1"
        env["WRF_AUDIO_DEVICE"] = "null"
    with log_path.open("wb") as log:
        child = subprocess.Popen([install / "rally"], cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            game = Game(child, log_path, install)
            with game.window:
                yield game
        finally:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)


def run_suite(source_install, out_dir):
    out_dir.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="wrf-attract-") as tmp:
        install = Path(tmp) / "game"
        work = Path(tmp) / "work"
        work.mkdir()
        shutil.copytree(source_install, install, symlinks=True)

        log_path = Path(tmp) / "attract.log"
        with launch(install, work, log_path) as g:
            g.wait(r"^module_load=front scene=3$")
            g.wait(r"^native_track=19 ")
            time.sleep(0.16)
            g.tap("Return")
            g.wait(r"^native_start_selection=0$")

            # Wait 700+ ticks idle (~10.4s) -> attract slot 0: ROLLING France (scene=14, course=3)
            g.wait(r"^native_start_attract next_scene=14 attract_index=1 rolling_course=3$", timeout=20)
            g.wait(r"^rolling_enter course=France id=3$")
            g.wait(r"^road_green$")
            time.sleep(1.5)
            rolling_shot = g.frame(out_dir / "headless-rolling.png")
            g.tap("Escape")
            g.wait(r"^rolling_exit reason=key\b")
            g.wait(r"^native_start_selection=0$")

            # Cycle 2: idle -> HISCORE (scene=5)
            g.wait(r"^native_start_attract next_scene=5 attract_index=2 rolling_course=0$", timeout=20)
            g.wait(r"^native_scores_table=1$")
            g.tap("Escape")
            g.wait(r"^native_start_selection=0$")

            # Cycle 3: idle -> BIGI (scene=3)
            g.wait(r"^native_start_attract next_scene=3 attract_index=0 rolling_course=0$", timeout=20)
            time.sleep(0.20)
            g.tap("Escape")
            g.wait(r"^native_start_selection=0$")
            g.exit_menu()

        txt = log_path.read_text(errors="replace")
        m = re.search(r"^alsa_output=.+ underruns=(\d+) dropped=(\d+)$", txt, re.M)
        require(m and int(m[1]) == 0 and int(m[2]) == 0, f"ALSA issue: {m}")

    report = {
        "pass": True,
        "alsa": {"underruns": int(m[1]), "dropped": int(m[2])},
        "screenshots": {"headless-rolling": rolling_shot},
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
