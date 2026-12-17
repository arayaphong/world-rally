#!/usr/bin/env python3
"""Inventory retail course placements and compare with the prior DOS loader observations."""

import argparse
from collections import Counter
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/prepare-world-rally"))
from disc import DataTrack

WORD = struct.Struct("<H")
OBJECT = struct.Struct("<Hhhh")
COURSE_NAME = re.compile(r"MAP/LEVEL([0-9]{2})\.MAP")
ROW_SIZE = 14
ROW_LENGTH = 64
END = 0xFFFF


def map_rows(data):
    rows = []
    for offset in range(0, len(data) - 1, ROW_SIZE):
        group = WORD.unpack_from(data, offset)[0]
        if group == END:
            return rows
        if offset + ROW_SIZE > len(data):
            break
        rows.append(group)
    raise ValueError("missing MAP terminator")


def object_groups(data):
    groups, group = [], []
    offset = 0
    while offset + WORD.size <= len(data):
        sprite = WORD.unpack_from(data, offset)[0]
        if sprite == END:
            groups.append(group)
            group = []
            offset += WORD.size
            if offset + WORD.size <= len(data) and WORD.unpack_from(data, offset)[0] == END:
                return groups
        else:
            group.append((offset, *OBJECT.unpack_from(data, offset)))
            offset += OBJECT.size
    raise ValueError("missing OBJ terminator")


def object_descriptors(bank):
    # See the retail object bank loader note in 2026-12-13-native-road-contact.md.
    count = WORD.unpack_from(bank)[0]
    descriptors = []
    for sprite in range(count):
        offset = 120 + struct.unpack_from("<I", bank, 4 + 4 * sprite)[0]
        if bank[offset:offset + 6] != b"mhwanh" or bank[offset + 32:offset + 36] != b"TANG":
            raise ValueError(f"invalid object header for sprite {sprite}")
        tag, depth = struct.unpack_from("<HH", bank, offset + 36)
        descriptors.append((tag >> 12, f"0x{tag:04x}", depth))
    return descriptors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path, help="retail WorldRal directory")
    parser.add_argument("dos_report", type=Path, help="prior track-tables-le-report.json")
    parser.add_argument("placements", type=Path, help="output CSV of pre-load placements")
    args = parser.parse_args()
    previous = json.loads(args.dos_report.read_text())
    cases = previous["cases"]
    rally = (args.install / "RALLY.EXE").read_bytes()
    road = (args.install / "ROAD.EXE").read_bytes()
    summary = {
        "rally_sha256": sha256(rally).hexdigest(),
        "road_sha256": sha256(road).hexdigest(),
        "rally_dispatch_file_offset": "0x6f3",
        "rally_dispatch_words": [f"0x{word:04x}" for word in struct.unpack_from("<16H", rally, 0x6F3)],
        "prior_dos_reference_sha256": previous["reference_sha256"],
        "courses": {},
    }
    totals = Counter()
    with (args.install / "WRF.GOG").open("rb") as disc, args.placements.open("w", newline="") as csv_file:
        track = DataTrack(disc)
        files = {name.as_posix(): (lba, size) for name, lba, size in track.entries(track.root, Path(), set())}

        def read(name):
            return b"".join(track.payload(*files[name]))

        writer = csv.writer(csv_file, lineterminator="\n")
        writer.writerow(("course", "map_row", "obj_group", "obj_byte_offset", "object_id",
                         "distance", "lateral", "height", "type", "descriptor_tag", "depth"))
        courses = sorted(match[1] for name in files if (match := COURSE_NAME.fullmatch(name)))
        if {f"LEVEL{course}" for course in courses} != {case for case in cases if case.startswith("LEVEL")}:
            raise ValueError("retail CD and prior DOS report list different course IDs")
        for course in courses:
            level = f"LEVEL{course}"
            assets = [f"MAP/{level}.{extension}" for extension in ("ANG", "COD", "CRV", "MAP", "OBJ", "POS")]
            assets.extend((f"OBJS/OBJS{course}.MAW", f"TEXT/TEXT{course}.MAW"))
            map_data = read(f"MAP/{level}.MAP")
            object_data = read(f"MAP/{level}.OBJ")
            bank_data = read(f"OBJS/OBJS{course}.MAW")
            rows, groups = map_rows(map_data), object_groups(object_data)
            descriptors = object_descriptors(bank_data)
            counts = Counter()
            examples = {}
            for row, group in enumerate(rows):
                for offset, sprite, lateral, height, distance in groups[group]:
                    kind, tag, depth = descriptors[sprite] if sprite < 0x1000 else ("wall", "", "")
                    counts[str(kind)] += 1
                    object_id = f"0x{sprite:04x}"
                    track_distance = row * ROW_LENGTH + distance
                    writer.writerow((course, row, group, offset, object_id, track_distance,
                                     lateral, height, kind, tag, depth))
                    examples.setdefault(str(kind), {
                        "row": row, "object_id": object_id, "obj_offset": offset, "tag": tag,
                        "distance": track_distance, "lateral": lateral, "height": height, "depth": depth,
                    })
            dos = cases[level]
            if not dos["passed"]:
                raise ValueError(f"{level}: prior DOS result did not pass")
            expected = (dos["rows"], dos["groups"], dos["moving"])
            measured = (len(rows), len(groups), counts["4"] + counts["5"])
            if measured != expected:
                raise ValueError(f"{level}: retail counts {measured} differ from prior DOS result {expected}")
            totals.update(counts)
            summary["courses"][course] = {
                "map_rows": len(rows), "object_groups": len(groups), "sprite_descriptors": len(descriptors),
                "placements": sum(counts.values()), "placements_by_type": dict(sorted(counts.items())),
                "dos_starting_moving_objects": dos["moving"], "dos_triggers": dos["triggers"],
                "dos_oscillators": dos["oscillators"], "assets": {name: files[name][1] for name in assets},
                "first_placement_by_type": examples,
                "input_sha256": {"map": sha256(map_data).hexdigest(), "obj": sha256(object_data).hexdigest(),
                                 "objects_maw": sha256(bank_data).hexdigest()},
            }
    summary["placements_by_type"] = dict(sorted(totals.items()))
    summary["placements"] = sum(totals.values())
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
