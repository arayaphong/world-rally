#!/usr/bin/env python3
"""Build the DOS LE indexed RAW viewer for the SPLIT entry point."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from build_setup import SOURCE, build


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stub_source", type=Path, help="prepared executable with the common PMODE/W extender")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    binary = build(args.stub_source, (SOURCE / "split.c", SOURCE / "vga_retrace.c"),
                   entry_point="split_main", module="split")
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"SPLIT sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
