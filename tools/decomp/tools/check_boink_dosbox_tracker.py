#!/usr/bin/env python3
"""Exercise generated external four-channel MODs in BOINK on DOSBox Staging."""

import argparse
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from math import sqrt
from pathlib import Path
from statistics import median
import struct

from check_boink_audio_modes import DECOMP, PREVIOUS_REFERENCE, TRACKER_VALID, build, observe


def module(rows, fine=0, patterns=1):
    header = bytearray(1084)
    header[:17] = b"BOINK MOD fixture"
    length = 1024
    struct.pack_into(">HBBHH", header, 42, length // 2, fine, 32, 0, length // 2)
    header[950] = patterns
    header[952:952 + patterns] = bytes(range(patterns))
    header[1080:] = b"M.K."
    score = bytearray(1024 * patterns)
    for pattern, row, channel, period, instrument, effect, parameter in rows:
        offset = 1024 * pattern + 16 * row + 4 * channel
        struct.pack_into(">HH", score, offset, (instrument & 0xf0) << 8 | period,
                         (instrument & 15) << 12 | effect << 8 | parameter)
    sample = bytes(48 if i % 32 < 16 else 208 for i in range(length))
    return header + score + sample


def first_channel(*rows):
    return [(0, row, 0, period, instrument, effect, parameter)
            for row, (period, instrument, effect, parameter) in enumerate(rows)]


TUNES = {
    "finetune": module(first_channel((428, 1, 0, 0), (0, 0, 0xe, 0x57)), fine=7),
    "arpeggio": module(first_channel((428, 1, 0, 0x37), (428, 1, 0, 0))),
    "tone-portamento": module(first_channel((428, 1, 0, 0), (381, 0, 3, 8), (0, 0, 5, 1))),
    "vibrato-tremolo": module(first_channel((428, 1, 4, 0x36), (0, 0, 6, 0x10), (0, 0, 7, 0x36))),
    "ignored-commands": module(first_channel((428, 1, 8, 0xff), (0, 0, 0xe, 0x33), (428, 0, 0xe, 0xd2))),
    "fine-slides": module(first_channel((428, 1, 0xe, 0x1f), (0, 0, 0xe, 0x2a),
                                          (0, 0, 0xe, 0xa6), (0, 0, 0xe, 0xb4))),
    "cut-retrigger": module(first_channel((428, 1, 0xe, 0xc2), (428, 1, 0xe, 0x91), (0, 0, 9, 1))),
    "pattern-loop": module(first_channel((428, 1, 0xe, 0x60), (381, 1, 0xe, 0x62), (0, 0, 0, 0))),
    "pattern-delay": module(first_channel((428, 1, 0xe, 0xe2), (381, 1, 0, 0))),
    "position-tempo": module([(0, 0, 0, 428, 1, 0xf, 0x64), (0, 1, 0, 0, 0, 0xd, 0x04),
                              (1, 4, 0, 339, 1, 0, 0), (1, 8, 0, 0, 0, 0xb, 0)], patterns=2),
}

# Align measurements to note onset. Stable stretches use multiple windows
# because a single capture buffer can contain a gap in DOSBox's SDL stream.
PITCHES = {
    "finetune": (((30, 75, 110), 264), ((285, 330, 410, 550), 264)),
    "arpeggio": (((30,), 399), ((195, 240, 285, 330, 410, 550), 264)),
    "tone-portamento": (((30, 75, 110), 264), ((285, 330, 410, 550), 296)),
    "vibrato-tremolo": (((75, 110, 150), 261), ((285, 330, 410, 550), 264)),
    "ignored-commands": (((30, 75, 110), 264), ((285, 330, 410, 550), 264)),
    "fine-slides": (((30, 75), 274), ((285, 330, 410, 550), 267)),
    "cut-retrigger": (((30,), 264), ((240, 285, 330, 410, 550), 264)),
    "pattern-loop": (((30, 75), 264), ((150, 195), 296), ((285, 330), 264), ((410,), 296)),
    "pattern-delay": (((30, 75), 264), ((285, 330, 410, 550), 296)),
    "position-tempo": (((30, 75, 110), 264), ((410, 550), 333)),
}


def windows(path):
    if not path.is_file():
        return []
    signal = array("f")
    data = path.read_bytes()
    signal.frombytes(data[:len(data) - len(data) % signal.itemsize])
    left = signal[::2]
    onset = next((i for i, value in enumerate(left) if abs(value) >= 0.01), len(left))
    samples = []
    # Windows referenced to note onset rather than SDL audio stream start.
    for ms in (30, 75, 110, 150, 195, 240, 285, 330, 410, 550):
        start = onset + ms * 48
        values = left[start:start + 960]
        if not values:
            break
        rising = [i for i in range(1, len(values)) if values[i - 1] <= 0 < values[i]]
        periods = [b - a for a, b in zip(rising, rising[1:])]
        samples.append({"offset_ms": ms,
                        "rms": sqrt(sum(v * v for v in values) / len(values)),
                        "pitch_hz": 48000 / median(periods) if len(periods) >= 3 else None})
    return samples


def enough_pitch_windows(case, observations):
    observed = {sample["offset_ms"] for sample in observations if sample["pitch_hz"] is not None}
    return all(len(observed.intersection(offsets)) >= (len(offsets) + 1) // 2 for offsets, _ in PITCHES[case])


def run_case(dosbox, game, probe, state, case, executable, out, variant):
    attempts = []
    for attempt in range(3):
        run = out / f"attempt-{attempt + 1}"
        result = observe(dosbox, game, executable, probe, state, "ultrasound-only", TRACKER_VALID, 0,
                         run, tracker_data=TUNES[case])
        observed = windows(run / "audio.f32")
        result["enough_pitch_windows"] = enough_pitch_windows(case, observed)
        attempts.append(result)
        if result["dos_exit"] is not None and not result["invalid_memory"] and (
                variant != "reference" or result["enough_pitch_windows"]):
            break
    return {"attempts": attempts, "windows": observed}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "rebuilt", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--case", action="append", choices=TUNES)
    args = parser.parse_args()
    paths = {key: value.resolve() for key, value in vars(args).items() if isinstance(value, Path)}
    game, dosbox, rebuilt, output = (paths[name] for name in ("game", "dosbox", "rebuilt", "output"))
    output.mkdir()
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    variants = {"reference": game / "WorldRal/GO/BOINK.EXE", "rebuilt": rebuilt}
    cases = args.case or TUNES
    report = {"dosbox": sha256(dosbox.read_bytes()).hexdigest(),
              "executables": {label: sha256(path.read_bytes()).hexdigest() for label, path in variants.items()},
              "cases": {}, "differences": {}}
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = {case: {label: pool.submit(run_case, dosbox, game, probe, state, case, executable,
                                            output / case / label, label) for label, executable in variants.items()}
                   for case in cases}
        for case, runs in futures.items():
            results = {label: future.result() for label, future in runs.items()}
            report["cases"][case] = {"mod_sha256": sha256(TUNES[case]).hexdigest(), **results}
            last = {label: result["attempts"][-1] for label, result in results.items()}
            differences = [f"{label}.complete_scene" for label, data in last.items()
                           if data["dos_exit"] != 0 or data["dosbox_exit"] != 0 or data["invalid_memory"]]
            for field in ("vga_handoff_sha256", "console", "wav_error"):
                if last["reference"][field] != last["rebuilt"][field]:
                    differences.append(field)
            for label, result in results.items():
                observed = {sample["offset_ms"]: sample for sample in result["windows"]}
                for offsets, expected in PITCHES[case]:
                    pitches = [observed[offset]["pitch_hz"] for offset in offsets
                               if offset in observed and observed[offset]["pitch_hz"] is not None]
                    if len(pitches) < (len(offsets) + 1) // 2 or abs(median(pitches) - expected) > 5:
                        differences.append(f"{label}.pitch_at_{offsets[0]}ms")
                if case == "cut-retrigger" and observed.get(75, {}).get("rms", 1) >= 0.01:
                    differences.append(f"{label}.cut_at_75ms")
                if case == "vibrato-tremolo" and max(observed.get(offset, {}).get("rms", 0)
                                                      for offset in (285, 330, 410, 550)) <= 0.065:
                    differences.append(f"{label}.tremolo_at_330ms")
            if differences:
                report["differences"][case] = differences
            print(f"{case}: {', '.join(differences) if differences else 'pass'}", flush=True)
    (output / "tracker-cases.json").write_text(json.dumps(report, indent=2) + "\n")
    if report["differences"]:
        raise SystemExit(f"{len(report['differences'])} tracker cases differed")


if __name__ == "__main__":
    main()
