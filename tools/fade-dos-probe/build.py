#!/usr/bin/env python3
"""Build a DOS MZ trial with FADE's palette writer replaced by compiled C."""

import argparse
from hashlib import sha256
from pathlib import Path
from struct import pack_into, unpack_from
import subprocess
from tempfile import TemporaryDirectory


SOURCE_SHA = "716b4e9871d44d2fa617226e52ae45ccd9608c02e4096d68cf0b4987db3efdf4"
PALETTE_ENTRY = 0x026D
PAYLOAD_CAPACITY = 0x0200
SOURCE = Path(__file__).resolve().parent


def build_payload(work):
    subprocess.run(["gcc", "-m32", "-c", SOURCE / "entry.S", "-o", "entry.o"], cwd=work, check=True)
    subprocess.run([
        "gcc", "-m16", "-march=i386", "-Os", "-ffreestanding", "-fno-pic", "-fno-pie",
        "-fno-stack-protector", "-fno-asynchronous-unwind-tables", "-fno-unwind-tables",
        "-mpreferred-stack-boundary=2", "-mincoming-stack-boundary=2", "-Wall", "-Wextra",
        "-Werror", "-c", SOURCE / "palette.c", "-o", "palette.o",
    ], cwd=work, check=True)
    subprocess.run([
        "ld", "-m", "elf_i386", "-Ttext", "0", "-e", "fade_probe_entry",
        "-o", "payload.elf", "entry.o", "palette.o",
    ], cwd=work, check=True)
    symbols = subprocess.check_output(["nm", "payload.elf"], cwd=work, text=True)
    if "00000000 T fade_probe_entry" not in symbols.splitlines():
        raise ValueError("Unexpected address of the far-call bridge")
    subprocess.run([
        "objcopy", "-O", "binary", "--only-section=.text", "payload.elf", "payload.bin",
    ], cwd=work, check=True)
    payload = (work / "payload.bin").read_bytes()
    if not 0 < len(payload) <= PAYLOAD_CAPACITY:
        raise ValueError("Payload must fit in the reserved prefix")
    return payload


def patch_executable(original, payload):
    header = unpack_from("<14H", original)
    header_size = header[4] * 16
    paragraphs = PAYLOAD_CAPACITY // 16
    result = bytearray(original[:header_size])
    image = bytearray(original[header_size:])
    if image[PALETTE_ENTRY:PALETTE_ENTRY + 5] != bytes.fromhex("c8 00 00 00 1e"):
        raise ValueError("Unexpected FADE palette prologue")
    table = header[12]
    table_end = table + header[3] * 4
    if table_end + 4 > header_size:
        raise ValueError("No space for the new far-jump relocation")

    # Keep the probe below the shifted original image and its runtime data/stack.
    for record in range(table, table_end, 4):
        offset, segment = unpack_from("<HH", result, record)
        target = segment * 16 + offset
        relative_segment = unpack_from("<H", image, target)[0]
        pack_into("<H", image, target, (relative_segment + paragraphs) & 0xffff)
        pack_into("<H", result, record + 2, segment + paragraphs)

    # JMP FAR to prefix offset zero, with the segment fixed up by the DOS loader.
    pack_into("<BHH", image, PALETTE_ENTRY, 0xEA, 0, 0)
    pack_into("<HH", result, table_end, PALETTE_ENTRY + 3, paragraphs)
    pack_into("<H", result, 0x06, header[3] + 1)
    pack_into("<H", result, 0x0E, header[7] + paragraphs)
    pack_into("<H", result, 0x16, header[11] + paragraphs)
    result.extend(payload.ljust(PAYLOAD_CAPACITY, b"\0"))
    result.extend(image)
    pack_into("<HH", result, 0x02, len(result) % 512, (len(result) + 511) // 512)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="unpacked FADE.EXE with the supported SHA-256")
    parser.add_argument("output", type=Path, help="path for the new trial executable")
    args = parser.parse_args()
    original = args.source.read_bytes()
    if sha256(original).hexdigest() != SOURCE_SHA:
        parser.error("expected the supported unpacked FADE.EXE")
    if args.output.exists():
        parser.error("output already exists")

    with TemporaryDirectory(prefix="wrf-fade-dos-build-") as directory:
        payload = build_payload(Path(directory))
    result = patch_executable(original, payload)
    with args.output.open("xb") as output:
        output.write(result)
    print(f"FADE sha256={sha256(result).hexdigest()} payload={len(payload)} "
          f"prefix={PAYLOAD_CAPACITY} palette_entry=0000:0000 relocations=137")


if __name__ == "__main__":
    main()
