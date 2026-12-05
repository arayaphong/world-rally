#!/usr/bin/env python3
"""Run BOINK's alternate audio configurations directly under DOSBox."""

import argparse
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from math import sqrt
import os
from pathlib import Path
from statistics import median
import struct
import subprocess
import sys
from shutil import copyfile

sys.dont_write_bytecode = True
from check_boink_c_dosbox import ASSETS, DECOMP, PREVIOUS_REFERENCE
from build_rally import build


CARDS = {
    "none": (0x00, "sbpro2", 0x220, 7, 1),
    "ultrasound": (0x10, "sbpro2", 0x240, 7, 3),
    "ultrasound-only": (0x10, "none", 0x240, 7, 3),
    "sb2": (0x20, "sb2", 0x220, 7, 1),
    "sbpro": (0x21, "sbpro2", 0x220, 7, 1),
    "sb16": (0x22, "sb16", 0x220, 7, 5),
    "sb16-hdma1": (0x22, "sb16", 0x220, 7, 1),
    "sb16-dma1": (0x22, "sb16", 0x220, 7, 1),
    "sb16-dma1-no-hdma": (0x22, "sb16", 0x220, 7, 1),
}
TRACKER_MISSING = 1
TRACKER_TRUNCATED = 2
TRACKER_VALID = 3


def synthetic_tune_bytes():
    header = bytearray(1084)
    header[:17] = b"BOINK trace probe"
    size = 512
    struct.pack_into(">HBBHH", header, 42, size // 2, 0, 32, 0, size // 2)
    header[950] = 1
    header[1080:] = b"M.K."
    pattern = bytearray(1024)
    pattern[:4] = bytes.fromhex("01ac1e91")
    samples = bytes(48 if i % 32 < 16 else 208 for i in range(size))
    return header + pattern + samples


def config(game, card, tracker, effects_voices):
    code, _, base, irq, dma = CARDS[card]
    cfg = bytearray((game / "WorldRal/SETUP/SETUP.CFG").read_bytes())
    cfg[1] = code
    cfg[2:4] = base.to_bytes(2, "little")
    cfg[4:6] = bytes([irq, dma])
    cfg[8] = bool(tracker)
    if effects_voices is not None:
        cfg[11] = effects_voices
    return bytes(cfg)


def observe(dosbox, game, exe, probe, state, card, tracker, effects_voices, dest, *, tracker_data=None,
            capture_video=False, capture_buffer=None):
    dest.mkdir(parents=True)
    for name in ASSETS:
        target = dest / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / name, target)
    cfg = config(game, card, tracker, effects_voices)
    (dest / "WorldRal/SETUP/SETUP.CFG").write_bytes(cfg)
    if tracker in (TRACKER_TRUNCATED, TRACKER_VALID):
        (dest / "SPL").mkdir()
        data = b"W" if tracker == TRACKER_TRUNCATED else tracker_data
        (dest / "SPL/COFFEE2.MOD").write_bytes(synthetic_tune_bytes() if data is None else data)
    (dest / "CHECK.EXE").write_bytes(probe)
    (dest / "STATE.BIN").write_bytes(state)
    if capture_video:
        (dest / "AVCAP.DAT").touch()
    child = dest / "WorldRal/GO/BOINK.EXE"
    child.parent.mkdir(parents=True)
    copyfile(exe, child)
    lines = ["@echo off", r"CHECK.EXE > C:\CONSOLE.TXT"]
    lines.extend(f"if errorlevel {code} goto status{code}" for code in range(255, -1, -1))
    for code in range(256):
        lines.extend((f":status{code}", rf"echo {code} > C:\STATUS.TXT", "goto done"))
    (dest / "RUN.BAT").write_bytes(("\r\n".join((*lines, ":done")) + "\r\n").encode("ascii"))
    _, sbtype, _, _, _ = CARDS[card]
    hdma = {"sb16-hdma1": "1", "sb16-dma1-no-hdma": "0"}.get(card, "5")
    options = ["sbtype=" + sbtype, "sbbase=220", "irq=7", "dma=1", "hdma=" + hdma,
               "mididevice=none", "cpu_cycles=30000", "cpu_cycles_protected=60000",
               "output=surface", "gus=" + ("true" if card.startswith("ultrasound") else "false"),
               "gusbase=240", "gusirq=7", "gusdma=3"]
    if capture_buffer is not None:
        blocksize, prebuffer = capture_buffer
        options.extend((f"blocksize={blocksize}", f"prebuffer={prebuffer}"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for option in options:
        command.extend(("--set", option))
    command.extend(("-c", "mount c .", "-c", "c:"))
    if capture_video:
        command.extend(("--set", f"capture_dir={dest / 'capture'}", "-c", "config -avistart"))
    command.extend(("-c", "call run.bat"))
    if capture_video:
        command.extend(("-c", "config -avistop"))
    command.extend(("-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="disk",
               SDL_DISKAUDIOFILE=str(dest / "audio.f32"))
    timed_out = False
    with (dest / "dosbox.log").open("w") as log:
        try:
            process = subprocess.run(command, cwd=dest, env=env, stdout=log, stderr=subprocess.STDOUT,
                                     timeout=14, check=False)
        except subprocess.TimeoutExpired:
            timed_out = True
    status = dest / "STATUS.TXT"
    frame = dest / "FRAME.BIN"
    audio = dest / "audio.f32"
    console = dest / "CONSOLE.TXT"
    samples = array("f")
    if audio.is_file():
        data = audio.read_bytes()
        samples.frombytes(data[:len(data) // 4 * 4])
    signal = samples[::2]
    active = [i for i, sample in enumerate(signal) if abs(sample) > .001]
    pitch, rms = None, None
    if active and card == "ultrasound-only" and tracker == TRACKER_VALID:
        # Analyze the first held note from the generated sample with SB disabled.
        window = signal[active[0] + 1000:active[0] + 6200]
        edges = [i for i in range(1, len(window)) if window[i] > 0 >= window[i - 1]]
        if len(edges) > 2:
            pitch = 48000 / median(b - a for a, b in zip(edges, edges[1:]))
            rms = sqrt(sum(sample * sample for sample in window) / len(window))
    log = (dest / "dosbox.log").read_text(errors="replace")
    decoder = lambda path: path.read_bytes().decode("cp437", errors="replace").strip() if path.is_file() else None
    return {
        "cfg_sound_hex": cfg[1:13].hex(),
        "dosbox_hdma": int(hdma) if sbtype == "sb16" else None,
        "dos_exit": int(status.read_text()) if status.is_file() else None,
        "timed_out": timed_out,
        "dosbox_exit": None if timed_out else process.returncode,
        "console": decoder(console),
        "invalid_memory": log.count("Illegal read") + log.count("Illegal write"),
        "vga_handoff_sha256": sha256(frame.read_bytes()).hexdigest() if frame.is_file() else None,
        "audio_active_frames": len(active),
        "audio_span_frames": active[-1] - active[0] + 1 if active else 0,
        "audio_rate": 48000,
        "synthetic_gf1_pitch_hz": pitch,
        "synthetic_gf1_note_rms": rms,
        "wav_error": decoder(dest / "WAVERROR.TXT"),
    }


def observe_variant(dosbox, game, exe, probe, state, card, tracker, effects_voices, dest, variant):
    result = observe(dosbox, game, exe, probe, state, card, tracker, effects_voices, dest)
    if variant == "reference" and (result["dos_exit"] is None or result["dosbox_exit"] != 0):
        retry = observe(dosbox, game, exe, probe, state, card, tracker, effects_voices,
                        dest.with_name(f"{variant}-retry"))
        retry["initial_attempt"] = result
        return retry
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--rebuilt", type=Path)
    parser.add_argument("--cards", nargs="+", choices=CARDS, default=list(CARDS))
    parser.add_argument("--tracker", action="store_true")
    parser.add_argument("--valid-tracker", action="store_true", help="also install a synthetic looping M.K. tune")
    parser.add_argument("--effects-voices", type=int, choices=(0, 2, 4, 8))
    parser.add_argument("--jobs", type=int, default=3)
    args = parser.parse_args()
    game, dosbox, output = (path.resolve() for path in (args.game, args.dosbox, args.output))
    output.mkdir()
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    variants = {"reference": game / "WorldRal/GO/BOINK.EXE"}
    if args.rebuilt:
        variants["rebuilt"] = args.rebuilt.resolve()
    cases = {card: (card, 0) for card in args.cards}
    if args.tracker:
        cases.update({f"{card}-tracker": (card, TRACKER_MISSING) for card in args.cards})
        if "sbpro" in args.cards:
            cases["sbpro-truncated-tracker"] = ("sbpro", TRACKER_TRUNCATED)
    if args.valid_tracker:
        cases.update({f"{card}-valid-tracker": (card, TRACKER_VALID) for card in args.cards if card != "none"})
    report = {"executables": {label: sha256(path.read_bytes()).hexdigest()
                              for label, path in variants.items()}, "cases": {}, "differences": {}}
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = {case: {label: pool.submit(observe_variant, dosbox, game, path, probe, state, card, tracker,
                                          args.effects_voices, output / case / label, label)
                       for label, path in variants.items()}
                for case, (card, tracker) in cases.items()}
        for case, runs in jobs.items():
            report["cases"][case] = {label: future.result() for label, future in runs.items()}
    for case, runs in report["cases"].items():
        card, tracker = cases[case]
        expected_exit = 0
        if tracker in (TRACKER_MISSING, TRACKER_TRUNCATED) and card != "none":
            expected_exit = 3 if tracker == TRACKER_TRUNCATED else 2
        differences = [f"{label}.dos_exit" for label, result in runs.items()
                       if result["dos_exit"] != expected_exit or result["dosbox_exit"] != 0]
        if "rebuilt" in runs:
            ref, rebuilt = runs["reference"], runs["rebuilt"]
            for key in ("console", "vga_handoff_sha256", "wav_error"):
                if ref[key] != rebuilt[key]:
                    differences.append(key)
            if bool(ref["audio_active_frames"]) != bool(rebuilt["audio_active_frames"]):
                differences.append("audio signal presence")
            if card == "ultrasound-only" and tracker == TRACKER_VALID:
                for label, result in runs.items():
                    pitch = result["synthetic_gf1_pitch_hz"]
                    if pitch is None or abs(pitch - 263.78) > 1:
                        differences.append(f"{label}.synthetic_gf1_pitch_hz")
            if rebuilt["invalid_memory"]:
                differences.append("rebuilt.invalid_memory")
        if differences:
            report["differences"][case] = differences
    summary = output / "audio-modes.json"
    summary.write_text(json.dumps(report, indent=2) + "\n")
    print(summary)
    if report["differences"]:
        raise SystemExit(f'{len(report["differences"])} audio cases differed')


if __name__ == "__main__":
    main()
