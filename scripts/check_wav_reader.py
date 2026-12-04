#!/usr/bin/env python3
"""Exercise the production DOS reader across buffer wraps, pause and track ends."""
import argparse
import os
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory
import wave
from zipfile import ZipFile

import apply_wav_patch as patch


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--road", type=Path, help="prepared ROAD.EXE to supply the DOS extender and LE image")
    parser.add_argument("--dosbox", type=Path, help="path to the DOSBox executable")
    args = parser.parse_args()
    if args.road is None:
        with ZipFile(next(patch.ROOT.glob("World_Rally_Fever*.zip"))) as archive:
            exe = archive.read("WorldRal/ROAD.EXE")
    else:
        exe = args.road.read_bytes()
    if args.dosbox is None:
        dosbox, = (patch.ROOT/"runtime").glob("dosbox-staging-*/dosbox")
    else:
        dosbox = args.dosbox.resolve()
    le = exe.index(b"LE\0\0")
    dp = patch.u32(exe, le+0x80)
    with TemporaryDirectory(prefix="wrf-reader-") as tmp:
        d = Path(tmp)
        music = d / "wrf/MUSIC"
        music.mkdir(parents=True)
        for n in (2, 19):
            with wave.open(str(music/f"TRACK{n:02}.WAV"), "wb") as w:
                w.setparams((2, 2, 44100, 0, "NONE", ""))
                w.writeframes(struct.pack("<hh", 16384, 16384) * (6*44100))
        patch.compile_c(d)
        (d/"entry.s").write_text(".code32\n.text\npush %ds\npop %es\ncld\n"
                                 "call reader_test\nmov $0x4c,%ah\nint $0x21\n")
        subprocess.run(["as", "--32", "-o", d/"entry.o", d/"entry.s"], check=True)
        subprocess.run(["gcc", *patch.FLAGS, "-c", patch.SRC/"check_reader.c", "-o", d/"test.o"], check=True)
        start = patch.align(len(exe)-dp, 32)
        (d/"map.ld").write_text("SECTIONS { . = %d; .test : { *(.text*) *(.rodata*) *(.data*) "
                                "*(.got*) *(.bss*) BYTE(0) } }" % start)
        subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "--no-warn-rwx-segments", "-T", d/"map.ld",
                        "-o", d/"test.elf", *[d/f"{n}.o" for n in ("entry","test","wav","solo")]], check=True)
        subprocess.run(["objcopy", "-O", "binary", "-j", ".test", d/"test.elf", d/"test.bin"], check=True)
        image = exe[dp:] + bytes(start-(len(exe)-dp)) + (d/"test.bin").read_bytes()
        built = bytearray(patch.extend_le(exe, image))
        struct.pack_into("<I", built, le+0x1c, start)
        (d/"TEST.EXE").write_bytes(built)
        (d/"RUN.BAT").write_bytes(b"@echo off\r\ntest.exe\r\nif errorlevel 1 goto end\r\n"
                                  b"echo OK>PASS.TXT\r\n:end\r\n")
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles_protected=60000",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"], cwd=d,
                       env=dict(os.environ, SDL_AUDIODRIVER="dummy", SDL_VIDEODRIVER="offscreen"),
                       stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, timeout=30, check=True)
        diagnostic = d/"WAVERROR.TXT"
        if not (d/"PASS.TXT").exists() or not diagnostic.exists() or b"TRACK07.WAV" not in diagnostic.read_bytes():
            raise RuntimeError("DOS reader or missing-track diagnostic failed")
        print("PASS: PCM level, ring wrap, pause/resume, 2-second trim, lead-out and missing track")


if __name__ == "__main__":
    main()
