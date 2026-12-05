#!/usr/bin/env python3
"""Compare the reference and C INTRO2 through RALLY using VGA and real keyboard scans."""

import argparse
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
from check_split_game import frame_pixels
from runner_x11 import RunnerWindow
from verify_runner import (
    BOINK_FILES, INTRO2_FILES, byte_hash, check_event_order, check_opening_paths,
    check_prerace_reads, check_scene_state, copy_scene_fixture, expected_mono_pcm, start_fixture,
)

INTRO2 = Path("WorldRal/GO/INTRO2.EXE")
REFERENCE_SHA256 = "e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c"
TRACK = Path("wrf/MUSIC/TRACK12.WAV")
SETUP = Path("WorldRal/SETUP/SETUP.CFG")
C_ASSETS = tuple(name for name in INTRO2_FILES if not re.fullmatch(r"FLAG[1-4]B\.RAW", name))


def read_frame(output, match, label):
    path = output / f"vga-{match[1]}.ppm"
    pixels = frame_pixels(path)
    if byte_hash(pixels) != int(match[2], 16) or len(set(pixels)) < 16:
        raise ValueError(f"unexpected VGA frame at {path}")
    return {"checkpoint": label, "file": path.name, "rgb_sha256": sha256(pixels).hexdigest()}


def asset_pixels(frame, source, x, y, transparent=False):
    raw = source.read_bytes()
    width, _ = struct.unpack_from(">HH", raw, 8)
    palette = bytes((channel & 0xfc) | (channel >> 6) for channel in raw[32:800])
    expected = matched = 0
    for index, pixel in enumerate(raw[800:]):
        if (transparent and pixel == 0) or pixel >= 252:
            continue
        row, col = divmod(index, width)
        offset = ((y + row) * 320 + x + col) * 3
        expected += 1
        matched += frame[offset:offset + 3] == palette[pixel * 3:pixel * 3 + 3]
    if not expected or matched != expected:
        raise ValueError(f"{source.name}: {matched} of {expected} VGA pixels matched")
    return matched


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
    pcm = output / "track12.pcm"
    env = {**os.environ, "WRF_INTRO2_FRAME_PREFIX": str(output / "vga"),
           "WRF_INTRO2_PCM": str(pcm)}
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

        def advance(window, label, event=None, release_event=None):
            window.key("Return", True)
            if event:
                wait_line(event)
            else:
                capture(label)
            window.key("Return", False)
            if release_event:
                wait_line(release_event)

        try:
            xid = int(wait_line(r"x11_window=([0-9a-f]+)")[1], 16)
            wait_line(r"x11_menu_presented=1", 120)
            with RunnerWindow(xid) as window:
                advance(window, "start", r"start_exit_at=\w+:\w+ ah=4c al=0")
                if candidate:
                    capture("rookie")
                    wait_line(r"x11_intro2_presented=1")
                    for label in ("default-driver", "initials-first", "initials-second", "initials-third"):
                        advance(window, label, release_event=r"keyboard_scan=9c")
                    advance(window, "initials-confirmed")
                else:
                    for page in ("cup", "driver", "name"):
                        capture(page)
                        wait_line(rf"x11_{page}_presented=1")
                        if page != "name":
                            advance(window, page, rf"intro2_confirm={page}")
                    for count in range(1, 4):
                        ready = rf"intro2_name_ready={count}" if count < 3 else None
                        if count < 3:
                            advance(window, "name", rf"intro2_name_chars={count}", ready)
                        else:
                            advance(window, "initials-confirmed")
                            wait_line(r"intro2_name_chars=3")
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
    check_prerace_reads(log, work, "intro2", C_ASSETS if candidate else INTRO2_FILES, "TRACK12")
    check_prerace_reads(log, work, "boink", BOINK_FILES, "TRACK15")
    report = {
        "exe_sha256": sha256((work / INTRO2).read_bytes()).hexdigest(),
        "state_hex": shared.hex(), "frames": frames, "drivers": drivers,
        "boink_rgb": re.findall(r"^boink_frame=.* rgb=([0-9a-f]+)$", log, re.MULTILINE),
    }
    if candidate:
        pcm_data = pcm.read_bytes()
        if (pcm_data != expected_mono_pcm(work / TRACK, 22222, 1024)
                or not re.search(r"^intro2_dma=.* rate=22222 .* stopped=1$", log, re.MULTILINE)):
            raise ValueError("INTRO2 did not play the expected first 1024 Sound Blaster DMA samples")
        report["track12_pcm_sha256"] = sha256(pcm_data).hexdigest()
        raw = work / "wrf/GO"
        portrait = raw / "DEWEYDEL.RAW"
        width = struct.unpack_from(">H", portrait.read_bytes(), 8)[0]
        report["trophy_pixels"] = asset_pixels(frame_pixels(output / "vga-0.ppm"), raw / "CUP1.RAW", 205, 50)
        report["driver_pixels"] = asset_pixels(frame_pixels(output / "vga-1.ppm"), portrait,
                                               242 - width // 2, 42, transparent=True)
        for slot, capture in enumerate(range(2, 6)):
            rgb = frame_pixels(output / f"vga-{capture}.ppm")
            markers = [rgb[offset:offset + 3] for offset in ((143 * 320 + x) * 3 for x in (23, 69, 115))]
            if [i for i, color in enumerate(markers) if color == bytes((255, 170, 52))] != (
                [slot] if slot < 3 else []
            ):
                raise ValueError(f"incorrect initials cursor in frame {capture}")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    root, runner, candidate, output = (path.resolve() for path in
                                       (args.game_root, args.runner, args.candidate, args.output))
    if sha256((root / INTRO2).read_bytes()).hexdigest() != REFERENCE_SHA256:
        parser.error("expected the prepared reference INTRO2.EXE")
    if sha256(candidate.read_bytes()).hexdigest() == REFERENCE_SHA256:
        parser.error("candidate must differ from the reference")
    output.mkdir(parents=True)
    report = {}
    with TemporaryDirectory(prefix="wrf-intro2-compare-") as scratch:
        for name, executable in (("candidate", candidate), ("reference", None)):
            work = Path(scratch) / name
            work.mkdir()
            captures = output / name
            captures.mkdir()
            report[name] = run_case(runner, root, work, captures, executable)
            print(f"PASS {name}: entered AAA, ran BOINK and reached ROAD dispatch", flush=True)
    if report["reference"]["state_hex"] != report["candidate"]["state_hex"]:
        raise ValueError("reference and C handoff states differ")
    boink_frames = report["reference"]["boink_rgb"]
    if len(boink_frames) != 2 or len(set(boink_frames)) != 2 or boink_frames != report["candidate"]["boink_rgb"]:
        raise ValueError("expected the same two distinct Scotland frames from BOINK")
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS: reference and C INTRO2 passed identical 219-byte state blocks through BOINK")


if __name__ == "__main__":
    main()
