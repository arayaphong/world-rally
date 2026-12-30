#!/usr/bin/env python3
"""Make the models of a course from its pictures alone: make_3d_courses.py GAME_ROOT OUTPUT_DIR [LEVEL ...]

It needs the Python of setup_3d_python.sh. make_3d_files.sh runs it for all courses.

Walls take their corners from road_walls.inc. Everything else starts from the outline of its picture: a round body
bulges out of it like a soap film, and a board stays flat. The tables below have all that this file cannot find out.
A name is LEVEL/number of any course that has the picture. It counts for all pictures with the same outline.
"""
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys

import numpy as np
from PIL import Image
from scipy import ndimage, sparse
from scipy.sparse.linalg import spsolve
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
import triangle

import make_3d_models as models

LEVELS = [f"{group}{number}" for group in range(4) for number in range(4) if (group, number) != (0, 0)]  # 00 is made by hand

# Boards, signs and flags.
BOARDS = """00/00 00/01 00/04 00/05 00/06 00/27 00/28 01/01 01/08 02/09 02/10 02/11 02/12 03/06 03/07 03/08 03/09 03/10 10/00 10/05
            11/02 11/09 11/14 21/07 21/08 21/10 21/12 23/01 23/02 23/04 33/02 33/03 33/06 33/07""".split()
# Their dark parts look like a shadow, but are not.
WITHOUT_SHADOW = "01/05 01/06 01/07 21/01 21/06 21/13 21/15".split()
SHAPED = {"00/19": models.crate, "00/23": models.bomb}  # by hand, for all courses
# Shrubs and hedges (not the cherry-tree crowns or the palm leaves). Same outline works for paired courses.
BUSHES = """00/09 00/14 00/15 00/16 00/17 01/05 01/06 02/01 02/02 02/03 02/04 10/06 11/08 11/13
            13/00 13/01 13/02 21/01 23/00""".split()

SHADOWS = {(27, 0, 0), (0, 0, 0), (23, 0, 0)}
FLATTER = .3        # than a round body, as ROAD shows things
DEEPEST = 10
BOARD = 4           # units thick
SHADOW_LENGTH = 1.5 # units ahead for each row of the picture
SHADOW_CORNERS = 12
SIZES = (400, 40), (100, 90), (0, 300)  # placed more often than this: about so many triangles
BUSH_SIZES = (400, 60), (100, 120), (0, 400)  # a little smoother shrubs, without raising every object's budget


def outline_of(path):
    with Image.open(path) as image:
        return image.size, bytes(pixel != 0 for pixel in image.tobytes())


class Names:
    """The tables above by the outline of the picture."""
    def __init__(self, game):
        def outlines(names):
            return {outline_of(game / f"OBJS/OBJS{name[:2]}/{name[3:]}.png"): name for name in names}
        self.boards, self.without_shadow, self.shaped = map(outlines, (BOARDS, WITHOUT_SHADOW, SHAPED))
        self.bushes = set(outlines(BUSHES))


def shadow_of(picture):
    """The pixels of the shadow on the ground: of one color, wide, flat and at the bottom. Without them, an empty array."""
    best = np.zeros((picture.height, picture.width), bool)
    for color in SHADOWS:
        dark = np.zeros_like(best)
        for (x, y), found in picture.colors.items():
            dark[y, x] = found == color and y >= picture.height * .55
        dark &= ndimage.binary_dilation(ndimage.binary_opening(dark, np.ones((1, 9))), np.ones((3, 5)))
        parts, count = ndimage.label(dark, np.ones((3, 3)))
        for part in range(1, count + 1):
            rows, columns = np.nonzero(parts == part)
            if rows.max() < picture.height * .93 or np.ptp(rows) + 1 > max(4, .45 * (np.ptp(columns) + 1)):
                dark[parts == part] = False
        if dark.sum() > best.sum():
            best = dark
    return best


def polygon_of(pixels, tolerance):
    """The outline of these pixels with few corners: corners, edges between them and a point in each hole."""
    rows = {}
    for x, y in sorted(pixels, key=lambda at: (at[1], at[0])):
        runs = rows.setdefault(y, [])
        if runs and runs[-1][1] == x:
            runs[-1][1] = x + 1
        else:
            runs.append([x, x + 1])
    whole = unary_union([box(a, y, b, y + 1) for y, runs in rows.items() for a, b in runs]).buffer(.3, join_style=2).buffer(-.3, join_style=2)
    # The small steps back take apart what touches in a single point, which triangle can not take.
    shape = whole.simplify(tolerance, preserve_topology=True).buffer(-.05, join_style=2).simplify(.2).buffer(0)
    corners, edges, holes = [], [], []
    for part in getattr(shape, "geoms", [shape]):
        if part.area < max(12, .004 * len(pixels)):
            continue
        for inner, ring in enumerate((part.exterior, *part.interiors)):
            if inner and Polygon(ring).area < 10:
                continue
            first, points = len(corners), list(ring.coords)[:-1]
            corners += points
            edges += [(first + i, first + (i + 1) % len(points)) for i in range(len(points))]
            if inner:
                holes.append(Polygon(ring).representative_point().coords[0])
    if not corners:
        return corners, edges, holes
    # Fewer corners must not make the thing smaller, since its place is measured at its outermost points.
    limits = whole.bounds
    corners = np.array(corners)
    low, high = corners.min(0), corners.max(0)
    scale = (np.array(limits[2:]) - limits[:2]) / (high - low)
    holes = [tuple((np.array(hole) - low) * scale + limits[:2]) for hole in holes]
    return (corners - low) * scale + limits[:2], edges, holes


def triangles_of(corners, edges, holes, area=None):
    shape = {"vertices": corners, "segments": np.array(edges)}
    if holes:
        shape["holes"] = np.array(holes)
    done = triangle.triangulate(shape, "pQ" if area is None else f"pq20a{max(12, area):.0f}YQ")
    return done["vertices"], done["triangles"], done["vertex_markers"].ravel() != 0


def bulge(picture):
    """How far a soap film over the outline rises at each pixel. It is a half circle over a pole and over a disc alike."""
    inside = np.zeros((picture.height + 2, picture.width + 2), bool)
    for x, y in picture.body:
        inside[y + 1, x + 1] = True
    number = np.full(inside.shape, -1)
    rows, columns = np.nonzero(inside)
    number[rows, columns] = np.arange(len(rows))
    pairs = [(np.nonzero(near >= 0)[0], near[near >= 0]) for near in
             (number[rows + down, columns + across] for down, across in ((0, 1), (1, 0), (0, -1), (-1, 0)))]
    at, near = (np.concatenate(side) for side in zip(*pairs))
    laplace = sparse.csc_matrix((-np.ones(len(at)), (at, near)), (len(rows),) * 2) + 4 * sparse.eye(len(rows), format="csc")
    height = np.zeros(inside.shape)
    height[rows, columns] = np.sqrt(np.maximum(2 * spsolve(laplace, np.ones(len(rows))), 0))
    return ndimage.gaussian_filter(height, 1.5)


def spot(picture, corner):
    x, y = np.clip(corner, 0, (picture.width, picture.height))
    return picture.texture.spot(x / picture.width, y / picture.height)


def thing(picture, count, board, bush=False):
    model = models.Model()
    sizes = BUSH_SIZES if bush else SIZES
    budget = next(size for more, size in sizes if count >= more)
    size = math.sqrt(len(picture.body))
    corners, edges, holes = polygon_of(picture.body, 1.5 if board else max(1.5, size / (22 if budget > 150 else 12)))
    if not len(corners):
        return model
    points, faces, rim = triangles_of(corners, edges, holes, None if board else 2 * len(picture.body) / budget)
    ahead = np.zeros(len(points))
    if not board:
        height = ndimage.map_coordinates(bulge(picture), [points[:, 1] + .5, points[:, 0] + .5], order=1)
        ahead = np.where(rim, 0, -DEEPEST * np.tanh(height * FLATTER / DEEPEST))
    for face in faces:
        model.picture(*((picture.place(points[i], ahead[i]), spot(picture, points[i])) for i in face))
    if board:
        middle = np.array([picture.width / 2, picture.height / 2])
        for a, b in edges:
            near, far = [corners[a], corners[b]], [corners[i] + (middle - corners[i]) * .05 for i in (b, a)]
            model.picture(*((picture.place(at), spot(picture, at)) for at in near),
                          *((picture.place(corners[i], BOARD), spot(picture, at)) for i, at in zip((b, a), far)))
    return model


def add_shadow(model, picture, shadow):
    """An ellipse on the ground as wide as the shadow. The game puts it at the height of the ground."""
    rows, columns = np.nonzero(shadow)
    color = picture.colors[int(columns[0]), int(rows[0])]
    left, top, right, bottom = columns.min(), rows.min(), columns.max() + 1, rows.max() + 1
    middle, up = (left + right) / 2 - picture.width / 2, picture.height / 2 - (top + bottom) / 2
    rim = [(middle + (right - left) / 2 * math.cos(turn), up, (bottom - top) / 2 * SHADOW_LENGTH * math.sin(turn))
           for turn in (2 * math.pi * i / SHADOW_CORNERS for i in range(SHADOW_CORNERS))]
    for a, b in zip(rim[1:], rim[2:]):
        model.face(color, rim[0], a, b, role="shadow")


def wall(line, pictures):
    _, texture, *numbers, _ = map(int, re.findall(r"-?\d+", line))
    corners = [(x, -y, ahead) for x, y, ahead in zip(*[iter(numbers)] * 3)]
    model = models.Model()
    if texture < 0:
        model.paint((60, 60, 70), *corners)  # a bridge without a picture
        return model
    place = pictures[texture].texture
    upright = any(len({corner[axis] for corner in corners}) == 1 for axis in (0, 2))
    if upright:  # ROAD fills the height of each column
        left, right = math.dist(corners[0], corners[3]), math.dist(corners[1], corners[2])
        model.picture(*zip(corners, (place.spot(0, 0, left), place.spot(1, 0, right), place.spot(1, right, right), place.spot(0, left, left))))
    else:
        model.picture(*zip(corners, (place.spot(x, y) for x, y in models.CORNERS)))
    return model


def fit(pictures):
    """All pictures in one, as small as it can be."""
    for size in (1024, 2048):
        models.Textures.size = size
        textures = models.Textures()
        try:
            for picture in sorted(pictures, key=lambda picture: -picture.height):
                picture.texture = textures.add(picture.image)
            return textures
        except SystemExit:
            if size == 2048:
                raise


def make(game, out, level, names):
    course = json.loads((game / f"MAP/LEVEL{level}.json").read_text())
    groups = course["groups"]
    placed = Counter(thing["object"] for row in course["rows"] for thing in groups[row["group"]] if "object" in thing)
    source = (models.ROOT / "src/scenes/road/road_walls.inc").read_text()
    table = source[source.index(f"walls_{level}[]"):]
    lines = table[:table.index("};")].splitlines()[1:]
    used = {int(re.findall(r"-?\d+", line)[1]) for line in lines}
    paths = {int(path.stem): path for path in sorted((game / f"OBJS/OBJS{level}").glob("*.png"))}
    things = {number: models.Picture(path) for number, path in paths.items()}
    houses = {number: models.Picture(game / f"TEXT/TEXT{level}/{number:02}.png") for number in used if number >= 0}
    shadows = {}
    for number, picture in things.items():
        shadow = shadow_of(picture)
        if outline_of(paths[number]) in names.without_shadow:
            shadow[:] = False
        shadows[number] = shadow
        picture.body = {(x, y) for x, y in picture.colors if not shadow[y, x]}
        with Image.open(paths[number]) as image:
            image.load()
            picture.image = picture.filled(image) if picture.body else image
    textures = fit([*things.values(), *houses.values()])
    folder = out / level
    folder.mkdir(parents=True, exist_ok=True)
    total = 0
    for number, picture in things.items():
        outline = outline_of(paths[number])
        if outline in names.shaped:
            model = SHAPED[names.shaped[outline]](picture)
        else:
            model = thing(picture, placed[number], outline in names.boards, outline in names.bushes)
            if shadows[number].any():
                add_shadow(model, picture, shadows[number])
        if model.parts:
            model.save(folder / f"object-{number:02}.glb")
        total += placed[number] * sum(len(points) // 3 for (mode, *_), points in model.parts.items() if mode == "TRIANGLES")
    for number, line in enumerate(lines):
        wall(line, houses).save(folder / f"wall-{number:02}.glb")
    textures.save(folder / "textures.png")
    # What verify_3d_gpu.py measures against: the outermost pixels of each picture without its shadow.
    (folder / "bodies.txt").write_text("".join(
        f"{number} {min(xs)} {min(ys)} {max(xs) + 1} {max(ys) + 1}\n"
        for number, picture in things.items() if picture.body for xs, ys in [tuple(zip(*picture.body))]))
    print(f"{level}: {total} triangles beside the road, pictures of {textures.size}", flush=True)


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    game, out = Path(sys.argv[1]) / "assets", Path(sys.argv[2])
    names = Names(game)
    for level in sys.argv[3:] or LEVELS:
        make(game, out, level, names)


if __name__ == "__main__":
    main()
