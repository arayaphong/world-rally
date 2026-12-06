#!/usr/bin/env python3
"""Check the ROAD migration contract references against the prepared LE image."""

import argparse
import csv
from hashlib import sha256
from pathlib import Path
import re

from le_image import load_le


ROAD_SHA256 = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
LINE = re.compile(r"^([0-9a-f]+):\s+([0-9a-f]+)\s+(\S.*)$")
SITES = {
    1: (0x5df13, 0x5df19, 0x5df4d, 0x5df8d, 0x5dfb1),
    2: (0x5ef77, 0x5ef84, 0x5ef99, 0x5efa1, 0x5efc9, 0x5efd6, 0x5efe6,
        0x5effe, 0x5f011, 0x5f01c, 0x5f026, 0x5f02c, 0x31a03, 0x5f03b, 0x5f03d),
    3: (0x5e381, 0x5e3b4, 0x5e469, 0x5e4be, 0x5e4f5, 0x5e518, 0x5e526, 0x5e52f),
    4: (0x5dfe8, 0x5e00f, 0x5e06e, 0x5e0b4, 0x5e0b7),
    5: (0x5f043, 0x5f05d, 0x5f08c, 0x5f0d8, 0x5f1e2, 0x5f2e2),
    6: (0x5e7a0, 0x5e820, 0x5e903, 0x5e917, 0x5e965, 0x5e10d, 0x5e35e),
    7: (0x5ada6, 0x5ae3e, 0x5ae54, 0x5aea1, 0x5af32, 0x5af44, 0x5afaf, 0x5b034),
    8: (0x5a06e, 0x5a0c8, 0x5a0da, 0x5a146, 0x5a9ae, 0x5ab0b, 0x5ab12),
    9: (0x5f36e, 0x5f400, 0x5f47b, 0x5f4a2, 0x5f534, 0x5f5ff, 0x5f616),
    10: (0x5f820, 0x5f833, 0x5f851, 0x5f85d, 0x5f8a3, 0x5f8b2, 0x5f8b5, 0x5f8c0),
    11: (0x5f8c6, 0x5f8ea, 0x5f8f9, 0x5f900, 0x5f934, 0x5f98d, 0x5f998, 0x5f9c3),
    12: (0x5f9c9, 0x5f9ee, 0x5fa4a, 0x5fa60, 0x5fa6a, 0x5fb4d, 0x5fb65, 0x5fb8a),
    13: (0x6084d, 0x60860, 0x60885, 0x6088a, 0x60894, 0x60ad4, 0x60b97, 0x60bec),
    14: (0x60d24, 0x60d47, 0x60d59, 0x60d82, 0x60d98, 0x60dc1, 0x60dda, 0x60de1),
    15: (0x5fbf2, 0x5fc02, 0x5fc0d, 0x5fc18, 0x5fc2e, 0x5fc3a, 0x5fc4b, 0x5fc5d, 0x5fc5f),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("listing", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    image = args.road.read_bytes()
    if sha256(image).hexdigest() != ROAD_SHA256:
        raise SystemExit("Expected the prepared WAV ROAD.EXE")
    layout = load_le(image)
    instructions = {}
    for line in args.listing.read_text().splitlines():
        match = LINE.fullmatch(line)
        if match:
            position, encoding, instruction = match.groups()
            instructions[int(position, 16)] = (bytes.fromhex(encoding), instruction)

    rows = []
    for work, sites in SITES.items():
        for position in sites:
            if position not in instructions:
                raise ValueError(f"Missing instruction at {position:#x} for work {work}")
            encoding, instruction = instructions[position]
            if image[position:position + len(encoding)] != encoding:
                raise ValueError(f"Instruction bytes differ at {position:#x} for work {work}")
            rows.append((work, hex(position - layout.data_file_offset), hex(position), encoding.hex(), instruction))

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow(("work", "object_1_offset", "file_offset", "bytes", "instruction"))
        writer.writerows(rows)
    print(f"Verified {len(rows)} instruction references for {len(SITES)} work items")


if __name__ == "__main__":
    main()
