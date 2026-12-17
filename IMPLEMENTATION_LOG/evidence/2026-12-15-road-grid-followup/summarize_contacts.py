#!/usr/bin/env python3
"""Extract the relevant fixed-object observations and original course entries."""

import argparse
import gzip
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
EVIDENCE = HERE.parent
sys.path[:0] = [str(EVIDENCE / dirname) for dirname in
               ("2026-12-15-road-grid-reachability", "2026-12-14-road-object-cases")]
from check_grid import FIXED_FIELDS, FIXED_ROW, track
from probe_course_contacts import course, read_courses, signed_word
from verify_grid import read_json, write_table

SECTIONS = {
    "11": ((200, 216, {0, 12, 15, 16}), (245, 257, {7})),
    "12": ((234, 236, {24}),),
    "31": ((156, 183, {1, 12, 4115}),),
    "32": ((134, 155, {4097, 4109, 4110}), (180, 200, {11, 12, 4103})),
    "33": ((88, 94, {4116}), (132, 143, {6, 7})),
}


def relevant(course_id, row, sprite):
    return any(first <= row <= last and sprite in sprites
               for first, last, sprites in SECTIONS.get(course_id, ()))


def course_objects():
    courses = read_courses()
    for course_id, sections in SECTIONS.items():
        loaded = courses["LEVEL" + course_id]
        for first, last, sprites in sections:
            for row in range(first, last + 1):
                group, floor = struct.unpack_from("<Hh", loaded.rows, row * 14)
                start = struct.unpack_from("<I", loaded.groups, 4 * group)[0]
                for offset, (sprite, x, z, distance) in course.group_objects(loaded.objects, start):
                    if sprite in sprites:
                        yield (course_id, row, floor, offset, sprite, signed_word(x) - 400,
                               signed_word(z), distance)


def trace(directory, name, schema, fields):
    return track.decode(schema, fields, gzip.decompress((directory / (name + ".gz")).read_bytes()))


def matches(recorded):
    for path in sorted(recorded.glob("*/*/report.json")):
        report = read_json(path)
        line = report["result"]["line_frame"]
        if line is None or not report["case"].get("fixed_contacts"):
            continue
        course_id = report["case"]["course"]
        rows = trace(path.parent, "TRANS.OUT", track.ROW, track.ROW_FIELDS)
        after = {row["frame"]: row for row in rows}
        for point in trace(path.parent, "FIXED.OUT", FIXED_ROW, FIXED_FIELDS):
            row = point["distance"] >> 6
            if point["frame"] <= line or not relevant(course_id, row, point["sprite"]):
                continue
            current = after[point["frame"]]
            following = after.get(point["frame"] + 1)
            yield (path.relative_to(recorded).as_posix(), course_id, row,
                   *(point[key] for key in FIXED_FIELDS), point["descriptor_flags"] >> 12,
                   current["flags_after"], following["flags_after"] if following else "")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--recorded", type=Path, default=HERE / "recorded")
    parser.add_argument("--output", type=Path, default=HERE)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    write_table(args.output / "course-objects.csv", ("course", "row", "map_floor", "obj_offset", "sprite",
                "lateral", "obj_z", "local_distance"), course_objects())
    write_table(args.output / "fixed-events.csv", ("recorded_report", "course", "row", *FIXED_FIELDS,
                "effect_kind", "flags_after", "next_flags_after"), matches(args.recorded))


if __name__ == "__main__":
    main()
