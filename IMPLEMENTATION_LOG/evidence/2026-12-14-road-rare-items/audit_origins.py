#!/usr/bin/env python3
"""Locate stock item producers and rare-selector entries in ROAD and ROLLING."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
from le_image import load_le

LAYOUTS = {
    "ROAD.EXE": {
        "templates": 0x4EC38, "cars": 0x4F698, "jump": 0x52A96,
        "box": 0x4CEA6, "ai_far": 0x5C574, "ai_near": 0x5C587,
    },
    "ROLLING.EXE": {
        "templates": 0x4EB84, "cars": 0x4F5E4, "jump": 0x52A02,
        "box": 0x4CDF2, "ai_far": 0x5C4C8, "ai_near": 0x5C4DB,
    },
}
SIZES = {"box": 256, "ai_far": 19, "ai_near": 19}
MOV_STORES = (0x88, 0x89, 0xC6, 0xC7)


def occurrences(raw, pattern):
    cursor = 0
    while (at := raw.find(pattern, cursor)) >= 0:
        yield at
        cursor = at + 1


def register_displacement_writes(raw):
    """Find explicit MOV [reg+0x114] stores, including SIB and 16-bit prefixes."""
    displacement = struct.pack("<I", 0x114)
    entries = []
    for at in occurrences(raw, displacement):
        for prefix_size in (2, 3):
            start = at - prefix_size
            if start < 1:
                continue
            opcode, modrm = raw[start:start + 2]
            if opcode not in MOV_STORES or modrm >> 6 != 2 or ((modrm & 7) == 4) != (prefix_size == 3):
                continue
            if opcode in (0xC6, 0xC7) and modrm & 0x38:
                continue
            word = raw[start - 1] == 0x66 and opcode in (0x89, 0xC7)
            immediate = 1 if opcode == 0xC6 else (2 if word else 4) if opcode == 0xC7 else 0
            first = start - int(word)
            end = at + 4 + immediate
            entries.append({"le_offset": hex(first), "bytes": raw[first:end].hex()})
    return entries


def rel32_candidates(raw, targets):
    """Find direct relative calls, jumps and conditions to the supplied entry points."""
    found = []
    for at in range(len(raw) - 6):
        opcode = raw[at]
        if opcode in (0xE8, 0xE9):
            width = 1
        elif opcode == 0x0F and 0x80 <= raw[at + 1] <= 0x8F:
            width = 2
        else:
            continue
        end = at + width + 4
        destination = end + struct.unpack_from("<i", raw, at + width)[0]
        if destination in targets:
            found.append({"le_offset": hex(at), "target": hex(destination), "bytes": raw[at:end].hex()})
    return found


def read_templates(raw, base):
    result = []
    for slot in range(8):
        pos = base + slot * 0x14C
        if raw[pos + 0x148:pos + 0x14C] != b"mel\0":
            raise ValueError(f"unexpected template signature at {pos:#x}")
        selector = struct.unpack_from("<i", raw, pos + 0x114)[0]
        result.append({"slot": slot, "selector_le_offset": hex(pos + 0x114), "selector": selector})
    return result


def prepare(raw_bytes):
    layout = load_le(raw_bytes)
    offset = layout.data_file_offset
    image = raw_bytes[offset:offset + layout.file_backed_bytes]
    return layout, image


def audit_module(original, wav, offsets):
    layout, image = prepare(original)
    wav_layout, wav_image = prepare(wav)
    region_bytes = {}
    jump_base = offsets["jump"]
    handlers = dict(enumerate(struct.unpack_from("<9I", image, jump_base), start=-1))
    region_bytes["templates"] = (offsets["templates"], 8 * 0x14C)
    region_bytes["jump"] = (jump_base, 36)
    region_bytes["case_4"] = (handlers[4], handlers[5] - handlers[4])
    region_bytes["case_7"] = (handlers[7], 2)
    arrays = {}
    for key, length in SIZES.items():
        at = offsets[key]
        values = list(image[at:at + length])
        region_bytes[key] = (at, length)
        arrays[key] = {"le_offset": hex(at), "file_offset": hex(layout.data_file_offset + at),
                       "entries": values, "counts": dict(sorted(Counter(values).items())),
                       "fixup_sources": [hex(f.source_offset) for f in layout.fixups if f.target_offset == at]}
    destinations = {handlers[4], handlers[7]}
    by_handler = {hex(value): [hex(f.source_offset) for f in layout.fixups if f.target_offset == value]
                  for value in destinations}
    selector_addrs = {offsets["cars"] + i * 0x148 + 0x114 for i in range(8)}
    compare = {name: image[start:start + size] == wav_image[start:start + size]
               for name, (start, size) in region_bytes.items()}
    return {"retail_sha256": sha256(original).hexdigest(), "wav_sha256": sha256(wav).hexdigest(),
            "retail_data_start": hex(layout.data_file_offset), "wav_data_start": hex(wav_layout.data_file_offset),
            "original_and_wav_regions_equal": compare, "tables": arrays,
            "templates": read_templates(image, offsets["templates"]),
            "dispatch_entries": {str(key): hex(value) for key, value in handlers.items()},
            "rare_handler_fixup_sources": by_handler,
            "rare_handler_rel32_candidates": rel32_candidates(image, destinations),
            "absolute_selector_fixup_sources": [hex(f.source_offset) for f in layout.fixups
                                                if f.target_offset in selector_addrs],
            "explicit_mov_candidates": register_displacement_writes(image)}


def disassemble(raw, regions):
    with tempfile.TemporaryDirectory(prefix="wrf-rare-le-") as scratch:
        path = Path(scratch) / "object-1.bin"
        path.write_bytes(raw)
        blocks = []
        for title, start, stop in regions:
            text = subprocess.check_output(
                ["objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel",
                 f"--start-address={start:#x}", f"--stop-address={stop:#x}", path], text=True,
            )
            section = text.split("Disassembly of section .data:", 1)[1].strip()
            lines = "\n".join(line.rstrip() for line in section.splitlines())
            blocks.append(f"# {title} (LE {start:#x}–{stop:#x})\n{lines}")
        return "\n\n".join(blocks) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("retail", type=Path, help="directory containing original ROAD.EXE and ROLLING.EXE")
    parser.add_argument("wav", type=Path, help="directory containing the prepared WAV equivalents")
    parser.add_argument("--assembly", type=Path, help="write decoded excerpts on the ROAD effect and ROLLING producers")
    args = parser.parse_args()
    variants = {}
    for name, offsets in LAYOUTS.items():
        variants[name] = audit_module((args.retail / name).read_bytes(), (args.wav / name).read_bytes(), offsets)
    print(json.dumps(variants, indent=2, sort_keys=True))
    if args.assembly:
        _, road = prepare((args.retail / "ROAD.EXE").read_bytes())
        _, rolling = prepare((args.retail / "ROLLING.EXE").read_bytes())
        road_regions = (
            ("ROAD player-only item cue", 0x23D6E, 0x23DB0),
            ("ROAD jump flags produce an ascending arc", 0x50FA4, 0x510B0),
            ("ROAD selector 4", 0x52D97, 0x52DEC),
            ("ROAD selector 7", 0x52F21, 0x52F24),
            ("ROAD timer requests a jump except on its owner", 0x52F9F, 0x52FEB),
            ("ROAD timer decrement, palette update and camera shake", 0x530BC, 0x5318D),
        )
        rolling_regions = (
            ("ROLLING field-box producer", 0x4CC54, 0x4CC70),
            ("ROLLING AI delivery", 0x5C395, 0x5C3B1),
            ("ROLLING selector 4", 0x52D03, 0x52D58),
            ("ROLLING selector 7", 0x52E8D, 0x52E90),
        )
        args.assembly.write_text(disassemble(road, road_regions) + "\n" + disassemble(rolling, rolling_regions))


if __name__ == "__main__":
    main()
