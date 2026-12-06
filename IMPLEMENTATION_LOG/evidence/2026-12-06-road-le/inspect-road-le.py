#!/usr/bin/env python3
"""Read the prepared ROAD.EXE as MZ+LE and disassemble selected file offsets."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from le_image import load_le


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    data = args.road.read_bytes()
    image = load_le(data)
    le, = struct.unpack_from("<I", data, 0x3c)

    def header(field):
        return struct.unpack_from("<I", data, le + field)[0]

    def file_position(object_offset):
        return image.file_offset(image.image_base + object_offset)

    mz_paragraphs, = struct.unpack_from("<H", data, 8)
    ip, cs = struct.unpack_from("<HH", data, 0x14)
    mz_entry = (mz_paragraphs + cs) * 16 + ip
    entries_at = le + header(0x40)
    page_map_at = le + header(0x48)
    fixup_records_at = le + header(0x6c)
    objects = []
    for index in range(header(0x44)):
        words = struct.unpack_from("<6I", data, entries_at + 24 * index)
        objects.append(dict(zip(("memory_size", "preferred_base", "flags", "first_page",
                                 "page_count", "reserved"), words)))

    first_instruction = file_position(image.entry_offset)
    if first_instruction is None or data[first_instruction] != 0xe9:
        raise ValueError("Expected the prepared ROAD protected-mode entry JMP")
    relative, = struct.unpack_from("<i", data, first_instruction + 1)
    target = image.entry_offset + 5 + relative
    fixup = image.first_fixup
    if fixup is None:
        raise ValueError("Expected an LE fixup in the prepared ROAD")
    operand_at = file_position(fixup.source_offset)
    fixup_flags = data[fixup_records_at + 1]
    fixup_size = 9 if fixup_flags & 0x10 else 7
    report = {
        "target": str(args.road),
        "sha256": sha256(data).hexdigest(),
        "size": len(data),
        "mz": {"header_bytes": mz_paragraphs * 16, "cs": cs, "ip": ip, "entry_file_offset": mz_entry},
        "le": {
            "header_file_offset": le, "object_table_file_offset": entries_at, "objects": objects,
            "page_map_file_offset": page_map_at, "page_size": image.page_size,
            "page_count": image.page_count, "last_page_bytes": header(0x2c),
            "first_page_map_record_hex": data[page_map_at:page_map_at + 4].hex(),
            "last_page_map_record_hex": data[page_map_at + 4 * (image.page_count - 1):
                                             page_map_at + 4 * image.page_count].hex(),
            "data_pages_file_offset": image.data_file_offset, "entry_object": header(0x18),
            "initial_stack_object": header(0x20), "initial_stack_offset": header(0x24),
            "fixup_page_table_file_offset": le + header(0x68), "fixup_records_file_offset": fixup_records_at,
            "fixup_count": len(image.fixups), "cross_page_duplicate_records": image.duplicate_fixups,
            "first_fixup": {
                "record_hex": data[fixup_records_at:fixup_records_at + fixup_size].hex(),
                "operand_file_offset": operand_at, "operand_hex_on_disk": data[operand_at:operand_at + 4].hex(),
                "source_object_offset": fixup.source_offset, "target_object_offset": fixup.target_offset,
                "value_at_preferred_base": fixup.value,
            },
        },
        "entry_jump": {
            "source_object_offset": image.entry_offset, "source_file_offset": first_instruction,
            "bytes": data[first_instruction:first_instruction + 5].hex(),
            "target_object_offset": target, "target_file_offset": file_position(target),
        },
        "checkpoints": {name: {"object_offset": offset, "file_offset": file_position(offset)}
                        for name, offset in (("race_selector", 0x593e6), ("resource_digits", 0x5a112))},
    }
    args.output.mkdir()
    (args.output / "layout.json").write_text(json.dumps(report, indent=2) + "\n")
    ranges = (
        ("MZ real-mode stub", "i8086", mz_entry, mz_entry + 0x16),
        ("Protected-mode entry JMP", "i386", first_instruction, first_instruction + 5),
        ("First LE fixup operand", "i386", operand_at - 2, operand_at + 8),
        ("ROAD initializer", "i386", file_position(target), file_position(target + 0x58)),
        ("Scotland selector reader", "i386", file_position(0x593e6), file_position(0x59428)),
        ("Resource digits", "i386", file_position(0x5a112), file_position(0x5a15f)),
    )
    with (args.output / "file-offsets.asm").open("w") as assembly:
        for name, machine, start, end in ranges:
            listing = subprocess.check_output([
                "objdump", "-D", "-b", "binary", "-m", machine, "-Mintel",
                f"--start-address={start:#x}", f"--stop-address={end:#x}", args.road,
            ], text=True)
            assembly.write(f"\n# {name}\n")
            assembly.writelines(line.rstrip() + "\n" for line in listing.splitlines())


if __name__ == "__main__":
    main()
