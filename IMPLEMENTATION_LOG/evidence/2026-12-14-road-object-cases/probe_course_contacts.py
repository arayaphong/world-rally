#!/usr/bin/env python3
"""Test selected contacts using object data captured from the DOSBox course loader."""

import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys


ROOT = Path(__file__).resolve().parents[3]
CAPTURE = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-07-road-track-tables-c"
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
import check_road_object_contact_dosbox as probe
import check_road_track_tables_dosbox as course


def signed_word(value):
    return value if value < 0x8000 else value - 0x10000


class LoadedCourse:
    def __init__(self, data):
        offset = course.HEADER.size
        fields = []
        for width in course.FIELD_BYTES:
            fields.append(data[offset:offset + width])
            offset += width
        self.groups, _, _, self.moving, self.rows, self.objects, self.descriptors = fields

    def row_heights(self, anchor):
        return tuple(struct.unpack_from("<h", self.rows, 14 * row + 2)[0] for row in range(anchor - 1, anchor + 4))

    def object_at(self, row, offset):
        group = course.WORD.unpack_from(self.rows, 14 * row)[0]
        start = struct.unpack_from("<I", self.groups, 4 * group)[0]
        return dict(course.group_objects(self.objects, start))[offset]

    def descriptor(self, sprite):
        return self.descriptors[36 * sprite:36 * (sprite + 1)]


def read_courses():
    source = gzip.decompress((CAPTURE / "tables.bin.gz").read_bytes())
    index = json.loads((CAPTURE / "table-comparison.json").read_text())
    if sha256(source).hexdigest() != index["sha256"]:
        raise ValueError("invalid course-loader evidence digest")
    result = {}
    for case in index["snapshots"]:
        start = case["start"]
        result[case["case"]] = LoadedCourse(source[start:start + case["bytes"]])
    return result


def static_cases(game):
    data = game["LEVEL00"]
    row = 4
    sprite, side, height, distance = data.object_at(row, 5356)
    shapes = {0: data.descriptor(sprite)}
    track = data.row_heights(row)
    object_rows = {1: ((0, side, height, distance),)}
    floor = track[1]
    car = {"distance": 64 + distance, "height": (floor - signed_word(height)) << 16}
    right = struct.unpack_from("<h", shapes[0], 8)[0]
    edge = side - 400 + right + 41
    yield ("level00_row4_bump_at_lateral_edge",
           probe.fixture(car={**car, "lateral": edge}, rows=object_rows, heights=track, descriptors=shapes),
           {"flags": 0x80000})
    yield ("level00_row4_bump_just_outside_lateral_edge",
           probe.fixture(car={**car, "lateral": edge + 1}, rows=object_rows, heights=track, descriptors=shapes),
           {"flags": 0, **probe.NO_AUDIO})

    data = game["LEVEL21"]
    row = 204
    pair = [data.object_at(row, offset) for offset in (2748, 2756, 2780, 2788)]
    shapes = {0: data.descriptor(pair[0][0]), 1: data.descriptor(pair[1][0])}
    object_rows = {1: tuple((i % 2, *obj[1:]) for i, obj in enumerate(pair))}
    track = data.row_heights(row)
    yield ("level21_row204_object_pair_midpoint",
           probe.fixture(car={"distance": 72, "lateral": 80}, rows=object_rows, heights=track, descriptors=shapes),
           {"object_slope": 18 * 65536 // 16, "object_height": 11 << 16})
    yield ("level21_row204_object_pair_outside_lateral_range",
           probe.fixture(car={"distance": 72, "lateral": 212}, rows=object_rows, heights=track, descriptors=shapes),
           {"object_slope": 0, "object_height": probe.EMPTY_HEIGHT})

    data = game["LEVEL12"]
    row = 235
    sprite, side, height, distance = data.object_at(row, 8506)
    track = data.row_heights(row)
    car = {"distance": 64 + distance, "lateral": side - 400, "height": (track[1] - signed_word(height)) << 16}
    object_rows = {1: ((0, side, height, distance),)}
    shapes = {0: data.descriptor(sprite)}
    yield ("level12_row235_type_nine_at_speed_threshold",
           probe.fixture(car=car, rows=object_rows, heights=track, descriptors=shapes), {"flags": 0x8000})
    yield ("level12_row235_type_nine_below_speed_threshold",
           probe.fixture(car={**car, "speed": 0x27FFF}, rows=object_rows, heights=track, descriptors=shapes),
           {"flags": 0})


def moving_cases(game):
    for level, event, expected in (
        ("LEVEL01", 0x684EC, (0, 255, 1920, 0x28000 * 70)),
        ("LEVEL32", 0x684E6, (1, 0, 0x28000, 0xFFFFFFFF)),
    ):
        data = game[level]
        sprite, side, height, distance, *rest = probe.MOVING.unpack_from(data.moving)
        row, fraction = divmod(distance, 64)
        track = data.row_heights(row)
        floor = track[1] + (track[2] - track[1]) * fraction // 64
        object_state = {0: probe.MOVING.pack(0, side, height, 64 + fraction, *rest)}
        shapes = {0: data.descriptor(sprite)}
        car = {"distance": 64 + fraction, "lateral": side - 400, "height": (floor - signed_word(height)) << 16,
               "flags": 2}
        right = struct.unpack_from("<h", shapes[0], 8)[0]
        edge = side - 400 + right + 41
        yield (f"{level.lower()}_row{row}_moving_object_contact",
               probe.fixture(car=car, heights=track, objects=object_state, descriptors=shapes),
               {"flags": 0x40002, "event": event, "moving": expected})
        yield (f"{level.lower()}_row{row}_moving_object_outside_lateral_range",
               probe.fixture(car={**car, "lateral": edge + 1}, heights=track, objects=object_state, descriptors=shapes),
               {"flags": 2, "event": 0, "moving": tuple(rest[:4]), **probe.NO_AUDIO})


def main():
    data = read_courses()
    fixed = tuple(static_cases(data))
    _, exact_edge, expected = fixed[0]
    inside = bytearray(exact_edge)
    offset, value_type = probe.FIELDS["lateral"]
    location = len(inside) - probe.CAR_SIZE + offset
    edge = struct.unpack_from("<" + value_type, inside, location)[0]
    struct.pack_into("<" + value_type, inside, location, edge - 1)
    probe.CASES = (*fixed, *moving_cases(data),
                   ("level00_row4_bump_just_inside_lateral_edge", bytes(inside), expected))
    sys.argv.extend(("--implementation", "le"))
    probe.main()


if __name__ == "__main__":
    main()
