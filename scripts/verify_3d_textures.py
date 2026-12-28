#!/usr/bin/env python3
"""Check that what stands out from the houses of Scotland lies on its own picture.

  python3 scripts/verify_3d_textures.py GAME_DIR [OUT_DIR]

Makes the models, reads the files again, and looks at textures.png through them, as the graphics card does:
  - every picture is there whole, with the colors of its edge around it
  - the part of the picture on a window or a ledge is the one that the wall has behind it
  - the edges of windows and ledges lie at most one pixel from an edge in the picture. Level ones do in both halves
    of their width, so they are straight
OUT_DIR keeps the models.
"""
import json
import math
from pathlib import Path
import re
import struct
import subprocess
import sys
import tempfile

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SIZE, BORDER, HOUSES = 1024, 8, range(15)
NEAR, CLEAR = 1, .7  # pixels, and the part of the change at the clearest edge within 4 pixels
FAINT = 25  # a change of colors that is no edge


def textured_faces(path):
    """Each face as four corners of (point, spot)."""
    file = path.read_bytes()
    size = struct.unpack_from("<I", file, 12)[0]
    model, data = json.loads(file[20:20 + size]), file[28 + size:]

    def points(accessor):
        view = model["bufferViews"][model["accessors"][accessor]["bufferView"]]
        return list(struct.iter_unpack("<3f", data[view["byteOffset"]:view["byteOffset"] + view["byteLength"]]))
    for part in model["meshes"][0]["primitives"]:
        if "_TEXTURE" in part["attributes"]:
            corners = list(zip(points(part["attributes"]["POSITION"]), points(part["attributes"]["_TEXTURE"])))
            for i in range(0, len(corners), 6):
                yield corners[i], corners[i + 1], corners[i + 2], corners[i + 5]


def on_picture(spot):
    across, down, whole = spot
    return across * SIZE, down / whole * SIZE


class Look:
    def __init__(self, atlas):
        self.pixels = atlas.load()

    def change(self, a, b, moved, halves):
        """How much the colors change across the way from a to b, moved by some pixels, for each part of the way."""
        # The card divides at each pixel, so that a level way is bent in the picture below a gable.
        (ax, ay), (bx, by) = map(on_picture, (a, b))
        flat = abs(bx - ax) > .5
        steps = max(round(abs(bx - ax) if flat else abs(by - ay)), 1)
        found = []
        for i in range(steps):
            part = (i + .5) / steps
            x, y = on_picture([v + (w - v) * part for v, w in zip(a, b)])
            pair = ((int(x), round(y) + moved - 1), (int(x), round(y) + moved)) if flat else ((round(x) + moved - 1, int(y)), (round(x) + moved, int(y)))
            found.append(math.dist(*(self.pixels[at] for at in pair)))
        cut = [round(steps * i / halves) for i in range(halves + 1)]
        return [sum(found[l:r]) / max(r - l, 1) for l, r in zip(cut, cut[1:])]


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    game = Path(sys.argv[1])
    with tempfile.TemporaryDirectory() as folder:
        out = Path(sys.argv[2] if len(sys.argv) == 3 else folder)
        subprocess.run([sys.executable, "-B", ROOT / "scripts/make_3d_models.py", game, out], check=True)
        check(game, out / "00")


def check(game, models):
    source = (ROOT / "src/scenes/road/road_walls.inc").read_text()
    table = source[source.index("walls_00[]"):]
    textures = [int(re.findall(r"-?\d+", line)[1]) for line in table[:table.index("};")].splitlines()[1:]]
    with Image.open(models / "textures.png") as image:
        atlas = image.convert("RGB")
    look, problems, seen, edges, faint, furthest = Look(atlas), [], set(), 0, 0, 0
    for number, texture in enumerate(textures):
        if texture in seen:
            continue
        seen.add(texture)
        faces = list(textured_faces(models / f"wall-{number:02}.glb"))
        wall = faces[0]
        corners = [on_picture(spot) for _, spot in wall]
        left, top = (round(min(axis)) for axis in zip(*corners))
        with Image.open(game / f"assets/TEXT/TEXT00/{texture:02}.png") as image:
            picture = image.convert("RGB")
        right, bottom = left + picture.width, top + picture.height
        if any(abs(x - edge_x) > .01 or abs(y - edge_y) > .01 for (x, y), (edge_x, edge_y) in
               zip(sorted(corners), sorted((x, y) for x in (left, right) for y in (top, bottom)))):
            problems.append(f"{texture:02}: the corners are not those of the picture: {corners}")
        around = atlas.crop((left - BORDER, top - BORDER, right + BORDER, bottom + BORDER))
        for y in range(around.height):
            for x in range(around.width):
                inside = min(max(x - BORDER, 0), picture.width - 1), min(max(y - BORDER, 0), picture.height - 1)
                if around.getpixel((x, y)) != picture.getpixel(inside):
                    problems.append(f"{texture:02}: another color at {x - BORDER}, {y - BORDER}")
                    break
        if texture not in HOUSES:
            continue
        # The wall goes along x or along z, and its corners are at the bottom left, bottom right, top right and top left.
        axis = 0 if wall[0][0][0] != wall[1][0][0] else 2
        first, last, ground = wall[0][0][axis], wall[1][0][axis], wall[0][0][1]
        for face in faces[1:]:
            for point, spot in face:
                part = (point[axis] - first) / (last - first)
                whole = wall[3][0][1] + (wall[2][0][1] - wall[3][0][1]) * part - ground
                behind = left + part * picture.width, top + (1 - (point[1] - ground) / whole) * picture.height
                if math.dist(behind, on_picture(spot)) > .01:
                    problems.append(f"{texture:02}: {on_picture(spot)} on what stands out, {behind} on the wall")
            spots = [spot for _, spot in face]
            a, b, c, d = map(on_picture, spots)
            for name, i, k, inwards in (("bottom", 0, 1, -1), ("right", 1, 2, -1), ("top", 3, 2, 1), ("left", 0, 3, 1)):
                start, end = on_picture(spots[i]), on_picture(spots[k])
                flat = name in ("bottom", "top")
                if max(start[1], end[1]) > bottom - 1.5 and flat or not flat and not left + 1 < start[0] < right - 1:
                    continue  # on the ground or at the end of the wall
                if name == "top" and min(start[1], end[1]) < top + 1.5:
                    continue  # at the roof
                if not flat and min(start[1], end[1]) < top + 1.5:
                    continue  # cut off by the roof
                # Not in the other half, where the opposite edge is.
                size = min(a[1] - d[1], b[1] - c[1]) if flat else b[0] - a[0]
                halves = 2 if flat and b[0] - a[0] >= 16 else 1
                ways = [moved for moved in range(-4, 5) if moved * inwards < size / 2]
                for half, changes in enumerate(zip(*(look.change(spots[i], spots[k], moved, halves) for moved in ways))):
                    best = max(changes)
                    if best < FAINT:
                        faint += 1
                        continue
                    edges += 1
                    away = min(abs(moved) for moved, change in zip(ways, changes) if change >= CLEAR * best)
                    furthest = max(furthest, away)
                    if away > NEAR:
                        problems.append(f"{texture:02}: {name} of {[tuple(round(v - o, 1) for v, o in zip(p, (left, top))) for p in (a, c)]}, half {half}:"
                                        f" an edge {away} pixels away {[round(v) for v in changes]}")
    missing = set(HOUSES) - seen
    if missing:
        problems.append(f"no wall with the pictures {missing}")
    print(f"{len(seen)} pictures, {edges} edges of windows and ledges at most {furthest} pixels from those in the picture, {faint} without one there")
    print("\n".join(problems) if problems else "PASS")
    sys.exit(bool(problems))


if __name__ == "__main__":
    main()
