"""Verify the ten candidate hashes and inspect representative source-referenced data. Read-only."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
from le_image import load_le

# LE object 1 offsets, including BIGI's conversion from the 0x10000 analysis base.
# Sizes describe the inspected slice, not the extent of the containing structure.
REGIONS = {
    "SETUP": [("root_menu_head", 0x88, 24)],
    "BIGI": [("introback_path", 0x66963, 18), ("background_1_path", 0x669a9, 16)],
    "START": [("background_path", 0x45, 18), ("label_pointers", 0x6a7, 16),
              ("label_x", 0x6d8, 16), ("label_y", 0x6e8, 16), ("destinations", 0x6f8, 16)],
    "INTRO2": [("cup_values_and_flag_pointers", 0x2cdfd, 32)],
    "ROAD": [("lap_options_set", 0x5cb15, 20), ("lap_options_clear", 0x5cb29, 20)],
    "HISCORE": [("default_scores", 0x24335, 512), ("score_path", 0x449ab, 19)],
}
TOKENS = {"FADE": b"logo\\logo.dat", "RALLY": b"road.exe", "SPLIT": b"logo\\split.raw",
          "BOINK": b"go\\intengl.raw"}


def c_string(image, pointer):
    start = pointer - image.image_base
    if not 0 <= start < image.file_backed_bytes:
        raise ValueError(f"pointer outside file-backed data: {pointer:#x}")
    return image.image[start:image.image.index(0, start)].decode("ascii")


def audit(game):
    manifest = json.loads((HERE.parent / "2026-12-12-modern-os-port-phase-1-closure/candidate.manifest.json").read_text())
    report = {"executables": {}}
    for item in manifest["executables"]:
        p = game / item["path"]
        binary = p.read_bytes()
        digest = sha256(binary).hexdigest()
        if digest != item["sha256"]:
            raise ValueError(f"unexpected candidate {item['path']}: {digest}")
        row = report["executables"][item["path"]] = {"sha256": digest}
        name = p.stem
        if name in TOKENS:
            token = TOKENS[name]
            row["lookup_text"] = token.decode()
            row["file_offset_of_text"] = hex(binary.lower().index(token))
        else:
            image = load_le(binary)
            row["object_base"] = hex(image.image_base)
            parts = row["mapped_regions"] = {}
            for label, offset, count in REGIONS[name]:
                data = image.image[offset:offset + count]
                pos = image.file_offset(image.image_base + offset)
                if pos is None or offset + count > image.file_backed_bytes:
                    raise ValueError(f"{name} {label} is not file-backed")
                parts[label] = {"object_offset": hex(offset), "file_offset": hex(pos), "bytes": count,
                                "sha256_after_fixups": sha256(data).hexdigest()}
                if count <= 32:
                    parts[label]["hex_after_fixups"] = data.hex()
            if name == "START":
                row["labels"] = [c_string(image, value) for value in struct.unpack_from("<4I", image.image, 0x6a7)]
                row["destinations"] = struct.unpack_from("<4i", image.image, 0x6f8)
            if name == "INTRO2":
                row["first_flag"] = c_string(image, struct.unpack_from("<I", image.image, 0x2cdfd + 16)[0])

    path = "wrf/START/BG_LOGO.RAW"
    raw = (game / path).read_bytes()
    if (raw[:8] != b"mhwanh\x00\x04" or struct.unpack_from(">3H", raw, 8) != (320, 200, 256)
            or len(raw) != 64800):
        raise ValueError("unexpected opening RAW format")
    palette = bytes((c & 0xfc) | (c >> 6) for c in raw[32:800])
    rgb = b"".join(palette[3*i:3*i+3] for i in raw[800:])
    report["opening"] = {"path": path, "sha256": sha256(raw).hexdigest(), "bytes": len(raw),
                         "index_sha256": sha256(raw[800:]).hexdigest(), "rgb24_sha256": sha256(rgb).hexdigest()}
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="prepared LE2C candidate containing WorldRal/ and wrf/")
    args = parser.parse_args()
    print(json.dumps(audit(args.game), indent=2))
