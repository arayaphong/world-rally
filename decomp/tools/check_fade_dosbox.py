#!/usr/bin/env python3
"""Check the standalone VGA player in DOSBox with shipped and synthetic input."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory


REFERENCE = "716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4"


def run_case(dosbox, work, program, content, *, parent_layout=False):
    work.mkdir()
    (work / "FADE.EXE").write_bytes(program)
    if content is not None:
        assets = work / "LOGO" if parent_layout else work
        assets.mkdir(exist_ok=True)
        (assets / "LOGO.DAT").write_bytes(content)
    # ERRORLEVEL comparisons are ordered highest first.
    (work / "RUN.BAT").write_bytes(
        b"@echo off\r\nFADE.EXE\r\n"
        b"if errorlevel 2 goto unexpected\r\n"
        b"if errorlevel 1 goto fail\r\n"
        b"echo 0 > STATUS.TXT\r\ngoto done\r\n"
        b":fail\r\necho 1 > STATUS.TXT\r\ngoto done\r\n"
        b":unexpected\r\necho unexpected > STATUS.TXT\r\n:done\r\n"
    )
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
               "-c", "call run.bat", "-c", "exit"]
    result = subprocess.run(command, cwd=work, capture_output=True, check=True, timeout=40,
                            env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                                 "SDL_VIDEODRIVER": "offscreen"})
    status = work / "STATUS.TXT"
    if not status.exists():
        raise ValueError(f"DOS did not return from {work.name}: {result.stderr!r}")
    return int(status.read_text())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for parameter in ("dosbox", "reference_exe", "rebuilt_exe", "logo_dat", "output"):
        parser.add_argument(parameter, type=Path)
    args = parser.parse_args()
    original = args.reference_exe.read_bytes()
    rebuilt = args.rebuilt_exe.read_bytes()
    logo = args.logo_dat.read_bytes()
    if sha256(original).hexdigest() != REFERENCE or sha256(rebuilt).hexdigest() == REFERENCE:
        raise ValueError("expected unpacked reference and separately rebuilt MZ")

    # One valid full-screen record exercises the last VGA byte and a partial
    # final buffer. The pixel and palette bytes are generated for this test.
    synthetic = struct.pack("<HH", 320, 200) + bytes(range(256)) * 3 + bytes(range(256)) * 250
    cases = (
        ("reference", original, logo, 0),
        ("rebuilt", rebuilt, logo, 0),
        ("full_height", rebuilt, synthetic, 0),
        ("truncated", rebuilt, synthetic[:-1], 1),
        ("out_of_range", rebuilt, struct.pack("<HH", 320, 201), 1),
        ("missing", rebuilt, None, 1),
    )
    status = {}
    with TemporaryDirectory(prefix="wrf-fade-dosbox-") as directory:
        for name, program, data, expected in cases:
            status[name] = run_case(args.dosbox.resolve(), Path(directory) / name, program, data,
                                    parent_layout=name in ("reference", "rebuilt"))
            if status[name] != expected:
                raise ValueError(f"{name}: DOS returned {status[name]}, expected {expected}")
    report = {"input_sha256": sha256(logo).hexdigest(), "reference_sha256": REFERENCE,
              "rebuilt_sha256": sha256(rebuilt).hexdigest(), "dos_exit_codes": status}
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print(f"PASS {len(cases)} DOSBox executions")


if __name__ == "__main__":
    main()
