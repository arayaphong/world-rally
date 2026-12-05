#!/usr/bin/env python3
"""Compare BOINK's original and rebuilt scene using DOSBox's native AVI capture."""

import argparse
from array import array
import csv
from dataclasses import dataclass
from difflib import SequenceMatcher
from fractions import Fraction
from hashlib import sha256
from itertools import takewhile
import json
from math import sqrt
from pathlib import Path
import subprocess
import sys

sys.dont_write_bytecode = True
from check_boink_audio_modes import CARDS, DECOMP, PREVIOUS_REFERENCE, TRACKER_VALID, build, observe


WIDTH, HEIGHT = 320, 200
RGB_FRAME_BYTES = WIDTH * HEIGHT * 3
AUDIO_THRESHOLD = 32


@dataclass
class Timeline:
    video_rate: Fraction
    first_visible_frame: int
    first_frame: int
    last_frame: int
    hashes: list[str]
    frame_events: list[int]
    audio_rate: int
    first_sample: int | None
    last_sample: int | None
    active_pcm_sha256: str | None
    audio: list[float]


def ffmpeg(clip, *args):
    return subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", clip, *args])


def read_timeline(clip, frame_path, output):
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", clip,
    ]))["streams"]
    video = next(stream for stream in streams if stream["codec_type"] == "video")
    audio = next(stream for stream in streams if stream["codec_type"] == "audio")
    if video["codec_name"] != "zmbv" or (video["width"], video["height"]) != (WIDTH, HEIGHT):
        raise ValueError("expected the DOSBox ZMBV 320x200 capture")
    rgb = ffmpeg(clip, "-map", "0:v:0", "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-")
    if not rgb or len(rgb) % RGB_FRAME_BYTES:
        raise ValueError("incomplete video capture")
    frames = memoryview(rgb)
    hashes = [sha256(frames[i:i + RGB_FRAME_BYTES]).hexdigest() for i in range(0, len(rgb), RGB_FRAME_BYTES)]
    blank = sha256(bytes(RGB_FRAME_BYTES)).hexdigest()
    first = next((i for i, digest in enumerate(hashes) if digest != blank), None)
    # The DOS probe also reads the completed frame from VGA and the hardware DAC.
    raw = frame_path.read_bytes()
    if len(raw) != 768 + WIDTH * HEIGHT:
        raise ValueError("missing VGA handoff checkpoint")
    dac = bytes((v * 255 + 31) // 63 for v in raw[:768])
    colors = [dac[i:i + 3] for i in range(0, 768, 3)]
    last_hash = sha256(b"".join(colors[index] for index in raw[768:])).hexdigest()
    if first is None or hashes[-1] != last_hash:
        raise ValueError("AVI did not end at the DOS probe's VGA checkpoint")
    first_visible_frame = first
    last = len(hashes) - sum(1 for _ in takewhile(lambda h: h == last_hash, reversed(hashes)))
    events = [i for i in range(first, last + 1) if i == first or hashes[i] != hashes[i - 1]]
    partial_first_raster = None
    if len(events) > 1 and events[1] == first + 1:
        row_bytes = WIDTH * 3
        a, b = first * RGB_FRAME_BYTES, events[1] * RGB_FRAME_BYTES
        if (frames[a:a + row_bytes] == bytes(row_bytes) and
                frames[b:b + row_bytes] != bytes(row_bytes) and
                frames[a + row_bytes:a + RGB_FRAME_BYTES] == frames[b + row_bytes:b + RGB_FRAME_BYTES]):
            # A capture can begin on the refresh that still has a black top scanline.
            # The next refresh contains the same image with that scanline completed.
            partial_first_raster = {"video_frame": first, "first_complete_frame": events[1],
                                    "rgb_sha256": hashes[first]}
            events.pop(0)
            first = events[0]
    with (output / "capture-frames.csv").open("w", newline="") as file:
        writer = csv.writer(file)
        writer.writerow(("video_frame", "rgb_sha256"))
        writer.writerows(enumerate(hashes))
    if partial_first_raster:
        (output / "partial-first-raster.json").write_text(json.dumps(partial_first_raster, indent=2) + "\n")
    middle = events[len(events) // 2] * RGB_FRAME_BYTES
    (output / "boink-mid.ppm").write_bytes(b"P6\n320 200\n255\n" + frames[middle:middle + RGB_FRAME_BYTES].tobytes())
    samples = array("h")
    samples.frombytes(ffmpeg(clip, "-map", "0:a:0", "-c:a", "pcm_s16le", "-f", "s16le", "-"))
    if sys.byteorder != "little":
        samples.byteswap()
    channels = audio["channels"]
    if channels != 2 or len(samples) % channels:
        raise ValueError("expected stereo PCM in the DOSBox AVI")
    mono = [0.5 * (a + b) for a, b in zip(samples[::2], samples[1::2])]
    active = [i for i, (a, b) in enumerate(zip(samples[::2], samples[1::2]))
              if max(abs(a), abs(b)) > AUDIO_THRESHOLD]
    active_pcm = sha256(samples[active[0] * channels:(active[-1] + 1) * channels].tobytes()).hexdigest() if active else None
    return Timeline(Fraction(video["r_frame_rate"]), first_visible_frame, first, last, hashes, events,
                    int(audio["sample_rate"]), active[0] if active else None, active[-1] if active else None,
                    active_pcm, mono)


def compare_audio(reference, rebuilt):
    if reference.first_sample is None or rebuilt.first_sample is None:
        return {"signal_present_in_both": False,
                "both_silent": reference.first_sample is None and rebuilt.first_sample is None}
    if reference.audio_rate != rebuilt.audio_rate:
        raise ValueError("DOSBox audio capture sample rates differ")
    rate = reference.audio_rate

    def timings(clip):
        onset_ms = 1000 * (clip.first_sample / rate - clip.first_visible_frame / float(clip.video_rate))
        end_ms = 1000 * (clip.last_sample / rate - clip.last_frame / float(clip.video_rate))
        span_ms = 1000 * (clip.last_sample - clip.first_sample + 1) / rate
        return {"onset_from_first_video_ms": onset_ms, "end_from_last_video_ms": end_ms, "span_ms": span_ms}

    def correlation_window(offset_ms):
        # Use short decimated waveform windows to measure drift independently of mixer gain.
        offset = offset_ms * rate // 1000
        stride = 8
        count = rate // 10
        a0 = reference.first_sample + offset
        b0 = rebuilt.first_sample + offset
        original = reference.audio[a0:a0 + count:stride]
        magnitude = sqrt(sum(a * a for a in original))
        if len(original) < count // stride or magnitude == 0:
            return {"offset_ms": offset_ms, "correlation": None, "lag_ms": None}
        max_shift = rate // 20

        def score_at(shift):
            start = b0 + shift
            if start < 0 or start + count > len(rebuilt.audio):
                return -1.0
            candidate = rebuilt.audio[start:start + count:stride]
            candidate_magnitude = sqrt(sum(b * b for b in candidate))
            if candidate_magnitude == 0:
                return -1.0
            return sum(a * b for a, b in zip(original, candidate)) / (magnitude * candidate_magnitude)

        coarse = range(-max_shift, max_shift + 1, stride)
        best_shift = max(coarse, key=score_at)
        fine = range(max(-max_shift, best_shift - stride + 1), min(max_shift, best_shift + stride - 1) + 1)
        best_shift = max(fine, key=score_at)
        best = score_at(best_shift)
        return {"offset_ms": offset_ms, "correlation": max(0, min(1, best)), "lag_ms": 1000 * best_shift / rate}

    timing_reference, timing_rebuilt = timings(reference), timings(rebuilt)
    return {"signal_present_in_both": True, "sample_rate": rate,
            "reference_timing": timing_reference, "rebuilt_timing": timing_rebuilt,
            "timing_delta_ms": {key: timing_rebuilt[key] - timing_reference[key] for key in timing_reference},
            "exact_pcm_after_audio_onset": reference.active_pcm_sha256 == rebuilt.active_pcm_sha256,
            "waveform_windows": [correlation_window(offset) for offset in (200, 600, 1000, 1400)]}


def compare(reference, rebuilt):
    a = [reference.hashes[i] for i in reference.frame_events]
    b = [rebuilt.hashes[i] for i in rebuilt.frame_events]
    blocks = SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks()
    matched = [(block.a + i, block.b + i) for block in blocks for i in range(block.size)]
    skew = [(rebuilt.frame_events[j] - rebuilt.first_frame) - (reference.frame_events[i] - reference.first_frame)
            for i, j in matched]
    if rebuilt.video_rate != reference.video_rate:
        raise ValueError("DOSBox capture retrace rates differ")
    return {"video_rate_hz": float(reference.video_rate), "reference_distinct_frame_events": len(a),
            "rebuilt_distinct_frame_events": len(b), "matching_frame_events_in_order": len(matched),
            "exact_distinct_frame_sequence": a == b,
            "maximum_matching_event_skew_frames": max(map(abs, skew), default=None),
            "final_frame_matches": a[-1] == b[-1],
            "audio": compare_audio(reference, rebuilt)}


def compare_with_repeatability(result, baselines):
    """Keep pixel exactness, temporal resolution, and waveform parity separate."""
    differences = []
    if not result["exact_distinct_frame_sequence"]:
        differences.append("distinct_vga_frames")
    if not result["final_frame_matches"]:
        differences.append("final_vga_frame")
    frame_jitter = max((b["maximum_matching_event_skew_frames"] or 0 for b in baselines), default=0)
    # DOSBox AVI samples the displayed image at VGA refresh intervals. Allow
    # one interval of capture quantization beyond the original's measured spread.
    if (result["maximum_matching_event_skew_frames"] or 0) > frame_jitter + 1:
        differences.append("video_event_timing")
    audio = result["audio"]
    if not audio["signal_present_in_both"]:
        if not audio["both_silent"]:
            differences.append("audio_signal_presence")
        return differences

    audio_baselines = [b["audio"] for b in baselines if b["audio"]["signal_present_in_both"]]
    frame_ms = 1000 / result["video_rate_hz"]
    for metric, value in audio["timing_delta_ms"].items():
        observed = max((abs(b["timing_delta_ms"][metric]) for b in audio_baselines), default=0)
        if abs(value) > observed + frame_ms:
            differences.append(metric)
    if not audio_baselines:
        if not audio["exact_pcm_after_audio_onset"]:
            differences.append("audio_waveform_repeatability_unmeasured")
        return differences
    for i, window in enumerate(audio["waveform_windows"]):
        original_scores = [b["waveform_windows"][i]["correlation"] for b in audio_baselines
                           if b["waveform_windows"][i]["correlation"] is not None]
        if original_scores and (window["correlation"] is None or window["correlation"] < min(original_scores) - 1e-8):
            differences.append(f"audio_waveform_{window['offset_ms']}ms")
    return differences


def capture_timeline(dosbox, game, executable, probe, state, card, tracker, dest, capture_buffer):
    run = observe(dosbox, game, executable, probe, state, card, tracker, None, dest, capture_video=True,
                  capture_buffer=capture_buffer)
    if run["dos_exit"] != 0 or run["dosbox_exit"] != 0:
        return run, None
    clips = sorted((dest / "capture").glob("*.avi"))
    if len(clips) != 1:
        run["capture_error"] = f"expected one AVI, got {len(clips)}"
        return run, None
    try:
        timeline = read_timeline(clips[0], dest / "FRAME.BIN", dest)
    except (ValueError, subprocess.CalledProcessError) as failure:
        run["capture_error"] = str(failure)
        return run, None
    run["active_pcm_sha256"] = timeline.active_pcm_sha256
    partial_raster = dest / "partial-first-raster.json"
    if partial_raster.is_file():
        run["partial_first_raster"] = json.loads(partial_raster.read_text())
    return run, timeline


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "rebuilt", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--cards", nargs="+", choices=CARDS, default=list(CARDS))
    parser.add_argument("--reference-runs", type=int, default=2)
    parser.add_argument("--valid-tracker", action="store_true", help="also capture the E91 MOD fixture")
    parser.add_argument("--waveform-diagnostic", action="store_true",
                        help="record waveform differences separately from pass/fail")
    parser.add_argument("--capture-buffer", nargs=2, type=int, metavar=("BLOCKSIZE", "PREBUFFER_MS"),
                        help="use these DOSBox mixer buffer settings for both sides")
    args = parser.parse_args()
    if args.reference_runs < 1:
        parser.error("--reference-runs must be positive")
    game, dosbox, rebuilt, out = (p.resolve() for p in (args.game, args.dosbox, args.rebuilt, args.output))
    out.mkdir()
    original = game / "WorldRal/GO/BOINK.EXE"
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    versions = {label: sha256(path.read_bytes()).hexdigest()
                for label, path in (("reference", original), ("rebuilt", rebuilt))}
    summary = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
               "executables": versions, "capture_buffer": args.capture_buffer,
               "waveform_diagnostic": args.waveform_diagnostic, "onset_anchor": "first_visible_frame",
               "cases": {}, "differences": {}}
    cases = [(card, card, 0) for card in args.cards]
    if args.valid_tracker:
        cases.extend((f"{card}-valid-tracker", card, TRACKER_VALID) for card in args.cards if card != "none")
    for case, card, tracker in cases:
        report = {"runs": {}, "reference_repeatability": [], "rebuilt_comparisons": []}
        summary["cases"][case] = report
        timelines = {}
        variants = [(f"reference-{i + 1}", original) for i in range(args.reference_runs)] + [("rebuilt", rebuilt)]
        for side, executable in variants:
            run, timeline = capture_timeline(dosbox, game, executable, probe, state, card, tracker,
                                             out / case / side, args.capture_buffer)
            report["runs"][side] = run
            if timeline is None and side.startswith("reference-"):
                retry = side + "-retry"
                run, timeline = capture_timeline(dosbox, game, original, probe, state, card, tracker,
                                                 out / case / retry, args.capture_buffer)
                report["runs"][retry] = run
                side = retry
            if timeline is not None:
                timelines[side] = timeline
        references = [side for side in timelines if side.startswith("reference-")]
        if not references or "rebuilt" not in timelines:
            summary["differences"][case] = ["incomplete_dosbox_avi"]
            continue
        for other in references[1:]:
            report["reference_repeatability"].append({"original_run": other,
                **compare(timelines[references[0]], timelines[other])})
        for side in references:
            comparison = compare(timelines[side], timelines["rebuilt"])
            differences = compare_with_repeatability(comparison, report["reference_repeatability"])
            if args.waveform_diagnostic:
                comparison["waveform_differences"] = [name for name in differences if name.startswith("audio_waveform_")]
                differences = [name for name in differences if not name.startswith("audio_waveform_")]
            ref, candidate = report["runs"][side], report["runs"]["rebuilt"]
            differences.extend(key for key in ("console", "vga_handoff_sha256", "wav_error") if ref[key] != candidate[key])
            if candidate["invalid_memory"]:
                differences.append("rebuilt_invalid_memory")
            report["rebuilt_comparisons"].append({"original_run": side, **comparison, "differences": differences})
        if all(item["differences"] for item in report["rebuilt_comparisons"]):
            summary["differences"][case] = {
                item["original_run"]: item["differences"] for item in report["rebuilt_comparisons"]
            }
    path = out / "timeline.json"
    path.write_text(json.dumps(summary, indent=2) + "\n")
    print(path)
    if summary["differences"]:
        raise SystemExit(f"Unresolved DOSBox A/V parity: {', '.join(summary['differences'])}")


if __name__ == "__main__":
    main()
