#!/usr/bin/env python3
"""Build the standalone C BIGI scene as a DOS LE executable."""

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
    sources = [SOURCE / name for name in ("bigi.c", "indexed_media.c", "vga_retrace.c")]
    sources.extend((driver / "wav.c", driver / "solo.c"))
    binary = build(args.stub_source, sources, entry_point="bigi_main", module="bigi")
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"BIGI sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
