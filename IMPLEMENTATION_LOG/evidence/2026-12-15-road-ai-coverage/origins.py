"""Recheck exact LE offsets with the DOS file and collect the tables for offline comparisons."""
from drive import HERE, grid, verify
from hashlib import sha256
import argparse
from pathlib import Path
import struct
import subprocess
import tempfile


def audit(game, out):
    src = (game / "WorldRal/ROAD.EXE").read_bytes()
    if sha256(src).hexdigest() != grid.live.ROAD_SHA256:
        raise ValueError("unsupported ROAD")
    le = grid.live.load_le(src)
    base = le.data_file_offset
    refs = verify.read_json(HERE / "origin/rea.json")
    found = [r["file_offset"] for r in refs["normalized_result"]["matches"]]
    direct = [p for p in range(len(src)) if src.startswith(b"\x0c\x01\0\0", p)]
    if found != direct or base != 0xde00 or refs["subject"]["identity"]["sha256"] != grid.live.ROAD_SHA256:
        raise ValueError("REA and raw search disagree")
    m = le.image
    fields = [struct.unpack_from("<i4xi", m, 0x4ec38+0x14c*i+0x10c) for i in range(8)]
    def addresses(region, stride):
        return [src.count(struct.pack("<I", region + i*stride + 0x10c)) for i in range(8)]
    out.mkdir(parents=True)
    grid.track.write_json(out / "tables.json", dict(sha256=sha256(src).hexdigest(),
        cooldown_displacements=[hex(x-base) for x in direct],
        car_absolute_matches=addresses(0x4f698, 0x148), template_absolute_matches=addresses(0x4ec38, 0x14c),
        template_cooldown_selector=fields, bonus=list(m[0x4cea6:0x4cfa6]),
        far=list(m[0x5c574:0x5c587]), near=list(m[0x5c587:0x5c59a]),
        delay=struct.unpack_from("<20I", m, 0x5ca70)))
    with (out / "cooldown.asm").open("w") as stream:
        for start, stop in [(0x4cc93,0x4ccaa),(0x51e64,0x51e82),(0x52a4d,0x52a60)]:
            with tempfile.NamedTemporaryFile() as fragment:
                fragment.write(src[base+start:base+stop])
                fragment.flush()
                data = subprocess.check_output(["objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel",
                    "--adjust-vma="+hex(start), fragment.name]).replace(fragment.name.encode(), b"ROAD.LE")
            stream.writelines(line.rstrip()+"\n" for line in data.decode().splitlines())


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("game", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    audit(args.game, args.output)
