#!/usr/bin/env python3
"""Compare C far-memory primitives with the prepared FADE executable."""

import argparse
from hashlib import sha256
import os
from pathlib import Path
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from run_palette_tests import ROOT, probe, write_json


SOURCE = ROOT / "tools/decomp/src/dos"
TESTS = ROOT / "tools/decomp/tests"
ROUTINES = {"fill": (0x0309, 0x19, b"\xcb"), "copy": (0x0322, 0x26, b"\xca\x02\x00")}
REGISTERS = ("EAX", "EBX", "ECX", "EDX", "ESI", "EDI", "EBP", "ESP", "CS", "DS", "ES", "FS", "FLAGS")
STATE = struct.Struct("<8I5H")
SEGMENT_SIZE = 65536
FLAGS_MASK = 0xed5

# Operation (fill, disjoint copy, same-segment copy), destination, source, count,
# fill register, and caller's FLAGS. Cases deliberately start with status bits set.
CASES = {
    "FILLZERO": (0, 0x1234, 0, 0, 0xf37a, 0xad7),
    "FILLONE": (0, 0x1234, 0, 1, 0xf37a, 0xad7),
    "FILLODD": (0, 0x1235, 0, 5, 0xf37a, 0xad7),
    "FILLEVEN": (0, 0x1234, 0, 6, 0xf37a, 0xad7),
    "FILLREV": (0, 0x1234, 0, 5, 0xf37a, 0xcd7),
    "FILLWRAP": (0, 0xfffe, 0, 5, 0xf37a, 0xad7),
    "FILLVGA": (0, 0, 0, 0xfa00, 0xf37a, 0xad7),
    "COPYZERO": (1, 0x0324, 0x0124, 0, 0, 0xad7),
    "COPYONE": (1, 0x0324, 0x0124, 1, 0, 0xcd7),
    "COPYODD": (1, 0x0345, 0x0124, 5, 0, 0xad7),
    "COPYEVEN": (1, 0x0344, 0x0125, 6, 0, 0xad7),
    "COPYREV": (1, 0x0344, 0x0124, 5, 0, 0xcd7),
    "COPYWRAP": (1, 0xfffe, 0xfffc, 7, 0, 0xad7),
    "OVERUP": (2, 0x0125, 0x0124, 9, 0, 0xad7),
    "OVERDOWN": (2, 0x0124, 0x0125, 9, 0, 0xad7),
    "OVERREV": (2, 0x0124, 0x0125, 9, 0, 0xcd7),
}


def build_symbols(path):
    return {name: int(address, 16) for address, _, name in
            (line.split() for line in subprocess.check_output(
                ["nm", "--defined-only", path], text=True).splitlines())}


def build_payload(work):
    compiler_flags = [
        "-m16", "-march=i386", "-Os", "-ffreestanding", "-fno-pic", "-fno-pie",
        "-fno-stack-protector", "-fno-asynchronous-unwind-tables", "-fno-unwind-tables",
        "-mpreferred-stack-boundary=2", "-mincoming-stack-boundary=2", "-Wall", "-Wextra", "-Werror",
    ]
    subprocess.run(["gcc", *compiler_flags, "-c", SOURCE / "far_memory.c", "-o", "far-memory.o"],
                   cwd=work, check=True)
    subprocess.run(["as", "--32", "-o", "entry.o", SOURCE / "far_memory_entry.S"],
                   cwd=work, check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-Ttext", "0", "--build-id=none", "-e", "dos_far_fill_entry",
                    "-o", "payload.elf", "entry.o", "far-memory.o"], cwd=work, check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", "payload.elf", "payload.bin"],
                   cwd=work, check=True)
    symbols = build_symbols(work / "payload.elf")
    return (work / "payload.bin").read_bytes(), {kind: symbols[f"dos_far_{kind}_entry"] for kind in ROUTINES}


def read_original(executable):
    if sha256(executable).hexdigest() != probe.SOURCE_SHA:
        raise ValueError("input must be FADE.EXE from the supported prepared game")
    count, paragraphs = struct.unpack_from("<HH", executable, 6)
    table = struct.unpack_from("<H", executable, 0x18)[0]
    relocations = [16 * segment + offset for offset, segment in
                   struct.iter_unpack("<HH", executable[table:table + 4 * count])]
    payloads = {}
    evidence = {}
    for kind, (start, size, return_opcode) in ROUTINES.items():
        file_offset = paragraphs * 16 + start
        payload = executable[file_offset:file_offset + size]
        if not payload.endswith(return_opcode) or any(start - 1 <= offset < start + size
                                                    for offset in relocations):
            raise ValueError(f"unexpected far return or MZ relocation in {kind}")
        payloads[kind] = payload
        evidence[kind] = {"image_offset": start, "file_offset": file_offset, "size": len(payload),
                          "sha256": sha256(payload).hexdigest()}
    return payloads, evidence


def build_fixture(directory, payloads, offsets):
    directory.mkdir()
    for kind, payload in payloads.items():
        (directory / f"{kind}.bin").write_bytes(payload)
    definitions = [f"--defsym={kind}_entry_offset={offset}" for kind, offset in offsets.items()]
    subprocess.run(["as", "--32", *definitions, "-o", "driver.o", TESTS / "far_memory_driver.S"],
                   cwd=directory, check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-Ttext", "0x100", "-e", "dos_entry",
                    "--build-id=none", "-o", "driver.elf", "driver.o"], cwd=directory, check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", "driver.elf", "MEMTEST.COM"],
                   cwd=directory, check=True)
    symbols = build_symbols(directory / "driver.elf")
    return [hex(symbols[name]) for name in ("fixture_start", "fixture_return", "fixture_input")]


def run_dosbox(work, dosbox, output):
    commands = ["@echo off"]
    for variant in ("ORIG", "REBUILT"):
        for name in CASES:
            commands.extend((f"cd \\{variant}\\{name}", "MEMTEST.COM"))
    (work / "RUN.BAT").write_bytes(("\r\n".join(commands) + "\r\n").encode("ascii"))
    with (output / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=max",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"], cwd=work,
                       env={**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"},
                       stdout=log, stderr=subprocess.STDOUT, timeout=60, check=True)


def expected_memory(case):
    operation, destination, source, count, value, flags = case
    target = bytearray((offset ^ (offset >> 8) ^ 0x5a) & 0xff for offset in range(SEGMENT_SIZE))
    second = bytes((offset ^ (offset >> 8) ^ 0xa5) & 0xff for offset in range(SEGMENT_SIZE))
    origin = second if operation == 1 else target
    fill_byte = bytes([value & 0xff])
    step = -2 if flags & 0x400 else 2
    for _ in range(count // 2):
        target[destination:destination + 2] = origin[source:source + 2] if operation else fill_byte * 2
        destination = (destination + step) & 0xffff
        source = (source + step) & 0xffff
    if count & 1:
        target[destination] = origin[source] if operation else fill_byte[0]
    return target, second


def verify_result(label, case, raw, memory):
    operation, destination, source, count, value, flags = case
    if len(raw) != STATE.size + SEGMENT_SIZE * 2:
        raise ValueError(f"{label}: wrong result size {len(raw)}")
    *registers, actual_flags = STATE.unpack_from(raw)
    cs = registers[8]
    destination_segment = cs + 0x1000
    status_flags = 0 if count & 1 else 0x44
    expected = (0x13570000 | destination, 0x24680000 | (source if operation else value),
                0x89ab0000, 0x76540000 | destination_segment, 0x89abcdef, 0x01234567, 0x98765432,
                0xabcd7ffc, cs, cs, cs + 0x0300, cs + 0x0200, (flags & 0x600) | status_flags)
    for name, got, want in zip(REGISTERS, [*registers, actual_flags & FLAGS_MASK], expected, strict=True):
        if got != want:
            raise ValueError(f"{label}: {name} {got:#x} != {want:#x}")
    for index, expected_segment in enumerate(memory):
        offset = STATE.size + index * SEGMENT_SIZE
        segment = raw[offset:offset + SEGMENT_SIZE]
        if segment != expected_segment:
            different = next(i for i, (actual, want) in enumerate(zip(segment, expected_segment)) if actual != want)
            raise ValueError(f"{label}: segment {index} offset {different:#06x}, "
                             f"got {segment[different]:#04x}, want {expected_segment[different]:#04x}")
    return dict(zip(REGISTERS, expected, strict=True))


def verify(fade, dosbox, output):
    originals, routines = read_original(fade.read_bytes())
    reports = []
    with TemporaryDirectory(prefix="wrf-far-memory-") as scratch:
        work = Path(scratch)
        payload, offsets = build_payload(work)
        addresses = {
            "ORIG": build_fixture(work / "ORIG", originals, dict.fromkeys(routines, 0)),
            "REBUILT": build_fixture(work / "REBUILT", dict.fromkeys(routines, payload), offsets),
        }
        trace = work / "trace"
        subprocess.run(["gcc", "-std=c11", "-Wall", "-Wextra", "-Werror", TESTS / "far_memory_trace.c",
                        "-o", trace, "-lx86emu"], check=True)
        for variant in addresses:
            for name, case in CASES.items():
                directory = work / variant / name
                directory.mkdir()
                (directory / "MEMTEST.COM").write_bytes((work / variant / "MEMTEST.COM").read_bytes())
                (directory / "INPUT.BIN").write_bytes(struct.pack("<6H", *case))
        run_dosbox(work, dosbox, output)
        for name, case in CASES.items():
            memory = expected_memory(case)
            values = {}
            for variant, symbols in addresses.items():
                directory = work / variant / name
                label = f"{name} {variant}"
                raw = subprocess.check_output([trace, directory / "MEMTEST.COM", directory / "INPUT.BIN", *symbols])
                values[variant] = verify_result(f"libx86emu {label}", case, raw, memory)
                verify_result(f"DOSBox {label}", case, (directory / "RESULT.BIN").read_bytes(), memory)
            if values["ORIG"] != values["REBUILT"]:
                raise ValueError(f"{name}: libx86emu return states differ")
            reports.append({"case": name, "operation": case[0], "destination_offset": case[1],
                            "source_offset": case[2], "count": case[3], "fill_register": case[4],
                            "input_flags": case[5], "return_registers": values["ORIG"],
                            "memory_sha256": [sha256(segment).hexdigest() for segment in memory]})
            print(f"PASS {name}: far ABI and two full segments match in libx86emu and DOSBox")
    write_json(output / "far-memory-tests.json", {"baseline_sha256": probe.SOURCE_SHA,
               "routines": routines, "c_payload_size": len(payload), "c_payload_sha256": sha256(payload).hexdigest(),
               "c_entry_offsets": offsets, "flags_mask": FLAGS_MASK, "cases": reports,
               "libx86emu_and_dosbox_far_return_and_memory": "pass"})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fade", type=Path, help="FADE.EXE from the prepared game")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging binary")
    parser.add_argument("output", type=Path, help="new evidence directory")
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    verify(args.fade.resolve(), args.dosbox.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
