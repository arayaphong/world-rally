#!/usr/bin/env python3
"""Build the indexed VGA slideshow player as a standalone DOS MZ executable."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_rally import SOURCE, compile_image, encode_single_segment_mz


def build():
    with TemporaryDirectory(prefix="wrf-fade-build-") as work:
        image, symbols = compile_image(
            Path(work), (SOURCE / "vga_slideshow.c", SOURCE / "vga_retrace.c"),
            assembly=SOURCE / "vga_slideshow_entry.S", linker=SOURCE / "vga_slideshow.ld",
        )
    if symbols["slideshow_entry"] != 0 or image[0] != 0xe9:
        raise ValueError("expected near JMP at DOS entry")
    return encode_single_segment_mz(image, symbols["__stack_top"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    executable = build()
    with args.output.open("xb") as output:
        output.write(executable)
    print(f"FADE sha256={sha256(executable).hexdigest()} size={len(executable)}")


if __name__ == "__main__":
    main()
