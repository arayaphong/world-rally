#!/usr/bin/env python3
"""Read the stock LE item and scheduling tables and optionally disassemble their code."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile


TOOLS = Path(__file__).resolve().parents[3] / "tools/decomp/tools"
sys.path.insert(0, str(TOOLS))
from check_road_le_checkpoints import ROAD_SHA256
from le_image import load_le


REGIONS = (
    ("player key direction masks", 0x50119, 0x501B1),
    ("field-box bonus pickup", 0x4CC70, 0x4CD27),
    ("player HUD and cooldown", 0x51DF2, 0x51EA6),
    ("contact effects", 0x4C4AC, 0x4C61C),
    ("dispatch gate", 0x52A4C, 0x52A96),
    ("single rear object and homing target", 0x52ABA, 0x52CCF),
    ("boost, trap, delayed effect, protection, and burst", 0x52CD4, 0x52F0D),
    ("moving-object insertion", 0x56B1C, 0x56B4A),
    ("AI timed delivery", 0x5C424, 0x5C45D),
    ("AI selects and schedules", 0x5C486, 0x5C56A),
)


def tables(source, file_offset):
    tables = {}
    locations = (("bonus", 0x4CEA6, 256), ("ai_far", 0x5C574, 19), ("ai_near", 0x5C587, 19))
    for name, offset, count in locations:
        values = list(source[offset:offset + count])
        tables[name] = {"le_offset": hex(offset), "file_offset": hex(file_offset + offset),
                        "counts": dict(sorted(Counter(values).items())), "entries": values}
    return tables


def scan_direct_selector_stores(source):
    # Match explicit 32-bit MOV stores with a +0x114 displacement, with or without SIB.
    start, stop = 0x20000, 0x684FA
    matches = []
    displacement = struct.pack("<I", 0x114)
    cursor = start
    while (at := source.find(displacement, cursor, stop)) >= 0:
        cursor = at + 1
        for size in (2, 3):
            instruction = at - size
            opcode, modrm = source[instruction:instruction + 2]
            if opcode not in (0x89, 0xC7) or modrm >> 6 != 2 or ((modrm & 7) == 4) != (size == 3):
                continue
            if opcode == 0xC7 and modrm & 0x38:
                continue
            end = at + (8 if opcode == 0xC7 else 4)
            matches.append({"le_offset": hex(instruction), "bytes": source[instruction:end].hex()})
    return {"start": hex(start), "end_exclusive": hex(stop), "direct_mov_stores": matches}


def disassemble(source, out):
    with tempfile.TemporaryDirectory(prefix="road-ai-le-") as scratch:
        image = Path(scratch) / "object-1.bin"
        image.write_bytes(source)
        sections = []
        for name, start, stop in REGIONS:
            raw = subprocess.check_output(
                ["objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel",
                 f"--start-address={start:#x}", f"--stop-address={stop:#x}", image], text=True,
            )
            decoded = raw.split("Disassembly of section .data:", 1)[1].strip()
            listing = "\n".join(line.rstrip() for line in decoded.splitlines())
            sections.append(f"# {name} ({start:#x}–{stop:#x}, LE object 1)\n{listing}")
        out.write_text("\n\n".join(sections) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("--assembly", type=Path)
    args = parser.parse_args()
    binary = args.road.read_bytes()
    digest = sha256(binary).hexdigest()
    if digest != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    layout = load_le(binary)
    offset = layout.data_file_offset
    raw = binary[offset:offset + layout.file_backed_bytes]
    entries = {str(i): hex(entry) for i, entry in enumerate(struct.unpack_from("<9I", raw, 0x52A96), start=-1)}
    print(json.dumps({"source_sha256": digest, "object_file_offset": hex(offset), "tables": tables(raw, offset),
                      "dispatch_jump_table": {"le_offset": "0x52a96", "entries": entries},
                      "selector_store_scan": scan_direct_selector_stores(raw)}, indent=2))
    if args.assembly:
        disassemble(raw, args.assembly)


if __name__ == "__main__":
    main()
