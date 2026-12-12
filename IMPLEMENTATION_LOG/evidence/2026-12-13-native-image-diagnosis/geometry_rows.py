"""Compare the Scotland grid with the archived DOS scanlines and sprite camera states.

Run from the project root:
    python3 IMPLEMENTATION_LOG/evidence/2026-12-13-native-image-diagnosis/geometry_rows.py

Uses the original LEVEL00.MAP from the project tree. To use a prepared installation,
pass --game build/native-game. Only the Python standard library is required.
"""
import argparse
import gzip
import hashlib
import json
import math
from pathlib import Path
import struct

EVIDENCE = Path(__file__).resolve().parents[1]
ROOT = EVIDENCE.parent.parent
ROW = struct.Struct("<5HhH")
GROUND_HEADER = struct.Struct("<6I7i3I")
SPRITE_HEADER = struct.Struct("<IIi")
RENDER_HEADER = struct.Struct("<4Ii8I8I")
SECTION, VIEW = 64, 2624


def capture(archive, record):
    start = record["offset"]
    blob = archive[start:start + record["bytes"]]
    if hashlib.sha256(blob).hexdigest() != record["sha256"]:
        raise ValueError(f"Archive digest mismatch at offset {start}")
    return blob


def captures(name, stem):
    folder = EVIDENCE / name
    index = json.loads((folder / f"{stem}-capture-index.json").read_text())["captures"]
    data = gzip.decompress((folder / f"{stem}-captures.bin.gz").read_bytes())
    return data, index


def ground_capture():
    data, index = captures("2026-12-08-road-ground-render-c", "ground-render")
    record = next(c for c in index if c["suite"] == "acceptance-1" and c["case"] == "ready")
    blob = capture(data, record)
    header = GROUND_HEADER.unpack_from(blob)
    start = GROUND_HEADER.size
    rows = list(ROW.iter_unpack(blob[start:start + 199 * ROW.size]))
    return record, header, rows


def sprite_camera():
    data, index = captures("2026-12-08-road-sprite-render-c", "sprite-render")
    result = []
    for case in index:
        if case["graphics"] != 1 or case["case"] == "moving_merge":
            continue
        render = RENDER_HEADER.unpack_from(capture(data, case["RENDER.OUT"]))
        entries = capture(data, case["SPRITES.OUT"])
        stage, count, camera_y = SPRITE_HEADER.unpack_from(entries)
        assert stage == 1 and render[0] == 1
        result.append({"case": case["case"], "frame": render[1], "countdown": render[4],
                       "lap": render[5], "speed": render[6], "rank": render[7],
                       "stationary_count": count, "camera_y": camera_y,
                       "sprite_archive_offset": case["SPRITES.OUT"]["offset"],
                       "render_archive_offset": case["RENDER.OUT"]["offset"]})
    return result


def native_ground(map_file):
    # Mirror modules/road_render.cpp Projection and draw_ground, using the grid position
    # initialized by modules/road.cpp for the last (human) car.
    data = map_file.read_bytes()
    if data[-2:] != b'\xff\xff' or len(data) % 14 != 2:
        raise ValueError(f"Invalid Scotland map at {map_file}")
    segments = list(struct.iter_unpack("<7h", data[:-2]))
    origin = len(segments) * SECTION - 1000
    eye_x = -128

    def sample(distance, field):
        index = math.floor(distance / SECTION)
        a = segments[index % len(segments)][field]
        delta = segments[(index + 1) % len(segments)][field] - a
        fraction = distance / SECTION - index
        if field == 5:
            return (a + math.remainder(delta, 11520) * fraction) * (math.tau / 11520)
        return a + delta * fraction

    altitude = sample(origin, 1) + 286
    grade = (sample(origin + 32, 1) - sample(origin - 32, 1)) / 64
    heading = sample(origin, 5)
    centers = [0.]
    for i in range(1, VIEW // SECTION + 5):
        angle = sample(origin + (i - 1.5) * SECTION, 5) - heading
        centers.append(centers[-1] + math.sin(angle) * SECTION * 4)

    def center(z):
        position = min(max(z / SECTION, 0), len(centers) - 2)
        i = int(position)
        return centers[i] + (centers[i + 1] - centers[i]) * (position - i)

    def screen_y(z):
        elevation = altitude - sample(origin + z - SECTION, 1) + grade * (z - SECTION)
        return 100 + elevation * 64 / z

    scan = {}
    index, subrow = divmod(origin, SECTION)
    near, far = SECTION, 2 * SECTION - subrow
    while near < VIEW:
        near_y, far_y = screen_y(near), screen_y(far)
        if far_y < near_y:
            for y in range(max(0, math.ceil(far_y)), min(199, math.ceil(near_y))):
                if y in scan:  # The native depth test retains the nearer section.
                    continue
                t = (near_y - y) / (near_y - far_y)
                iz = (1 - t) / near + t / far
                z = 1 / iz
                width = 51200 * iz
                left = 160 + (center(z) - eye_x) * 64 / z - width / 2
                tex_y = math.floor(origin + z - SECTION) % SECTION // 2
                shade = max(0, min(3, int((z - 64) / -160) + 3))
                scan[y] = (tex_y, width, left, shade)
        near, far = far, far + SECTION
    return scan, {"section": index, "subrow": subrow, "altitude": altitude,
                  "eye_x": eye_x, "slope": grade,
                  "map_sha256": hashlib.sha256(data).hexdigest()}


def compare(game):
    record, header, original = ground_capture()
    native, grid = native_ground(game / "wrf/MAP/LEVEL00.MAP")
    original_visible = {i for i, row in enumerate(original) if row[0] != 0xffff}
    common = sorted(original_visible.intersection(native))
    samples = []
    for y in (114, 120, 128, 142, 150, 168, 180, 190, 197):
        tex0, width0, left0, shade0 = original[y][3:]
        tex1, width1, left1, shade1 = native[y]
        samples.append({"y": y, "surfaces_original": original[y][:3],
                        "texture_y": [tex0, tex1], "width": [width0, round(width1, 2)],
                        "left": [left0, round(left1, 2)], "shade": [shade0, shade1]})
    return {
        "ground_capture": record,
        "original_grid": {"frame": header[1], "graphics": header[2], "section": header[4] // 14,
                          "subrow": header[5], "camera_y": header[6], "camera_x": header[7],
                          "slope": header[8]},
        "native_grid": grid,
        "first_ground_row_original_native": [min(original_visible), min(native)],
        "visible_rows_original_native_common": [len(original_visible), len(native), len(common)],
        "mismatching_rows": {
            "texture_y": sum(original[y][3] != native[y][0] for y in common),
            "nearest_integer_width": sum(original[y][4] != round(native[y][1]) for y in common),
            "nearest_integer_left": sum(original[y][5] != round(native[y][2]) for y in common),
            "first_center_tile_pixel_x": sum(original[y][5] != math.ceil(native[y][2]) for y in common),
            "shade": sum(original[y][6] != native[y][3] for y in common)},
        "sample_order": ["original", "native_formula"],
        "samples": samples,
        "sprite_capture_camera": sprite_camera(),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--game", type=Path, default=ROOT, help="Installation containing wrf/MAP/LEVEL00.MAP")
    print(json.dumps(compare(parser.parse_args().game), indent=2))
