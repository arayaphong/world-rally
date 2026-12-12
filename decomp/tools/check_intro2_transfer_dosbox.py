#!/usr/bin/env python3
"""Test both actual INTRO2 transfer entries against 219 seeded bytes and guards."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from le_image import load_le


def run(binary, dosbox, work):
    work.mkdir()
    layout = load_le(binary)
    abi, test = work / "abi.o", work / "test.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_transfer_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "intro2_transfer_probe.c", "-o", test], check=True)
    code, symbols = link_payload(work, [abi, test], layout.file_backed_bytes, "test_transfer",
                                 {"copy_from_vga": 0x2ed3b, "copy_to_vga": 0x2ed61})
    entry = layout.entry_offset
    old = branch(b"\xe9", entry, 0x22ebd)
    new = branch(b"\xe9", entry, symbols["test_transfer"])
    binary, _ = patch_road(binary, layout, [(layout.data_file_offset + entry, old, new)])
    patched, _ = append_payload(binary, code)
    (work / "CHECK.EXE").write_bytes(patched)
    commands = ["@echo off", "check", "if errorlevel 1 goto failed", "echo PASS>RESULT.TXT",
                "goto done", ":failed", "echo FAIL>RESULT.TXT", ":done"]
    (work / "RUN.BAT").write_bytes(("\r\n".join(commands) + "\r\n").encode("ascii"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, stdout=log, stderr=log,
                       env=env, timeout=30, check=True)
    if (work / "RESULT.TXT").read_text().strip() != "PASS":
        raise ValueError(f"State transfer or guards differed in {work}")
    return {"probe_sha256": sha256(patched).hexdigest(), "passed": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = args.reference.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected prepared INTRO2 reference")
    output = args.output.resolve()
    output.mkdir(parents=True)
    report = {"tested_bytes_per_direction": 219, "guards_per_buffer": 2}
    for role, binary in (("reference", reference), ("candidate", args.candidate.read_bytes())):
        report[role] = {"exe_sha256": sha256(binary).hexdigest(),
                        **run(binary, args.dosbox.resolve(), output / role)}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS original and C state transfers in both directions, 219 bytes and adjacent guards")


if __name__ == "__main__":
    main()
