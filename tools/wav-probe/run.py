#!/usr/bin/env python3
"""Build two isolated DOS probes, run both, and verify their audio output."""
import argparse
from array import array
from hashlib import sha256
import math
import os
from pathlib import Path
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import wave
from zipfile import ZipFile

TOOLS = Path(__file__).resolve().parent
ROOT = TOOLS.parents[1]
RATE = 11025
SECTION = 8192
ROAD_HASH = "90e8e41b25f4b8643e1e3e0443d45b1833c797c3ec599b49c9bd7f76e6dfbcf3"


def assemble(directory, name, address, target):
    obj = directory / (name + ".o")
    elf = directory / (name + ".elf")
    subprocess.run(["as", "--32", "-o", obj, TOOLS / (name + ".s")], check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-Ttext", hex(address), "-o", elf, obj], check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", elf, target], check=True)


def build(directory):
    image = bytearray((ROOT / "game/WorldRal/ROAD.EXE").read_bytes())
    if image.endswith(b"WRF-WAV-LE-1\0"):
        with ZipFile(next(ROOT.glob("World_Rally_Fever*.zip"))) as original:
            image = bytearray(original.read("WorldRal/ROAD.EXE"))
    if sha256(image).hexdigest() != ROAD_HASH:
        raise ValueError("Unrecognized ROAD.EXE")
    slot = 0x97200
    entry = 0xd400
    payload = directory / "probe.bin"
    assemble(directory, "probe", slot - entry, payload)
    code = payload.read_bytes()
    if len(code) > 0x500:
        raise ValueError("Probe overlaps its input buffer")
    image[entry:entry + 5] = b"\xe9" + struct.pack("<i", slot - entry - 5)
    image[slot:slot + len(code)] = code
    (directory / "PROBE.EXE").write_bytes(image)
    assemble(directory, "play", 0x100, directory / "PLAY.COM")


def engine_loop():
    data = (ROOT / "game/wrf/SPL/ENGLAND.MOD").read_bytes()
    if data[1080:1084] != b"M.K." or data[50:57] != b"Engine\0":
        raise ValueError("Unexpected MOD sample bank")
    patterns = 1 + max(data[952:952 + data[950]])
    samples = 1084 + patterns * 1024
    first_size = 2 * struct.unpack_from(">H", data, 42)[0]
    start, size = struct.unpack_from(">HH", data, 50 + 26)
    begin = samples + first_size + start * 2
    result = data[begin:begin + size * 2]
    if not result or len(result) != size * 2:
        raise ValueError("Incomplete engine loop")
    return result


def little_endian(samples):
    if sys.byteorder != "little":
        samples.byteswap()
    return samples.tobytes()


def fixture(directory):
    engine = engine_loop()
    music = array("h")
    effect = bytearray()
    expected = bytearray()
    for i in range(4 * SECTION):
        section = i // SECTION
        fx = engine[i % len(engine)] if section in (2, 3) else 0
        effect.append(fx)
        total = 0
        for k in range(4):
            t = (4 * i + k) / (4 * RATE)
            left = round(17000 * math.sin(math.tau * 440 * t)) if section in (1, 3) else 0
            right = round(11000 * math.sin(math.tau * 660 * t)) if section in (1, 3) else 0
            music.extend((left, right))
            total += left + right
        signed_fx = fx if fx < 128 else fx - 256
        expected.append((256 + signed_fx + total // 2048) // 2)
    with wave.open(str(directory / "MUSIC.WAV"), "wb") as wav:
        wav.setparams((2, 2, 44100, 0, "NONE", ""))
        wav.writeframes(little_endian(music))
    (directory / "ENGINE.S8").write_bytes(effect)
    return expected


def run_dos(directory):
    exe, = (ROOT / "game/runtime").glob("dosbox-staging-*/dosbox")
    (directory / "TEST.BAT").write_bytes(
        b"@echo off\r\nPROBE.EXE\r\nif errorlevel 1 goto end\r\n"
        b"PLAY.COM\r\nif errorlevel 1 goto end\r\necho OK>PASS.TXT\r\n:end\r\n")
    env = dict(os.environ, SDL_AUDIODRIVER="disk", SDL_DISKAUDIOFILE=str(directory / "audio.raw"))
    args = [exe, "--noprimaryconf", "--nolocalconf", "--set", "sbtype=sbpro2",
            "--set", "mididevice=none", "--set", "cpu_cycles_protected=60000",
            "-c", "mount c .", "-c", "c:", "-c", "call test.bat", "-c", "exit"]
    result = subprocess.run(args, cwd=directory, env=env, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, timeout=25)
    if result.returncode or not (directory / "PASS.TXT").exists():
        raise RuntimeError(result.stdout.decode(errors="replace")[-3000:])


def check_capture(directory, expected, output):
    # SDL's disk backend in this bundled build emits float32 stereo at 48 kHz.
    samples = array("f")
    samples.frombytes((directory / "audio.raw").read_bytes())
    if sys.byteorder != "little":
        samples.byteswap()
    left = samples[::2]
    if not left or any(not math.isfinite(x) for x in samples):
        raise ValueError("Invalid SDL audio capture")
    # Match a 32-ms window in each active section, in order, independently of
    # host startup silence and gaps between the witness program's DMA blocks.
    ratio = 48000 * 91 / 1_000_000
    lower = 0
    scores = []
    for section in (1, 2, 3):
        begin = section * SECTION + 1536
        signal = [expected[begin + n * 2] - 128 for n in range(176)]
        norm = sum(x*x for x in signal)
        offsets = [round(n * 2 * ratio) for n in range(len(signal))]
        def score(start):
            actual = [left[start + k] for k in offsets]
            energy = sum(v*v for v in actual)
            if energy < 0.001:
                return 0.0
            return sum(a*b for a, b in zip(actual, signal)) / math.sqrt(norm * energy)
        candidates = range(lower, len(left) - offsets[-1], 8)
        # The first qualifying match allows for repeated tone cycles.
        found = next((t for t in candidates if score(t) > 0.83), None)
        if found is None:
            raise ValueError(f"Captured audio does not match section {section}")
        at = max(range(max(0, found-8), min(found+9, len(left)-offsets[-1])), key=score)
        scores.append(round(score(at), 3))
        lower = at + round(SECTION * ratio * 0.70)
    pcm = array("h", (round(max(-1, min(1, x))*32767) for x in samples))
    with wave.open(str(output), "wb") as wav:
        wav.setparams((2, 2, 48000, 0, "NONE", ""))
        wav.writeframes(little_endian(pcm))
    return scores


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "build/logs/wav-probe-capture.wav")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="wrf-wav-probe-") as tmp:
        path = Path(tmp)
        build(path)
        expected = fixture(path)
        run_dos(path)
        actual = (path / "MIX.U8").read_bytes()
        if actual != expected:
            raise ValueError(f"Finalizer output mismatch ({len(actual)} bytes)")
        args.output.parent.mkdir(parents=True, exist_ok=True)
        scores = check_capture(path, expected, args.output)
        print(f"PASS: {len(actual)} mixer bytes, SHA-256 {sha256(actual).hexdigest()}")
        print(f"SDL capture correlation (WAV, engine, both): {scores}")
        print(args.output)


if __name__ == "__main__":
    main()
