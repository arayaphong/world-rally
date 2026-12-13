#!/usr/bin/env python3
"""Compare the original FADE palette routine against its compiled C replacement."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[3]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "tools/fade-dos-probe"))
import build as probe


# Each case specifies a source offset, first DAC index, CX count and direction flag.
CASES = {
    "SINGLE": (0x1234, 7, 1, 0),
    "STARTUP": (0x0034, 0, 255, 0),
    "FULL": (0x0aee, 0, 256, 0),
    "DACWRAP": (0x4321, 0xfffe, 3, 0),
    "PTRWRAP": (0xfffe, 45, 3, 0),
    "REVERSE": (0x0001, 11, 3, 0x400),
    "ZERO": (0x1234, 0, 0, 0),
}
STATE = struct.Struct("<12I")
DOS_STATE = struct.Struct("<8I3HB")
DRIVER = ROOT / "tools/decomp/tests/palette_driver.S"
REGISTER_NAMES = ("EAX", "EBX", "ECX", "EDX", "ESI", "EDI", "EBP", "ESP", "DS", "ES", "FLAGS")


def build_fixture(directory, payload):
    directory.mkdir()
    (directory / "palette.bin").write_bytes(payload)
    subprocess.run(["as", "--32", "-o", "driver.o", DRIVER], cwd=directory, check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-Ttext", "0x100", "-e", "dos_entry", "--build-id=none",
                    "-o", "driver.elf", "driver.o"], cwd=directory, check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", "driver.elf", "DRIVER.COM"],
                   cwd=directory, check=True)
    symbols = {}
    for line in subprocess.check_output(["nm", "--defined-only", "driver.elf"], cwd=directory,
                                        text=True).splitlines():
        address, _, name = line.split()
        symbols[name] = address
    return [symbols[name] for name in ("fixture_start", "fixture_return", "fixture_input")]


def expected_ports(args):
    offset, first, count, direction = args
    stride = -1 if direction else 1
    ports = bytearray(b"\xc6\x03\xff")
    last = 0
    for color in range(count or 65536):
        ports.extend((0xc8, 3, (first + color) & 0xff))
        for _ in range(3):
            last = (offset ^ (offset >> 8) ^ 0x5a) & 0xff
            ports.extend((0xc9, 3, last >> 2))
            offset = (offset + stride) & 0xffff
    return bytes(ports), last


def compare_ports(expected, actual, instruction="OUT"):
    for offset, (left, right) in enumerate(zip(expected, actual)):
        if left != right:
            start = offset // 3 * 3
            port, value = struct.unpack_from("<HB", expected, start)
            found_port, found_value = struct.unpack_from("<HB", actual, start)
            return (f"{instruction} #{start // 3 + 1}: expected {port:#05x}={value:#04x}, "
                    f"got {found_port:#05x}={found_value:#04x}")
    if len(expected) != len(actual):
        return f"{instruction} count: expected {len(expected) // 3}, got {len(actual) // 3}"
    return None


def equal_registers(name, reference, rebuilt):
    differences = [f"{label}: {left:#x} != {right:#x}"
                   for label, left, right in zip(REGISTER_NAMES, reference, rebuilt) if left != right]
    if differences:
        raise ValueError(f"{name}: " + ", ".join(differences))


def run_port_cases(work, addresses):
    reports = []
    for name, args in CASES.items():
        expected, last = expected_ports(args)
        states = {}
        for variant, symbols in addresses.items():
            directory = work / variant / name
            path = directory / "PORTS.BIN"
            subprocess.run([work / "dos-far-trace", directory / "PALTEST.COM", directory / "INPUT.BIN",
                            *symbols, path], check=True)
            trace = path.read_bytes()
            registers = STATE.unpack_from(trace)
            if difference := compare_ports(expected, trace[STATE.size:]):
                raise ValueError(f"{name} {variant}: {difference}")
            states[variant] = registers[:-1]
            if registers[-1] != len(expected) // 3:
                raise ValueError(f"{name}: inconsistent OUT count")
        equal_registers(name, states["ORIG"], states["REBUILT"])
        eax, ebx, ecx, edx, esi, edi, ebp, esp, ds, es, flags = states["ORIG"]
        if (eax != (0x13572400 | (last >> 2)) or ebx != (0x24680000 | ((args[1] + args[2]) & 0xffff))
                or ecx != 0x89ab0000 or edx != 0x765403c8 or esi != 0x89abcdef or edi != 0x01234567
                or ebp != 0x98765432 or esp != 0x7ff4 or ds != 0x1000 or es != 0x2000
                or (flags & 0x401) != (args[3] | ((last >> 1) & 1))):
            raise ValueError(f"{name}: recorded DOS ABI differs from the documented contract")
        reports.append({"case": name, "source_offset": args[0], "first": args[1], "cx": args[2],
                        "direction_flag": bool(args[3]), "out_count": len(expected) // 3,
                        "return_registers": dict(zip(REGISTER_NAMES, states["ORIG"])),
                        "out_sha256": sha256(expected).hexdigest()})
    return reports


def run_dosbox(work, dosbox, output, cases):
    commands = ["@echo off"]
    for variant in ("ORIG", "REBUILT"):
        for name in cases:
            commands.extend((f"cd \\{variant}\\{name}", "PALTEST.COM"))
    (work / "RUN.BAT").write_bytes(("\r\n".join(commands) + "\r\n").encode("ascii"))
    with (output / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=max",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"], cwd=work,
                       env={**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"},
                       stdout=log, stderr=subprocess.STDOUT, timeout=60, check=True)


def run_dosbox_cases(work, dosbox, output, reports):
    run_dosbox(work, dosbox, output, CASES)
    for report in reports:
        name = report["case"]
        args = CASES[name]
        ref = (work / "ORIG" / name / "RESULT.BIN").read_bytes()
        rebuilt = (work / "REBUILT" / name / "RESULT.BIN").read_bytes()
        if len(ref) != DOS_STATE.size + 768 or len(rebuilt) != len(ref):
            raise ValueError(f"{name}: DOS did not write the complete state and DAC readback")
        registers = DOS_STATE.unpack_from(rebuilt)[:-1]
        equal_registers(name, DOS_STATE.unpack_from(ref)[:-1], registers)
        if ref[DOS_STATE.size - 1:] != rebuilt[DOS_STATE.size - 1:]:
            for index, (left, right) in enumerate(zip(ref[DOS_STATE.size - 1:], rebuilt[DOS_STATE.size - 1:])):
                if left != right:
                    location = "mask" if index == 0 else f"DAC index {(index - 1) // 3}/{('R', 'G', 'B')[(index - 1) % 3]}"
                    raise ValueError(f"{name}: DOS VGA {location}: original {left:#04x}, C {right:#04x}")
        mask = rebuilt[DOS_STATE.size - 1]
        if mask != 0xff:
            raise ValueError(f"{name}: VGA mask is {mask:#04x}")
        events, _ = expected_ports(args)
        # Later writes to the same index supersede earlier writes in wraparound cases.
        expected_colors = {}
        for offset in range(3, len(events), 12):
            index = events[offset + 2]
            expected_colors[index] = events[offset + 5:offset + 12:3]
        dac = rebuilt[DOS_STATE.size:]
        if any(dac[index * 3:index * 3 + 3] != expected_colors.get(index, bytes(3)) for index in range(256)):
            raise ValueError(f"{name}: DOS palette does not contain the expected colors")
        report["dosbox"] = {"return_registers": dict(zip(REGISTER_NAMES, registers)),
                            "dac_mask": mask, "dac_sha256": sha256(dac).hexdigest()}


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def read_routine(fade, image_offset, size):
    original = fade.read_bytes()
    if sha256(original).hexdigest() != probe.SOURCE_SHA:
        raise ValueError("input must be FADE.EXE from the supported prepared game")
    offset = struct.unpack_from("<H", original, 8)[0] * 16 + image_offset
    original_routine = original[offset:offset + size]
    if len(original_routine) != size or original_routine[-1] != 0xcb:
        raise ValueError("unexpected size or far return of the original routine")
    reloc_count = struct.unpack_from("<H", original, 6)[0]
    reloc_table = struct.unpack_from("<H", original, 0x18)[0]
    for pointer, segment in struct.iter_unpack("<HH", original[reloc_table:reloc_table + reloc_count * 4]):
        target = segment * 16 + pointer
        if image_offset - 1 <= target < image_offset + size:
            raise ValueError("MZ relocation overlaps the routine")
    return offset, original_routine


def build_trace_driver(work):
    trace_driver = work / "dos-far-trace"
    subprocess.run(["gcc", "-std=c11", "-Wall", "-Wextra", "-Werror",
                    ROOT / "tools/decomp/tests/dos_far_trace.c", "-o", trace_driver, "-lx86emu"], check=True)
    return trace_driver


def verify(fade, dosbox, output):
    offset, original_routine = read_routine(fade, probe.PALETTE_ENTRY, 0x33)
    with TemporaryDirectory(prefix="wrf-palette-test-") as scratch:
        work = Path(scratch)
        payload = probe.build_payload(work)
        addresses = {variant: build_fixture(work / variant, code)
                     for variant, code in (("ORIG", original_routine), ("REBUILT", payload))}
        build_trace_driver(work)
        for variant in addresses:
            for name, args in CASES.items():
                directory = work / variant / name
                directory.mkdir()
                (directory / "PALTEST.COM").write_bytes((work / variant / "DRIVER.COM").read_bytes())
                (directory / "INPUT.BIN").write_bytes(struct.pack("<4H", *args))
        results = run_port_cases(work, addresses)
        run_dosbox_cases(work, dosbox, output, results)

    reference, _ = expected_ports(CASES["SINGLE"])
    damaged = bytearray(reference)
    damaged[2] ^= 1
    mismatch = compare_ports(reference, damaged)
    if mismatch != "OUT #1: expected 0x3c6=0xff, got 0x3c6=0xfe":
        raise ValueError("synthetic mismatch was not localized correctly")
    write_json(output / "palette-tests.json", {"baseline_sha256": probe.SOURCE_SHA,
               "routine_file_offset": offset, "routine_image_offset": probe.PALETTE_ENTRY,
               "routine_size": len(original_routine), "routine_sha256": sha256(original_routine).hexdigest(),
               "c_payload_size": len(payload), "c_payload_sha256": sha256(payload).hexdigest(),
               "emulated_flags_mask": 0xed5, "source_palette_unchanged": True,
               "cases": results, "dosbox_register_and_vga_readback": "pass", "synthetic_mismatch": mismatch})
    for result in results:
        print(f"PASS {result['case']}: {result['out_count']} ordered OUTs, DOS ABI and VGA DAC readback")
    print(f"Comparator example: {mismatch}")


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
