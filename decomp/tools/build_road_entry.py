#!/usr/bin/env python3
"""Build the DOS MZ entry for the prepared ROAD engine."""

import argparse
from hashlib import sha256
from pathlib import Path

from build_rally import SOURCE, build


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="new ROAD.EXE path")
    args = parser.parse_args()
    image, _ = build([SOURCE / "road_entry.c"])
    with args.output.open("xb") as file:
        file.write(image)
    print(f"ROAD entry sha256={sha256(image).hexdigest()} size={len(image)}")


if __name__ == "__main__":
    main()
