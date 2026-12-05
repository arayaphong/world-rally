#!/usr/bin/env python3
"""Verify BOINK's tracker gain on GUS and SB16 in DOSBox Staging."""

import argparse
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from math import sqrt
from pathlib import Path
from statistics import median

from check_boink_audio_modes import ASSETS, DECOMP, PREVIOUS_REFERENCE, TRACKER_VALID, build, observe


GAINS = (0, 50, 100)
CARDS = {"sb16": 8, "ultrasound-only": 0}
SETTINGS = "WorldRal/SETUP/SETUP.CFG"


def configure(game, dest, gain):
    for name in ASSETS:
        target = dest / name
        target.parent.mkdir(parents=True, exist_ok=True)
        if name == SETTINGS:
            settings = bytearray((game / name).read_bytes())
            settings[9] = 64
            settings[10] = 0
            settings[12] = gain
            target.write_bytes(settings)
        else:
            target.symlink_to(game / name)


def audio_envelope(path):
    if not path.is_file():
        return []
    audio = array("f")
    data = path.read_bytes()
    audio.frombytes(data[:len(data) - len(data) % audio.itemsize])
    block = 4800  # 100 ms of left-channel PCM at 48 kHz.
    left = audio[::2]
    return [sqrt(sum(value * value for value in left[start:start + block]) / block)
            for start in range(0, len(left) - block + 1, block)]


def complete(result):
    return result["dos_exit"] == result["dosbox_exit"] == result["invalid_memory"] == 0


def run(dosbox, source, exe, probe, state, card, dest):
    attempts = []
    for number in range(1, 4):
        path = dest / f"attempt-{number}"
        attempts.append(observe(dosbox, source, exe, probe, state, card, TRACKER_VALID, CARDS[card], path))
        if complete(attempts[-1]):
            break
    envelope = audio_envelope(path / "audio.f32")
    return {"attempts": attempts, "rms_100ms": envelope,
            "early_rms": max(envelope[7:10]) if len(envelope) >= 10 else None,
            "steady_rms": median(envelope[11:21]) if len(envelope) >= 21 else None}


def differences(card, runs):
    mismatches = []
    for gain in GAINS:
        reference, rebuilt = (runs[gain][variant]["attempts"][-1] for variant in ("reference", "rebuilt"))
        for field in ("vga_handoff_sha256", "console", "wav_error"):
            if reference[field] != rebuilt[field]:
                mismatches.append(f"{gain}.{field}")
    for variant in ("reference", "rebuilt"):
        muted, middle, full = (runs[gain][variant] for gain in GAINS)
        if any(not complete(run["attempts"][-1]) or run["steady_rms"] is None
               for run in (muted, middle, full)):
            mismatches.append(f"{variant}.complete_scene")
            continue
        muted_frames = muted["attempts"][-1]["audio_active_frames"]
        full_frames = full["attempts"][-1]["audio_active_frames"]
        # SB16 can emit brief digital transients outside the sustained tracker note.
        if muted["steady_rms"] >= 0.002 or muted_frames > 0.15 * full_frames:
            mismatches.append(f"{variant}.muted")
        if full_frames < 40000 or full["steady_rms"] <= 0.01:
            mismatches.append(f"{variant}.full")
        if card == "sb16":
            # With 12 total voices the original SB16 converter wraps. Compare
            # the early tracker-only part, where 50% and 100% differ measurably.
            if abs(middle["early_rms"] - full["early_rms"]) < 0.06:
                mismatches.append(f"{variant}.middle")
        elif not 0.35 * full["steady_rms"] < middle["steady_rms"] < 0.75 * full["steady_rms"]:
            mismatches.append(f"{variant}.middle")
    for gain in (50, 100):
        field = "early_rms" if card == "sb16" else "steady_rms"
        ref, candidate = (runs[gain][variant][field] for variant in ("reference", "rebuilt"))
        if ref is not None and candidate is not None and abs(ref - candidate) > max(0.003, ref * 0.10):
            mismatches.append(f"{gain}.{field}")
    return mismatches


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "rebuilt", "output"):
        parser.add_argument(name, type=lambda value: Path(value).resolve())
    args = parser.parse_args()
    args.output.mkdir()
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    variants = {"reference": args.game / "WorldRal/GO/BOINK.EXE", "rebuilt": args.rebuilt}
    report = {"dosbox": sha256(args.dosbox.read_bytes()).hexdigest(),
              "executables": {name: sha256(path.read_bytes()).hexdigest() for name, path in variants.items()},
              "cases": {}, "differences": {}}
    inputs = {gain: args.output / "input" / str(gain) for gain in GAINS}
    for gain, source in inputs.items():
        configure(args.game, source, gain)
    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = {
            card: {
                gain: {
                    variant: pool.submit(run, args.dosbox, source, exe, probe, state, card,
                                         args.output / card / str(gain) / variant)
                    for variant, exe in variants.items()}
                for gain, source in inputs.items()}
            for card in CARDS}
        for card, card_jobs in jobs.items():
            runs = {gain: {variant: job.result() for variant, job in group.items()}
                    for gain, group in card_jobs.items()}
            report["cases"][card] = runs
            mismatches = differences(card, runs)
            if mismatches:
                report["differences"][card] = mismatches
            print(f"{card}: {', '.join(mismatches) if mismatches else 'pass'}", flush=True)
    (args.output / "tracker-volume.json").write_text(json.dumps(report, indent=2) + "\n")
    if report["differences"]:
        raise SystemExit(f"{len(report['differences'])} tracker gain cases differed")


if __name__ == "__main__":
    main()
