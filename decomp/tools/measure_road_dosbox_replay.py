#!/usr/bin/env python3
"""Measure isolated ROAD audio cues and driving checkpoints from DOSBox AVI."""

import argparse
from array import array
from fractions import Fraction
from hashlib import file_digest, sha256
import json
from math import sqrt
from operator import mul
from pathlib import Path
from statistics import median
import subprocess
import sys

from PIL import Image

from measure_road_audio_onset import FRAME_BYTES, THRESHOLD, WIDTH, HEIGHT, ffmpeg


EVIDENCE = Path(__file__).resolve().parents[2] / "IMPLEMENTATION_LOG/evidence"
READY = EVIDENCE / "2026-12-06-road-c-entry/scotland-ready.png"
LAP_ONE = EVIDENCE / "2026-12-05-road-dosbox-baseline/scotland-driving.png"
SEGMENTS = ((7, 177), (13, 181), (13, 188), (7, 190), (2, 188), (2, 181), (7, 183))
DIGITS = {frozenset("abcdef"): 0, frozenset("bc"): 1, frozenset("abdeg"): 2,
          frozenset("abcdg"): 3, frozenset("bcfg"): 4, frozenset("acdfg"): 5,
          frozenset("acdefg"): 6, frozenset("abc"): 7, frozenset("abcdefg"): 8,
          frozenset("abcdfg"): 9}
HUD_YELLOW = (255, 231, 49)
HUD_WHITE = (255, 243, 243)


def pixel(rgb, x, y):
    offset = (WIDTH * y + x) * 3
    return tuple(rgb[offset:offset + 3])


def speed(rgb):
    digits = []
    for left in (248, 264, 280):
        lit = frozenset(name for name, (x, y) in zip("abcdefg", SEGMENTS)
                        if pixel(rgb, left + x, y) == HUD_YELLOW)
        digit = DIGITS.get(lit)
        if digit is None:
            return None
        digits.append(digit)
    return digits[0] * 100 + digits[1] * 10 + digits[2]


def lap_digit(rgb):
    return tuple(pixel(rgb, x, y) == HUD_WHITE for y in range(84, 98) for x in range(24, 30))


def lights(rgb):
    colors = [pixel(rgb, x, 101) for x in (111, 143, 177, 209)]
    return tuple("red" if r >= 240 and r - g >= 20 and r - b >= 40 else
                 "green" if g >= 220 and g - r >= 40 and g - b >= 40 else "off" for r, g, b in colors)


def read_video(clip, frame_rate, ready, lap_one, work):
    first = None
    ready_frame = None
    lap_frame = None
    light_frames = {}
    speed_samples = []
    command = ["ffmpeg", "-nostdin", "-v", "error", "-i", clip, "-map", "0:v:0", "-fps_mode",
               "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    with subprocess.Popen(command, stdout=subprocess.PIPE) as runner:
        index = 0
        while rgb := runner.stdout.read(FRAME_BYTES):
            if len(rgb) != FRAME_BYTES:
                raise ValueError(f"Truncated ROAD frame in {clip}")
            at = index / frame_rate
            if first is None and any(rgb):
                first = at
            if first is not None:
                if ready_frame is None and rgb == ready:
                    ready_frame = at
                if 2 <= at - first <= 8:
                    state = lights(rgb)
                    for n, color in enumerate(("red", "red", "red", "green")):
                        expected = ("off",) * n + (color,) + ("off",) * (3 - n)
                        if state == expected:
                            light_frames.setdefault(n, at)
                if lap_frame is None and at - first > 6 and lap_digit(rgb) == lap_one:
                    lap_frame = at
                    if work.parent.name == "driving":
                        Image.frombytes("RGB", (WIDTH, HEIGHT), rgb).save(work / "first-lap.png")
                speed_samples.append((at, speed(rgb)))
            index += 1
        if runner.wait():
            raise ValueError(f"Could not decode ROAD video in {clip}")
    if first is None or set(light_frames) != set(range(4)):
        raise ValueError(f"Incomplete Scotland countdown in {clip}")
    return first, ready_frame, [light_frames[n] for n in range(4)], lap_frame, speed_samples


def read_pcm(clip):
    pcm = array("h", ffmpeg(clip, "-map", "0:a:0", "-c:a", "pcm_s16le", "-f", "s16le", "-"))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm


def first_signal(pcm, rate):
    return next(i / rate for i in range(len(pcm) // 2)
                if max(abs(pcm[2 * i]), abs(pcm[2 * i + 1])) >= THRESHOLD)


def cue_bursts(pcm, rate):
    chunk = rate // 100 * 2
    bursts = []
    for index in range(len(pcm) // chunk):
        block = pcm[index * chunk:(index + 1) * chunk]
        if sum(s * s for s in block) <= chunk * THRESHOLD ** 2:
            continue
        if not bursts or index - bursts[-1][1] > 8:
            bursts.append([index, index])
        else:
            bursts[-1][1] = index
    # The muted fixture also exposes short transients. Retain them in the report
    # but use the four sustained countdown cues for matching with the four lamps.
    return [{"onset": start / 100, "duration": (end - start + 1) / 100} for start, end in bursts]


def music_alignment(root, pair, offsets=(1, 3, 6, 9, 12, 15)):
    rate = 2000
    audio = {}
    for name in ("reference", "rebuilt"):
        case = pair[name]
        clip = root / case["directory"] / case["dosbox_avi"][0]
        samples = array("h", ffmpeg(clip, "-map", "0:a:0", "-af", "highpass=f=150,lowpass=f=700",
                                    "-ac", "1", "-ar", str(rate), "-c:a", "pcm_s16le", "-f", "s16le", "-"))
        if sys.byteorder != "little":
            samples.byteswap()
        audio[name] = samples
    alignment = []
    for offset in offsets:
        ref_start = round((pair["reference"]["first_road_frame_seconds"] + offset) * rate)
        candidate_start = round((pair["rebuilt"]["first_road_frame_seconds"] + offset) * rate)
        count = rate // 2
        section = audio["reference"][ref_start:ref_start + count]
        mean = sum(section) / count
        centered = [sample - mean for sample in section]
        magnitude = sqrt(sum(sample * sample for sample in centered))
        if not magnitude:
            raise ValueError(f"Silent reference music window at +{offset}s")
        best_score, best_lag = -1, None
        for lag in range(-rate // 2, rate // 2 + 1):
            at = candidate_start + lag
            window = audio["rebuilt"][at:at + count]
            if at < 0 or len(window) != count:
                continue
            energy = sum(sample * sample for sample in window) - sum(window) ** 2 / count
            if energy > 0:
                score = sum(map(mul, centered, window)) / (magnitude * sqrt(energy))
                if score > best_score:
                    best_score, best_lag = score, lag
        if best_lag is None:
            raise ValueError(f"No audible candidate music window at +{offset}s")
        alignment.append({"seconds_after_first_frame": offset,
                          "entry_minus_reference_ms": 1000 * best_lag / rate, "correlation": best_score})
    return alignment


def capture_clock(clip):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", clip,
    ]))["streams"]
    video = next(info for info in streams if info["codec_type"] == "video")
    audio = next(info for info in streams if info["codec_type"] == "audio")
    if ((video["width"], video["height"], video["codec_name"]) != (WIDTH, HEIGHT, "zmbv")
            or (audio["channels"], audio["codec_name"]) != (2, "pcm_s16le")
            or any(Fraction(s["start_time"]) != 0 for s in (video, audio))):
        raise ValueError(f"Unexpected DOSBox capture clock or format in {clip}")
    return float(Fraction(video["avg_frame_rate"])), int(audio["sample_rate"])


def driving_result(speeds, onset, work, clip):
    def median_speed(start, stop):
        values = [value for at, value in speeds if onset + start <= at <= onset + stop and value is not None]
        return median(values) if values else None

    for name, seconds in (("before-brake", 14.6), ("after-brake", 16.8)):
        subprocess.run(["ffmpeg", "-v", "error", "-nostdin", "-y", "-i", clip, "-ss", str(onset + seconds),
                        "-frames:v", "1", work / f"{name}.png"], check=True)
    return {"idle_speed_kmh": median_speed(7, 7.8), "speed_before_brake_kmh": median_speed(14.3, 14.8),
            "speed_after_brake_kmh": median_speed(16.3, 16.8)}


def measure(root, mode, case, ready, lap_one):
    work = root / mode / case["directory"]
    clip = work / case["dosbox_avi"][0]
    frame_rate, rate = capture_clock(clip)
    first, ready_at, lamps, lap_at, speeds = read_video(clip, frame_rate, ready, lap_one, work)
    pcm = read_pcm(clip)
    onset = first_signal(pcm, rate)
    with clip.open("rb") as source:
        clip_hash = file_digest(source, "sha256").hexdigest()
    result = {
        **case, "avi_sha256": clip_hash, "vga_frame_ms": 1000 / frame_rate, "first_road_frame_seconds": first,
        "ready_frame_seconds": ready_at, "first_audio_seconds": onset, "audio_after_first_frame_ms": (onset - first) * 1000,
        "lap_one_seconds": lap_at, "countdown_lights_seconds": lamps,
    }
    if mode == "countdown":
        bursts = cue_bursts(pcm, rate)
        cues = [burst["onset"] for burst in bursts if burst["duration"] >= .20]
        if len(cues) != len(lamps):
            raise ValueError(f"Expected four sustained countdown cues in {clip}, got {cues}")
        result["audio_bursts"] = bursts
        result["cue_onsets_seconds"] = cues
        result["cue_after_light_ms"] = [(cue - lamp) * 1000 for cue, lamp in zip(cues, lamps)]
    if mode == "driving":
        result.update(driving_result(speeds, onset, work, clip))
    return result


def frame_bytes(path):
    with Image.open(path) as image:
        return image.convert("RGB").tobytes()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path)
    args = parser.parse_args()
    ready = frame_bytes(READY)
    lap_one = lap_digit(frame_bytes(LAP_ONE))
    results = {"ready_frame_rgb_sha256": sha256(ready).hexdigest(), "modes": {}}
    for mode in ("music", "countdown", "driving"):
        comparison = args.capture / mode / "comparison.json"
        if not comparison.exists():
            continue
        pair = json.loads(comparison.read_text())
        measured = {name: measure(args.capture, mode, case, ready, lap_one) for name, case in pair.items()}
        direct, c_entry = (measured[name] for name in ("reference", "rebuilt"))
        measured["entry_minus_reference_audio_onset_ms"] = (
            c_entry["audio_after_first_frame_ms"] - direct["audio_after_first_frame_ms"])
        if mode == "countdown":
            measured["entry_minus_reference_cue_relative_to_light_ms"] = [b - a for a, b in
                zip(direct["cue_after_light_ms"], c_entry["cue_after_light_ms"])]
            measured["entry_minus_reference_lamp_relative_to_first_frame_ms"] = [
                1000 * ((b - c_entry["first_road_frame_seconds"]) - (a - direct["first_road_frame_seconds"]))
                for a, b in zip(direct["countdown_lights_seconds"], c_entry["countdown_lights_seconds"])]
        if mode == "music":
            measured["music_alignment"] = music_alignment(args.capture / mode, measured)
        results["modes"][mode] = measured
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
