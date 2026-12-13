#!/usr/bin/env python3
"""Check the C stand-alone WAV driver against bytes consumed by DOSBox's DMA 1."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import build

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts"))
from verify_runner import byte_hash, expected_mono_pcm

RATE = 22_222
RING_SIZE = 16_384
PREFIX_SIZE = 1_024


def verify(stub, wav, dosbox):
    driver = ROOT / "tools/wav-patch"
    binary = build(stub, [ROOT / "tools/decomp/tests/wav_dma_probe.c", driver / "wav.c", driver / "solo.c"],
                   entry_point="probe_main", module="wavprobe")
    expected = expected_mono_pcm(wav, RATE, PREFIX_SIZE)
    with TemporaryDirectory(prefix="wrf-wav-dma-") as directory:
        work = Path(directory)
        music = work / "WRF/MUSIC"
        music.mkdir(parents=True)
        shutil.copyfile(wav, music / "TRACK19.WAV")
        (work / "PROBE.EXE").write_bytes(binary)
        (work / "PROBE.BAT").write_bytes(b"@echo off\r\nPROBE.EXE\r\n"
                                         b"if errorlevel 1 goto bad\r\necho PASS > RESULT.TXT\r\n"
                                         b"goto done\r\n:bad\r\necho FAIL > RESULT.TXT\r\n:done\r\n")
        config = work / "audio.conf"
        config.write_text("[sblaster]\nsbtype = sbpro2\nsbbase = 220\nirq = 7\ndma = 1\n")
        command = [dosbox, "--noprimaryconf", "--nolocalconf", "-conf", config,
                   "-c", "mount c .", "-c", "c:", "-c", "call probe.bat", "-c", "exit"]
        subprocess.run(command, cwd=work, env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                       "SDL_VIDEODRIVER": "offscreen"}, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       timeout=60, check=True)
        result = (work / "RESULT.TXT").read_text().strip()
        if result != "PASS":
            error = work / "WAVERROR.TXT"
            detail = error.read_text() if error.exists() else result
            raise ValueError(f"DOS WAV probe failed: {detail}")
        raw = (work / "DMA.BIN").read_bytes()
    if len(raw) != 12 + PREFIX_SIZE:
        raise ValueError(f"unexpected DMA snapshot size {len(raw)}")
    page, address, remaining = struct.unpack_from("<3I", raw)
    transferred = RING_SIZE - 1 - remaining
    base = (page << 16) | ((address - transferred) & 0xffff)
    if not (PREFIX_SIZE <= transferred < RING_SIZE and base + RING_SIZE <= 0xa0000 and
            (base & 0xffff) + RING_SIZE <= 0x10000 and raw[12:] == expected):
        raise ValueError(f"DMA snapshot differs from WAV: base={base:#x}, transferred={transferred}, "
                         f"expected={expected[:16].hex()} sampled={raw[12:28].hex()}")
    return {"stub_input_sha256": sha256(stub.read_bytes()).hexdigest(),
            "wav_sha256": sha256(wav.read_bytes()).hexdigest(), "probe_sha256": sha256(binary).hexdigest(),
            "rate_hz": RATE, "channel": 1, "ring_size": RING_SIZE, "physical_base": base,
            "transferred_at_capture": transferred, "compared_bytes": PREFIX_SIZE,
            "pcm_sha256": sha256(raw[12:]).hexdigest(), "pcm_fnv1a32": f"{byte_hash(raw[12:]):08x}",
            "dos_exit_code": 0}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stub", type=Path, help="prepared SETUP.EXE providing the shared DOS extender")
    parser.add_argument("wav", type=Path, help="stereo PCM16 44100 Hz source to test")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging executable")
    parser.add_argument("output", type=Path, help="new verification report JSON")
    args = parser.parse_args()
    report = verify(args.stub.resolve(), args.wav.resolve(), args.dosbox.resolve())
    with args.output.open("x") as f:
        json.dump(report, f, indent=2)
        f.write("\n")
    print(f"PASS: {PREFIX_SIZE} consumed DMA bytes match WAV, SHA-256 {report['pcm_sha256']}")


if __name__ == "__main__":
    main()
