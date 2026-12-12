#!/usr/bin/env python3
"""Compare SETUP's actual Sound Accept callbacks against emulated DOS hardware."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_setup import SETUP_REFERENCE_SHA256
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le


PROFILES = {
    "no-hardware": ("none", False),
    "sb16": ("sb16", False),
    "ultrasound": ("none", True),
}
CASES = (
    (0, 0x220),
    (0x10, 0x240),
    (0x10, 0x260),
    (0x20, 0x220),
    (0x20, 0x260),
    (0x21, 0x220),
    (0x21, 0x260),
    (0x22, 0x220),
    (0x22, 0x260),
    (0x11, 0x240),
    (0x23, 0x220),
)


def prepare(binary, work):
    layout = load_le(binary)
    base = layout.file_backed_bytes
    code, symbols = assemble("setup_sound_platform_probe.S", "sound-platform", work, base,
                             {"setup_accept_original_entry": 0x3381c})
    edits = [
        (layout.data_file_offset + layout.entry_offset, "e9ef870200",
         branch(b"\xe9", layout.entry_offset, base + symbols["probe_main"])),
        (layout.data_file_offset + 0x3388a, "e84fccfdff",
         branch(b"\xe9", 0x3388a, base + symbols["record_not_found"])),
    ]
    revised, _ = patch_road(binary, layout, edits)
    return append_payload(revised, code)[0]


def run(program, command, work, profile):
    work.mkdir()
    (work / "PROBE.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(
        b"@echo off\r\nprobe\r\nif errorlevel 1 goto end\r\necho ok>STATUS.TXT\r\n:end\r\n"
    )
    sb, gus = PROFILES[profile]
    options = (f"sbtype={sb}", "sbbase=220", f"gus={str(gus).lower()}", "gusbase=240",
               "memsize=16", "core=normal", "cpu_cycles=30000")
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([command, "--noprimaryconf", "--nolocalconf",
                        *(arg for option in options for arg in ("--set", option)),
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       env=env, cwd=work, stdout=log, stderr=subprocess.STDOUT, timeout=30, check=True)
    status = work / "STATUS.TXT"
    if not status.exists() or status.read_text().strip() != "ok":
        raise ValueError(f"Sound callback fixture did not return DOS 0: {work}")
    return (work / "SOUND.OUT").read_bytes()


def compare(reference, candidate, dosbox, output):
    """Check the byte records and the expected device selection in each profile."""
    original = reference.read_bytes()
    if sha256(original).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected prepared SETUP.EXE")
    output.mkdir(parents=True)
    roles = {"reference": original, "candidate": candidate.read_bytes()}
    programs = {}
    for name, binary in roles.items():
        work = output / name
        work.mkdir()
        programs[name] = prepare(binary, work)
    report = {"runs": {name: {"exe_sha256": sha256(binary).hexdigest(),
                             "probe_sha256": sha256(programs[name]).hexdigest()}
                       for name, binary in roles.items()},
              "checked": {"bytes_per_record": 12, "register": "EAX",
                          "success_flags": {"CF": 0, "ZF": 1}},
              "profiles": {}}
    for profile, (sb, gus) in PROFILES.items():
        left, right = (run(program, dosbox, output / name / profile, profile)
                       for name, program in programs.items())
        if left != right or len(left) != 12 * len(CASES):
            raise ValueError(f"{profile}: SETUP sound callbacks produced different or incomplete records")
        rows = []
        for expected, (card, error, port, leave, redraw) in zip(CASES, struct.iter_unpack("<BBHII", left)):
            accepted = (card == 0 or (gus and card == 0x10 and port == 0x240)
                        or (sb != "none" and card in (0x20, 0x21, 0x22) and port == 0x220))
            expected_flags = (1, 1) if accepted else (0x11223344, 0x55667788)
            if (card, port) != expected or error != int(not accepted) or (leave, redraw) != expected_flags:
                raise ValueError(f"{profile}: unexpected callback result {(card, error, port, leave, redraw)}")
            rows.append({"card": hex(card), "port": hex(port), "accepted": accepted,
                         "error_dialog": bool(error), "leave": hex(leave), "redraw": hex(redraw)})
        report["profiles"][profile] = {"sound_blaster": sb, "ultrasound": gus, "records": rows}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS SETUP Sound Accept: {len(CASES)} cases each on {len(PROFILES)} DOSBox hardware profiles")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(args.reference.resolve(), args.candidate.resolve(), args.dosbox.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
