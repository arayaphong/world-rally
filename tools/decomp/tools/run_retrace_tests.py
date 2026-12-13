#!/usr/bin/env python3
"""Compare DOS VGA retrace polling with the routine in a prepared FADE.EXE."""

import argparse
from hashlib import sha256
from pathlib import Path
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
import run_palette_tests as fixture


SOURCE = fixture.ROOT / "tools/decomp/src/dos"
IMAGE_OFFSET = 0x02a0
ROUTINE_SIZE = 0x1e
# CRT base, scripted status samples, direction flag
CASES = {
    "ACTIVE": (0x03d4, [0x08, 0x00], 0),
    "DELAY": (0x03d4, [0x00, 0x00, 0x08, 0x08, 0x00], 0),
    "OTHERBIT": (0x03d4, [0x01, 0xf7, 0x89, 0x08, 0x01], 0),
    "MONO": (0x03b4, [0x07, 0x0f, 0x00], 0),
    "WRAP": (0x03fe, [0x00, 0x08, 0x00], 0),
    "REVERSE": (0x03d4, [0x08, 0x08, 0x00], 0x400),
}
NO_EDGE_CASES = {"NEVERON": [0, 0, 0], "NEVEROFF": [8, 8, 8]}


def build_c(work):
    subprocess.run(["as", "--32", "-o", "retrace-entry.o", SOURCE / "vga_retrace_entry.S"],
                   cwd=work, check=True)
    subprocess.run(["gcc", "-m16", "-march=i386", "-Os", "-ffreestanding", "-fno-pic",
                    "-fno-pie", "-fno-stack-protector", "-fno-asynchronous-unwind-tables",
                    "-fno-unwind-tables", "-mpreferred-stack-boundary=2", "-mincoming-stack-boundary=2",
                    "-Wall", "-Wextra", "-Werror", "-c", SOURCE / "vga_retrace.c", "-o", "retrace.o"],
                   cwd=work, check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-Ttext", "0", "-e", "vga_retrace_entry",
                    "--build-id=none", "-o", "retrace.elf", "retrace-entry.o", "retrace.o"],
                   cwd=work, check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", "retrace.elf", "retrace.bin"],
                   cwd=work, check=True)
    return (work / "retrace.bin").read_bytes()


def prepare_case(work, variant, name, base, samples, direction, symbols):
    directory = work / variant / name
    directory.mkdir()
    (directory / "PALTEST.COM").write_bytes((work / variant / "DRIVER.COM").read_bytes())
    (directory / "INPUT.BIN").write_bytes(struct.pack("<4H", 0, 0, 0, direction))
    (directory / "RETRACE.BIN").write_bytes(struct.pack("<H", base) + bytes(samples))
    capture = directory / "PORTS.BIN"
    command = [work / "dos-far-trace", directory / "PALTEST.COM", directory / "INPUT.BIN",
               *symbols, capture, directory / "RETRACE.BIN"]
    return command, capture


def trace_case(work, name, base, samples, direction, addresses):
    port = (base & 0xff00) | ((base + 6) & 0xff)
    expected = b"".join(struct.pack("<HB", port, value) for value in samples)
    registers = {}
    for variant, symbols in addresses.items():
        command, capture = prepare_case(work, variant, name, base, samples, direction, symbols)
        subprocess.run(command, check=True)
        trace = capture.read_bytes()
        *state, count = fixture.STATE.unpack_from(trace)
        if difference := fixture.compare_ports(expected, trace[fixture.STATE.size:], "IN"):
            raise ValueError(f"{name} {variant}: {difference}")
        if count != len(samples):
            raise ValueError(f"{name} {variant}: inconsistent IN count")
        state[-1] &= ~0x10  # AF is architecturally undefined after TEST.
        registers[variant] = state

    abi = (0x13572468, 0x24681357, 0x89ab7654, 0x765489ab, 0x89abcdef, 0x01234567,
           0x98765432, 0x7ff4, 0x1000, 0x2000, 0x244 | direction)
    fixture.equal_registers(name, abi, registers["ORIG"])
    fixture.equal_registers(name, abi, registers["REBUILT"])
    return {"case": name, "crtc_base": base, "port": port, "samples": samples,
            "return_registers": dict(zip(fixture.REGISTER_NAMES, abi))}


def verify_dosbox(work, dosbox, output):
    fixture.run_dosbox(work, dosbox, output, CASES)
    for name, (_, _, direction) in CASES.items():
        states = {}
        for variant in ("ORIG", "REBUILT"):
            result = (work / variant / name / "RESULT.BIN").read_bytes()
            *state, mask = fixture.DOS_STATE.unpack_from(result)
            if result[fixture.DOS_STATE.size:] != bytes(768) or mask != 0xff:
                raise ValueError(f"{name} {variant}: retrace changed the VGA palette or mask")
            state[-1] &= ~0x10
            if (state[-1] & 0x0cc5) != (0x44 | direction):
                raise ValueError(f"{name} {variant}: unexpected flags at far return")
            states[variant] = state
        fixture.equal_registers(name, states["ORIG"], states["REBUILT"])


def verify_no_edge(work, addresses):
    for name, samples in NO_EDGE_CASES.items():
        expected = f"unexpected IN at port 03da (event {len(samples) + 1})"
        for variant, symbols in addresses.items():
            command, _ = prepare_case(work, variant, name, 0x03d4, samples, 0, symbols)
            result = subprocess.run(command, capture_output=True, text=True, timeout=5)
            if result.returncode != 1 or expected not in result.stderr:
                raise ValueError(f"{name} {variant}: expected continued polling after the last sample")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fade", type=Path, help="FADE.EXE from the prepared game")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging binary")
    parser.add_argument("output", type=Path, help="new evidence directory")
    args = parser.parse_args()
    file_offset, original = fixture.read_routine(args.fade, IMAGE_OFFSET, ROUTINE_SIZE)
    args.output.mkdir(parents=True)
    with TemporaryDirectory(prefix="wrf-retrace-") as scratch:
        work = Path(scratch)
        compiled = build_c(work)
        addresses = {variant: fixture.build_fixture(work / variant, payload)
                     for variant, payload in (("ORIG", original), ("REBUILT", compiled))}
        fixture.build_trace_driver(work)
        reports = [trace_case(work, name, *case, addresses) for name, case in CASES.items()]
        verify_no_edge(work, addresses)
        verify_dosbox(work, args.dosbox.resolve(), args.output)

    fixture.write_json(args.output / "retrace-tests.json", {
        "baseline_sha256": fixture.probe.SOURCE_SHA, "routine_image_offset": IMAGE_OFFSET,
        "routine_file_offset": file_offset, "routine_size": len(original),
        "routine_sha256": sha256(original).hexdigest(), "c_payload_size": len(compiled),
        "c_payload_sha256": sha256(compiled).hexdigest(),
        "cases": reports, "continued_polling_in_both_variants": NO_EDGE_CASES,
        "dosbox_far_return_and_unchanged_vga": "pass",
    })
    for report in reports:
        print(f"PASS {report['case']}: {len(report['samples'])} reads of {report['port']:#05x} and far-return ABI")
    for name, samples in NO_EDGE_CASES.items():
        print(f"PASS {name}: both variants still polling after {len(samples)} samples")
    print("PASS DOSBox: far return and unchanged VGA DAC in both variants")


if __name__ == "__main__":
    main()
