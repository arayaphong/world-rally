#!/usr/bin/env python3
"""Compare the prepared and replacement SPLIT.EXE through the BIGI request."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory


sys.dont_write_bytecode = True
from check_fade_game import SETUP_CFG, prepare_game
from verify_runner import byte_hash, check_event_order, check_image_reads, check_opening_paths


SPLIT = Path("WorldRal/LOGO/SPLIT.EXE")
IMAGE = Path("wrf/LOGO/SPLIT.RAW")
RUNNER = Path("runtime/wrf-runner")
SPLIT_EXEC = r"C:\WorldRal\logo\split.exe"
BIGI_EXEC = r"C:\WorldRal\bigi\bigi.exe"
WIDTH, HEIGHT = 320, 200
PIXEL_OFFSET = 800
RGB_HEADER = b"P6\n320 200\n255\n"
FRAME = r"split_frame=width=320 height=200 pixels=([0-9a-f]+) palette=([0-9a-f]+)"
CAPTURE = r"split_capture=width=320 height=200 pixels=([0-9a-f]+) palette=([0-9a-f]+)"
RGB = r"split_rgb=frame=([0-9a-f]+)"
HANDOFF = r"split_handoff=mode=([0-9a-f]+) pixels=([0-9a-f]+) palette=([0-9a-f]+) rgb=([0-9a-f]+)"


def frame_pixels(path):
    if not path.is_file():
        raise ValueError("the runner did not capture the SPLIT frame; use a runner with WRF_SPLIT_FRAME support")
    data = path.read_bytes()
    if not data.startswith(RGB_HEADER) or len(data) != len(RGB_HEADER) + WIDTH * HEIGHT * 3:
        raise ValueError(f"expected a 320x200 P6 RGB capture at {path}")
    return data[len(RGB_HEADER):]


def check_split(trace, raw, capture):
    pixels = frame_pixels(capture)
    check_opening_paths(trace, "2.6")
    check_event_order(
        trace, r"parent_fade_status=ah=0 al=0 cf=0", r"exec_ax=4b00", r"exec_state=8",
        re.escape(f"exec_path={SPLIT_EXEC}"), r"split_open=path=wrf/LOGO/SPLIT\.RAW",
        FRAME, r"split_exit_at=\w+:\w+ ah=4c al=0",
        CAPTURE, RGB, HANDOFF, r"parent_restored_after_split=\w+:\w+",
        r"parent_split_status=ah=0 al=0 cf=0", r"exec_ax=4b00", r"exec_state=5",
        re.escape(f"exec_path={BIGI_EXEC}"),
    )
    if trace.count("\nchild_entry=") != 3:
        raise ValueError("expected SETUP, FADE and SPLIT to run before the BIGI request")

    frames = list(re.finditer(rf"^{FRAME}$", trace, re.MULTILINE))
    visible_frames = re.findall(rf"^{CAPTURE}$", trace, re.MULTILINE)
    frames_rgb = re.findall(rf"^{RGB}$", trace, re.MULTILINE)
    handoffs = re.findall(rf"^{HANDOFF}$", trace, re.MULTILINE)
    if any(len(events) != 1 for events in (frames, visible_frames, frames_rgb, handoffs)):
        raise ValueError("expected one SPLIT framebuffer checkpoint, RGB capture and handoff frame")
    frame = frames[0]
    if (check_image_reads(trace[:frame.start()], raw, prefix="split") != len(raw)
            or check_image_reads(trace, raw, prefix="split") != len(raw)):
        raise ValueError("SPLIT did not read the complete SPLIT.RAW before displaying it")
    source_indices = byte_hash(raw[PIXEL_OFFSET:])
    visible_indices, visible_palette = visible_frames[0]
    if int(frame[1], 16) != source_indices or int(visible_indices, 16) != source_indices:
        raise ValueError("SPLIT VGA indices differ from SPLIT.RAW")

    if int(frames_rgb[0], 16) != byte_hash(pixels):
        raise ValueError("captured SPLIT RGB bytes differ from the guest framebuffer checkpoint")
    if not any(pixels):
        raise ValueError("the captured SPLIT RGB frame is black")

    _, _, bigi_trace = trace.partition(f"\nexec_path={BIGI_EXEC}\n")
    bigi_block = re.search(r"^state_source=([0-9a-f]{438})\nstate_vga=([0-9a-f]{438})$", bigi_trace, re.MULTILINE)
    if (bigi_block is None or bigi_block[1] != bigi_block[2]
            or bytes.fromhex(bigi_block[1])[0xcf:0xd3] != b"\xff" * 4):
        raise ValueError("RALLY did not pass the expected 219-byte VGA block to BIGI")

    reads = re.findall(r"^split_read=offset=(\w+) bytes=(\w+) hash=(\w+)$", trace, re.MULTILINE)
    interrupts = re.search(r"^split_timer_irqs=(\d+)$", trace, re.MULTILINE)
    mode, indices, palette, rgb = handoffs[0]
    return {
        "reads": [{"offset": int(offset, 16), "bytes": int(size, 16), "fnv1a32": digest}
                  for offset, size, digest in reads],
        "first_frame_palette_fnv1a32": frame[2],
        "indexed_fnv1a32": visible_indices,
        "palette_fnv1a32": visible_palette,
        "rgb_fnv1a32": frames_rgb[0],
        "rgb_sha256": sha256(pixels).hexdigest(),
        "capture": capture.name,
        "timer_interrupts": int(interrupts[1]) if interrupts else None,
        "handoff_frame": {"vga_mode": int(mode, 16), "indexed_fnv1a32": indices,
                          "palette_fnv1a32": palette, "rgb_fnv1a32": rgb},
        "split_exit": 0,
        "bigi_exec": BIGI_EXEC,
        "bigi_state_hex": bigi_block[1],
    }


def run_variant(game, output, raw, setup_config):
    output.mkdir()
    (game / SETUP_CFG).write_bytes(setup_config)
    path = output / "startup.trace"
    capture = output / "split.ppm"
    environment = {**os.environ, "WRF_SPLIT_FRAME": str(capture)}
    with path.open("w") as stream:
        subprocess.run([game / "run.sh", "--step", "2.6"], env=environment, stdout=stream,
                       stderr=subprocess.STDOUT, check=True, timeout=120)
    try:
        report = check_split(path.read_text(), raw, capture)
    except ValueError as error:
        raise ValueError(f"{path}: {error}") from error
    report["split_sha256"] = sha256((game / SPLIT).read_bytes()).hexdigest()
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="prepare-world-rally.pyz")
    parser.add_argument("source_zip", type=Path, help="local original archive")
    parser.add_argument("candidate", type=Path, help="replacement DOS SPLIT.EXE")
    parser.add_argument("output", type=Path, help="new directory for traces, captures, and comparison")
    parser.add_argument("--runner", type=Path, help="use this runner with WRF_SPLIT_FRAME support for both runs")
    args = parser.parse_args()
    candidate = args.candidate.read_bytes()
    if candidate[:2] != b"MZ":
        parser.error(f"{args.candidate}: expected a DOS MZ executable")

    output = args.output.resolve()
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="wrf-split-game-") as scratch:
        game, bundle_hash = prepare_game(Path(scratch), args.bundle.resolve(strict=True),
                                        args.source_zip.resolve(strict=True), output)
        if args.runner:
            copyfile(args.runner, game / RUNNER)
        runner_hash = sha256((game / RUNNER).read_bytes()).hexdigest()
        raw = (game / IMAGE).read_bytes()
        if (len(raw) != PIXEL_OFFSET + WIDTH * HEIGHT
                or struct.unpack_from(">HH", raw, 8) != (WIDTH, HEIGHT)):
            raise ValueError("expected a 320x200 SPLIT.RAW with a complete palette and indexed image")
        setup_config = (game / SETUP_CFG).read_bytes()
        reference = run_variant(game, output / "reference", raw, setup_config)
        (game / SPLIT).write_bytes(candidate)
        replacement = run_variant(game, output / "candidate", raw, setup_config)

    report = {"bundle_sha256": bundle_hash, "runner_sha256": runner_hash,
              "split_raw_sha256": sha256(raw).hexdigest(), "split_raw_bytes": len(raw),
              "setup_config_sha256": sha256(setup_config).hexdigest(),
              "reference": reference, "candidate": replacement}
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    for observation in ("first_frame_palette_fnv1a32", "indexed_fnv1a32", "palette_fnv1a32",
                        "rgb_fnv1a32", "rgb_sha256", "handoff_frame", "bigi_state_hex"):
        if reference[observation] != replacement[observation]:
            raise ValueError(f"SPLIT differs at {observation}; see {output / 'comparison.json'}")
    reference_rgb = frame_pixels(output / "reference" / reference["capture"])
    candidate_rgb = frame_pixels(output / "candidate" / replacement["capture"])
    if reference_rgb != candidate_rgb:
        raise ValueError("SPLIT reference and candidate RGB captures differ")
    print("PASS: SPLIT.RAW reads, VGA indices and palette, exact 320x200 RGB, DOS exit 0, and BIGI request")


if __name__ == "__main__":
    main()
