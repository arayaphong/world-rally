#!/usr/bin/env python3
"""Compare prepared and replacement FADE.EXE in the game's normal startup."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory


sys.dont_write_bytecode = True
from capture_reference import framebuffer_hash
from verify_runner import byte_hash, check_event_order, check_image_reads, check_opening_paths, verify_x11


FADE = Path("WorldRal/LOGO/FADE.EXE")
LOGO = Path("WorldRal/LOGO/LOGO.DAT")
SETUP_CFG = Path("WorldRal/SETUP/SETUP.CFG")
SOURCE_ZIP = "World_Rally_Fever_-_Born_on_the_Road_1996.zip"
FRAME_NAMES = ("microprose.png", "team17.png")
FRAME_PATTERN = (r"^logo_frame=record=(\w+) vga_offset=(\w+) palette=(\w+) pixels=(\w+) "
                 r"width=(\d+) height=(\d+)$")
RGB_PATTERN = r"^logo_rgb=record=(\w+) pixels=(\w+) rgb=(\w+)$"


def run_logged(command, path, timeout):
    with path.open("w") as output:
        subprocess.run(command, check=True, stdout=output, stderr=subprocess.STDOUT, timeout=timeout)
    return path.read_text()


def prepare_game(work, bundle, source_zip, output):
    inbox = work / "inbox"
    inbox.mkdir()
    installer = inbox / "prepare-world-rally.pyz"
    copyfile(bundle, installer)
    bundle_hash = sha256(installer.read_bytes()).hexdigest()
    (inbox / SOURCE_ZIP).symlink_to(source_zip)
    game = work / "game"
    run_logged([sys.executable, installer, "--output", game], output / "prepare.log", 180)
    return game, bundle_hash


def image_records(logo):
    records = []
    offset = 0
    for _ in FRAME_NAMES:
        if len(logo) - offset < 772:
            raise ValueError(f"missing LOGO.DAT record at {offset:#x}")
        width, height = struct.unpack_from("<HH", logo, offset)
        start = offset + 772
        end = start + width * height
        if width != 320 or not 0 < height <= 200 or end > len(logo):
            raise ValueError(f"invalid LOGO.DAT record at {offset:#x}")
        records.append({"offset": offset, "end": end, "width": width, "height": height,
                        "pixel_hash": byte_hash(logo[start:end])})
        offset = end
    if offset != len(logo):
        raise ValueError("LOGO.DAT has bytes after its two logo records")
    return records


def check_fade(trace, logo, records):
    check_opening_paths(trace, "3.1")
    check_event_order(
        trace, re.escape(r"exec_path=C:\WorldRal\logo\fade.exe"), r"fade_video_mode=13",
        r"logo_open=handle=\d+ path=WorldRal/LOGO/LOGO\.DAT", r"logo_frame=record=0 .*",
        rf"logo_frame=record={records[1]['offset']:x} .*", r"fade_exit_at=\w+:\w+ ah=4c al=0",
        r"parent_exec_after_fade_cf=0", r"rally_video_after_fade=13", r"parent_fade_status=ah=0 al=0 cf=0",
        r"exec_ax=4b00", r"exec_state=8", re.escape(r"exec_path=C:\WorldRal\logo\split.exe"),
        r"start_rgb=background=\w+ frame=\w+", r"start_checkpoint=idle object_offset=231e1",
    )
    reads = re.findall(r"^logo_read=offset=(\w+) bytes=(\w+) buffer=\w+ hash=(\w+)$", trace, re.MULTILINE)
    opens = trace.count("\nlogo_open=")
    if (opens != trace.count("\nlogo_close=") or "\nlogo_open_error=" in trace
            or check_image_reads(trace, logo) != len(logo)):
        raise ValueError("FADE did not read and close the full LOGO.DAT")

    frames = list(re.finditer(FRAME_PATTERN, trace, re.MULTILINE))
    rgb_frames = re.findall(RGB_PATTERN, trace, re.MULTILINE)
    if len(frames) != 2 * len(records) or len(rgb_frames) != len(frames):
        raise ValueError("missing palette or RGB samples for one of the two FADE logos")
    checkpoints = []
    for i, record in enumerate(records):
        pair = frames[2 * i:2 * i + 2]
        rgb_pair = rgb_frames[2 * i:2 * i + 2]
        if check_image_reads(trace[:pair[0].start()], logo) < record["end"]:
            raise ValueError(f"FADE drew record {record['offset']:#x} before reading all its bytes")
        samples = []
        for event, (rgb_offset, rgb_pixels, rgb) in zip(pair, rgb_pair, strict=True):
            offset, position, palette, rows, width, height = event.groups()
            if (int(offset, 16) != record["offset"] or (rgb_offset, rgb_pixels) != (offset, rows)
                    or int(position, 16) != (200 - record["height"]) // 2 * record["width"]
                    or int(rows, 16) != record["pixel_hash"]
                    or (int(width), int(height)) != (record["width"], record["height"])):
                raise ValueError(f"VGA pixels or geometry differ at LOGO.DAT record {record['offset']:#x}")
            samples.append({"palette_fnv1a32": palette, "indexed_fnv1a32": rows, "rgb_fnv1a32": rgb})
        black_hash = byte_hash(bytes(record["width"] * record["height"] * 3))
        if (int(samples[0]["rgb_fnv1a32"], 16) != black_hash
                or samples[0]["palette_fnv1a32"] == samples[1]["palette_fnv1a32"]
                or samples[0]["rgb_fnv1a32"] == samples[1]["rgb_fnv1a32"]):
            raise ValueError(f"FADE did not brighten LOGO.DAT record {record['offset']:#x}")
        checkpoints.append({"record_offset": record["offset"], "samples": samples})
    video = re.search(r"^start_rgb=background=(\w+) frame=(\w+)$", trace, re.MULTILINE)
    cycles = re.search(r"^fade_retrace_cycles=([1-9][0-9]*)$", trace, re.MULTILINE)
    if cycles is None:
        raise ValueError("missing FADE retrace count")
    return {
        "logo_file_opens": opens,
        "logo_reads": [{"offset": int(offset, 16), "bytes": int(size, 16), "fnv1a32": digest}
                       for offset, size, digest in reads],
        "palette_vga_checkpoints": checkpoints,
        "fade_retrace_cycles": int(cycles[1]),
        "fade_dos_exit_code": 0,
        "parent_fade_status": 0,
        "next_exec": r"C:\WorldRal\logo\split.exe",
        "start_rgb_fnv1a32": video[2],
    }


def check_variant(game, output, logo, records, setup_config, screenshots):
    output.mkdir()
    (game / SETUP_CFG).write_bytes(setup_config)
    trace = run_logged([game / "run.sh", "--step", "3.1"], output / "startup.trace", 120)
    report = check_fade(trace, logo, records)
    report["fade_sha256"] = sha256((game / FADE).read_bytes()).hexdigest()
    if screenshots:
        (game / SETUP_CFG).write_bytes(setup_config)
        menu = output / "start-menu.png"
        frames = tuple((f"{record['offset']:x}", output / name)
                       for record, name in zip(records, FRAME_NAMES, strict=True))
        trace = verify_x11(None, game, "3.2", installed_command=[game / "run.sh", "--step", "3.2"],
                           opening_frames=frames, menu_frame=menu)
        (output / "x11-startup.trace").write_text(trace)
        frame_paths = [path for _, path in frames] + [menu]
        report["x11_rgb_fnv1a32"] = {path.name: framebuffer_hash(path) for path in frame_paths}
        if report["x11_rgb_fnv1a32"][menu.name] != report["start_rgb_fnv1a32"]:
            raise ValueError("X11 START screenshot differs from its guest framebuffer checkpoint")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="prepare-world-rally.pyz")
    parser.add_argument("source_zip", type=Path, help="local original archive")
    parser.add_argument("candidate", type=Path, help="replacement DOS FADE.EXE")
    parser.add_argument("output", type=Path, help="new directory for execution traces and report")
    parser.add_argument("--screenshots", action="store_true", help="capture 320x200 from an accessible X11 display")
    args = parser.parse_args()
    candidate = args.candidate.read_bytes()
    if candidate[:2] != b"MZ":
        parser.error(f"{args.candidate}: expected a DOS MZ executable")

    output = args.output.resolve()
    output.mkdir(parents=True)
    bundle = args.bundle.resolve(strict=True)
    with TemporaryDirectory(prefix="wrf-fade-game-") as scratch:
        game, bundle_hash = prepare_game(Path(scratch), bundle, args.source_zip.resolve(strict=True), output)
        logo = (game / LOGO).read_bytes()
        setup_config = (game / SETUP_CFG).read_bytes()
        runner_hash = sha256((game / "runtime/wrf-runner").read_bytes()).hexdigest()
        records = image_records(logo)
        baseline = check_variant(game, output / "reference", logo, records, setup_config, args.screenshots)
        (game / FADE).write_bytes(candidate)
        replacement = check_variant(game, output / "candidate", logo, records, setup_config, args.screenshots)

    report = {"bundle_sha256": bundle_hash, "runner_sha256": runner_hash,
              "logo_sha256": sha256(logo).hexdigest(), "setup_config_sha256": sha256(setup_config).hexdigest(),
              "records": records,
              "reference": baseline, "candidate": replacement}
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    for checkpoint in ("palette_vga_checkpoints", "fade_retrace_cycles", "start_rgb_fnv1a32"):
        if baseline[checkpoint] != replacement[checkpoint]:
            raise ValueError(f"FADE replacement differs at {checkpoint}; see {output / 'comparison.json'}")
    print(f"PASS: both LOGO.DAT records, {baseline['fade_retrace_cycles']} retraces, palette and RGB checkpoints, "
          "FADE exit 0, SPLIT handoff, and START framebuffer")


if __name__ == "__main__":
    main()
