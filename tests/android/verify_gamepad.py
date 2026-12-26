#!/usr/bin/env python3
"""Play the installed game with a virtual Xbox gamepad: verify_gamepad.py ADB OUTPUT_DIR

Needs an emulator or a rooted phone (adb root) that already has the APK. The saves of the game are erased.
"""
import argparse
import json
import re
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NDK = ROOT / "build/android-sdk/ndk/30.0.16248370/toolchains/llvm/prebuilt/linux-x86_64/bin"
PACKAGE = "io.github.arayaphong.worldrally"
SETUP, BIGI, START, CUP, DRIVER, NAME, ROAD = 0, 3, 4, 6, 7, 8, 10
A, B, X, LB, RB, BACK, BEGIN = 304, 305, 307, 310, 311, 314, 315
STICK_X, STICK_Y, LT, RT, HAT_X, HAT_Y = 0, 1, 2, 5, 16, 17
EV_KEY, EV_ABS = 1, 3
RB_CODE = 140  # WRF_PAD_RB


class Phone:
    def __init__(self, adb):
        self.adb = adb

    def run(self, *command, binary=False):
        done = subprocess.run([self.adb, *command], check=True, capture_output=True, timeout=60)
        return done.stdout if binary else done.stdout.decode(errors="replace")

    def shell(self, command):
        return self.run("shell", command)

    def scene(self):
        found = re.findall(r"scene (\d+)", self.run("logcat", "-d", "-s", "rally"))
        return int(found[-1]) if found else None

    def picture(self, path):
        path.write_bytes(self.run("exec-out", "screencap", "-p", binary=True))


class Gamepad:
    """virtual_gamepad.cpp, which Android sees as plugged in while it runs."""

    def __init__(self, phone, output):
        target = {"x86_64": "x86_64", "arm64-v8a": "aarch64"}[phone.shell("getprop ro.product.cpu.abi").strip()]
        program = output / "virtual_gamepad"
        subprocess.run([NDK / f"{target}-linux-android29-clang++", "-std=c++23", "-static-libstdc++", "-O1", "-Wall", "-Wextra",
                        Path(__file__).with_name("virtual_gamepad.cpp"), "-o", program], check=True)
        phone.run("push", program, "/data/local/tmp/")
        self.log = output / "rumble.txt"
        with self.log.open("w") as log:
            self.process = subprocess.Popen([phone.adb, "shell", "/data/local/tmp/virtual_gamepad"],
                                            stdin=subprocess.PIPE, stdout=log, text=True)

    def set(self, code, value, kind=EV_ABS):
        self.process.stdin.write(f"{kind} {code} {value}\n")
        self.process.stdin.flush()

    def tap(self, code, wait=3.0):
        self.set(code, 1, EV_KEY)
        time.sleep(.15)
        self.set(code, 0, EV_KEY)
        time.sleep(wait)

    def nudge(self, axis, value, wait=3.0):
        self.set(axis, value)
        time.sleep(.15)
        self.set(axis, 0)
        time.sleep(wait)

    def rumbles(self):
        """Time in ms, heavy motor and light motor in percent."""
        rows = [[int(n) for n in line.split()] for line in self.log.read_text().splitlines()[1:]]
        return [(at, round(strong / 655.35), round(weak / 655.35)) for at, strong, weak in rows]

    def unplug(self):
        self.process.stdin.close()
        self.process.wait(20)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("adb")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    phone, report = Phone(args.adb), {}

    def shot(name):
        phone.picture(args.output / f"{name}.png")

    def reach(scene, *codes, seconds=400):
        end = time.time() + seconds
        while (now := phone.scene()) != scene:
            assert time.time() < end, f"scene {scene} not reached, at {now}"
            for code in codes:
                pad.tap(code, 2)

    phone.shell(f"am force-stop {PACKAGE}; pm clear {PACKAGE}; logcat -c")
    pad = Gamepad(phone, args.output)
    try:
        end = time.time() + 40
        while "Test pad" not in phone.shell("dumpsys input"):
            assert time.time() < end, "Android does not see the gamepad"
        phone.shell(f"am start -n {PACKAGE}/.RallyActivity")
        time.sleep(8)
        reach(START, A)
        time.sleep(1)
        pad.tap(B, 2)
        assert phone.scene() == START, "B acts in a menu"
        pad.nudge(HAT_Y, 1)  # soon, because START shows a demo when nobody plays
        reach(SETUP, A)
        time.sleep(2)
        pad.nudge(STICK_Y, 32767)  # CONTROLS
        pad.tap(A)
        pad.nudge(HAT_Y, 1)  # DEFINE JOYSTICK
        pad.tap(A)
        for _ in range(2):
            pad.nudge(HAT_Y, 1)  # jump
        pad.tap(A)
        pad.tap(RB)
        shot("joystick")
        for _ in range(3):
            pad.nudge(HAT_Y, 1)
        pad.tap(A)  # ACCEPT
        pad.nudge(HAT_Y, 1)
        pad.tap(A)  # ACCEPT in CONTROLS
        for _ in range(3):
            pad.nudge(HAT_Y, -1)
        reach(START, A)
        saved = phone.run("exec-out", "cat", f"/data/data/{PACKAGE}/files/data/SETUP/SETUP.CFG", binary=True)
        assert saved[0x1F] == RB_CODE, f"jump is not on RB: {list(saved[0x1D:0x21])}"
        report["rebound"] = True

        time.sleep(2)
        reach(DRIVER, A)
        pad.tap(BACK, 3)
        assert phone.scene() == CUP, "Back does not leave the driver page"
        reach(ROAD, A)
        pad.set(RT, 1023)
        time.sleep(15)
        shot("drive")
        pad.set(STICK_X, -32768)
        time.sleep(3)
        pad.set(STICK_X, 0)
        pad.tap(RB, .3)
        shot("jump")
        time.sleep(3)
        rumbles = pad.rumbles()
        report["rumbles"] = len(rumbles)
        report["strongest"] = max((strong, weak) for _, strong, weak in rumbles)
        landings = [row for row in rumbles if 54 <= row[1] <= 56 and 26 <= row[2] <= 28]
        assert landings, f"no landing shakes the gamepad: {rumbles}"
        pad.unplug()
        time.sleep(4)
        shot("unplugged")
        assert phone.scene() == ROAD
        report["errors"] = phone.run("logcat", "-d", "-s", "AndroidRuntime:E", "rally:E", "DEBUG:F").count(" E ")
        assert not report["errors"], "the game reports errors"
        report["pass"] = True
    finally:
        if pad.process.poll() is None:
            pad.unplug()
        (args.output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
