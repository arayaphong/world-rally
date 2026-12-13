#!/usr/bin/env python3
"""Compare an interactive SETUP edit/save with the prepared original through RALLY."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
from queue import Empty, Queue
import re
from shutil import copyfile, copytree
import subprocess
import sys
from tempfile import TemporaryDirectory
from threading import Thread
from time import monotonic, sleep

sys.dont_write_bytecode = True
from build_setup import SETUP_ORIGINAL_WRITE, build_setup_patch
from check_setup_game import SETUP, SETUP_CFG, check_event_order
from check_split_game import frame_pixels
from runner_x11 import RunnerWindow
from verify_runner import start_fixture

SETUP_ASSETS = ("wrf/DATA/SETUP4.RAW", "wrf/SETUP")
ROTATION = 0x3b
NORMAL, HUGE = 1, 2
KEYS = re.compile(r"^setup_key=tick=(\d+) scan=([0-9a-f]+)$", re.MULTILINE)
FRAMES = re.compile(r"setup_capture=frame=(\d+) rgb=([0-9a-f]+)")
SCANS = {"Down": ("50", "d0"), "Return": ("1c", "9c")}


def configuration(path):
    content = path.read_bytes()
    if len(content) != 68 or content[0] != 11:
        raise ValueError(f"unexpected SETUP.CFG format at {path}")
    return content


def setup_return_state(log):
    shared = re.search(r"^setup_state_vga=([0-9a-f]{438})\nparent_restored=\w+:\w+\n"
                       r"parent_restored_stack=\w+:\w+\nparent_exec_cf=0\n"
                       r"parent_state_readback=([0-9a-f]{438})$", log, re.MULTILINE)
    if not shared or shared[1] != shared[2] or bytes.fromhex(shared[1])[0xcb:0xcf] != bytes(4):
        raise ValueError("RALLY did not read the complete interactive SETUP state")
    return shared[1]


def run_menu(runner, source, work, output, candidate=None, replay_path=None):
    program, _ = start_fixture(source, work)
    raw, language = (Path(name) for name in SETUP_ASSETS)
    copyfile(source / raw, work / raw)
    copytree(source / language, work / language)
    if candidate:
        copyfile(candidate, work / SETUP)

    env = {**os.environ, "WRF_SETUP_FRAME_PREFIX": str(output / "setup"),
           "WRF_START_FRAME_PREFIX": str(output / "start")}
    if replay_path:
        env["WRF_SETUP_KEY_REPLAY"] = str(replay_path)
    queue = Queue()
    trace = output / "startup.trace"
    latest_frame = None
    shots = {}

    with trace.open("w") as log, subprocess.Popen(
        [runner, "--step", "3.4", program / "RALLY.EXE"],
        env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    ) as process:
        def collect():
            nonlocal latest_frame
            for line in process.stdout:
                log.write(line)
                if match := FRAMES.fullmatch(line.rstrip()):
                    latest_frame = int(match[1])
                queue.put(line.rstrip())
            queue.put(None)

        reader = Thread(target=collect, daemon=True)
        reader.start()

        def wait_line(pattern, timeout=20):
            deadline = monotonic() + timeout
            try:
                while (remaining := deadline - monotonic()) > 0:
                    line = queue.get(timeout=remaining)
                    if line is None:
                        break
                    match = re.fullmatch(pattern, line)
                    if match:
                        return match
            except Empty:
                pass
            raise ValueError(f"missing {pattern!r} in {trace}")

        def press(window, key, pause=.35):
            make, release = SCANS[key]
            window.key(key, True)
            wait_line(f"keyboard_scan={make}")
            sleep(.1)  # Hold through a guest UI poll without triggering repeat.
            window.key(key, False)
            wait_line(f"keyboard_scan={release}")
            sleep(pause)

        def checkpoint(name):
            if latest_frame is None:
                raise ValueError("SETUP did not draw the menu")
            shots[name] = f"setup-{latest_frame}.ppm"

        try:
            xid = int(wait_line(r"x11_window=([0-9a-f]+)")[1], 16)
            wait_line(r"x11_menu_presented=1", 120)
            initial_menu = frame_pixels(output / "start-0.ppm")
            with RunnerWindow(xid) as window:
                window.key("Down", True)
                wait_line(r"menu_turn=.* selected=1 .*")
                window.key("Down", False)
                wait_line(r"keyboard_scan=d0")
                window.key("Return", True)
                wait_line(r"menu_activate=selected=1")
                window.key("Return", False)
                wait_line(r"x11_setup_presented=1")
                before = configuration(work / SETUP_CFG)
                if before[ROTATION] != NORMAL:
                    raise ValueError("expected the original Graphics Rotation value NORMAL")
                if not replay_path:
                    sleep(1.5)  # Read the fully lit page after the original palette fade.
                    checkpoint("setup")
                    for _ in range(2):
                        press(window, "Down")
                    press(window, "Return")
                    checkpoint("graphics-before")
                    press(window, "Return")
                    press(window, "Down")
                    press(window, "Return")
                    checkpoint("graphics-after")
                    for _ in range(6):
                        press(window, "Down")
                    press(window, "Return")
                    for _ in range(3):
                        press(window, "Down")
                    checkpoint("save")
                    press(window, "Return", pause=0)
                wait_line(r"setup_exit_at=\w+:\w+ ah=4c al=0", 30)
                after = configuration(work / SETUP_CFG)
                wait_line(r"x11_menu_presented=1", 30)
                if frame_pixels(output / "start-0.ppm") != initial_menu:
                    raise ValueError("SETUP did not return to the original START menu")
                window.close()
                wait_line(r"x11_window_closed=1")
            if process.wait(timeout=10):
                raise ValueError(f"runner exited with {process.returncode} in {trace}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait(timeout=5)
            reader.join(timeout=5)

    changed = bytearray(before)
    changed[ROTATION] = HUGE
    if after != changed:
        diffs = [(index, first, last) for index, (first, last) in enumerate(zip(before, after, strict=True))
                 if first != last]
        raise ValueError(f"expected Rotation NORMAL -> HUGE at CFG offset 3Bh; got {diffs} in {trace}")
    log = trace.read_text()
    if re.findall(r"^exec_state=(\w+)$", log, re.MULTILINE) != ["2", "a", "8", "5", "1", "2", "1"]:
        raise ValueError(f"unexpected RALLY startup or SETUP dispatch in {trace}")
    last_setup = log.rsplit(r"exec_path=C:\WorldRal\setup\setup.exe", 1)[-1]
    check_event_order(last_setup, r"x11_setup_presented=1",
                      r"setup_key=tick=\d+ scan=9c",
                      r"cfg_event=truncate .*", r"cfg_event=write handle=\d+ bytes=68 cf=0 .*",
                      r"cfg_event=close .*", r"setup_exit_at=\w+:\w+ ah=4c al=0",
                      r"parent_child_status=ah=0 al=0 cf=0",
                      re.escape(r"exec_path=C:\WorldRal\start\start.exe"), r"x11_menu_presented=1")
    if candidate and last_setup.count("setup_write_c=bytes=68\n") != 2:
        raise ValueError("both interactive SETUP writes must run the C transfer")
    return {
        "exe_sha256": sha256((work / SETUP).read_bytes()).hexdigest(),
        "before_hex": before.hex(), "after_hex": after.hex(), "start_rgb_sha256": sha256(initial_menu).hexdigest(),
        "setup_return_state_hex": setup_return_state(last_setup),
        "keys": KEYS.findall(last_setup), "checkpoints": shots,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    source, runner, candidate, output = (path.resolve() for path in
                                         (args.game_root, args.runner, args.candidate, args.output))
    expected, offset = build_setup_patch((source / SETUP).read_bytes())
    if candidate.read_bytes() != expected:
        parser.error("candidate must match the locally built SETUP write patch")
    output.mkdir(parents=True)
    reference, replacement = (output / name for name in ("reference", "candidate"))
    reference.mkdir()
    replacement.mkdir()
    replay = output / "setup.keys"
    with TemporaryDirectory(prefix="wrf-setup-menu-") as temporary:
        work = Path(temporary)
        result = run_menu(runner, source, work / "reference", reference)
        replay.write_text("".join(f"{tick} {scan}\n" for tick, scan in result["keys"]))
        patched = run_menu(runner, source, work / "candidate", replacement, candidate, replay)
    for field in ("before_hex", "after_hex", "start_rgb_sha256", "setup_return_state_hex", "keys"):
        if result[field] != patched[field]:
            raise ValueError(f"reference and patched SETUP differ at {field}")

    frames = sorted(path.name for path in reference.glob("setup-*.ppm"))
    if frames != sorted(path.name for path in replacement.glob("setup-*.ppm")):
        raise ValueError("reference and patched SETUP captured a different number of frames")
    for name in frames:
        if frame_pixels(reference / name) != frame_pixels(replacement / name):
            raise ValueError(f"reference and patched SETUP differ at {name}")
    (output / "comparison.json").write_text(json.dumps({
        "reference": result, "candidate": patched, "matching_setup_frames": len(frames),
        "cfg_change": {"offset": ROTATION, "before": NORMAL, "after": HUGE},
        "patch_offset": offset, "patch_length": len(SETUP_ORIGINAL_WRITE),
    }, indent=2) + "\n")
    print(f"PASS: {len(frames)} identical SETUP VGA frames, NORMAL -> HUGE, 68-byte CFG and START return")


if __name__ == "__main__":
    main()
