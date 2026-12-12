#!/usr/bin/env python3
"""Compare both DOS START menus through RALLY using scan codes and VGA captures."""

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
from build_start import ORIGINAL_STORES, REFERENCE_SHA256, build_handoff
from check_split_game import frame_pixels
from runner_x11 import RunnerWindow
from verify_runner import (
    HISCORE_FILES, byte_hash, check_event_order, check_image_reads, check_opening_paths,
    check_scene_state, expected_menu_background, start_fixture,
)

START = Path("WorldRal/START/START.EXE")
BACKGROUND = Path("wrf/START/BG_LOGO.RAW")
SETUP = Path("WorldRal/SETUP/SETUP.CFG")
BACKGROUND_BYTES = 320 * 120 * 3
MARKER_INDEX = 235
ROUTES = {"intro2": ("3.5", 3, r"C:\WorldRal\go\intro2.exe", ("Up", "Down", "Down", "Up")),
          "hiscore": ("3.4", 12, r"C:\WorldRal\hiscore\hiscore.exe", ("Down", "Down"))}
SCAN_BREAK = {"Down": "d0", "Up": "c8"}


def marker_counts(rgb, marker):
    boxes = [(140, 120, 40, 8), (140, 130, 40, 8), (116, 140, 88, 8), (144, 160, 32, 8)]
    counts = []
    for x, y, width, height in boxes:
        found = 0
        for row in range(y, y + height):
            for column in range(x, x + width):
                offset = (row * 320 + column) * 3
                found += rgb[offset:offset + 3] == marker
        counts.append(found)
    return counts


def run_route(runner, work, output, source, candidate, route):
    program, _ = start_fixture(source, work)
    if route == "hiscore":
        for name in ("WorldRal/HISCORE/HISCORE.EXE", *HISCORE_FILES):
            if name.endswith("/HISCORE.DAT") and not (source / name).is_file():
                continue  # HISCORE initializes its own table on a fresh installation.
            path = work / name
            path.parent.mkdir(parents=True, exist_ok=True)
            copyfile(source / name, path)
    if candidate:
        copyfile(candidate, work / START)
    if (source / SETUP).is_file():
        copyfile(source / SETUP, work / SETUP)
    installed_sha256 = sha256((work / START).read_bytes()).hexdigest()

    raw = (work / BACKGROUND).read_bytes()
    palette = raw[32:800]
    marker = bytes((channel & 0xfc) | (channel >> 6)
                   for channel in palette[MARKER_INDEX * 3:MARKER_INDEX * 3 + 3])
    background = expected_menu_background(work)
    step, destination, exec_path, keys = ROUTES[route]
    prefix = output / "vga"
    environment = {**os.environ, "WRF_START_FRAME_PREFIX": str(prefix)}
    queue = Queue()
    report = []
    trace = output / "startup.trace"

    with trace.open("w") as log, subprocess.Popen(
        [runner, "--step", step, program / "RALLY.EXE"],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, env=environment,
    ) as process:
        def collect():
            for line in process.stdout:
                log.write(line)
                queue.put(line.rstrip("\n"))
            queue.put(None)

        reader = Thread(target=collect, daemon=True)
        reader.start()

        def wait_line(pattern, timeout=15):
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
            raise ValueError(f"missing event {pattern!r} in {trace}")

        def capture(number, selection, timeout=15):
            match = wait_line(rf"start_capture=frame={number} rgb=(\w+)", timeout)
            source_frame = output / f"vga-{number}.ppm"
            rgb = frame_pixels(source_frame)
            counts = marker_counts(rgb, marker)
            if (rgb[:BACKGROUND_BYTES] != background or byte_hash(rgb) != int(match[1], 16)
                    or counts[selection] == 0 or any(count for i, count in enumerate(counts) if i != selection)):
                raise ValueError(f"unexpected frame or selection {selection} in {source_frame}: {counts}")
            shot = output / f"menu-{len(report)}.ppm"
            copyfile(source_frame, shot)
            report.append({"selection": selection, "rgb_sha256": sha256(rgb).hexdigest(),
                           "marker_pixels": counts, "frame": shot.name})
            return rgb

        try:
            xid = int(wait_line(r"x11_window=(\w+)")[1], 16)
            first = capture(0, 0, 120)
            wait_line(r"x11_menu_presented=1", 120)
            with RunnerWindow(xid) as window:
                window.check_background(background)
                selection = 0
                for number, key in enumerate(keys, 1):
                    window.key(key, True)
                    selection = (selection + (1 if key == "Down" else -1)) % 4
                    rgb = capture(number, selection)
                    if (selection == 0) != (rgb == first):
                        raise ValueError("selection did not move away or return to the initial frame")
                    window.key(key, False)
                    wait_line(rf"keyboard_scan={SCAN_BREAK[key]}")
                window.key("Return", True)
                if candidate:
                    wait_line(rf"start_handoff_c=stage={destination}")
                wait_line(r"start_exit_at=\w+:\w+ ah=4c al=0")
                if route == "hiscore":
                    window.key("Return", False)
                    wait_line(r"x11_hiscore_presented=1", 35)
                    window.key("Escape", True)
                    wait_line(r"hiscore_dismiss=key=escape object_offset=45b23")
                    window.key("Escape", False)
                    if capture(0, 0) != first:
                        raise ValueError("HISCORE did not return to the same initial menu frame")
                    wait_line(r"x11_menu_presented=1")
                    window.close()
                    wait_line(r"x11_window_closed=1")
                else:
                    wait_line(r"menu_checkpoint=exec_requested stage=3")
            if process.wait(timeout=10):
                raise ValueError(f"runner returned a failure in {trace}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait(timeout=5)
            reader.join(timeout=5)

    text = trace.read_text()
    check_opening_paths(text, step)
    check_event_order(text, r"start_exit_at=\w+:\w+ ah=4c al=0", r"parent_start_status=ah=0 al=0 cf=0",
                      rf"exec_state={destination:x}", re.escape(f"exec_path={exec_path}"))
    shared = check_scene_state(text, "start")
    if struct.unpack_from("<II", shared, 0xcb) != (destination, 0xfffffffe):
        raise ValueError(f"unexpected RALLY destination in {trace}")
    size = check_image_reads(text, raw, prefix="start", path=BACKGROUND.as_posix())
    if size != len(raw):
        raise ValueError(f"START did not read the entire RAW background in {trace}")
    if route == "hiscore":
        check_event_order(text, r"hiscore_read=path=WorldRal/HISCORE/(?i:hiscore\.dat) .*",
                          r"hiscore_exit_at=\w+:\w+ ah=4c al=0", r"parent_hiscore_status=ah=0 al=0 cf=0",
                          re.escape(r"exec_path=C:\WorldRal\start\start.exe"))
        score_path = re.search(r"^hiscore_read=path=(WorldRal/HISCORE/(?i:hiscore\.dat)) ",
                               text, re.MULTILINE)[1]
        scores = (work / score_path).read_bytes()
        if len(scores) != 512 or check_image_reads(text, scores, prefix="hiscore", path=score_path) != 512:
            raise ValueError(f"HISCORE did not read the complete score table in {trace}")
    return {"start_sha256": installed_sha256, "destination": exec_path, "status": 0,
            "state_hex": shared.hex(), "background_rgb_sha256": sha256(background).hexdigest(),
            "frames": report}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared reference game")
    parser.add_argument("runner", type=Path, help="runner built from this checkout")
    parser.add_argument("candidate", type=Path, help="patched DOS START.EXE")
    parser.add_argument("output", type=Path, help="new directory for VGA captures and trace reports")
    parser.add_argument("--route", choices=ROUTES, help="limit the comparison to one route")
    args = parser.parse_args()
    root, runner, candidate, output = (path.resolve() for path in
                                       (args.game_root, args.runner, args.candidate, args.output))
    original = (root / START).read_bytes()
    if sha256(original).hexdigest() != REFERENCE_SHA256:
        parser.error("expected the prepared reference START.EXE")
    expected, offset = build_handoff(original)
    if candidate.read_bytes() != expected:
        parser.error("candidate must match the locally built START handoff patch")
    output.mkdir(parents=True)
    comparisons = {}
    with TemporaryDirectory(prefix="wrf-start-compare-") as temporary:
        for route in (args.route,) if args.route else ROUTES:
            results = {}
            for variant in ("reference", "candidate"):
                label = f"{route}-{variant}"
                work = Path(temporary) / label
                work.mkdir()
                results_dir = output / label
                results_dir.mkdir()
                results[variant] = run_route(runner, work, results_dir, root,
                                             candidate if variant == "candidate" else None, route)
            for field in ("state_hex", "status", "destination", "background_rgb_sha256"):
                if results["reference"][field] != results["candidate"][field]:
                    raise ValueError(f"{route}: reference and candidate differ at {field}")
            reference_dir = output / f"{route}-reference"
            candidate_dir = output / f"{route}-candidate"
            frames = sorted(path.name for path in reference_dir.glob("*.ppm"))
            if frames != sorted(path.name for path in candidate_dir.glob("*.ppm")):
                raise ValueError(f"{route}: reference and candidate captured different sets of VGA frames")
            framebuffer_hashes = {}
            for name in frames:
                frame = reference_dir / name
                if frame_pixels(frame) != frame_pixels(candidate_dir / name):
                    raise ValueError(f"{route}: full VGA frame differs at {name}")
                if name.startswith("vga-"):
                    framebuffer_hashes[name] = sha256(frame.read_bytes()).hexdigest()
            results["framebuffer_ppm_sha256"] = framebuffer_hashes
            comparisons[route] = results
            print(f"PASS {route}: full VGA parity, keyboard selection and RALLY handoff", flush=True)
    end = offset + len(ORIGINAL_STORES)
    comparisons["patch"] = {"offset": offset, "length": end - offset,
                            "before_hex": original[offset:end].hex(), "after_hex": expected[offset:end].hex()}
    (output / "comparison.json").write_text(json.dumps(comparisons, indent=2) + "\n")


if __name__ == "__main__":
    main()
