#!/usr/bin/env python3
"""Verify BIGI asset reads, Sound Blaster output, and the START handoff."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import subprocess
import sys
from tempfile import TemporaryDirectory


sys.dont_write_bytecode = True
from check_fade_game import SETUP_CFG, prepare_game
from check_split_game import RUNNER, frame_pixels
from verify_runner import (
    byte_hash, check_bigi_output, check_event_order, check_image_reads, check_opening_paths,
    expected_menu_background, expected_mono_pcm,
)


BIGI = Path("WorldRal/BIGI/BIGI.EXE")
BIGI_EXEC = r"C:\WorldRal\bigi\bigi.exe"
START_EXEC = r"C:\WorldRal\start\start.exe"
IMAGES = ("wrf/BIGI/INTROBCK.RAW", "wrf/BIGI/TITLE.RAW")
TRACK = "wrf/MUSIC/TRACK19.WAV"
WAV_REQUEST = r"bigi_wav_request=path=C:\wrf\MUSIC\TRACK19.WAV"
RATE = 22_222
SAMPLE_SIZE = 1_024
FRAME = r"bigi_frame=width=320 height=200 pixels=([0-9a-f]+) palette=([0-9a-f]+)"
CAPTURE = r"bigi_capture=width=320 height=200 pixels=([0-9a-f]+) palette=([0-9a-f]+) rgb=([0-9a-f]+)"
MENU = r"start_rgb=background=([0-9a-f]+) frame=([0-9a-f]+)"


def assets_read(trace, game):
    request_at = trace.index(f"\n{WAV_REQUEST}\n")
    coverage = {}
    for name in (*IMAGES, TRACK):
        data = (game / name).read_bytes()
        covered = check_image_reads(trace, data, prefix="bigi", path=name)
        if name in IMAGES:
            before_request = check_image_reads(trace[:request_at], data, prefix="bigi", path=name)
            if covered != len(data) or before_request != len(data):
                raise ValueError(f"BIGI did not read all of {name} before requesting music")
        else:
            # TRACK19.WAV is a canonical 44-byte PCM16 stereo WAV. Include all source frames for the DMA sample.
            last_sample = (SAMPLE_SIZE - 1) * 44_100 // RATE
            if data[36:40] != b"data" or covered < 44 + (last_sample + 1) * 4:
                raise ValueError("BIGI did not read the WAV data required for the DMA sample")
        reads = re.findall(rf"^bigi_read=path={re.escape(name)} offset=\w+ bytes=(\w+) hash=\w+$", trace, re.MULTILINE)
        coverage[name] = {"sha256": sha256(data).hexdigest(), "size": len(data), "covered_bytes": covered,
                          "read_calls": len(reads), "read_bytes": sum(int(size, 16) for size in reads)}
    return coverage


def captures(bigi_trace, frame_path, pcm_path, expected_pcm, required):
    pictures = re.findall(rf"^{CAPTURE}$", bigi_trace, re.MULTILINE)
    if len(pictures) > 1 or bool(pictures) != frame_path.is_file():
        raise ValueError("the BIGI frame trace and exported RGB file do not agree")
    if required and (not pictures or not pcm_path.is_file()):
        raise ValueError("the runner did not export both BIGI captures; use a runner with WRF_BIGI_FRAME and WRF_BIGI_PCM")

    frame_report = None
    if pictures:
        indices, palette, rgb = pictures[0]
        pixels = frame_pixels(frame_path)
        if int(rgb, 16) != byte_hash(pixels):
            raise ValueError("BIGI capture bytes differ from the RGB trace")
        frame_report = {"path": frame_path.name, "indices_fnv1a32": indices, "palette_fnv1a32": palette,
                        "rgb_fnv1a32": rgb, "rgb_sha256": sha256(pixels).hexdigest()}

    pcm_report = None
    if pcm_path.is_file():
        pcm = pcm_path.read_bytes()
        if pcm != expected_pcm:
            raise ValueError("BIGI guest DMA bytes differ from the expected TRACK19.WAV sample")
        pcm_report = {"path": pcm_path.name, "bytes": len(pcm), "sha256": sha256(pcm).hexdigest()}
    return {"frame": frame_report, "pcm": pcm_report}


def check_bigi(trace, game, frame_path, pcm_path, require_captures):
    check_opening_paths(trace, "3.1")
    check_event_order(
        trace, r"parent_split_status=ah=0 al=0 cf=0", r"exec_ax=4b00", r"exec_state=5",
        re.escape(f"exec_path={BIGI_EXEC}"), FRAME, FRAME, re.escape(WAV_REQUEST),
        r"bigi_wav_open=path=wrf/MUSIC/TRACK19\.WAV", r"bigi_read=path=wrf/MUSIC/TRACK19\.WAV .*",
        r"bigi_exit_at=\w+:\w+ ah=4c al=0", r"bigi_dma=channel=1 .*",
        r"parent_restored_after_bigi=\w+:\w+", r"parent_bigi_status=ah=0 al=0 cf=0",
        r"exec_ax=4b00", r"exec_state=1", re.escape(f"exec_path={START_EXEC}"),
        r"start_open=path=WorldRal/SETUP/SETUP\.CFG", r"start_open=path=wrf/START/BG_LOGO\.RAW",
        MENU, r"start_checkpoint=idle object_offset=231e1",
    )
    if trace.count("\nchild_entry=") != 5:
        raise ValueError("expected the five startup executables to run through START")

    _, _, bigi_trace = trace.partition(f"\nexec_path={BIGI_EXEC}\n")
    bigi_trace, _, start_trace = bigi_trace.partition(f"\nexec_path={START_EXEC}\n")
    menu = re.search(rf"^{MENU}$", start_trace, re.MULTILINE)
    menu_state = re.search(r"^state_source=([0-9a-f]{438})\nstate_vga=([0-9a-f]{438})$", start_trace, re.MULTILINE)
    readbacks = re.findall(r"^parent_state_readback=([0-9a-f]{438})$", bigi_trace, re.MULTILINE)
    if (menu_state is None or not readbacks or menu_state[1] != menu_state[2]
            or menu_state[1] != readbacks[-1]):
        raise ValueError("RALLY did not pass the 219-byte shared VGA state from BIGI to START")
    if int(menu[1], 16) != byte_hash(expected_menu_background(game)):
        raise ValueError("START did not draw the expected menu background")

    wav = game / TRACK
    _, transferred, sample = check_bigi_output(bigi_trace, wav)
    expected_pcm = expected_mono_pcm(wav, RATE, SAMPLE_SIZE)
    frames = re.findall(rf"^{FRAME}$", bigi_trace, re.MULTILINE)
    if len(frames) != 2:
        raise ValueError("expected two BIGI VGA checkpoints")
    return {
        "assets": assets_read(bigi_trace, game),
        "vga_frames": [{"indices_fnv1a32": indices, "palette_fnv1a32": palette} for indices, palette in frames],
        "dma_transferred_bytes": int(transferred),
        "dma_sample_fnv1a32": sample,
        "expected_pcm_sha256": sha256(expected_pcm).hexdigest(),
        "captures": captures(bigi_trace, frame_path, pcm_path, expected_pcm, require_captures),
        "bigi_exit": 0,
        "start_exec": START_EXEC,
        "start_state_hex": menu_state[1],
        "start_rgb_fnv1a32": menu[2],
    }


def run_variant(game, output, setup_config, require_captures, play_animation):
    output.mkdir()
    (game / SETUP_CFG).write_bytes(setup_config)
    trace = output / "startup.trace"
    frame = output / "bigi.ppm"
    pcm = output / "bigi-dma.u8"
    environment = {**os.environ, "WRF_BIGI_FRAME": str(frame), "WRF_BIGI_PCM": str(pcm)}
    anchor = output / "bigi-animation.ppm"
    if play_animation:
        environment["WRF_BIGI_ANIMATION_ANCHOR"] = str(anchor)
    with trace.open("w") as stream:
        subprocess.run([game / "run.sh", "--step", "3.1"], env=environment, stdout=stream,
                       stderr=subprocess.STDOUT, check=True, timeout=240 if play_animation else 120)
    try:
        report = check_bigi(trace.read_text(), game, frame, pcm, require_captures)
    except ValueError as error:
        raise ValueError(f"{trace}: {error}") from error
    report["bigi_sha256"] = sha256((game / BIGI).read_bytes()).hexdigest()
    if play_animation:
        if not anchor.is_file() or not any(frame_pixels(anchor)):
            raise ValueError(f"{trace}: missing lit opening frame from the animation fixture")
        state = bytes.fromhex(report["start_state_hex"])
        if state[0xcb:0xcf] != b"\0" * 4:
            raise ValueError(f"{trace}: BIGI did not take the natural completion branch")
        report["animation_anchor_rgb_sha256"] = sha256(frame_pixels(anchor)).hexdigest()
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="prepare-world-rally.pyz")
    parser.add_argument("source_zip", type=Path, help="local original archive")
    parser.add_argument("output", type=Path, help="new directory for traces, captures, and comparison")
    parser.add_argument("--candidate", type=Path, help="optional DOS BIGI.EXE for a paired comparison")
    parser.add_argument("--runner", type=Path, help="use this runner for both fixture runs")
    parser.add_argument("--require-captures", action="store_true", help="require RGB and raw guest DMA captures")
    parser.add_argument("--play-animation", action="store_true",
                        help="run both scenes to completion with the animation fixture runner")
    args = parser.parse_args()
    candidate = args.candidate.read_bytes() if args.candidate else None
    if candidate is not None and candidate[:2] != b"MZ":
        parser.error(f"{args.candidate}: expected a DOS MZ executable")

    output = args.output.resolve()
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="wrf-bigi-game-") as scratch:
        game, bundle_hash = prepare_game(Path(scratch), args.bundle.resolve(strict=True),
                                        args.source_zip.resolve(strict=True), output)
        if args.runner:
            copyfile(args.runner, game / RUNNER)
        runner_hash = sha256((game / RUNNER).read_bytes()).hexdigest()
        setup_config = (game / SETUP_CFG).read_bytes()
        reference = run_variant(game, output / "reference", setup_config, args.require_captures, args.play_animation)
        report = {"bundle_sha256": bundle_hash, "runner_sha256": runner_hash,
                  "setup_config_sha256": sha256(setup_config).hexdigest(), "reference": reference}
        if candidate is not None:
            (game / BIGI).write_bytes(candidate)
            replacement = run_variant(game, output / "candidate", setup_config,
                                      args.require_captures, args.play_animation)
            report["same_bigi_binary"] = reference["bigi_sha256"] == replacement["bigi_sha256"]
            report["candidate"] = replacement

    report_path = output / ("reference.json" if candidate is None else "comparison.json")
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    if candidate is not None:
        capture = "animation_anchor_rgb_sha256" if args.play_animation else "captures"
        for observation in ("vga_frames", "dma_sample_fnv1a32", capture, "start_state_hex", "start_rgb_fnv1a32"):
            if reference[observation] != replacement[observation]:
                raise ValueError(f"BIGI differs at {observation}; see {report_path}")
    sound = "exact guest DMA sample" if reference["captures"]["pcm"] else "guest DMA sample hash"
    pictures = "two VGA checkpoints and a lit opening frame" if args.play_animation else "two VGA checkpoints"
    print(f"PASS: BIGI assets, {pictures}, {sound}, DOS exit 0, and the START menu")


if __name__ == "__main__":
    main()
