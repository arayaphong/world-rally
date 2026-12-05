#!/usr/bin/env python3
"""Build the standalone C START menu as a DOS LE executable."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from build_setup import SOURCE, build


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stub_source", type=Path, help="prepared SETUP.EXE providing PMODE/W")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    sources = [SOURCE / name for name in ("start.c", "indexed_media.c", "vga_retrace.c")]
    binary = build(args.stub_source, sources, entry_point="start_main", module="start")
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"START sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
