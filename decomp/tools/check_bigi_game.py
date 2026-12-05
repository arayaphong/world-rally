#!/usr/bin/env python3
"""Verify BIGI asset reads, Sound Blaster output, and the START handoff."""

import argparse
from filecmp import cmp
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
from time import monotonic, sleep


sys.dont_write_bytecode = True
from check_fade_game import SETUP_CFG, prepare_game
from build_bigi import BIGI, C_COPY, ORIGINAL_COPY, build
from check_split_game import RGB_HEADER, RUNNER, frame_pixels
from runner_x11 import RunnerWindow
from verify_runner import (
    byte_hash, check_bigi_output, check_event_order, check_image_reads, check_opening_paths,
    expected_menu_background, expected_mono_pcm,
)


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
VIDEO_HEADER = struct.Struct("<QQQ")
VIDEO_PLANE_SIZE = 320 * 200 + 768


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


def check_bigi(trace, game, frame_path, pcm_path, require_captures, playback):
    check_opening_paths(trace, "3.1")
    check_event_order(
        trace, r"parent_split_status=ah=0 al=0 cf=0", r"exec_ax=4b00", r"exec_state=5",
        re.escape(f"exec_path={BIGI_EXEC}"), FRAME, FRAME, re.escape(WAV_REQUEST),
        r"bigi_wav_open=path=wrf/MUSIC/TRACK19\.WAV", r"bigi_read=path=wrf/MUSIC/TRACK19\.WAV .*",
        r"bigi_exit_at=\w+:\w+ ah=4c al=0", r"bigi_dma=channel=1 .*",
        r"parent_restored_after_bigi=\w+:\w+", r"parent_bigi_status=ah=0 al=0 cf=0",
        r"exec_ax=4b00", r"exec_state=1", re.escape(f"exec_path={START_EXEC}"),
        r"start_open=path=WorldRal/SETUP/SETUP\.CFG", r"start_open=path=wrf/START/BG_LOGO\.RAW",
        MENU, r"x11_menu_presented=1" if playback else r"start_checkpoint=idle object_offset=231e1",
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


def full_timing(trace, video, audio):
    end = re.search(r"^bigi_video_end=tick=(\d+) samples=(\d+)$", trace, re.MULTILINE)
    if end is None:
        raise ValueError("missing BIGI video clock and full PCM end marker")
    end_tick, samples = map(int, end.groups())
    pcm = audio.read_bytes()
    if len(pcm) != samples or samples < RATE * 10:
        raise ValueError("BIGI did not capture a full natural PCM stream")

    frames = []
    digest = sha256()
    with video.open("rb") as capture:
        while header := capture.read(VIDEO_HEADER.size):
            tick, audio_position, mask = VIDEO_HEADER.unpack(header)
            plane = capture.read(VIDEO_PLANE_SIZE)
            if (len(plane) != VIDEO_PLANE_SIZE or tick > end_tick or audio_position > samples or mask > 255
                    or (frames and (tick <= frames[-1][0] or audio_position < frames[-1][1]))):
                raise ValueError(f"invalid frame data or clock at {tick} in {video}")
            frames.append((tick, audio_position, mask, sha256(plane).hexdigest()))
            digest.update(header)
            digest.update(plane)
    if len(frames) < 30:
        raise ValueError("expected changing VGA frames throughout BIGI")
    pixels = plane[:320 * 200]
    palette = bytes((channel << 2) | (channel >> 4) for channel in plane[320 * 200:])
    colors = [palette[index:index + 3] for index in range(0, len(palette), 3)]
    rgb = b"".join(colors[pixel & mask] for pixel in pixels)
    video.with_name("bigi-final.ppm").write_bytes(RGB_HEADER + rgb)
    edges = video.with_suffix(".csv")
    with edges.open("w") as timeline:
        timeline.write("guest_tick,speaker_sample,pixel_mask,vga_sha256\n")
        for tick, audio_position, mask, frame_hash in frames:
            timeline.write(f"{tick},{audio_position},{mask},{frame_hash}\n")
    return {"frames": len(frames), "first_tick": frames[0][0], "last_tick": frames[-1][0],
            "end_tick": end_tick, "video_sha256": digest.hexdigest(),
            "last_frame_rgb_sha256": sha256(rgb).hexdigest(),
            "pcm_samples": samples, "pcm_sha256": sha256(pcm).hexdigest()}


def run_playback(game, trace, environment):
    alsa = trace.with_name("alsa-null.conf")
    alsa.write_text("pcm.!default { type null }\n")
    environment.update(ALSA_CONFIG_PATH=str(alsa), WRF_TRACE="1")
    with trace.open("w") as log, trace.open() as events, subprocess.Popen(
        [game / "run.sh", "--play"], env=environment, stdout=log, stderr=subprocess.STDOUT,
    ) as process:
        deadline = monotonic() + 240
        xid = None
        try:
            while monotonic() < deadline:
                line = events.readline().strip()
                if line.startswith("x11_window="):
                    xid = int(line.split("=", 1)[1], 16)
                elif line == "x11_menu_presented=1" and xid is not None:
                    with RunnerWindow(xid) as window:
                        window.close()
                    if process.wait(timeout=10) == 0:
                        return
                    break
                elif not line:
                    if process.poll() is not None:
                        break
                    sleep(.05)
            raise ValueError(f"BIGI playback did not reach and close START; inspect {trace}")
        finally:
            if process.poll() is None:
                process.kill()
                process.wait(timeout=5)


def run_variant(game, output, setup_config, require_captures, play_animation, playback):
    output.mkdir()
    (game / SETUP_CFG).write_bytes(setup_config)
    trace = output / "startup.trace"
    frame = output / "bigi.ppm"
    pcm = output / "bigi-dma.u8"
    environment = {**os.environ, "WRF_BIGI_FRAME": str(frame), "WRF_BIGI_PCM": str(pcm)}
    video = output / "bigi-video.bin"
    full_pcm = output / "bigi-full.u8"
    if play_animation:
        environment.update(WRF_BIGI_VIDEO=str(video), WRF_BIGI_FULL_PCM=str(full_pcm))
        if not playback:
            environment["WRF_BIGI_NO_SKIP"] = "1"
    if playback:
        run_playback(game, trace, environment)
    else:
        with trace.open("w") as stream:
            subprocess.run([game / "run.sh", "--step", "3.1"], env=environment, stdout=stream,
                           stderr=subprocess.STDOUT, check=True, timeout=240 if play_animation else 120)
    log = trace.read_text()
    try:
        report = check_bigi(log, game, frame, pcm, require_captures, playback)
    except ValueError as error:
        raise ValueError(f"{trace}: {error}") from error
    report["bigi_sha256"] = sha256((game / BIGI).read_bytes()).hexdigest()
    if play_animation:
        state = bytes.fromhex(report["start_state_hex"])
        if state[0xcb:0xcf] != b"\0" * 4:
            raise ValueError(f"{trace}: BIGI did not take the natural completion branch")
        report["full_timing"] = full_timing(log, video, full_pcm)
        report["c_copy_events"] = re.findall(r"^bigi_copy_c=(in|out)$", log, re.MULTILINE)
    if playback:
        audio = full_pcm.read_bytes()
        playback_line = (f"alsa_output=device=default format=U8 channels=1 rate={RATE} "
                         f"submitted={len(audio)} accepted={len(audio)} sample_hash={byte_hash(audio):x} "
                         "underruns=0 dropped=0")
        if playback_line not in log.splitlines():
            raise ValueError(f"the complete BIGI PCM stream did not reach ALSA; inspect {trace}")
        report["playback"] = playback_line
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
                        help="capture the full video timeline and Sound Blaster stream")
    parser.add_argument("--playback", action="store_true",
                        help="use --play on X11 and verify delivery to an isolated ALSA null device")
    args = parser.parse_args()
    if args.playback:
        args.play_animation = True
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
        if candidate is not None:
            original = (game / BIGI).read_bytes()
            expected, offsets = build(original)
            if candidate != expected:
                parser.error("candidate must match the locally built BIGI copy patch")
        reference = run_variant(game, output / "reference", setup_config, args.require_captures,
                                args.play_animation, args.playback)
        report = {"bundle_sha256": bundle_hash, "runner_sha256": runner_hash,
                  "setup_config_sha256": sha256(setup_config).hexdigest(), "reference": reference}
        if candidate is not None:
            (game / BIGI).write_bytes(candidate)
            replacement = run_variant(game, output / "candidate", setup_config,
                                      args.require_captures, args.play_animation, args.playback)
            report["same_bigi_binary"] = reference["bigi_sha256"] == replacement["bigi_sha256"]
            report["candidate"] = replacement
            report["patches"] = [{"offset": offset, "before_hex": ORIGINAL_COPY.hex(), "after_hex": C_COPY.hex()}
                                 for offset in offsets]

    report_path = output / ("reference.json" if candidate is None else "comparison.json")
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    if candidate is not None:
        for observation in ("vga_frames", "dma_sample_fnv1a32", "captures", "dma_transferred_bytes",
                            "start_state_hex", "start_rgb_fnv1a32"):
            if reference[observation] != replacement[observation]:
                raise ValueError(f"BIGI differs at {observation}; see {report_path}")
        if args.play_animation:
            if reference["c_copy_events"] or replacement["c_copy_events"] != ["in", "out"]:
                raise ValueError("expected both C state-copy sites to run only in the candidate")
            for name in ("bigi-video.bin", "bigi-full.u8"):
                if not cmp(output / "reference" / name, output / "candidate" / name, shallow=False):
                    raise ValueError(f"full BIGI {name} differs; see {report_path}")
            if reference["full_timing"] != replacement["full_timing"]:
                raise ValueError("BIGI video/PCM duration differs")
            print("PASS: complete BIGI video timeline and Sound Blaster stream match byte for byte")
            if args.playback:
                print("PASS: all BIGI samples reached the ALSA test device on both runs")
    sound = "exact guest DMA sample" if reference["captures"]["pcm"] else "guest DMA sample hash"
    print(f"PASS: BIGI assets, VGA checkpoints, {sound}, DOS exit 0, and the START menu")


if __name__ == "__main__":
    main()
