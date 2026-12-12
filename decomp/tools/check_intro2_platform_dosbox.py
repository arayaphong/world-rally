#!/usr/bin/env python3
"""Compare INTRO2 keyboard state after exhaustive byte inputs through both IRQ paths."""

import argparse
import json
from hashlib import sha256
import os
from pathlib import Path
import struct
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road, status_batch
from le_image import load_le

IRQ1 = 0xab1
IRQ0_READ = 0x232bb
IRQ0_CONTINUE = 0x23328


def inspect(binary, patched, dosbox, work):
    work.mkdir()
    layout = load_le(binary)
    abi, test = work / "abi.o", work / "test.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_platform_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "intro2_platform_probe.c",
                    "-o", test], check=True)
    payload, symbols = link_payload(work, [abi, test], layout.file_backed_bytes, "test_keyboard",
                                    {"keyboard_irq": IRQ1, "timer_keyboard": IRQ0_READ})
    data_at = layout.data_file_offset
    irq1_opcode = binary[data_at + IRQ1]
    if patched:
        if irq1_opcode != 0xe9 or binary[data_at + IRQ0_READ + 2:data_at + IRQ0_READ + 4] != b"\xeb\x57":
            raise ValueError("Both production keyboard hooks must be present")
        irq1_entry = IRQ1 + 5 + struct.unpack_from("<i", binary, data_at + IRQ1 + 1)[0]
    else:
        if irq1_opcode != 0x60:
            raise ValueError("Unexpected stock IRQ1 entry")
        irq1_entry = IRQ1
    # With IN removed, AL carries the test byte. Finish IRQ0 immediately after
    # keyboard state changes. IRQ1 executes its original EOI and IRET.
    edits = [
        (data_at + irq1_entry + 1, "e460", "9090"),
        (data_at + IRQ0_READ, "e460", "9090"),
        (data_at + IRQ0_CONTINUE, "e86feeffff", "c390909090"),
        (data_at + layout.entry_offset, branch(b"\xe9", layout.entry_offset, 0x22ebd),
         branch(b"\xe9", layout.entry_offset, symbols["test_keyboard"])),
    ]
    binary, _ = patch_road(binary, layout, edits)
    probe, _ = append_payload(binary, payload)
    (work / "CHECK.EXE").write_bytes(probe)
    (work / "RUN.BAT").write_bytes(status_batch("CHECK.EXE"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env, stdout=log,
                       stderr=log, timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text())
    if status:
        raise ValueError(f"INTRO2 keyboard probe exited with DOS status {status} in {work}")
    return {"probe_sha256": sha256(probe).hexdigest(), "status": status,
            "irq1_decoder_entry": hex(irq1_entry), "irq0_input": hex(IRQ0_READ)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference, candidate = args.reference.read_bytes(), args.candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected prepared INTRO2 reference")
    output = args.output.resolve()
    output.mkdir(parents=True)
    report = {
        "dosbox": subprocess.check_output([args.dosbox.resolve(), "--version"], text=True).splitlines()[0],
        "scans_per_prefix": 256,
        "prefixes": list(range(5)),
        "total_cases_per_executable": 2560,
        "table_bytes_per_case": 128,
    }
    for role, binary in (("reference", reference), ("candidate", candidate)):
        report[role] = {"exe_sha256": sha256(binary).hexdigest(),
                        **inspect(binary, role == "candidate", args.dosbox.resolve(), output / role)}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS INTRO2 IRQ0 and IRQ1 scan decoding, 2560 states per executable")


if __name__ == "__main__":
    main()
