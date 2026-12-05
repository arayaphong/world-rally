#!/usr/bin/env python3
"""Compare the reference and C lineup patch through RALLY using VGA and keyboard scans."""

import argparse
import ctypes
from hashlib import sha256
import json
import os
from pathlib import Path
from queue import Empty, Queue
import re
from shutil import copyfile
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
from threading import Thread
from time import monotonic

sys.dont_write_bytecode = True
from build_intro2 import REFERENCE_SHA256, build
from build_setup import SOURCE
from check_split_game import frame_pixels
from runner_x11 import RunnerWindow
from verify_runner import (
    BOINK_FILES, INTRO2_FILES, byte_hash, check_event_order, check_opening_paths,
    check_prerace_reads, check_scene_state, copy_scene_fixture, start_fixture,
)

INTRO2 = Path("WorldRal/GO/INTRO2.EXE")
SETUP = Path("WorldRal/SETUP/SETUP.CFG")


def read_frame(output, match, label):
    path = output / f"vga-{match[1]}.ppm"
    pixels = frame_pixels(path)
    if byte_hash(pixels) != int(match[2], 16) or len(set(pixels)) < 16:
        raise ValueError(f"unexpected VGA frame at {path}")
    return {"checkpoint": label, "file": path.name, "rgb_sha256": sha256(pixels).hexdigest()}


def check_lineup(work):
    library = work / "intro2-lineup.so"
    subprocess.run(["gcc", "-shared", "-fPIC", "-Wall", "-Wextra", "-Werror",
                    SOURCE / "intro2.c", "-o", library], check=True)
    lineup = ctypes.CDLL(str(library)).intro2_lineup
    lineup.argtypes = (ctypes.c_uint, ctypes.c_void_p)
    lineup.restype = None

    for player in range(8):
        seed = bytes((37 * index + player) % 256 for index in range(219))
        expected = bytearray(seed)
        for slot in range(8):
            driver = (player + slot + 1) % 8
            struct.pack_into("<III", expected, slot * 24, driver, 3 if slot == 7 else 0, 0)
            struct.pack_into("<I", expected, slot * 24 + 16, 0)
        struct.pack_into("<I", expected, 0xcb, 0)
        struct.pack_into("<I", expected, 0xd3, 0x12345678)
        actual = ctypes.create_string_buffer(seed, len(seed))
        lineup(player, actual)
        if actual.raw != expected:
            raise ValueError(f"C lineup overwrote or misencoded state for player {player}")
    return list(range(8))


def run_case(runner, root, work, output, candidate=None):
    program, _ = start_fixture(root, work)
    copy_scene_fixture(root, work, "INTRO2", INTRO2_FILES, "TRACK12")
    copy_scene_fixture(root, work, "BOINK", BOINK_FILES, "TRACK15")
    if (root / SETUP).is_file():
        copyfile(root / SETUP, work / SETUP)
    if candidate:
        copyfile(candidate, work / INTRO2)

    queue = Queue()
    frames = []
    trace = output / "startup.trace"
    env = {**os.environ, "WRF_INTRO2_FRAME_PREFIX": str(output / "vga")}
    with trace.open("w") as log, subprocess.Popen(
        [runner, "--step", "3.7", program / "RALLY.EXE"],
        env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    ) as process:
        def collect():
            for line in process.stdout:
                log.write(line)
                queue.put(line.rstrip("\n"))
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

        def capture(label):
            match = wait_line(r"intro2_capture=frame=(\d+) rgb=([0-9a-f]+)", 45)
            if int(match[1]) != len(frames):
                raise ValueError(f"missed frame {len(frames)} at {label}")
            frames.append(read_frame(output, match, label))

        def advance(window, event, release_event=None):
            window.key("Return", True)
            wait_line(event)
            window.key("Return", False)
            if release_event:
                wait_line(release_event)

        try:
            xid = int(wait_line(r"x11_window=([0-9a-f]+)")[1], 16)
            wait_line(r"x11_menu_presented=1", 120)
            with RunnerWindow(xid) as window:
                advance(window, r"start_exit_at=\w+:\w+ ah=4c al=0")
                for page in ("cup", "driver", "name"):
                    capture(page)
                    wait_line(rf"x11_{page}_presented=1")
                    if page != "name":
                        advance(window, rf"intro2_confirm={page}")
                for count in (1, 2):
                    advance(window, rf"intro2_name_chars={count}", rf"intro2_name_ready={count}")
                window.key("Return", True)
                capture("initials-confirmed")
                wait_line(r"intro2_name_chars=3")
                window.key("Return", False)
                if candidate:
                    wait_line(r"intro2_lineup_c=player=0")
                wait_line(r"x11_boink_presented=1", 30)
                wait_line(r"menu_checkpoint=exec_requested stage=0", 30)
            if process.wait(timeout=10):
                raise ValueError(f"runner exited with {process.returncode} in {trace}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait(timeout=5)
            reader.join(timeout=5)

    log = trace.read_text()
    check_opening_paths(log, "3.7")
    check_event_order(log, r"start_exit_at=\w+:\w+ ah=4c al=0",
                      r"parent_start_status=ah=0 al=0 cf=0",
                      re.escape(r"exec_path=C:\WorldRal\go\intro2.exe"),
                      r"intro2_exit_at=\w+:\w+ ah=4c al=0",
                      r"parent_intro2_status=ah=0 al=0 cf=0",
                      re.escape(r"exec_path=C:\WorldRal\go\boink.exe"),
                      r"boink_frame=.*", r"x11_boink_presented=1",
                      r"boink_exit_at=\w+:\w+ ah=4c al=0",
                      r"parent_boink_status=ah=0 al=0 cf=0",
                      re.escape(r"exec_path=C:\WorldRal\road.exe"))
    shared = check_scene_state(log, "intro2")
    if check_scene_state(log, "boink") != shared or len(set(f["rgb_sha256"] for f in frames)) != len(frames):
        raise ValueError(f"VGA frame or state mismatch in {trace}")
    if shared[0xc0:0xc3] != b"aaa" or struct.unpack_from("<IIIII", shared, 0xc3) != (
        0xfffffffe, 0xffffffff, 0, 0xfffffffe, 0x12345678
    ):
        raise ValueError(f"unexpected Rookie or player selection {shared[0xc0:].hex()}")
    drivers = [struct.unpack_from("<II", shared, driver * 24) for driver in range(8)]
    if drivers != [(1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 0), (7, 0), (0, 3)]:
        raise ValueError(f"unexpected default driver lineup {drivers}")
    check_prerace_reads(log, work, "intro2", INTRO2_FILES, "TRACK12")
    check_prerace_reads(log, work, "boink", BOINK_FILES, "TRACK15")
    return {
        "exe_sha256": sha256((work / INTRO2).read_bytes()).hexdigest(),
        "state_hex": shared.hex(), "frames": frames, "drivers": drivers,
        "boink_rgb": re.findall(r"^boink_frame=.* rgb=([0-9a-f]+)$", log, re.MULTILINE),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    root, runner, candidate, output = (path.resolve() for path in
                                       (args.game_root, args.runner, args.candidate, args.output))
    reference = (root / INTRO2).read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        parser.error("expected the prepared reference INTRO2.EXE")
    expected, offset, length = build(reference)
    if candidate.read_bytes() != expected:
        parser.error("candidate must match the locally built INTRO2 lineup patch")
    output.mkdir(parents=True)
    report = {"patch_file_offset": offset, "patch_length": length}
    with TemporaryDirectory(prefix="wrf-intro2-compare-") as scratch:
        report["lineup_player_ids_checked"] = check_lineup(Path(scratch))
        for name, executable in (("candidate", candidate), ("reference", None)):
            work = Path(scratch) / name
            work.mkdir()
            captures = output / name
            captures.mkdir()
            report[name] = run_case(runner, root, work, captures, executable)
            print(f"PASS {name}: entered AAA, ran BOINK and reached ROAD dispatch", flush=True)
    if report["reference"]["state_hex"] != report["candidate"]["state_hex"]:
        raise ValueError("reference and C handoff states differ")
    for frame in report["reference"]["frames"]:
        name = frame["file"]
        if frame_pixels(output / "reference" / name) != frame_pixels(output / "candidate" / name):
            raise ValueError(f'{frame["checkpoint"]}: reference and patched VGA frames differ')
    print("PASS: all four 320x200 INTRO2 checkpoints match pixel for pixel")
    boink_frames = report["reference"]["boink_rgb"]
    if len(boink_frames) != 2 or len(set(boink_frames)) != 2 or boink_frames != report["candidate"]["boink_rgb"]:
        raise ValueError("expected the same two distinct Scotland frames from BOINK")
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS: reference and C INTRO2 passed identical 219-byte state blocks through BOINK")


if __name__ == "__main__":
    main()
