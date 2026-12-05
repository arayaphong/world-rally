#!/usr/bin/env python3
"""Inventory the statically identified BOINK transfers from a prepared game."""

import argparse
from collections import Counter
import csv
from hashlib import sha256
import json
from pathlib import Path
import struct

from le_image import load_le

KNOWN_IMAGE = "7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25"
KNOWN_FONT = "bcbec750d4fb75bad21dd359a077e66dd172e409e8f86384020b66c85233f3de"

# end, stride, first destination, kind
MIXER_LOOPS = {
    0x69CF3: (0x6CEC0, 14, 0x69CFC, "mix one DMA block from a playing channel"),
    0x6CF79: (0x70144, 14, 0x6CF80, "mix up to the end of a playing sample"),
    0x70253: (0x73420, 14, 0x7025C, "resume mixing a looped sample to the end of the buffer"),
    0x734E8: (0x74A44, 6, 0x734F0, "fill remaining output for a disabled/exhausted channel"),
    0x74AB9: (0x75C82, 5, 0x74ABC, "convert one accumulator block to unsigned 8-bit DMA samples"),
    0x75CD9: (0x783F6, 11, 0x75CDC, "convert one accumulator block to signed 16-bit DMA samples"),
}

# table, number of entries controlled by the index, dispatch phase
EFFECT_TABLES = {
    0x6953C: (0x69595, 16, "MOD first tick effect"),
    0x6957C: (0x69615, 16, "MOD subsequent tick effect"),
    0x69909: (0x695D5, 16, "MOD first tick E command"),
    0x69919: (0x69655, 16, "MOD subsequent tick E command"),
}

EXTRA = {
    0x24987: 0x2493D,  # generic font engine helper
    0x325C1: 0x324B0,  # registered IRQ0
    0x33DF5: 0x33D1D,  # direct call into RAM generated at runtime
    0x69909: 0x698FB,
    0x69919: 0x6990B,
}

INTERRUPTS = {0x10: "video BIOS", 0x21: "DOS", 0x31: "DPMI"}


def digest(data):
    return sha256(data).hexdigest()


def verify(data, expected, label):
    if digest(data) != expected:
        raise ValueError(f"unexpected {label} SHA-256: {digest(data)}")


def cstring(data, start):
    return data[start:data.index(b"\0", start)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="prepared game root with WorldRal and wrf")
    parser.add_argument("inventory", type=Path, help="previous BOINK-indirect.csv")
    parser.add_argument("output", type=Path, help="directory for result files")
    args = parser.parse_args()

    executable = (args.game / "WorldRal/GO/BOINK.EXE").read_bytes()
    font = (args.game / "wrf/DATA/FON16X16.COD").read_bytes()
    verify(executable, KNOWN_IMAGE, "prepared BOINK")
    verify(font, KNOWN_FONT, "FON16X16.COD")
    layout = load_le(executable)
    image, base = layout.image, layout.image_base

    def at(address, count):
        offset = address - base
        if offset < 0 or offset + count > len(image):
            raise ValueError(f"address {address:#x} is out of range")
        return image[offset:offset + count]

    def table(address, count):
        return struct.unpack(f"<{count}I", at(address, count * 4))

    captions = [cstring(image, pointer - base) for pointer in table(0x3B356, 20)]
    valid_assets = at(0x3B46A, 20 * 15)
    lookup = at(0x24AA5, 99)
    caption_chars = sorted({ch for index, name in enumerate(captions) if index % 5 != 4 for ch in name})
    glyphs = []
    for ch in caption_chars:
        index = lookup.index(ch)
        if index >= 43:
            raise ValueError(f"glyph index for {ch:#x} is outside the installed font table")
        pixels, code = struct.unpack_from("<II", font, index * 8)
        if not 0 <= pixels <= code < len(font) - 43 * 8:
            raise ValueError(f"glyph index {index} is outside the installed font")
        glyphs.append((chr(ch), index, 0x27ACC + 43 * 8 + code))

    previous = []
    with args.inventory.open(newline="") as source:
        for row in csv.DictReader(source):
            previous.append((base + int(row["instruction_object_offset"], 16),
                             base + int(row["procedure_object_offset"], 16)))
    if len(previous) != 60 or len(dict(previous)) != 60:
        raise ValueError("unexpected baseline Ghidra inventory")
    if set(EXTRA) & set(dict(previous)):
        raise ValueError("supplemental inventory overlaps the baseline")

    def identify(address):
        data = at(address, 6)
        if data[0] == 0xCD and data[1] in INTERRUPTS:
            return (data[:2].hex(), "software interrupt", f"INT {data[1]:02X}h",
                    f"{INTERRUPTS[data[1]]} through the current protected-mode vector")
        if address in EFFECT_TABLES:
            if data[:2] not in (b"\xff\xd0", b"\xff\xe0"):
                raise ValueError(f"unexpected effect transfer opcode at {address:#x}")
            table_addr, count, phase = EFFECT_TABLES[address]
            if not any(at(source, 7) == b"\x8b\x04\x85" + struct.pack("<I", table_addr)
                       for source in range(address - 7, address)):
                raise ValueError(f"unexpected effect table load before {address:#x}")
            destinations = table(table_addr, count)
            if any(not base <= target < base + len(image) for target in destinations):
                raise ValueError(f"effect target outside BOINK at {address:#x}")
            return (data[:2].hex(), "table dispatch", " ".join(map(hex, destinations)), phase)
        if address in MIXER_LOOPS:
            end, stride, first, purpose = MIXER_LOOPS[address]
            if data[:2] not in (b"\xff\x25", b"\xff\xe0", b"\xff\xe5"):
                raise ValueError(f"unexpected calculated transfer opcode at {address:#x}")
            if end - 910 * stride != first:
                raise ValueError(f"bad unrolled loop bounds at {address:#x}")
            return (data[:6 if data[1] == 0x25 else 2].hex(), "calculated loop entry",
                    f"{end:#x} - {stride}*N, N=0..910", purpose)
        if address == 0x3B682 and data[:2] == b"\xff\xd3":
            return (data[:2].hex(), "resource entry", " ".join(hex(row[2]) for row in glyphs),
                    "caption glyph entrypoints from installed FON16X16.COD")
        if address == 0x24987 and data[:2] == b"\xff\xd3":
            return (data[:2].hex(), "resource entry", "font_base + 8*glyph_count + glyph_entry_offset",
                    "generic font helper using font descriptor 0x24999 and glyph lookup at 0x249A5")
        if address == 0x325C1 and data == b"\xff\x2d\xfe\x47\x02\x00":
            return (data.hex(), "saved IRQ handler", "far vector loaded from 0x247FE",
                    "DPMI Get Protected Mode Interrupt Vector for IRQ0 in 0x109D4")
        if address == 0x33DF5 and data[:5] == b"\xe8\x16\x00\x00\x00":
            return (data[:5].hex(), "generated code", "0x33E10",
                    "direct transfer to a dynamically generated scanline procedure from 0x34AF4")
        raise ValueError(f"unclassified instructions at {address:#x}")

    args.output.mkdir(parents=True, exist_ok=True)
    totals = Counter()
    vectors = Counter()
    with (args.output / "transfers.csv").open("w", newline="") as target:
        writer = csv.writer(target, lineterminator="\n")
        writer.writerow(("source", "object_offset", "elf_address", "file_offset", "procedure_elf_address",
                         "opcode", "kind", "static_targets", "evidence"))
        for address, procedure in sorted(previous + list(EXTRA.items())):
            opcode, kind, destination, evidence = identify(address)
            source = "additional" if address in EXTRA else "baseline"
            totals[f"{source}: {kind}"] += 1
            if kind == "software interrupt":
                vectors[destination] += 1
            writer.writerow((source, hex(address-base), hex(address), hex(layout.file_offset(address)),
                             hex(procedure), opcode, kind, destination, evidence))
    with (args.output / "caption-glyphs.csv").open("w", newline="") as target:
        writer = csv.writer(target, lineterminator="\n")
        writer.writerow(("character", "index", "elf_address"))
        writer.writerows((ch, index, hex(address)) for ch, index, address in glyphs)

    summary = {
        "boink_sha256": digest(executable),
        "font_sha256": digest(font),
        "base": hex(base),
        "totals": dict(sorted(totals.items())),
        "interrupts": dict(sorted(vectors.items())),
        "prepared_visual_asset_slots": sum(b"-----------" not in valid_assets[i:i+15] for i in range(0, len(valid_assets), 15)),
        "prepared_caption_glyph_targets": len({address for _, _, address in glyphs}),
    }
    (args.output / "static-summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
