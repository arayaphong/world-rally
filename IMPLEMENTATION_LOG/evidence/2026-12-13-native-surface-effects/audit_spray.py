#!/usr/bin/env python3
"""Check Scotland spray metadata and native COD assets against the retail game."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import struct
import sys

REPO = Path(__file__).resolve().parents[3]
sys.path[:0] = [str(REPO / "tools/decomp/tools"), str(REPO / "tools/prepare-world-rally")]
from disc import DataTrack
from le_image import load_le


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("dos_install", type=Path, help="directory with ROAD.EXE and WRF.GOG")
    parser.add_argument("native_install", type=Path, help="directory with wrf/DATA")
    args = parser.parse_args()
    exe = (args.dos_install / "ROAD.EXE").read_bytes()
    image = load_le(exe)
    table = struct.unpack_from("<I", image.image, 0x5b87f)[0] - image.image_base
    descriptors = []
    for index in range(8):
        offset = table + index * 32
        factor, = struct.unpack_from("<i", image.image, offset)
        depth, = struct.unpack_from("<H", image.image, offset + 0x12)
        spray, = struct.unpack_from("<H", image.image, offset + 0x1e)
        descriptors.append({"tiles": [2 * index, 2 * index + 1], "factor": factor / 65536,
                            "depth": depth, "spray": spray})

    offsets = list(struct.iter_unpack("<hh", image.image[0x24342:0x24342 + 432]))
    source = (REPO / "src/native/scenes/road/road_spray_offsets.inc").read_text()
    native_offsets = [(int(x), int(y)) for x, y in re.findall(r"\{(-?\d+), (-?\d+)\}", source)]
    if offsets != native_offsets:
        raise ValueError("native tyre sprite offsets differ from ROAD")

    assets = {}
    instruments = []
    with (args.dos_install / "WRF.GOG").open("rb") as disc:
        track = DataTrack(disc)
        for path, sector, size in track.entries(track.root, Path(), set()):
            if path.as_posix() in ("DATA/DUST.COD", "DATA/DUST2.COD"):
                data = b"".join(track.payload(sector, size))
                native = (args.native_install / "wrf" / path).read_bytes()
                if data != native:
                    raise ValueError(f"installed {path} differs from the retail CD")
                assets[str(path)] = {"bytes": size, "sha256": digest(data)}
            if path.as_posix() == "SPL/ENGLAND.MOD":
                data = b"".join(track.payload(sector, size))
                for index in range(31):
                    label = data[20 + 30 * index:42 + 30 * index].rstrip(b"\0").decode("ascii")
                    if label and label != "-":
                        instruments.append({"sample": index + 1, "label": label})
    if len(assets) != 2 or not instruments:
        raise ValueError("missing effect assets on the CD")
    print(json.dumps({"road_sha256": digest(exe), "descriptor_source": hex(table),
                      "descriptors": descriptors, "matched_offset_pairs": len(offsets),
                      "matched_cod_assets": assets, "england_mod_samples": instruments},
                     indent=2))


if __name__ == "__main__":
    main()
