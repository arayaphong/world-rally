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

WAV = SOURCE.parents[3] / "tools/wav-patch"
WAV_FLAGS = ("-fPIE", "-fno-builtin", "-mno-sse", "-mno-mmx", "-mpreferred-stack-boundary=2",
             "-fno-unwind-tables")
SOURCES = (
    SOURCE / "boink_entry_info.S", SOURCE / "boink_main.c", SOURCE / "boink_timer.c",
    SOURCE / "boink_video.c", SOURCE.parents[3] / "src/shared/indexed_media.c", SOURCE / "boink_audio.c",
    SOURCE / "boink_tracker.c",
    WAV / "wav.c", WAV / "solo.c",
)


def build(stub_source, *, link_image=None):
    with TemporaryDirectory(prefix="wrf-boink-c-") as directory:
        work = Path(directory)
        image, fixups = compile_program(work, SOURCES, "boink_main",
                                        source_flags={WAV / "wav.c": WAV_FLAGS, WAV / "solo.c": WAV_FLAGS})
        if link_image is not None:
            with link_image.open("xb") as output:
                output.write((work / "program.elf").read_bytes())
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
    parser.add_argument("--link-image", type=Path, help="save the linked ELF for DOSBox probe offsets")
    args = parser.parse_args()
    binary = build(args.stub_source, link_image=args.link_image)
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"BOINK C sha256={sha256(binary).hexdigest()} size={len(binary)}")


if __name__ == "__main__":
    main()
