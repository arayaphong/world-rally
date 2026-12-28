#!/usr/bin/env python3
"""Turn the three binary files of a course into one JSON file, and check that nothing is lost.

LEVELnn.MAP holds the rows of the road, LEVELnn.OBJ the groups of objects that stand beside a row, and
LEVELnn.POS a point on the small map for each row. LEVELnn.json has all of them. ./run_native.py --build all
does this for a new game. Both commands take folders with assets/MAP/:

    python3 -B scripts/course_json.py convert BINARY_GAME JSON_GAME
    python3 -B scripts/course_json.py verify BINARY_GAME JSON_GAME
"""
import argparse
import json
from pathlib import Path
import struct

from course_catalog import COURSES

VERSION = 1
END = 0xffff
ROW = struct.Struct("<Hh3HhH")     # group, height, surfaces, heading, line of the rivals
OBJECT = struct.Struct("<H3h")     # number, sideways, height, along the row
FIRST_WALL = 0x1000                # the walls have the numbers from here on
MIDDLE = 400                       # of the road, in the binary file
JUMP = 0x8000                      # rivals jump at this row
BINARY = ("MAP", "OBJ", "POS")


def _word(data, at):
    return struct.unpack_from("<H", data, at)[0]


def _rows(data, points):
    rows, at = [], 0
    while _word(data, at) != END:
        group, height, left, road, right, heading, line = ROW.unpack_from(data, at)
        if line & 0x7000:
            raise ValueError(f"row {len(rows)} has unknown bits")
        rows.append({"group": group, "height": height, "surface": [left, road, right], "heading": heading,
                     "rival_line": (line & 0x7ff) - (line & 0x800), "rival_jump": bool(line & JUMP),
                     "minimap": list(points[2 * len(rows):2 * len(rows) + 2])})
        at += ROW.size
    if len(points) < 2 * len(rows):
        raise ValueError("a row has no point on the small map")
    return rows


def _groups(data):
    groups, at = [], 0
    while True:
        group = []
        while _word(data, at) != END:
            number, x, y, z = OBJECT.unpack_from(data, at)
            kind = {"wall": number - FIRST_WALL} if number >= FIRST_WALL else {"object": number}
            group.append({**kind, "at": [x - MIDDLE, y, z]})
            at += OBJECT.size
        groups.append(group)
        at += 2
        if _word(data, at) == END:
            return groups


def _lines(items, indent):
    return "[\n" + ",\n".join(indent + item for item in items) + "\n" + indent[1:] + "]" if items else "[]"


def to_json(rows, objects, points):
    """Return the text of LEVELnn.json for the bytes of the MAP, OBJ and POS file. Rows and objects have a line each."""
    groups = [_lines(map(json.dumps, group), "  ") for group in _groups(objects)]
    return (f'{{"version": {VERSION},\n"rows": {_lines(list(map(json.dumps, _rows(rows, points))), " ")},\n'
            f'"groups": {_lines(groups, " ")}}}\n')


def to_binary(text):
    """Return the bytes of the MAP, OBJ and POS file for the text of LEVELnn.json."""
    course = json.loads(text)
    mark = struct.pack("<H", END)
    rows = b"".join(ROW.pack(row["group"], row["height"], *row["surface"], row["heading"],
                             row["rival_line"] & 0xfff | row["rival_jump"] * JUMP) for row in course["rows"])
    groups = b"".join(
        b"".join(OBJECT.pack(item["wall"] + FIRST_WALL if "wall" in item else item["object"],
                             item["at"][0] + MIDDLE, *item["at"][1:]) for item in group) + mark
        for group in course["groups"])
    return rows + mark, groups + mark, bytes(value for row in course["rows"] for value in row["minimap"])


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("command", choices=("convert", "verify"))
    parser.add_argument("binary", type=Path)
    parser.add_argument("json", type=Path)
    args = parser.parse_args()
    rows = objects = 0
    for course in COURSES:
        name = f"assets/MAP/LEVEL{course.level}"
        original = [(args.binary / f"{name}.{kind}").read_bytes() for kind in BINARY]
        target = args.json / f"{name}.json"
        if args.command == "convert":
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(to_json(*original), encoding="ascii", newline="\n")
        # The game never read what follows the last mark of a binary file.
        text = target.read_text(encoding="ascii")
        for kind, before, after in zip(BINARY, original, to_binary(text)):
            if before[:len(after)] != after:
                raise SystemExit(f"FAIL: {target} differs from the {kind} file")
        found = json.loads(text)
        rows += len(found["rows"])
        objects += sum(map(len, found["groups"]))
    print(f"PASS: {len(COURSES)} courses with {rows} rows and {objects} objects say the same in both formats")


if __name__ == "__main__":
    main()
