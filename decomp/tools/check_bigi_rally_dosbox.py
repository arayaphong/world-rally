#!/usr/bin/env python3
"""Compare natural completion and keyboard skip in the normal RALLY to BIGI to START route."""

import argparse
from array import array
from contextlib import ExitStack
from fractions import Fraction
import gzip
from hashlib import sha256
from itertools import groupby
import json
from math import sqrt
import os
from pathlib import Path
import shutil
import subprocess
import sys
from time import monotonic, sleep
import wave

from PIL import Image

sys.dont_write_bytecode = True
from build_bigi import REFERENCE_SHA256
from capture_phase_1_4 import (
    CONFIG, INTRO_MUSIC, OPENING, RALLY, START, digest, rally_observer,
    read_handoff, trace_matches, watch_assets, write_json,
)
from capture_road_dosbox_replay import RunnerWindow, dosbox_window

BIGI = "WorldRal/BIGI/BIGI.EXE"
INPUTS = ("WorldRal/ROOTS.DIR", "WorldRal/SETUP/SETUP.CFG", INTRO_MUSIC)
SKIP_AFTER_TRACK_SECONDS = 2.0


def capture(game, dosbox, binary, out, scenario):
    out.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", "--", game / "WorldRal", game / "wrf", out], check=True)
    observer = rally_observer(game / RALLY, out)
    shutil.copyfile(observer, out / RALLY)
    shutil.copyfile(binary, out / BIGI)
    cap = out / "capture"
    cap.mkdir()
    (out / "PLAY.BAT").write_bytes(b"cd \\WorldRal\r\nconfig -avistart\r\nautotype -w 4 enter\r\nrally.exe\r\nconfig -avistop\r\n")
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for option in (*CONFIG, f"capture_dir={cap}"):
        command.extend(("--set", option))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    reads, clips, keys = {}, {}, []
    window = None
    env = dict(os.environ, SDL_AUDIODRIVER="dummy",
               SDL_VIDEODRIVER="x11" if scenario == "skip" else "offscreen")
    watched = [BIGI, INTRO_MUSIC, START]
    watched += [p.relative_to(out).as_posix() for p in sorted((out / "wrf/BIGI").iterdir()) if p.is_file()]
    with ExitStack() as stack, watch_assets(out, watched) as events, (out / "dosbox.log").open("w") as log:
        epoch = monotonic()
        proc = subprocess.Popen(command, cwd=out, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while proc.poll() is None:
                elapsed = monotonic() - epoch
                for path in cap.glob("*.avi"):
                    clips.setdefault(path.name, elapsed)
                for name, event in events():
                    if event == "read":
                        reads.setdefault(name, elapsed)
                if INTRO_MUSIC in reads and scenario == "skip" and len(keys) < 2:
                    due = SKIP_AFTER_TRACK_SECONDS + (0.18 if keys else 0)
                    if elapsed >= reads[INTRO_MUSIC] + due:
                        if window is None:
                            window = stack.enter_context(RunnerWindow(dosbox_window(proc.pid)))
                        down = not keys
                        window.key("Return", down)
                        keys.append({"key": "Return", "pressed": down, "seconds": elapsed})
                if START in reads and elapsed > reads[START] + 1.2:
                    break
                if elapsed > 140:
                    raise TimeoutError(f"{out}: timed out, reads {reads}")
                sleep(.01)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    trace = read_handoff(out, OPENING)
    write_json(out / "handoff.json", trace)
    status = int.from_bytes(bytes.fromhex(trace[-1]["state_hex"])[0xcb:0xcf], "little")
    result = {"scenario": scenario, "reference_rally_sha256": digest(game / RALLY),
              "observed_rally_sha256": digest(out / RALLY), "bigi_sha256": digest(out / BIGI),
              "dosbox_sha256": digest(dosbox), "settings": CONFIG,
              "input_sha256": {p: digest(game / p) for p in INPUTS},
              "reads": reads, "clips": clips, "keys": keys, "skip_flag": status,
              "prelude_input": "autotype -w 4 enter (during FADE)"}
    write_json(out / "capture.json", result)
    if status != (scenario == "skip") or INTRO_MUSIC not in reads or START not in reads:
        raise ValueError(f"{out}: status={status} ({scenario}), reads={reads}, keys={keys}")
    print(f"{scenario} {out.name}: BIGI to START in {reads[START] - reads[BIGI]:.3f}s", flush=True)


SAMPLE_RATE = 48000
FRAME_BYTES = 320 * 200 * 3
CHECKPOINTS = {
    "skip": {"first-car": .55, "car-before-skip": 1.60},
    "complete": {"first-car": .55, "car-detail": 5.5, "flag": 9.5, "driver": 13.1,
                 "opponents": 18, "opponent-zoom": 20.9, "title-zoom": 23.2, "title": 24.8},
}


def analyze_capture(directory):
    report = json.loads((directory / "capture.json").read_text())
    report["batch"] = (directory / "PLAY.BAT").read_bytes().decode("ascii").splitlines()
    # Check the mounted data, including the art and every executable responsible for
    # the prelude. The post-SETUP configuration is the one BIGI actually observes.
    mounted = set(report["reads"]) - {BIGI}
    mounted.update((RALLY, "WorldRal/SETUP/SETUP.EXE", "WorldRal/LOGO/FADE.EXE",
                    "WorldRal/LOGO/SPLIT.EXE", *INPUTS))
    report["mounted_sha256"] = {p: digest(directory / p) for p in sorted(mounted)}
    if digest(directory / BIGI) != report["bigi_sha256"]:
        raise ValueError(f"{directory}: BIGI no longer matches its recording")
    (clip_name,) = report["clips"]
    clip = directory / "capture" / clip_name
    streams = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-show_streams", "-of", "json", clip]))["streams"]
    video = next(stream for stream in streams if stream["codec_type"] == "video")
    audio = next(stream for stream in streams if stream["codec_type"] == "audio")
    if (video["codec_name"], video["width"], video["height"]) != ("zmbv", 320, 200):
        raise ValueError(f"{clip}: expected DOSBox 320x200 capture")
    if (audio["codec_name"], audio["sample_rate"], audio["channels"]) != ("pcm_s16le", "48000", 2):
        raise ValueError(f"{clip}: expected stereo 48 kHz mixer capture")
    ffmpeg = ["ffmpeg", "-nostdin", "-v", "error", "-i", clip]
    stereo = subprocess.check_output([*ffmpeg, "-map", "0:a:0", "-f", "s16le", "-"])
    samples = array("h", subprocess.check_output([*ffmpeg, "-map", "0:a:0", "-ac", "1",
                      "-ar", str(SAMPLE_RATE), "-f", "s16le", "-"]))
    if sys.byteorder != "little":
        samples.byteswap()
    onset = next((i for i, sample in enumerate(samples) if abs(sample) > 32), None)
    if onset is None:
        raise ValueError(f"{clip}: silent mixer output")
    # Save an index of the native frames, independent of host time or screenshots.
    hashes = []
    with subprocess.Popen([*ffmpeg, "-map", "0:v:0", "-fps_mode", "passthrough",
                           "-pix_fmt", "rgb24", "-f", "rawvideo", "-"], stdout=subprocess.PIPE) as proc:
        while data := proc.stdout.read(FRAME_BYTES):
            if len(data) != FRAME_BYTES:
                raise ValueError(f"{clip}: incomplete frame")
            hashes.append(sha256(data).hexdigest())
        if proc.wait() != 0:
            raise ValueError(f"{clip}: video decoding failed")
    rate = float(Fraction(video["r_frame_rate"]))
    trace = json.loads((directory / "handoff.json").read_text())
    (directory / "frames.sha256").write_text("\n".join(hashes) + "\n")
    return {"clip": clip, "hashes": hashes, "samples": samples, "stereo": stereo, "rate": rate, "onset": onset, "trace": trace,
            "report": report, "bigi_bios_ticks": trace[-2]["bios_tick"] - trace[-3]["bios_tick"],
            "anchor": round(onset * rate / SAMPLE_RATE), "dir": directory}


def measure(reference, other):
    scenario = reference["report"]["scenario"]
    if scenario != other["report"]["scenario"] or reference["rate"] != other["rate"]:
        raise ValueError("Both captures must use the same scenario and video rate")
    rate = reference["rate"]
    a, b = reference["hashes"], other["hashes"]
    a0, b0 = reference["anchor"], other["anchor"]
    # Keep an eighth of a second clear of the handoff, which switches to START's image and music.
    scene_seconds = reference["report"]["reads"][START] - reference["report"]["reads"][INTRO_MUSIC]
    # The first loud sample occurs ~0.3 s after TRACK19 is read. Independently measure that
    # offset in each untrimmed AVI using the capture-open and inotify observations.
    anchor_after_read = reference["onset"] / SAMPLE_RATE - (
        reference["report"]["reads"][INTRO_MUSIC] - min(reference["report"]["clips"].values()))
    last = a0 + round((scene_seconds - anchor_after_read - .125) * rate)
    if not a0 < last < len(a):
        raise ValueError("Incomplete capture interval")
    groups = [(key, len(list(group))) for key, group in groupby(a[a0:last])]
    position, accepted, blank = 0, 0, sha256(bytes(FRAME_BYTES)).hexdigest()
    for key, length in groups:
        if key in b[max(0, b0 + position - 12):b0 + position + length + 12]:
            accepted += 1
        position += length
    frames = {}
    for name, seconds in CHECKPOINTS[scenario].items():
        at = a0 + round(seconds * rate)
        if at >= last:
            raise ValueError(f"Checkpoint {name} is outside BIGI")
        # A DOSBox refresh can sample a scrolling sprite a scanline earlier on repeat runs.
        # Search the same quarter-second checkpoint for complete, nonblank, pixel-exact frames.
        possibilities = []
        for i in sorted(range(at - 8, at + 9), key=lambda i: abs(i - at)):
            if a[i] == blank:
                continue
            delta = next((d for d in sorted(range(-12, 13), key=abs)
                          if 0 <= b0 + i - a0 + d < len(b) and b[b0 + i - a0 + d] == a[i]), None)
            if delta is not None:
                possibilities.append((i, delta))
        first, delta = possibilities[0] if possibilities else (at, None)
        frames[name] = {"reference_index": first, "other_index": None if delta is None else b0 + first - a0 + delta,
                        "rgb_sha256": a[first], "delta_frames": delta, "common_frames_in_window": len(possibilities)}
    windows = audio_windows(reference, other)
    # Compare *every stereo sample* from the first analysis window through the last.
    # The waveform measurements independently locate alignment; retain both hashes
    # even when host mixer buffering changes a short part of the uninterrupted track.
    start = round(windows[0]["seconds"] * SAMPLE_RATE)
    length = round((windows[-1]["seconds"] + .15) * SAMPLE_RATE) - start
    ref_start = start + reference["onset"]
    other_start = start + other["onset"] + windows[0]["lag_samples"]
    left = reference["stereo"][4 * ref_start:4 * (ref_start + length)]
    right = other["stereo"][4 * other_start:4 * (other_start + length)]
    if len(left) != 4 * length or len(right) != 4 * length:
        raise ValueError("Incomplete stereo capture")
    stereo_compare = {"sample_frames_per_channel": length, "duration_seconds": length / SAMPLE_RATE,
                      "reference_sha256": sha256(left).hexdigest(), "other_sha256": sha256(right).hexdigest(),
                      "identical": left == right}
    return {"reference_distinct_events": len(groups), "matched_events": accepted,
            "match_fraction": accepted / len(groups), "checkpoints": frames,
            "dos_bigi_duration_delta_ticks": other["bigi_bios_ticks"] - reference["bigi_bios_ticks"],
            "audio_windows": windows, "continuous_stereo": stereo_compare,
            "handoff": trace_matches(reference["trace"], other["trace"])}


def audio_windows(reference, other):
    """Correlate 0.15 s PCM windows after the first audible sample, allowing small mixer offsets."""
    a, b = reference["samples"], other["samples"]
    offsets = (.30, 1.25) if reference["report"]["scenario"] == "skip" else (.3, 4, 8, 12, 16, 20, 24)
    result = []
    for seconds in offsets:
        start = reference["onset"] + round(seconds * SAMPLE_RATE)
        expect = other["onset"] + round(seconds * SAMPLE_RATE)
        span = round(.15 * SAMPLE_RATE)
        left = a[start:start + span:32]
        norm = sum(x * x for x in left)

        def compare_shift(shift):
            right = b[expect + shift:expect + shift + span:32]
            other_norm = sum(x * x for x in right)
            if len(left) != len(right) or not norm or not other_norm:
                return -1., 0.
            dot = sum(x * y for x, y in zip(left, right))
            return dot / sqrt(norm * other_norm), sqrt(other_norm / norm)

        coarse = max(range(-4800, 4801, 16), key=lambda lag: compare_shift(lag)[0])
        lag = max(range(coarse - 16, coarse + 17), key=lambda lag: compare_shift(lag)[0])
        corr, gain = compare_shift(lag)
        result.append({"seconds": seconds, "normalized_correlation": round(corr, 6),
                       "rms_gain_ratio": round(gain, 6), "lag_samples": lag,
                       "lag_ms": round(lag / SAMPLE_RATE * 1000, 3)})
    return result


def compare_runs(reference_dir, repeat_dir, candidate_dir, output):
    reference, repeat, candidate = (analyze_capture(p) for p in (reference_dir, repeat_dir, candidate_dir))
    for other in (repeat, candidate):
        for key in ("scenario", "dosbox_sha256", "settings", "input_sha256", "observed_rally_sha256",
                    "batch", "skip_flag", "mounted_sha256"):
            if reference["report"].get(key) != other["report"].get(key):
                raise ValueError(f"Capture mismatch for {key} in {other['dir']}")
        if list(reference["report"]["reads"]) != list(other["report"]["reads"]):
            raise ValueError(f"Mounted file-read sequence differs in {other['dir']}")
    if reference["report"]["bigi_sha256"] != repeat["report"]["bigi_sha256"]:
        raise ValueError("Reference shots used different BIGI executables")
    baseline = measure(reference, repeat)
    result = measure(reference, candidate)
    report = {"scenario": reference["report"]["scenario"], "capture": {}, "repeatability": baseline,
              "candidate_comparison": result}
    for key, run in (("reference", reference), ("reference-repeat", repeat), ("candidate", candidate)):
        report["capture"][key] = {**run["report"], "avi_sha256": digest(run["clip"]),
                                  "frames_sha256": digest(run["dir"] / "frames.sha256"),
                                  "bigi_duration_bios_ticks": run["bigi_bios_ticks"],
                                  "audio_onset_sample": run["onset"], "video_rate_hz": run["rate"]}
        shutil.copyfile(run["dir"] / "handoff.json", output / f"{key}-handoff.json")
    for name, run in (("reference", reference), ("reference-repeat", repeat), ("candidate", candidate)):
        # Keep lossless, compact full-frame hashes; the AVI remains in the run directory.
        index = (run["dir"] / "frames.sha256").read_bytes()
        (output / f"{name}-frames.sha256.gz").write_bytes(gzip.compress(index, mtime=0))
    window = result["audio_windows"][-1]
    for name, run, lag in (("reference", reference, 0), ("candidate", candidate, window["lag_samples"])):
        first = run["onset"] + round(SAMPLE_RATE * window["seconds"]) + lag
        raw = run["stereo"][4 * first:4 * (first + round(.15 * SAMPLE_RATE))]
        with wave.open(str(output / f"{name}-late.wav"), "wb") as wav:
            wav.setparams((2, 2, SAMPLE_RATE, 0, "NONE", "not compressed"))
            wav.writeframes(raw)
    failures = []
    for name, comp in (("reference_repeat", baseline), ("candidate", result)):
        if any(row["differences"] for row in comp["handoff"]):
            failures.append(f"{name}_handoff")
        for label, frame in comp["checkpoints"].items():
            if frame["other_index"] is None:
                failures.append(f"{name}_vga_{label}")
    # The 1.3.5 criteria include scene pace. The DOS BIOS timer measures ~55 ms/tick.
    if abs(result["dos_bigi_duration_delta_ticks"]) > abs(baseline["dos_bigi_duration_delta_ticks"]) + 1:
        failures.append("scene_duration")
    for original, tested in zip(baseline["audio_windows"], result["audio_windows"], strict=True):
        if min(original["normalized_correlation"], tested["normalized_correlation"]) < .99:
            failures.append(f"audio_waveform_{tested['seconds']}")
        if abs(tested["rms_gain_ratio"] - 1) > abs(original["rms_gain_ratio"] - 1) + .01:
            failures.append(f"audio_level_{tested['seconds']}")
        if abs(tested["lag_ms"]) > abs(original["lag_ms"]) + 1000 / reference["rate"]:
            failures.append(f"audio_timing_{tested['seconds']}")
    report["failures"] = failures
    for label, frame in result["checkpoints"].items():
        index = frame["other_index"]
        if index is None:
            continue
        path = output / f"{label}.png"
        subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", candidate["clip"],
                        "-vf", f"select=eq(n\\,{index})", "-frames:v", "1", path], check=True)
        with Image.open(path) as picture:
            if sha256(picture.convert("RGB").tobytes()).hexdigest() != frame["rgb_sha256"]:
                raise ValueError(f"PNG {path} does not match the reported native frame")
    write_json(output / "comparison.json", report)
    return failures


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="prepared reference game root")
    parser.add_argument("dosbox", type=Path)
    parser.add_argument("binary", type=Path, help="candidate BIGI.EXE")
    parser.add_argument("output", type=Path, help="new output directory")
    parser.add_argument("--record", choices=CHECKPOINTS, help="record a single run for diagnosis")
    parser.add_argument("--references", type=Path, help="reuse a prior pair of reference captures per scenario")
    args = parser.parse_args()
    game, dosbox, binary, out = (p.resolve() for p in (args.game, args.dosbox, args.binary, args.output))
    if digest(game / BIGI) != REFERENCE_SHA256:
        raise ValueError("Expected the prepared DOS BIGI reference")
    if args.record:
        capture(game, dosbox, binary, out, args.record)
        return
    out.mkdir(parents=True)
    failures = {}
    for scenario in CHECKPOINTS:
        directory = out / scenario
        directory.mkdir()
        expected = args.references / scenario if args.references else directory
        original = game / BIGI
        for name in ("reference", "reference-repeat"):
            if not args.references:
                capture(game, dosbox, original, expected / name, scenario)
            else:
                cached = json.loads((expected / name / "capture.json").read_text())
                if cached["bigi_sha256"] != digest(original):
                    raise ValueError("A cached reference uses a different BIGI.EXE")
        capture(game, dosbox, binary, directory / "candidate", scenario)
        differences = compare_runs(expected / "reference", expected / "reference-repeat",
                                   directory / "candidate", directory)
        if differences:
            failures[scenario] = differences
    if failures:
        raise SystemExit(f"FAIL {failures}")
    print("PASS: complete and skipped BIGI, VGA, mixer PCM, DOS status and START handoff")


if __name__ == "__main__":
    main()
