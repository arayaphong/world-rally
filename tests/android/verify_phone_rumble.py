#!/usr/bin/env python3
"""Check that the phone itself shakes in a race played by touch: verify_phone_rumble.py ADB APK

Needs an emulator or a phone without a gamepad. Installs the APK, drives Scotland at full throttle without steering, and
reads from Android which vibrations the game asked for. The saves of the game are erased.
"""
import re
import subprocess
import sys
import time

PACKAGE = "io.github.arayaphong.worldrally"
ROAD = 10


def main():
    adb, apk = sys.argv[1:]

    def run(*command):
        return subprocess.run([adb, *command], check=True, capture_output=True, timeout=300).stdout.decode(errors="replace")

    subprocess.run([adb, "uninstall", PACKAGE], capture_output=True, timeout=120)
    run("install", apk)
    run("logcat", "-c")
    run("shell", "am", "start", "-n", f"{PACKAGE}/.RallyActivity")
    size = [int(n) for n in re.findall(r"(\d+)x(\d+)", run("shell", "wm", "size"))[-1]]
    width, height = max(size), min(size)

    def scene():
        found = re.findall(r"scene (\d+)", run("logcat", "-d", "-s", "rally"))
        return int(found[-1]) if found else None

    deadline = time.monotonic() + 240
    while scene() != ROAD:
        assert time.monotonic() < deadline, f"no race, at scene {scene()}"
        # The round button sits near the right edge, where its centre depends on the screen.
        run("shell", "input", "tap", str(width * 91 // 100), str(height * 65 // 100))
        time.sleep(1.5)

    def vibrations():
        return [line for line in run("shell", "dumpsys", "vibrator_manager").splitlines() if PACKAGE in line]

    deadline = time.monotonic() + 300  # a slow emulator needs minutes to reach the first jump
    while not (found := vibrations()) and time.monotonic() < deadline:
        run("shell", "input", "swipe", *map(str, [width * 3 // 4, height // 2] * 2), "15000")
    assert found, "the phone does not shake"
    print(f"PASS: {len(found)} vibrations, such as\n{found[0].strip()}")


if __name__ == "__main__":
    main()
