#!/usr/bin/env python3
"""Execute BOINK on DOSBox, verify the VGA handoff and capture diagnostic audio."""

import argparse
from array import array
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile
import subprocess
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from build_rally import build

DECOMP = Path(__file__).resolve().parents[1]
PREVIOUS_REFERENCE = (DECOMP.parent / "IMPLEMENTATION_LOG/evidence/2026-12-05-boink-av-parity/"
                      "comparison.json")
ASSETS = (
    "WorldRal/ROOTS.DIR", "WorldRal/SETUP/SETUP.CFG",
    *(f"wrf/DATA/{name}.COD" for name in ("FONT8X82", "FONT8X16", "FON16X16", "SPD16X16", "FNT32X32")),
    "wrf/SPL/EXTRA.MOD", "wrf/MUSIC/TRACK15.WAV",
    *(f"wrf/GO/{name}.RAW" for name in ("INTENGL", "INTCAR", "INTCAR2", "INTCAR3", "INTSMK", "INTSMK2",
                                        "INTSMK3", "INTSMK4")),
)
RGB_HEADER = b"P6\n320 200\n255\n"


def run(dosbox, source, executable, state, probe, output, *, extra_assets=(), truncated_asset=None,
        require_memory_clean=True):
    output.mkdir()
    for name in dict.fromkeys((*ASSETS, *extra_assets)):
        target = output / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(source / name, target)
    if truncated_asset is not None:
        name, size = truncated_asset
        with (output / name).open("r+b") as stream:
            stream.truncate(size)
    child = output / "WorldRal/GO/BOINK.EXE"
    child.parent.mkdir(parents=True)
    copyfile(executable, child)
    (output / "CHECK.EXE").write_bytes(probe)
    (output / "STATE.BIN").write_bytes(state)
    lines = ["@echo off", r"CHECK.EXE > C:\CONSOLE.TXT"]
    lines.extend(f"if errorlevel {code} goto status{code}" for code in range(255, -1, -1))
    for code in range(256):
        lines.extend((f":status{code}", rf"echo {code} > C:\STATUS.TXT", "goto done"))
    (output / "RUN.BAT").write_bytes(("\r\n".join((*lines, ":done")) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", "sbtype=sbpro2",
               "--set", "sbbase=220", "--set", "irq=7", "--set", "dma=1",
               "--set", "mididevice=none", "--set", "cpu_cycles=30000",
               "--set", "cpu_cycles_protected=60000", "-c", "mount c .", "-c", "c:",
               "-c", "call run.bat", "-c", "exit"]
    audio = output / "audio.f32"
    environment = dict(os.environ, SDL_VIDEODRIVER="offscreen",
                       SDL_AUDIODRIVER="disk", SDL_DISKAUDIOFILE=str(audio))
    log_path = output / "dosbox.log"
    with log_path.open("w") as log:
        subprocess.run(command, cwd=output, env=environment, stdout=log, stderr=subprocess.STDOUT,
                       timeout=45, check=True)
    status = int((output / "STATUS.TXT").read_text())
    if status:
        raise ValueError(f"DOS BOINK EXEC or VGA handoff returned {status} in {output}; see CONSOLE.TXT and dosbox.log")
    log = log_path.read_text()
    invalid_memory = log.count("Illegal read") + log.count("Illegal write")
    if require_memory_clean and invalid_memory:
        raise ValueError(f"DOSBox reported an invalid guest memory access in {log_path}")
    data = (output / "FRAME.BIN").read_bytes()
    if len(data) != 768 + 64000:
        raise ValueError("invalid VGA capture length")
    palette = [bytes((channel << 2) | (channel >> 4) for channel in data[i:i + 3])
               for i in range(0, 768, 3)]
    rgb = b"".join(palette[index] for index in data[768:])
    (output / "boink-final.ppm").write_bytes(RGB_HEADER + rgb)
    samples = array("f")
    samples.frombytes(audio.read_bytes())
    active = [i for i, sample in enumerate(samples[::2]) if abs(sample) > 0.001]
    if not active:
        raise ValueError(f"DOSBox captured silence in {output}")
    return {"boink_sha256": sha256(executable.read_bytes()).hexdigest(), "handoff_bytes": len(state),
            "frame_rgb_sha256": sha256(rgb).hexdigest(), "audio_active_first": active[0],
            "audio_active_last": active[-1], "audio_capture_rate": 48000, "invalid_memory": invalid_memory}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game_root", "dosbox", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--rebuilt", type=Path, help="also verify a BOINK built from C")
    args = parser.parse_args()
    source, dosbox, output = (path.resolve() for path in (args.game_root, args.dosbox, args.output))
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    output.mkdir()
    reference = source / "WorldRal/GO/BOINK.EXE"
    version = subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0]
    report = {"dosbox": version, "reference": run(dosbox, source, reference, state, probe, output / "reference")}
    if args.rebuilt:
        report["rebuilt"] = run(dosbox, source, args.rebuilt.resolve(), state, probe, output / "rebuilt")
    (output / "dosbox.json").write_text(json.dumps(report, indent=2) + "\n")
    if args.rebuilt and report["reference"]["frame_rgb_sha256"] != report["rebuilt"]["frame_rgb_sha256"]:
        raise ValueError("rebuilt BOINK returned a different VGA frame on DOSBox")
    print("PASS: DOSBox BOINK returned DOS 0 and the full VGA handoff")


if __name__ == "__main__":
    main()
