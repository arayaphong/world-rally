"""Rebuild the native starting grid and compare its isolated terrain pass with GROUND.OUT."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

from PIL import Image

HERE = Path(__file__).resolve().parent
EVIDENCE = HERE.parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "decomp/tools"))
import check_road_ground_render_dosbox as ground_capture

WIDTH, HEIGHT = 320, 200
TEXTURE_WIDTH = 640
GROUND_RECORD = "65534c96de674bef97fd26ec76328282f964cc16537c586c94683f941c585d89"
TEXTURE_HASH = "61af7b7f13018a8f29890377b72fdb5bbd4a7f71a059c0375cb2e2976f823c0c"


def raster_from_rows(rows, tiles, seed):
    """Draw with the reported DOS row parameters and a direct horizontal texture lookup."""
    pixels = bytearray(seed)
    for y, (left_surface, center_surface, right_surface, ty, width, left, shade) in enumerate(rows):
        if left_surface == 0xffff:
            continue
        for x in range(WIDTH):
            surface = left_surface if x < left else right_surface if x >= left + width else center_surface
            if surface > 23:
                continue
            tx = ((x - left) % width) * TEXTURE_WIDTH // width
            pixels[WIDTH*y + x] = (tiles[(surface*32 + ty)*TEXTURE_WIDTH + tx] + shade) & 255
    return pixels


def raster_with_dos_step(rows, tiles, seed, object_base):
    """Sensitivity check for the address-dependent fractional step at LE +0x537c6."""
    pixels = bytearray(seed)
    for y, (left_surface, center_surface, right_surface, ty, width, left, shade) in enumerate(rows):
        if left_surface == 0xffff:
            continue
        step = (TEXTURE_WIDTH << 16) // width
        first = left % width
        if first:
            first -= width
        for start in range(first, WIDTH, width):
            surface = left_surface if start < left else right_surface if start > left else center_surface
            if surface > 23:
                continue
            x1, x2 = max(0, start), min(WIDTH, start + width)
            source = (surface*32 + ty)*TEXTURE_WIDTH + (x1 - start)*step // 65536
            acc = object_base + 0x537c6 + 9*(WIDTH - (x2 - x1))
            increment = ((step << 16) & 0xffffffff) | shade
            for x in range(x1, x2):
                acc = ((acc & 0xffffff00) | tiles[source]) + increment
                pixels[y*WIDTH + x] = acc & 255
                source += (step >> 16) + (acc >> 32)
                acc &= 0xffffffff
    return pixels


def read_ground_capture():
    directory = EVIDENCE / "2026-12-08-road-ground-render-c"
    index = json.loads((directory / "ground-render-capture-index.json").read_text())
    record = next(r for r in index["captures"] if r["suite"] == "acceptance-1" and r["case"] == "ready")
    archive = gzip.decompress((directory / "ground-render-captures.bin.gz").read_bytes())
    raw = archive[record["offset"]:record["offset"] + record["bytes"]]
    assert hashlib.sha256(raw).hexdigest() == record["sha256"] == GROUND_RECORD
    return ground_capture.decode(raw)


def render_native(game, tmp):
    ref = EVIDENCE / "2026-12-12-modern-os-port-phase-1-closure/scotland/candidate-observed.json"
    handoff = bytes.fromhex(json.loads(ref.read_text())["handoff"][-1]["state_hex"])
    assert len(handoff) == 219
    (tmp / "state.bin").write_bytes(handoff)
    mods = ROOT / "modules"
    for src in ("road_physics", "front_font"):
        subprocess.run(["cc", "-std=c11", "-O2", "-c", mods / (src + ".c"), "-o", tmp / (src + ".o")], check=True)
    subprocess.run(["c++", "-std=c++17", "-O2", "-I", mods, "-I", ROOT / "runner",
                    HERE / "measure_ground.cpp", mods / "road_assets.cpp", tmp / "road_physics.o",
                    tmp / "front_font.o", "-o", tmp / "measure"], check=True)
    subprocess.run([tmp / "measure", game, tmp / "state.bin", tmp], check=True)


def run(game):
    meta, raw_rows, _, dos, _ = read_ground_capture()
    rows = list(ground_capture.ROW.iter_unpack(raw_rows))
    seed = dos["road_before"]
    assert seed == ground_capture.SEED
    texture = (game / "wrf/BACK/BLOX00.RAW").read_bytes()
    assert hashlib.sha256(texture).hexdigest() == TEXTURE_HASH
    tiles = texture[800:]
    palette = bytes((c & 0xfc) | (c >> 6) for c in texture[32:800])
    road_indices = [y*WIDTH + x for y, row in enumerate(rows) if row[0] != 0xffff for x in range(WIDTH)]
    sky_indices = [y*WIDTH + x for y, row in enumerate(rows) if row[0] == 0xffff for x in range(WIDTH)]

    def differences(layer):
        return sum(layer[i] != dos["road_after"][i] for i in road_indices)

    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        render_native(game, tmp)
        frame = Image.frombytes("P", (WIDTH, HEIGHT), (tmp / "native-frame.bin").read_bytes())
        frame.putpalette(palette)
        rgb = frame.convert("RGB").tobytes()
        reference = EVIDENCE / "2026-12-13-native-scotland-route/ready.png"
        with Image.open(reference) as saved:
            assert rgb == saved.convert("RGB").tobytes()
        native_ground = (tmp / "native-ground.bin").read_bytes()
        native_sky = (tmp / "native-sky.bin").read_bytes()
        ground_differences = {
            "native": differences(native_ground),
            "native_only_camera_x_changed": differences((tmp / "native-ground-x96.bin").read_bytes()),
            "dos_rows_with_direct_texture_sampling": differences(raster_from_rows(rows, tiles, seed)),
        }
    return {
        "dos_ground_record_sha256": GROUND_RECORD,
        "blox_sha256": TEXTURE_HASH,
        "map_row": meta["rows"]["map_offset"] // 14,
        "map_subrow": meta["rows"]["subrow"],
        "verified_native_x11_rgb_sha256": hashlib.sha256(rgb).hexdigest(),
        "visible_ground_pixels": len(road_indices),
        "native_ground_sha256": hashlib.sha256(native_ground).hexdigest(),
        "dos_ground_sha256": hashlib.sha256(dos["road_after"]).hexdigest(),
        "differing_ground_indices": ground_differences,
        "ground_differences_with_dos_step_at_trial_bases": {
            hex(base): differences(raster_with_dos_step(rows, tiles, seed, base)) for base in (0, 0x101000)
        },
        "sky_checked_pixels": len(sky_indices),
        "differing_sky_indices": sum(native_sky[i] != dos["sky_after"][i] for i in sky_indices),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_install", type=Path)
    print(json.dumps(run(parser.parse_args().native_install.resolve()), indent=2))
