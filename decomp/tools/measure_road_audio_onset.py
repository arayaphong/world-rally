#!/usr/bin/env python3
"""Measure ROAD's first audible output relative to its first frame in DOSBox AVI."""

import argparse
from array import array
from fractions import Fraction
from hashlib import file_digest
import json
from pathlib import Path
import subprocess
import sys

WIDTH, HEIGHT = 320, 200
FRAME_BYTES = WIDTH * HEIGHT * 3
BLACK_FRAME = bytes(FRAME_BYTES)
THRESHOLD = 32


def ffmpeg(clip, *arguments):
    return subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", clip, *arguments])


def measure(clip, ready_frame):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", clip,
    ]))["streams"]
    video = next(stream for stream in streams if stream["codec_type"] == "video")
    audio = next(stream for stream in streams if stream["codec_type"] == "audio")
    if ((video["codec_name"], video["width"], video["height"]) != ("zmbv", WIDTH, HEIGHT)
            or audio["codec_name"] != "pcm_s16le" or audio["channels"] != 2
            or any(Fraction(stream["start_time"]) != 0 for stream in (video, audio))):
        raise ValueError(f"Expected a DOSBox AVI with coincident VGA and stereo PCM time origins: {clip}")
    frame_rate = Fraction(video["avg_frame_rate"])
    sample_rate = int(audio["sample_rate"])
    start = max(0, ready_frame - int(3 * frame_rate))
    raw = ffmpeg(clip, "-map", "0:v:0", "-vf", f"select=between(n\\,{start}\\,{ready_frame})",
                 "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-")
    if len(raw) != (ready_frame - start + 1) * FRAME_BYTES:
        raise ValueError(f"Incomplete VGA window in {clip}")
    last_black = max((i for i in range(ready_frame - start)
                      if raw[i * FRAME_BYTES:(i + 1) * FRAME_BYTES] == BLACK_FRAME), default=-1)
    if last_black < 4 or raw[(last_black - 4) * FRAME_BYTES:(last_black + 1) * FRAME_BYTES] != BLACK_FRAME * 5:
        raise ValueError(f"No sustained blackout before the Scotland checkpoint in {clip}")
    road_frame = start + last_black + 1
    video_time = road_frame / frame_rate

    pcm = array("h", ffmpeg(clip, "-map", "0:a:0", "-c:a", "pcm_s16le", "-f", "s16le", "-"))
    if sys.byteorder != "little":
        pcm.byteswap()
    start_sample = max(0, int((video_time - Fraction(1, 2)) * sample_rate))
    stop_sample = min(len(pcm) // 2, int((video_time + 2) * sample_rate))
    peak = [max(abs(pcm[2 * i]), abs(pcm[2 * i + 1])) for i in range(start_sample, stop_sample)]
    onset = next((i for i, sample in enumerate(peak) if sample >= THRESHOLD), None)
    quiet = sample_rate // 4
    sustain = sample_rate // 20
    if onset is None or onset < quiet or sum(s >= THRESHOLD for s in peak[onset:onset + sustain]) < sustain // 2:
        raise ValueError(f"No sustained audio onset after a quiet interval in {clip}")
    sample = start_sample + onset
    with clip.open("rb") as source:
        clip_hash = file_digest(source, "sha256").hexdigest()
    return {
        "avi_sha256": clip_hash, "video_refresh_ms": float(1000 / frame_rate),
        "first_road_frame": road_frame, "first_road_video_seconds": float(video_time),
        "audio_sample_rate": sample_rate, "first_audio_sample": sample,
        "first_audio_seconds": sample / sample_rate,
        "audio_after_first_road_frame_ms": float(1000 * (Fraction(sample, sample_rate) - video_time)),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("captures", type=Path, nargs="+", help="directories from check_road_entry_dosbox.py")
    args = parser.parse_args()
    measurements = {}
    for capture in args.captures:
        comparison = json.loads((capture / "comparison.json").read_text())
        ready = json.loads((capture / "ready-compare.json").read_text())
        pair = {}
        for name in ("reference", "rebuilt"):
            case = comparison[name]
            clip = capture / case.get("directory", name) / case["dosbox_avi"][0]
            pair[name] = measure(clip, ready[name]["frame_index"])
            pair[name]["entry_sha256"] = case["road_sha256"]
        delay = "audio_after_first_road_frame_ms"
        pair["entry_minus_reference_ms"] = pair["rebuilt"][delay] - pair["reference"][delay]
        measurements[str(capture)] = pair
    print(json.dumps({"pcm_threshold_s16": THRESHOLD, "measurements": measurements}, indent=2))


if __name__ == "__main__":
    main()
