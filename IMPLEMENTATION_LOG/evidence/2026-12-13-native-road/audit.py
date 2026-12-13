#!/usr/bin/env python3
"""Check source constants against a development-only ROAD and summarize Scotland's data files."""
import argparse
import hashlib
import json
import struct
import sys
from pathlib import Path

repo = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(repo / "tools/decomp" / "tools"))
from le_image import load_le

def sha(data):
    return hashlib.sha256(data).hexdigest()

def walls(image):
    offset, = struct.unpack_from("<I", image.image, 0x5b82f)
    offset -= image.image_base
    first = offset
    records = []
    while struct.unpack_from("<I", image.image, offset)[0] != 0xffffffff:
        color, texture, *fields = struct.unpack_from("<Ii13h", image.image, offset)
        vertices = ", ".join("{{{}, {}, {}}}".format(*fields[i:i+3]) for i in range(0, 12, 3))
        records.append("    {"+f"{color}, {texture}, {{{vertices}}}"+"},")
        offset += 34
    checked = (repo / "src/native/scenes/road/road_walls.inc").read_text().splitlines()
    if records != checked[2:-1]:
        raise ValueError("source wall geometry differs from original Scotland table")
    return {"object_1_offset": hex(first), "count": len(records), "stride": 34,
            "sha256_including_orientation": sha(image.image[first:offset])}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("game", type=Path, help="reference root with WorldRal/ROAD.EXE and wrf/")
    args = p.parse_args()
    exe = (args.game/"WorldRal/ROAD.EXE").read_bytes()
    image = load_le(exe)
    paths = (["MAP/LEVEL00."+ext for ext in ["MAP","OBJ","POS","COD"]]
             +["BACK/"+name+".RAW" for name in ["BLOX00","SKY00AP1","SKY00AP2"]]
             +["DATA/CARS.MAW"]+[f"DATA/HERO{i}A.MAW" for i in range(8)]
             +["OBJS/OBJS00.MAW","TEXT/TEXT00.MAW","SPL/ENGLAND.MOD","MUSIC/TRACK05.WAV"]
             +["DATA/"+n+".COD" for n in ["FONT8X82","FNT32X32","FONT8X16","SPD16X16","FON16X16"]])
    hashes = {}
    for relative in paths:
        file = args.game/"wrf"/relative
        data = file.read_bytes()
        hashes[relative] = {"bytes":len(data),"sha256":sha(data)}
    print(json.dumps({"reference_road_sha256":sha(exe), "walls":walls(image),
                      "car_data":[struct.unpack_from("<II",image.image,0x4ec38+n*0x14c+0x34)
                                  for n in range(8)],
                      "assets":hashes},indent=2))

if __name__=="__main__":
    main()
