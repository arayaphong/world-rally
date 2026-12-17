#!/usr/bin/env python3
"""Extract the original ROAD branches used by the follow-up probes."""

import argparse
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools/decomp/tools"))
from check_road_le_checkpoints import ROAD_SHA256
from le_image import load_le

RANGES = (
    (0x30E4D, 0x30E6A),
    (0x4CC8D, 0x4CD29), (0x4C5CE, 0x4C611), (0x51E5F, 0x51EA6),
    (0x5291A, 0x5294C), (0x52A4C, 0x52A96), (0x52DFA, 0x52E1F),
    (0x56990, 0x569C3), (0x56B1C, 0x56B4A), (0x56B6F, 0x56B95),
    (0x5C424, 0x5C486), (0x5C53D, 0x5C569),
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    args = parser.parse_args()
    image = args.road.read_bytes()
    assert sha256(image).hexdigest() == ROAD_SHA256
    layout = load_le(image)
    data = image[layout.data_file_offset:layout.data_file_offset + layout.file_backed_bytes]
    print(f"# ROAD.EXE SHA-256 {ROAD_SHA256}")
    print("# Addresses are offsets within LE object 1.")
    for address in (0x52f0d, 0x6806c, 0x5ca6c):
        needle = address.to_bytes(4, "little")
        hits = (f"{offset:#x}" for offset in range(len(data)) if data.startswith(needle, offset))
        print(f"# Direct little-endian address operands for {address:#x}: {', '.join(hits)}")
    print("# Bonus table indices 16..20:", " ".join(str(n) for n in data[0x4CEA6 + 16:0x4CEA6 + 21]))
    with TemporaryDirectory() as directory:
        target = Path(directory) / "road-le.bin"
        target.write_bytes(data)
        for start, stop in RANGES:
            asm = subprocess.check_output(
                ["objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel",
                 f"--start-address={start:#x}", f"--stop-address={stop:#x}", target], text=True)
            print("\n".join(line.rstrip() for line in asm.splitlines()[6:]))


if __name__ == "__main__":
    main()
