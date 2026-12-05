#!/usr/bin/env python3
"""Build a DOS MZ+LE from the BOINK C scene and the shared PMODE/W loader."""

import argparse
from hashlib import sha256
from pathlib import Path
import struct
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, compile_program, extender, make_le
from le_image import load_le

WAV = SOURCE.parents[2] / "tools/wav-patch"
SOURCES = (
    SOURCE / "boink_entry_info.S", SOURCE / "boink_main.c", SOURCE / "boink_timer.c",
    SOURCE / "boink_video.c", SOURCE / "indexed_media.c", SOURCE / "boink_audio.c",
    WAV / "wav.c", WAV / "solo.c",
)


def build(stub_source):
    with TemporaryDirectory(prefix="wrf-boink-c-") as directory:
        image, fixups = compile_program(Path(directory), SOURCES, "boink_main")
    if image[5:9] != b"WBO1" or not {9, 13}.issubset(at for at, _ in fixups):
        raise ValueError("missing BOINK linked checkpoint record")
    _, irq_return = struct.unpack_from("<II", image, 9)
    if image[irq_return] != 0xcf:
        raise ValueError("BOINK's interrupt exit checkpoint must point to IRET")
    result = make_le(extender(stub_source), image, fixups, "boink")
    load_le(result)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stub_source", type=Path, help="prepared SETUP.EXE with the PMODE/W extender")
    parser.add_argument("output", type=Path, help="new BOINK.EXE path")
    args = parser.parse_args()
    binary = build(args.stub_source)
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"BOINK C sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
