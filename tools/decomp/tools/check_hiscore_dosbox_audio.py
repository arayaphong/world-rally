#!/usr/bin/env python3
"""Compare High Scores music and its VGA-relative timing in native DOSBox capture."""

import argparse
from array import array
from fractions import Fraction
from hashlib import sha256
import json
from math import sqrt
import os
from pathlib import Path
from shutil import copyfile
import struct
import subprocess
import sys

from PIL import Image

from check_boink_dosbox_timeline import AUDIO_THRESHOLD, RGB_FRAME_BYTES, Timeline, compare_audio, ffmpeg
from check_hiscore_dosbox import (HISCORE, HISCORE_FILES, RALLY, REFERENCE_SHA256, SCORE, SOUND_CONFIG,
                                 assemble, rally_probe, read_scene_symbols, scene_probe_sites, start_fixture,
                                 varied_scores)
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le


TRACK = HISCORE_FILES[-1]
CALLS = {0x22c2d: "start", 0x22d09: "fade", 0x22d0e: "stop", 0x4e715: "update"}
MARKERS = {"start": b"\xff\x00\xff", "fade": b"\x00\xff\xff", "stop": b"\xff\xff\x00"}
MARKER_BYTES = 8 * 3


def guest_music_probe(source, work, scene_symbols):
    layout = load_le(source)
    sites = scene_probe_sites(layout, work, CALLS, scene_symbols)
    targets = {}
    for legacy, site in sites.items():
        opcode, displacement = struct.unpack_from("<Bi", layout.image, site)
        if opcode not in (0xe8, 0xe9):
            raise ValueError(f"Expected a CALL or JMP at {site:#x}")
        targets[f"original_{CALLS[legacy]}"] = site + 5 + displacement
    offset = layout.file_backed_bytes
    defines = ("C_DISPATCH=1",) if scene_symbols is not None else ()
    payload, symbols = assemble("hiscore_music_probe.S", "music-probe", work, offset, targets, defines=defines)
    edits = [(layout.data_file_offset + site, layout.image[site:site + 5].hex(),
              branch(layout.image[site:site + 1], site, offset + symbols[f"music_probe_{CALLS[legacy]}"]))
             for legacy, site in sites.items()]
    patched, _ = patch_road(source, layout, edits)
    return append_payload(patched, payload)[0]


def capture(game, dosbox, work, source, *, missing=False, scene_symbols=None):
    work.mkdir(parents=True)
    start_fixture(game, work)
    for name in HISCORE_FILES[1:]:
        if missing and name == TRACK:
            continue
        dst = work / name
        dst.parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / name, dst)
    (work / HISCORE).parent.mkdir(exist_ok=True)
    (work / HISCORE).write_bytes(guest_music_probe(source, work, scene_symbols))
    (work / SCORE).write_bytes(varied_scores())
    rally = work / RALLY
    rally.write_bytes(rally_probe(rally.read_bytes(), work, False, capture_hiscore_audio=True))
    lines = (r"cd \WorldRal", "config -avistart", "rally.exe", "config -avistop")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(lines) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in (*SOUND_CONFIG, "core=dynamic", "blocksize=1024", "prebuffer=40",
                    f"capture_dir={work / 'capture'}"):
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="disk",
               SDL_DISKAUDIOFILE=str(work / "sdl-audio.f32"))
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT,
                       check=True, timeout=35)
    clips = list((work / "capture").glob("*.avi"))
    log = (work / "dosbox.log").read_text()
    if (len(clips) != 1 or (work / "CHILD.OUT").read_bytes() != b"\0\0\1" or
            "Illegal read" in log or "Illegal write" in log):
        raise ValueError(f"{work}: incomplete capture or unsuccessful RALLY return")
    return clips[0]


def analyze(clip):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", clip,
    ]))["streams"]
    video = next(stream for stream in streams if stream["codec_type"] == "video")
    pcm = next(stream for stream in streams if stream["codec_type"] == "audio")
    if (video["codec_name"], video["width"], video["height"], pcm["channels"]) != ("zmbv", 320, 200, 2):
        raise ValueError(f"{clip}: expected native VGA and stereo PCM")
    rgb = ffmpeg(clip, "-map", "0:v:0", "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-")
    if not rgb or len(rgb) % RGB_FRAME_BYTES:
        raise ValueError(f"{clip}: incomplete VGA frames")
    frames = [rgb[i:i + RGB_FRAME_BYTES] for i in range(0, len(rgb), RGB_FRAME_BYTES)]
    blank = bytes(RGB_FRAME_BYTES - MARKER_BYTES)
    lit = [i for i, frame in enumerate(frames) if frame[:-MARKER_BYTES] != blank]
    markers = {name: next((i for i, frame in enumerate(frames) if frame[-MARKER_BYTES:] == 8 * color), None)
               for name, color in MARKERS.items()}
    if (not lit or None in markers.values() or
            not markers["start"] < lit[0] <= lit[-1] <= markers["fade"] < markers["stop"] or
            len(frames) - markers["stop"] < 24):
        raise ValueError(f"{clip}: missing VGA landmarks. Markers: {markers}, visible: {lit[:1] + lit[-1:]}")
    checkpoint = (lit[0] + lit[-1]) // 2
    Image.frombytes("RGB", (320, 200), frames[checkpoint]).save(clip.parents[1] / "hiscore.png")
    samples = array("h", ffmpeg(clip, "-map", "0:a:0", "-c:a", "pcm_s16le", "-f", "s16le", "-"))
    if sys.byteorder != "little":
        samples.byteswap()
    if not samples or len(samples) % 2:
        raise ValueError(f"{clip}: incomplete stereo PCM")
    rate = int(pcm["sample_rate"])
    stereo = list(zip(samples[::2], samples[1::2]))
    mono = [0.5 * (left + right) for left, right in stereo]
    active = [i for i, (left, right) in enumerate(stereo) if max(abs(left), abs(right)) > AUDIO_THRESHOLD]
    first, last = (active[0], active[-1]) if active else (None, None)
    if active and len(mono) - last < rate // 5:
        raise ValueError(f"{clip}: record at least 200 ms below the stop threshold")
    digest = sha256(samples[2 * first:2 * (last + 1)].tobytes()).hexdigest() if active else None
    video_rate = Fraction(video["r_frame_rate"])
    timeline = Timeline(video_rate, lit[0], lit[0], markers["stop"], [], [], rate, first, last, digest, mono)
    # Per-10 ms RMS near the end preserves the PCM fade and settling evidence.
    envelope = []
    if active:
        black_sample = round((lit[-1] + 1) / video_rate * rate)
        for offset_ms in range(-100, 1300, 10):
            offset = black_sample + offset_ms * rate // 1000
            levels = mono[offset:offset + rate // 100]
            if levels:
                envelope.append(round(sqrt(sum(value * value for value in levels) / len(levels)), 2))
    timing_frames = {"start_before_first_lit": lit[0] - markers["start"],
                     "fade_after_first_black": markers["fade"] - lit[-1] - 1,
                     "fade_to_stop": markers["stop"] - markers["fade"]}
    report = {"video_rate": str(video_rate), "first_lit_frame": lit[0], "first_black_after_fade": lit[-1] + 1,
              "guest_audio_marker_frames": markers, "guest_timing_frames": timing_frames,
              "checkpoint_frame": checkpoint, "checkpoint_rgb_sha256": sha256(frames[checkpoint]).hexdigest(),
              "audio_rate": rate, "first_pcm_sample": first, "last_pcm_sample": last,
              "active_pcm_sha256": digest, "samples": len(mono), "peak_pcm": max(map(abs, samples)),
              "first_envelope_offset_from_black_ms": -100, "envelope_step_ms": 10, "mono_rms_envelope": envelope}
    return timeline, report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = map(Path.resolve, (args.game, args.dosbox, args.candidate, args.output))
    reference = (game / HISCORE).read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        parser.error("Expected the prepared WAV HISCORE.EXE")
    rebuilt = candidate.read_bytes()
    scene_symbols = read_scene_symbols(candidate, rebuilt)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "track16_sha256": sha256((game / TRACK).read_bytes()).hexdigest(), "pcm_threshold": AUDIO_THRESHOLD,
              "pcm_timing_landmarks": {"start": "first visible VGA frame", "end": "guest stop return marker"},
              "runs": {}}
    timelines = {}
    for label, source in (("reference", reference), ("repeat", reference), ("candidate", rebuilt), ("missing", rebuilt)):
        clip = capture(game, dosbox, output / label, source, missing=label == "missing",
                       scene_symbols=scene_symbols if label in ("candidate", "missing") else None)
        timelines[label], metrics = analyze(clip)
        report["runs"][label] = {"hiscore_sha256": sha256(source).hexdigest(), **metrics}
    for label in ("repeat", "candidate"):
        report[label] = compare_audio(timelines["reference"], timelines[label])
    path = output / "report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if report["runs"]["missing"]["peak_pcm"] != 0:
        raise ValueError(f"PCM present without TRACK16.WAV. See {path}")
    for label in ("repeat", "candidate"):
        comparison = report[label]
        guest = report["runs"][label]["guest_timing_frames"]
        baseline = report["runs"]["reference"]["guest_timing_frames"]
        good_windows = sum((window["correlation"] or 0) >= 0.99 for window in comparison.get("waveform_windows", ()))
        if (not comparison["signal_present_in_both"] or
                any(abs(guest[key] - baseline[key]) > 1 for key in baseline) or good_windows < 2):
            raise ValueError(f"{label}: audio waveform or start–stop timing differs. See {path}")
    print(f"PASS High Scores stereo PCM and VGA timing: {path}")


if __name__ == "__main__":
    main()
