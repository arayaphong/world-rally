#!/usr/bin/env python3
"""Compile and link freestanding C and the DOS runtime into a RALLY MZ executable."""

import argparse
from hashlib import sha256
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory


SOURCE = Path(__file__).resolve().parents[1] / "src/dos"
RALLY_SOURCES = (SOURCE / "rally_main.c", SOURCE / "rally_dispatch.c")
CHECKPOINTS = (
    "rally_roots_parsed", "rally_dispatch_ready", "rally_state_readback",
    "rally_program_root_offset", "rally_resource_root_offset",
    "rally_stage", "rally_shared", "rally_previous_mode",
)
CC_FLAGS = (
    "-m16", "-march=i386", "-Os", "-ffreestanding", "-fno-pic", "-fno-pie",
    "-fno-stack-protector", "-fno-asynchronous-unwind-tables", "-fno-unwind-tables",
    "-mpreferred-stack-boundary=2", "-mincoming-stack-boundary=2", "-Wall", "-Wextra", "-Werror",
)


def compile_image(work, sources, *, assembly=SOURCE / "rally_runtime.S",
                  linker=SOURCE / "rally_runtime.ld"):
    runtime = work / "runtime.o"
    subprocess.run(["as", "--32", "-o", runtime, assembly], check=True)
    objects = [runtime]
    for index, path in enumerate(sources):
        result = work / f"rally-{index}.o"
        subprocess.run(["gcc", *CC_FLAGS, "-I", SOURCE, "-c", path, "-o", result], check=True)
        objects.append(result)
    linked = work / "rally.elf"
    subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "--no-warn-rwx-segments",
                    "-T", linker, "-o", linked, *objects], check=True)
    flat = work / "rally.bin"
    subprocess.run(["objcopy", "-O", "binary", linked, flat], check=True)
    symbols = {}
    for line in subprocess.check_output(["nm", "--defined-only", linked], text=True).splitlines():
        address, _, name = line.split()
        symbols[name] = int(address, 16)
    return flat.read_bytes(), symbols


def encode_mz(image, symbols):
    if (image[:1] != b"\xe9" or image[3:7] != b"WRF1" or
            struct.unpack_from("<8H", image, 7) != tuple(symbols[name] for name in CHECKPOINTS)):
        raise ValueError("invalid RALLY entry or runner checkpoint directory")
    if symbols["rally_entry"] != 0 or symbols["__bss_end"] < len(image):
        raise ValueError("unexpected image or entry layout")
    return encode_single_segment_mz(image, symbols["__stack_top"])


def encode_single_segment_mz(image, stack):
    min_extra = (stack + 15) // 16 - (len(image) + 15) // 16
    # The image uses one segment and every code/data reference is a linked offset.
    header_size = 32
    size = len(image) + header_size
    header = struct.pack("<14H", 0x5a4d, size % 512, (size + 511) // 512, 0,
                         header_size // 16, min_extra, 0xffff, 0, stack,
                         0, 0, 0, 0x1c, 0)
    return header.ljust(header_size, b"\0") + image


def build(sources):
    with TemporaryDirectory(prefix="wrf-rally-build-") as scratch:
        image, symbols = compile_image(Path(scratch), sources)
    return encode_mz(image, symbols), symbols


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="new path for RALLY.EXE")
    args = parser.parse_args()
    if args.output.exists():
        parser.error("output already exists")
    executable, symbols = build(RALLY_SOURCES)
    with args.output.open("xb") as output:
        output.write(executable)
    print(f"RALLY sha256={sha256(executable).hexdigest()} size={len(executable)} "
          f"stack=0000:{symbols['__stack_top']:04x} parent={symbols['__parent_paragraphs']:04x}")


if __name__ == "__main__":
    main()
