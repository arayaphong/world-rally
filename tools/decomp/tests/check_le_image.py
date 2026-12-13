#!/usr/bin/env python3
"""Check relocation and fail-closed behavior of the prepared ROAD LE mapper."""

from hashlib import sha256
from pathlib import Path
import struct
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from le_image import load_le


def main():
    source = Path(sys.argv[1]).read_bytes()
    if sha256(source).hexdigest() != "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a":
        raise ValueError("expected the prepared ROAD.EXE from phase 1.1")
    le = load_le(source)
    first = le.first_fixup
    if (le.data_file_offset != 0xde00 or first.source_offset != 0x1f
            or first.target_offset != 0x159
            or struct.unpack_from("<I", le.image, 0x1f)[0] != le.image_base + 0x159):
        raise ValueError("ROAD first fixup does not match the traced loader")

    header, = struct.unpack_from("<I", source, 0x3c)
    pages, = struct.unpack_from("<I", source, header + 0x48)
    fixup_pages, fixups = struct.unpack_from("<2I", source, header + 0x68)
    cases = (
        (0, b"XX", "expected an MZ header"),
        (header, b"LX", "expected a little-endian LE header"),
        (header + 0x28, b"\x00\x20", "expected at least one 4 KiB LE page"),
        (header + 0x70, b"\x00\xff\xff\xff", "ranges are inconsistent"),
        (header + pages + 3, b"\x01", "is not a sequential file-backed page"),
        (header + fixup_pages, b"\x01", "do not span the fixup records"),
        (header + fixup_pages + 4, b"\x01\x00\x00\x00", "truncated LE fixup"),
        (header + fixups + 1, b"\x01", "unsupported LE fixup"),
        (header + fixups + 2, b"\xfc\xff", "is outside its object"),
    )
    for position, replacement, expected in cases:
        mutated = source[:position] + replacement + source[position + len(replacement):]
        try:
            load_le(mutated)
        except ValueError as error:
            if expected in str(error):
                print(f"PASS {position:#x}: {error}")
                continue
            raise
        raise ValueError(f"LE mutation at file offset {position:#x} unexpectedly loaded")
    print(f"PASS ROAD first fixup and {len(cases)} rejected mutations")


if __name__ == "__main__":
    main()
