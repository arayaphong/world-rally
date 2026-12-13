"""Read front-scene constants from the LE2C reference for independent reproduction."""
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
from le_image import load_le


def inspect(game):
    report = {}
    for name, path in [("SETUP","SETUP/SETUP.EXE"), ("BIGI","BIGI/BIGI.EXE"),
                       ("START","START/START.EXE"), ("HISCORE","HISCORE/HISCORE.EXE")]:
        binary = (game / "WorldRal" / path).read_bytes()
        le = load_le(binary)
        image = le.image
        record = report[name] = {"exe_sha256": sha256(binary).hexdigest()}
        def strings(at, count):
            result = []
            for p in struct.unpack_from("<" + str(count) + "I", image, at):
                i = p - le.image_base
                result.append(image[i:image.index(0, i)].decode("ascii"))
            return result
        if name == "SETUP":
            record.update(default_config=image[:68].hex(), background_scroll_steps_16_16=[
                struct.unpack_from("<i", image, i)[0] for i in [0x8326, 0x8332]])
        if name == "BIGI":
            record["opening_layers"] = strings(0x668f4, 3)
            record["actor_cels"] = strings(0x669c5, 8)
            record["actor_ticks"] = struct.unpack_from("<8i", image, 0x66b18)
            record["actor_origins"] = struct.unpack_from("<8i", image, 0x66b38)
        if name == "START":
            record["labels"] = strings(0x6a7, 4)
            record["x"] = struct.unpack_from("<4i", image, 0x6d8)
            record["y"] = struct.unpack_from("<4i", image, 0x6e8)
            record["destinations"] = struct.unpack_from("<4i", image, 0x6f8)
            record["glyph_order"] = image[0x14b71:0x14b71 + 99].hex()
            record["sample_bank"] = image[13:image.index(0, 13)].decode()
        if name == "HISCORE":
            record["cup_names"] = strings(0x44a21, 4)
            record["track_names"] = strings(0x44a4b, 16)
            defaults = image[0x24335:0x24335 + 512]
            record["default_rank_group"] = defaults[:32].hex()
            record["all_defaults_repeat_group"] = defaults == defaults[:32] * 16
            wave = image[0x45d8c:0x45d8c + 1260]
            record["one_wave_hex"] = wave[:630].hex()
            record["second_period_repeats"] = wave[:630] == wave[630:]
            record["wave_sha256"] = sha256(wave[:630]).hexdigest()
    return report


if __name__ == "__main__":
    print(json.dumps(inspect(Path(sys.argv[1])), indent=2))
