#!/usr/bin/env python3
"""Compare a static BOINK asset composition to the DOS VGA oracle without running any game scene."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import struct

from PIL import Image


def raw(path, width, height):
    data = path.read_bytes()
    if (data[:8] != b"mhwanh\0\x04" or len(data) != 800 + width * height
            or struct.unpack_from(">3H", data, 8) != (width, height, 256)):
        raise ValueError(f"invalid RAW: {path}")
    return data[32:800], data[800:]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prepared", type=Path)
    parser.add_argument("library", type=Path)
    args = parser.parse_args()
    art = args.prepared / "wrf/GO"
    folder = args.prepared / "wrf/DATA"
    dll = ctypes.CDLL(str(args.library.resolve()))
    dll.front_font_decode.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p,
                                      ctypes.c_uint, ctypes.c_uint, ctypes.c_uint]
    dll.front_text.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_uint, ctypes.c_uint,
                               ctypes.c_uint, ctypes.c_int, ctypes.c_int, ctypes.c_char_p]
    dll.front_text.restype = None
    for filename, edge, count in (("FONT8X82.COD", 8, 99), ("FON16X16.COD", 16, 43)):
        cod = (folder / filename).read_bytes()
        raster = ctypes.create_string_buffer(edge * edge * count)
        if dll.front_font_decode(cod, len(cod), raster, edge, edge, count) != 1:
            raise ValueError(f"could not decode {filename}")

    mountains, bg = raw(art / "INTENGL.RAW", 320, 200)
    car_palette, _ = raw(art / "INTCAR.RAW", 90, 70)
    palette = bytearray(car_palette)
    palette[192*3:224*3] = mountains[192*3:224*3]
    indices = ctypes.create_string_buffer(bg, len(bg))
    dll.front_text(indices, raster, 16, 16, 43, 8, 40, b"1.1 scotland")
    dac = bytes(c >> 2 for c in palette)
    rgb = bytes((c << 2 | c >> 4) for c in dac)
    full_frame = b"".join(rgb[i*3:i*3+3] for i in indices.raw)
    oracle = Path(__file__).resolve().parents[1] / "2026-12-11-modern-os-port-1-4-1/before-road.png"
    with Image.open(oracle) as reference:
        if reference.size != (320, 200) or reference.convert("RGB").tobytes() != full_frame:
            raise ValueError("BOINK final composition differs from saved DOS VGA frame")

    print(json.dumps({"size": [320, 200], "palette_indices_sha256": hashlib.sha256(dac + indices.raw).hexdigest(),
                      "rgb_sha256": hashlib.sha256(full_frame).hexdigest(), "mismatched_pixels": 0}, indent=2))


if __name__ == "__main__":
    main()
