#!/usr/bin/env python3
"""Build the C INTRO2 selection pages as a DOS LE executable."""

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
    driver = SOURCE.parents[2] / "tools/wav-patch"
    sources = [SOURCE / name for name in ("intro2.c", "indexed_media.c", "vga_retrace.c")]
    sources.extend((driver / "wav.c", driver / "solo.c"))
    binary = build(args.stub_source, sources, entry_point="intro2_main", module="intro2")
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"INTRO2 sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
