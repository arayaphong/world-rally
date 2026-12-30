#!/usr/bin/env python3
"""Make the models of the 3D renderer from the pictures of the game: make_3d_models.py GAME_ROOT OUTPUT_DIR

Writes one glTF binary for each object and wall of Scotland, such as 00/object-09.glb and 00/wall-00.glb, and the parts
of a car, such as car/body.glb. The game reads them from assets/MODELS. They come from pictures of the game, so they
must not go into the repository. ROAD draws things without a model as boxes.

Coordinates are those of ROAD: right, up and ahead, with one unit for each pixel of a picture. glTF counts the way
ahead backwards. An object has its middle where its picture has it, and its outline at 0 ahead has the size of the
picture. A wall has its middle at its place in the course. Its shape follows the corners in road_walls.inc.
The parts of a car keep its real length. The game makes it as flat as in the pictures.

The materials tell the renderer what to do with the lines:
    outline   the shape itself
    near end, far end   also the shape, but left out where the next piece goes on
    detail    left out far away
    fine      only close to the player
and with the triangles:
    body      for every style
    hull      only hides what is behind the lines, where the solid style has a finer shape
    paint     only for the solid style, in colors from the pictures
    shaded    of the car of the solid style, with a normal at each corner, nine shades from dark to light in the extras
              of the material, and how much darker each corner is (_SHADOW, in parts of all shades)
    car, helmet, shirt    the same, in the shades of the color that a car or a driver has
    lamp      the same, but the light does not change it
"""
from collections import defaultdict
import json
import math
from pathlib import Path
import random
import re
import struct
import sys

from PIL import Image

import make_3d_car

ROOT = Path(__file__).resolve().parents[1]
LEVEL = "00"
SHADOW = (27, 0, 0)  # below trees and rocks

PEACH, SAND, BROWN, DARK, WHITE, LILAC, PANE, GREY, TAN, NAVY = (
    tuple(bytes.fromhex(c)) for c in ("f6c496", "cf9f7c", "8f6242", "6a6c82", "f6eee8", "c9c9de", "7f83d8", "8a8a9c", "b98a5c", "5a5cc0"))
LEAF, BUSH, GRASS, STONE, BARK = (tuple(bytes.fromhex(c)) for c in ("4f9a3a", "3f8a46", "7ab648", "b5a3a0", "a87a5e"))
CORNERS = (0, 0), (1, 0), (1, 1), (0, 1)  # of a picture, from the upper left on
ALONG = 128  # units until the picture along the wall comes again, as in solid.cpp. The length of a course is a multiple of it.


class Model:
    def __init__(self):
        self.parts = defaultdict(list)  # points by mode, name, color and whether they have a texture
        self.spots = defaultdict(list)  # in the texture, for the points of those that have one

    def face(self, color, *corners, role="body"):
        """A flat face with corners in turn around it, without a dent."""
        for i in range(1, len(corners) - 1):
            self.parts["TRIANGLES", role, color, False] += [corners[0], corners[i], corners[i + 1]]

    def hull(self, color, *corners):
        self.face(color, *corners, role="hull")

    def paint(self, color, *corners):
        self.face(tuple(min(255, round(c / 10) * 10) for c in color), *corners, role="paint")

    def picture(self, *corners, role="paint"):
        """A face with a picture on it: each corner is a point and its spot from Texture.spot."""
        part = "TRIANGLES", role, WHITE, True
        for i in range(1, len(corners) - 1):
            for point, spot in (corners[0], corners[i], corners[i + 1]):
                self.parts[part].append(point)
                self.spots[part].append(spot)

    def line(self, role, color, *points, closed=False):
        points = [*points, points[0]] if closed else points
        for a, b in zip(points, points[1:]):
            self.parts["LINES", role, color, False] += [a, b]

    def save(self, path):
        file = File()
        for (mode, name, color, textured), points in self.parts.items():
            attributes = {"POSITION": [(x, y, -z) for x, y, z in points]}
            if textured:
                attributes["_TEXTURE"] = self.spots[mode, name, color, textured]
            linear = [round((c / 255) ** 2.2, 5) for c in color]
            file.add(mode, attributes, {"name": name, "doubleSided": True, "pbrMetallicRoughness": {"baseColorFactor": [*linear, 1], "metallicFactor": 0}})
        file.save(path)


class File:
    """A model in the binary form of glTF 2.0."""

    def __init__(self):
        self.views, self.accessors, self.primitives, self.materials, self.data = [], [], [], [], b""

    def store(self, rows):
        """One or three numbers for each point."""
        size = len(rows[0])
        packed = b"".join(struct.pack(f"<{size}f", *row) for row in rows)
        stored = list(struct.iter_unpack(f"<{size}f", packed))
        self.views.append({"buffer": 0, "byteOffset": len(self.data), "byteLength": len(packed)})
        self.accessors.append({"bufferView": len(self.accessors), "componentType": 5126, "count": len(rows), "type": {1: "SCALAR", 3: "VEC3"}[size],
                               "min": [min(axis) for axis in zip(*stored)], "max": [max(axis) for axis in zip(*stored)]})
        self.data += packed
        return len(self.accessors) - 1

    def add(self, mode, attributes, material):
        self.primitives.append({"attributes": {name: self.store(rows) for name, rows in attributes.items()}, "material": len(self.primitives),
                                "mode": {"LINES": 1, "TRIANGLES": 4}[mode]})
        self.materials.append(material)

    def save(self, path):
        head = json.dumps({"asset": {"version": "2.0", "generator": "make_3d_models.py"}, "scene": 0, "scenes": [{"nodes": [0]}],
                           "nodes": [{"mesh": 0, "name": path.stem}], "meshes": [{"primitives": self.primitives}], "materials": self.materials,
                           "accessors": self.accessors, "bufferViews": self.views, "buffers": [{"byteLength": len(self.data)}]},
                          separators=(",", ":")).encode()
        head += b" " * (-len(head) % 4)
        path.write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(head) + len(self.data)) + struct.pack("<I4s", len(head), b"JSON") + head
                         + struct.pack("<I4s", len(self.data), b"BIN\0") + self.data)


# ---- the pictures on the models

class Texture:
    """The place of one picture in textures.png."""
    def __init__(self, left, top, width, height):
        self.left, self.top, self.width, self.height = left, top, width, height

    def spot(self, across, down, whole=1.0):
        """What a point of a model has to know: the part of the width, and how far down it lies of the whole height.

        ROAD stretches each column of a picture over the whole height of the wall there. Below a gable this height
        changes from column to column, so the graphics card divides by it only at each pixel."""
        return ((self.left + across * self.width) / Textures.size, (self.top * whole + down * self.height) / Textures.size, whole)


class Textures:
    """One picture with all others in it, in the colors of the course."""
    size = 1024
    border = 8  # around each one, with the colors of its edge. The smallest picture for the distance has 1/8 of the size.

    def __init__(self):
        self.whole, self.palette = Image.new("P", (self.size, self.size)), None
        self.left = self.top = self.lowest = 0

    def add(self, image):
        if self.palette not in (None, image.getpalette()):
            sys.exit("a picture has other colors than those before it")
        self.palette = image.getpalette()
        wide, high = (-(-side // self.border) * self.border + 2 * self.border for side in image.size)
        if self.left + wide > self.size:
            self.left, self.top = 0, self.lowest
        if self.top + high > self.size:
            sys.exit("textures.png is too small")
        texture = Texture(self.left + self.border, self.top + self.border, *image.size)
        for y in range(high):
            for x in range(wide):
                inside = tuple(min(max(at - self.border, 0), side - 1) for at, side in zip((x, y), image.size))
                self.whole.putpixel((self.left + x, self.top + y), image.getpixel(inside))
        self.left += wide
        self.lowest = max(self.lowest, self.top + high)
        return texture

    def save(self, path):
        self.whole.putpalette(self.palette)
        self.whole.save(path)


# ---- shapes in a picture

class Picture:
    def __init__(self, path):
        with Image.open(path) as image:
            image.load()
        self.width, self.height = image.size
        rgb = image.convert("RGB")
        self.colors = {(x, y): rgb.getpixel((x, y)) for y in range(self.height) for x in range(self.width)
                       if image.getpixel((x, y))}
        self.body = {at for at, color in self.colors.items() if color != SHADOW}
        self.image = self.filled(image) if len(self.colors) < self.width * self.height else image  # a wall has no shadow
        self.texture = None  # its place among the others, once Textures has it

    def filled(self, image):
        """The picture with more of itself where there is none, since a model covers a little more: it is seen as in a
        mirror at its nearest edge."""
        image, body = image.copy(), {at: image.getpixel(at) for at in self.body}
        nearest, edge = {at: at for at in self.body}, sorted(self.body)
        while edge:
            after = []
            for x, y in edge:
                for at in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if at not in nearest and 0 <= at[0] < self.width and 0 <= at[1] < self.height:
                        nearest[at] = nearest[x, y]
                        after.append(at)
            edge = after
        for at, (x, y) in nearest.items():
            image.putpixel(at, body.get((2 * x - at[0], 2 * y - at[1]), body[x, y]))
        return image

    def pictured(self, corner, ahead=0.0):
        """The same place as a point of the model and a spot in the texture."""
        return self.place(corner, ahead), self.texture.spot(corner[0] / self.width, corner[1] / self.height)

    def place(self, corner, ahead=0.0):
        """From the corner of a pixel to the units of the model."""
        return corner[0] - self.width / 2, self.height / 2 - corner[1], ahead

    def loops(self, pixels, tolerance, smallest=6):
        """The borders of these pixels as polygons with few corners, the longest first."""
        after = defaultdict(list)
        for x, y in pixels:  # with the pixel to the right of each step
            for neighbour, step in (((x, y - 1), ((x, y), (x + 1, y))), ((x + 1, y), ((x + 1, y), (x + 1, y + 1))),
                                    ((x, y + 1), ((x + 1, y + 1), (x, y + 1))), ((x - 1, y), ((x, y + 1), (x, y)))):
                if neighbour not in pixels:
                    after[step[0]].append(step[1])
        loops = []
        while after:
            start = at = min(after)
            loop = []
            while True:
                loop.append(at)
                at = after[at].pop() if len(after[at]) > 1 else after.pop(at)[0]
                if at == start:
                    break
            if len(loop) >= smallest:
                loops.append(simplify(loop, tolerance))
        return sorted((loop for loop in loops if len(loop) > 2), key=length, reverse=True)

    def like(self, color, near=70):
        """What the picture has for a color that was read off by eye."""
        found = [c for c in self.colors.values() if math.dist(c, color) < near]
        return tuple(sum(channel) / len(found) for channel in zip(*found)) if found else color

    def pieces(self):
        """What the picture covers as few rectangles: (left, top, right, bottom)."""
        left = set(self.colors)
        while left:
            x, y = min(left, key=lambda at: (at[1], at[0]))
            right, bottom = x, y
            while (right, y) in left:
                right += 1
            while all((i, bottom) in left for i in range(x, right)):
                bottom += 1
            left -= {(i, j) for i in range(x, right) for j in range(y, bottom)}
            yield x, y, right, bottom

    def where(self, test):
        return {at for at in self.body if test(*self.colors[at])}


def length(loop):
    return sum(math.dist(a, b) for a, b in zip(loop, [*loop[1:], loop[0]]))


def simplify(loop, tolerance):
    """Leave out corners of a closed loop that lie this close to the line between the others. Keeps the outermost ones."""
    keep = {min(range(len(loop)), key=lambda i: sign * loop[i][axis]) for axis in (0, 1) for sign in (1, -1)}

    def split(a, b):
        points = [i % len(loop) for i in range(a + 1, b)]
        if not points:
            return
        (x0, y0), (x1, y1) = loop[a % len(loop)], loop[b % len(loop)]
        span = math.hypot(x1 - x0, y1 - y0)

        def off(i):
            x, y = loop[i]
            return abs((x1 - x0) * (y - y0) - (y1 - y0) * (x - x0)) / span if span else math.hypot(x - x0, y - y0)
        far = max(range(a + 1, b), key=lambda i: off(i % len(loop)))
        if off(far % len(loop)) > tolerance:
            keep.add(far % len(loop))
            split(a, far)
            split(far, b)

    corners = sorted(keep)
    for a, b in zip(corners, [*corners[1:], corners[0] + len(loop)]):
        split(a, b)
    return [loop[i] for i in sorted(keep)]


def around(loop):
    """The middle of a polygon, and the polygon without the corners where its border turns back as seen from there. So a
    dome over it has no folds. Keeps the outermost corners."""
    limits = [[f(p[axis] for p in loop) for f in (min, max)] for axis in (0, 1)]
    middle = tuple(sum(limit) / 2 for limit in limits)
    rim = list(loop)

    def turn(a, b):
        (ax, ay), (bx, by) = ((p[0] - middle[0], p[1] - middle[1]) for p in (a, b))
        return math.atan2(ax * by - ay * bx, ax * bx + ay * by)

    def outermost(p):
        return any(p[axis] in limits[axis] for axis in (0, 1))
    way = math.copysign(1, sum(turn(a, b) for a, b in zip(rim, [*rim[1:], rim[0]])))
    while len(rim) > 3:
        back = [i for i in range(len(rim)) if turn(rim[i - 1], rim[i]) * way <= 0]
        if not back:
            break
        rim.remove(min((rim[back[0] - 1], rim[back[0]]), key=lambda p: (outermost(p), math.dist(p, middle))))
    return middle, rim


WOOD, IRON, WARNING, RUBBER, STEEL, HELMET = (tuple(bytes.fromhex(c)) for c in ("e0b070", "b4bedc", "ff6a32", "8c8e9c", "a9aebd", "ffd75e"))


# ---- objects

def solid(picture, color, *, tolerance, depth, inner=(.55, .55), folds=0, rings=((.8, .6), (.42, .95)), rough=0.0):
    """A rounded body behind and in front of the outline of a picture, with some of its folds as lines."""
    model = Model()
    middle, rim = around(picture.loops(picture.body, tolerance)[0])
    ring = [(middle[0] + (x - middle[0]) * inner[0], middle[1] + (y - middle[1]) * inner[1]) for x, y in rim]
    for side in (-depth, depth):
        front = [picture.place(p, side) for p in ring]
        for i, (a, b) in enumerate(zip(rim, [*rim[1:], rim[0]])):
            model.hull(color, picture.place(a), picture.place(b), front[(i + 1) % len(rim)], front[i])
            model.hull(color, picture.place(middle, side), front[i], front[(i + 1) % len(rim)])
    model.line("outline", color, *(picture.place(p) for p in rim), closed=True)
    if folds:
        for i in range(0, len(rim), folds):
            model.line("detail", color, picture.place(rim[i]), picture.place(ring[i], -depth))
        model.line("detail", color, *(picture.place(p, -depth) for p in ring), closed=True)
    relief(model, picture, middle, rim, depth, rings, rough)
    return model


def relief(model, picture, middle, rim, depth, rings, rough):
    """The side of a body that faces the player, with its picture. Each ring has a size and a part of the depth."""
    chance = random.Random(len(rim))
    loops = [[(x, y, 0) for x, y in rim]]
    for size, ahead in rings:
        loops.append([(middle[0] + (x - middle[0]) * (size + rough * chance.uniform(-.5, .5)), middle[1] + (y - middle[1]) * (size + rough * chance.uniform(-.5, .5)),
                       -depth * (ahead - rough * chance.random())) for x, y in rim])

    def face(*corners):
        model.picture(*(picture.pictured((x, y), ahead) for x, y, ahead in corners))
    for outer, inner in zip(loops, loops[1:]):
        for i in range(len(rim)):
            j = (i + 1) % len(rim)
            face(outer[i], outer[j], inner[j])
            face(outer[i], inner[j], inner[i])
    top = (*middle, -depth)
    for i, corner in enumerate(loops[-1]):
        face(corner, loops[-1][(i + 1) % len(rim)], top)


def turned(model, picture, depth, bands):
    """The near half of a body that is round around an upright axis, through the borders of the picture at these rows."""
    steps = 6
    circles = []
    for row in bands:
        around_row = 3 if row in (bands[0], bands[-1]) else 1  # the picture ends in a point
        line = [x for x, y in picture.body if abs(y + .5 - row) < around_row]
        left, right = (min(line), max(line) + 1) if line else (picture.width / 2,) * 2
        middle, half = (left + right) / 2, (right - left) / 2
        circles.append([(middle - half * math.cos(math.pi * i / steps), row, -depth * math.sin(math.pi * i / steps)) for i in range(steps + 1)])
    for upper, lower in zip(circles, circles[1:]):
        for i in range(steps):
            corners = upper[i], upper[i + 1], lower[i + 1], lower[i]
            model.picture(*(picture.pictured((x, y), ahead) for x, y, ahead in corners))


def bands_of(picture, count):
    rows = [y for _, y in picture.body]
    first, last = min(rows), max(rows) + 1
    return [first + (last - first) * i / count for i in range(count + 1)]


def leaves(picture, color, tolerance):
    """The crown of a tree is made of many of these, so each shows only its outline and a crease or two."""
    model = solid(picture, color, tolerance=tolerance, depth=7, rings=((.86, .45), (.62, .8), (.34, .95)), rough=.22)
    w, h = picture.width, picture.height
    for x, y, reach in ((-.2, .12, .2), (.12, -.08, .17)):
        arc = [(w * (x + reach * math.cos(t)), h * (y + reach * .8 * math.sin(t)), -8) for t in (math.pi * q / 4 for q in range(5))]
        model.line("fine", color, *arc)
    return model


def sign(picture, color, *, tolerance=1.5, depth=3, marks=()):
    """Boards cut out along the outline of the picture. Marks are the parts that lines go around."""
    model = Model()
    edge = picture.like(color)
    for left, top, right, bottom in picture.pieces():
        model.picture(*map(picture.pictured, ((left, top), (right, top), (right, bottom), (left, bottom))))
    for rim in picture.loops(picture.body, tolerance, 40):
        middle, turn = around(rim)
        for ahead in (0, depth):
            for a, b in zip(turn, [*turn[1:], turn[0]]):
                model.hull(color, picture.place(middle, ahead), picture.place(a, ahead), picture.place(b, ahead))
            model.line("outline" if not ahead else "detail", color, *(picture.place(p, ahead) for p in turn), closed=True)
        for a, b in zip(turn, [*turn[1:], turn[0]]):
            model.hull(color, picture.place(a), picture.place(b), picture.place(b, depth), picture.place(a, depth))
            model.paint(edge, picture.place(a), picture.place(b), picture.place(b, depth), picture.place(a, depth))
            model.paint(edge, picture.place(middle, .6), picture.place(a, .6), picture.place(b, .6))
    for role, mark, test, close, smallest in marks:
        for loop in picture.loops(picture.where(test), close, smallest):
            model.line(role, mark, *(picture.place(p, -.5) for p in loop), closed=True)
    return model


def along_wall(left, right):
    """The side of the wall along the road, where the pieces to the left and right of the road go on in each other.

    Both pictures end lower on one side, so each column fills the height."""
    border = 10  # the shade beside the stones
    columns = [(left, x) for x in range(border, left.width)] + [(right, x) for x in range(right.width - border)]
    image = left.image.resize((len(columns), left.height))
    for at, (picture, x) in enumerate(columns):
        rows = [y for column, y in picture.body if column == x]
        for y in range(image.height):
            image.putpixel((at, y), picture.image.getpixel((x, min(rows) + y * (max(rows) + 1 - min(rows)) // image.height)))
    return image


def stones(picture, beside_road, color):
    """A piece of the wall along the road. The next one stands right behind it."""
    model = Model()
    xs, ys = zip(*picture.body)
    x0, x1, y0, y1 = min(xs) - picture.width / 2, max(xs) + 1 - picture.width / 2, picture.height / 2 - max(ys) - 1, picture.height / 2 - min(ys)
    ends = {ahead: [(x0, y0, ahead), (x1, y0, ahead), (x1, y1, ahead), (x0, y1, ahead)] for ahead in (0, 16)}
    near, far = ends[0], ends[16]
    model.hull(color, *near)
    model.hull(color, *far)
    for i in range(4):
        j = (i + 1) % 4
        model.hull(color, near[i], near[j], far[j], far[i])
        model.line("outline", color, near[i], far[i])
    model.line("near end", color, *near, closed=True)
    model.line("far end", color, *far, closed=True)
    rows = 4
    for x in (x0, x1):
        up = [y0 + (y1 - y0) * row / rows for row in range(rows + 1)]
        for row in range(rows):
            ahead = 4 if row % 2 else 12
            model.line("fine", color, (x, up[row], ahead), (x, up[row + 1], ahead))
            if row:
                model.line("detail" if row == 2 else "fine", color, (x, up[row], 0), (x, up[row], 16))
    left, top = x0 + picture.width / 2, picture.height / 2 - y1
    inside = .3  # so that it does not show between this piece and the one before it
    corners = [(inside if not x else x1 - x0 - inside, inside if not y else y1 - y0) for x, y in CORNERS]
    model.picture(*(picture.pictured((left + x, top + y), inside) for x, y in corners))
    # The picture along the road goes on from piece to piece, see "along" in model.h.
    part = 16 / ALONG
    for x in (x0, x1):
        model.picture(*(((x, y1 - down * (y1 - y0), ahead * 16), beside_road.spot(ahead * part, down)) for ahead, down in CORNERS), role="along")
    model.picture(*(((x0 + (x1 - x0) * across, y1, ahead * 16), beside_road.spot(ahead * part, .1 + .6 * across)) for ahead, across in CORNERS), role="along")
    return model


def objects(pictures, beside_road):
    picture = pictures.__getitem__
    dark = lambda r, g, b: r + g + b < 420
    yield 0, sign(picture(0), LILAC, marks=[("fine", TAN, lambda r, g, b: r > b + 20, .8, 8)])
    yield 1, sign(picture(1), GREY, marks=[("fine", PEACH, lambda r, g, b: r > b + 20, .8, 8)])
    for number in (2, 3):
        lamp = sign(picture(number), PEACH, depth=8, marks=[("detail", LILAC, lambda r, g, b: b > r, 1.2, 40)])
        yield number, round_body(lamp, picture(number), 9, 14)
    yield 4, sign(picture(4), PANE, marks=[("fine", PEACH, lambda r, g, b: r > b, .8, 8)])
    yield 5, sign(picture(5), PEACH, marks=[("detail", TAN, dark, .9, 14)])
    yield 6, sign(picture(6), GREY)
    for number in (7, 8):
        yield number, solid(picture(number), GRASS, tolerance=5, depth=5)
    yield 9, solid(picture(9), BUSH, tolerance=5, depth=3)
    yield 10, solid(picture(10), STONE, tolerance=4, depth=7, folds=2, rough=.3)
    for number in (11, 12):
        yield number, stones(picture(number), beside_road, STONE)
    yield 13, round_body(solid(picture(13), BARK, tolerance=4, depth=2, inner=(.45, .93)), picture(13), 6, 9)
    for number in (14, 15, 16):
        yield number, leaves(picture(number), LEAF, 7)
    yield 17, solid(picture(17), LEAF, tolerance=4, depth=6)
    yield 27, sign(picture(27), WHITE, marks=[("detail", (255, 96, 40), lambda r, g, b: r > g + 90, 1, 12)])

    # Weapons, their pieces and explosions
    yield 19, crate(picture(19))
    for number in (20, 21, 22):
        yield number, solid(picture(number), WOOD, tolerance=2, depth=3, folds=3)
    yield 23, bomb(picture(23))
    for number, color in ((25, (255, 214, 110)), (26, (255, 100, 40))):
        yield number, solid(picture(number), color, tolerance=1.5, depth=8, folds=2)
    yield 28, sign(picture(28), WARNING, marks=[("outline", WHITE, dark, 1, 20)])


def round_body(model, picture, depth, count):
    """The same lines, but round for the solid style."""
    for key in [key for key in model.parts if key[1] == "paint"]:
        del model.parts[key]
        model.spots.pop(key, None)
    turned(model, picture, depth, bands_of(picture, count))
    return model


def bomb(picture):
    """A ball with its fuse up on the left."""
    radius, depth, corners = 18, 10, 14
    model = Model()

    def circle(size, ahead):
        return [(radius * size * math.cos(2 * math.pi * i / corners), -4 + radius * size * math.sin(2 * math.pi * i / corners), ahead) for i in range(corners)]
    rings = [circle(math.cos(turn), depth * math.sin(turn)) for turn in (math.radians(part) for part in (-70, -35, 0, 35, 70))]
    for end in (rings[0], rings[-1]):
        model.hull(IRON, *end)
    for a, b in zip(rings, rings[1:]):
        for i in range(corners):
            model.hull(IRON, a[i], a[(i + 1) % corners], b[(i + 1) % corners], b[i])
    model.line("outline", IRON, *rings[2], closed=True)
    model.line("detail", IRON, *rings[1], closed=True)
    for i in (0, 3, 7, 10):
        model.line("detail", IRON, rings[2][i], rings[1][i])
    left, top = -picture.width / 2, picture.height / 2
    model.line("outline", (255, 190, 90), (-12, 10, 0), (left + 3, top - 7, 0), (left + 6, top - 1, 0), (left + 13, top - 1, 0))

    def face(*corners):
        model.picture(*(picture.pictured((x + picture.width / 2, picture.height / 2 - y), ahead) for x, y, ahead in corners))
    face(*rings[0])
    for a, b in zip(rings[:3], rings[1:3]):
        for i in range(corners):
            face(a[i], a[(i + 1) % corners], b[(i + 1) % corners], b[i])
    fuse = [(-12, 10), (left + 3, top - 7), (left + 6, top - 1), (left + 13, top - 1)]
    for (ax, ay), (bx, by) in zip(fuse, fuse[1:]):
        model.paint((255, 190, 90), (ax - 1, ay - 1, 0), (ax + 1, ay + 1, 0), (bx + 1, by + 1, 0), (bx - 1, by - 1, 0))
    return model


def crate(picture):
    model = Model()
    x, y, depth = picture.width / 2, picture.height / 2, 24
    near, far = ([(-x, -y, ahead), (x, -y, ahead), (x, y, ahead), (-x, y, ahead)] for ahead in (0, depth))
    model.hull(WOOD, *near)
    model.hull(WOOD, *far)
    for i in range(4):
        model.hull(WOOD, near[i], near[(i + 1) % 4], far[(i + 1) % 4], far[i])
        model.line("outline", WOOD, near[i], far[i])
    for end in (near, far):
        model.line("outline", WOOD, *end, closed=True)
    inside = [(px * .78, py * .78, -.5) for px, py, _ in near]
    model.line("detail", WOOD, *inside, closed=True)
    for loop in picture.loops(picture.where(lambda r, g, b: r < 160 and g < 90 and b < 60), 1.2, 60)[:1]:
        model.line("detail", (222, 140, 74), *(picture.place(p, -1) for p in loop), closed=True)
    w, h = picture.width, picture.height
    model.picture(*map(picture.pictured, ((0, 0), (w, 0), (w, h), (0, h))))
    # The other sides are made of the board at the left edge of the picture, and the top of the one that shows there.
    board, boards = 8, 3
    for i in range(4):
        a, b, c, d = near[i], near[(i + 1) % 4], far[(i + 1) % 4], far[i]
        ends = ((0, 0), (w, 0), (w, board), (0, board)) if a[1] == b[1] else ((0, board), (0, h), (board, h), (board, board))
        for part in range(boards):
            begin, end = part / boards, (part + 1) / boards
            strip = between(a, d, begin), between(b, c, begin), between(b, c, end), between(a, d, end)
            model.picture(*zip(strip, (picture.texture.spot(x / w, y / h) for x, y in ends)))
    return model


# ---- the car, measured in the pictures of its nine directions. The middle of the rear axle is at 0 ahead.

def tube(model, color, *points, thick=2.2):
    model.line("outline", color, *points)
    for a, b in zip(points, points[1:]):
        along = [q - p for p, q in zip(a, b)]
        size = math.hypot(*along)
        aside = (0, 1, 0) if abs(along[1]) < .7 * size else (1, 0, 0)
        u = [along[1] * aside[2] - along[2] * aside[1], along[2] * aside[0] - along[0] * aside[2], along[0] * aside[1] - along[1] * aside[0]]
        u = [c / math.hypot(*u) for c in u]
        v = [(along[i - 2] * u[i - 1] - along[i - 1] * u[i - 2]) / size for i in range(3)]
        ends = [[tuple(p[k] + thick * (u[k] * math.cos(turn) + v[k] * math.sin(turn)) for k in range(3))
                 for turn in (math.pi / 4 + math.pi / 2 * i for i in range(4))] for p in (a, b)]
        for i in range(4):
            j = (i + 1) % 4
            model.paint(color, ends[0][i], ends[0][j], ends[1][j], ends[1][i])


def loft(model, color, sections):
    """A body through sections of (ahead, half width below, half width above, low, high)."""
    rings = [[(-below, low, ahead), (below, low, ahead), (above, high, ahead), (-above, high, ahead)] for ahead, below, above, low, high in sections]
    for ring in (rings[0], rings[-1]):
        model.face(color, *ring)
        model.line("outline", color, *ring, closed=True)
    for ring in rings[1:-1]:
        model.line("detail", color, *ring, closed=True)
    for a, b in zip(rings, rings[1:]):
        for i in range(4):
            model.face(color, a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i])
            model.line("outline", color, a[i], b[i])


def block(model, color, x0, x1, y0, y1, z0, z1, line, role="body"):
    near, far = ([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)] for z in (z0, z1))
    for end in (near, far):
        model.face(color, *end, role=role)
        if line:
            model.line(line, color, *end, closed=True)
    for i in range(4):
        model.face(color, near[i], near[(i + 1) % 4], far[(i + 1) % 4], far[i], role=role)
        if line:
            model.line(line, color, near[i], far[i])


def ring(x, y, ahead, radius, corners):
    return [(x + radius * math.cos(2 * math.pi * i / corners), y + radius * math.sin(2 * math.pi * i / corners), ahead) for i in range(corners)]


def wheel(half_width, radius):
    """Around its own middle. The renderer turns it by half of the way between two treads."""
    model = Model()
    treads = 12
    rims = [[(x, -radius * math.cos(2 * math.pi * i / treads), radius * math.sin(2 * math.pi * i / treads)) for i in range(treads)]
            for x in (-half_width, half_width)]
    for rim in rims:
        model.hull(RUBBER, *rim)
        model.line("outline", RUBBER, *rim, closed=True)
        model.line("detail", GREY, *((x * 1.02, y * .5, z * .5) for x, y, z in rim), closed=True)
    for i in range(treads):
        after = (i + 1) % treads
        model.hull(RUBBER, rims[0][i], rims[1][i], rims[1][after], rims[0][after])
        model.line("outline", RUBBER, rims[0][i], rims[1][i])
    return model


def car_parts():
    """The car of wireframe. make_3d_car.py has that of the solid style."""
    paint = (255, 255, 255)  # the renderer gives each car its color
    body = Model()
    loft(body, paint, [(-8, 31, 26, -19, 8), (30, 32, 30, -19, 12), (78, 28, 28, -19, 12), (128, 14, 17, -15, 2)])
    for side in (-1, 1):
        x0, x1 = sorted((side * 26, side * 52))
        block(body, paint, x0, x1, 5, 9, 88, 120, "outline")
        tube(body, paint, (side * 28, 9, -4), (side * 16, 33, 24), (side * 15, 33, 46), (side * 25, 12, 74))
        tube(body, paint, (side * 19, 9, 8), (side * 16, 33, 24))
    tube(body, paint, (-16, 33, 24), (16, 33, 24))
    tube(body, paint, (-15, 33, 46), (15, 33, 46))
    yield "body", body

    parts = Model()
    block(parts, STEEL, -13, 13, -6, 9, -16, 4, "outline")
    for x in (-7, 7):
        parts.line("detail", STEEL, *ring(x, -1, -16.5, 4.5, 8), closed=True)
    for x in (-19, -13, 13, 19):
        parts.line("detail", STEEL, *ring(x, -16, -12, 2.6, 6), closed=True)
    tube(parts, STEEL, (-32, -21, -10), (32, -21, -10))
    for x in (-9, 9):
        parts.line("detail", WHITE, *ring(x, 36, 24, 3.5, 6), closed=True)
    block(parts, HELMET, -12, 12, 8, 14, 30, 42, "detail", role="hull")
    head = [ring(0, 21, 26, 4, 8), ring(0, 21, 34, 8, 8), ring(0, 21, 42, 4, 8)]
    parts.hull(HELMET, *head[0])
    for a, b in zip(head, head[1:]):
        for i in range(8):
            parts.hull(HELMET, a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i])
    parts.line("outline", HELMET, *head[1], closed=True)
    parts.line("detail", HELMET, *head[0], closed=True)
    yield "parts", parts
    yield "rear-wheel", wheel(13, 15)
    yield "front-wheel", wheel(8, 13)


# ---- houses, in units above the ground and parts of the width, read from the pictures

def window(left, right, low, high, frame=WHITE, columns=3, rows=4):
    return left, right, low, high, frame, columns, rows


# For each texture: the color, the ledges and beams as (low, high, color), and the windows and doors.
GABLE = [(372, 418, BROWN), (155, 195, BROWN)]
TIMBER = [(155, 195, BROWN), (470, 503, DARK), (585, 610, BROWN)]
TALL = [(690, 722, BROWN), (450, 475, BROWN), (155, 195, BROWN)]
PLAIN = [(690, 722, GREY), (450, 475, GREY), (185, 198, GREY)]
FRONTS = {
    0: (PEACH, GABLE, [window(.86, 1, 485, 570, columns=1, rows=2), window(.66, 1, 215, 370), window(.19, 1, 50, 150, columns=6, rows=3)]),
    1: (PEACH, GABLE, [window(0, .17, 485, 570, columns=1, rows=2), window(0, .34, 215, 370), window(0, .24, 50, 150, columns=2, rows=3),
                       window(.38, .82, 0, 130, PANE, 1, 1)]),
    2: (SAND, [(620, 640, BROWN), (405, 425, BROWN), (183, 200, BROWN)],
        [window(at, at + .19, low, low + 155, LILAC) for at in (.17, .65) for low in (445, 215)]
        + [window(.67, .81, 55, 140, LILAC, 2, 2), window(.17, .36, 0, 135, BROWN, 1, 1)]),
    3: (LILAC, [(690, 720, WHITE), (195, 222, WHITE)], [window(.37, .79, 475, 660), window(.37, .79, 245, 435), window(.18, 1, 45, 150, columns=3, rows=1)]),
    4: (LILAC, [(690, 720, WHITE), (195, 222, WHITE)], [window(.2, .63, 475, 660), window(.2, .63, 245, 435), window(.38, .82, 0, 130, TAN, 2, 2)]),
    5: (PEACH, TIMBER, [window(.3, .72, 265, 410, BROWN), window(.77, 1, 605, 670, BROWN, 2, 2), window(.24, .74, 0, 135, BROWN, 3, 1)]),
    6: (PEACH, TIMBER, [window(.04, .46, 265, 410, BROWN), window(.55, .97, 265, 410, BROWN), window(0, .2, 605, 670, BROWN, 2, 2),
                        window(.3, .7, 0, 130, BROWN, 3, 1)]),
    7: (PEACH, TIMBER, [window(.3, .72, 265, 410, BROWN), window(.77, 1, 605, 670, BROWN, 2, 2), window(.18, .8, 35, 155, BROWN, 5, 3)]),
    8: (LILAC, [(180, 195, DARK)], [window(.43, .57, 70, 150, BROWN, 1, 2)]),
    9: (WHITE, TALL, [window(.38, .78, 520, 680, BROWN), window(.38, .78, 265, 410, BROWN), window(.85, 1, 785, 860, BROWN, 1, 2),
                      window(.05, .8, 25, 150, BROWN, 6, 3), window(.82, 1, 0, 150, NAVY, 1, 1)]),
    10: (WHITE, TALL, [window(.22, .62, 520, 680, BROWN), window(.22, .62, 265, 410, BROWN), window(0, .17, 785, 860, BROWN, 1, 2),
                       window(.2, 1, 25, 150, BROWN, 6, 3), window(0, .18, 0, 150, NAVY, 1, 1)]),
    11: (PEACH, PLAIN, [window(.37, .66, 565, 640, DARK, 3, 2), window(.31, .72, 270, 415, DARK), window(.25, .73, 0, 135, DARK, 4, 1)]),
    12: (PEACH, PLAIN, [window(.13, .4, 565, 640, DARK, 3, 2), window(.6, .88, 565, 640, DARK, 3, 2), window(.08, .48, 270, 415, DARK),
                        window(.54, .95, 270, 415, DARK), window(.07, .82, 25, 150, DARK, 7, 1), window(.86, 1, 0, 120, NAVY, 1, 1)]),
    13: (PEACH, PLAIN, [window(.3, .58, 565, 640, DARK, 3, 2), window(.22, .64, 270, 415, DARK), window(.2, .97, 25, 150, DARK, 7, 1),
                        window(0, .16, 0, 120, NAVY, 1, 1)]),
    14: (SAND, [(440, 452, BROWN)], [window(.4, .6, 490, 640, DARK), window(.3, .7, 270, 415, DARK), window(.25, .73, 40, 145, NAVY, 2, 1),
                                     window(.07, .24, 0, 130, DARK, 1, 1)]),
}
BANNER, ROOFS = 19, {15: TAN, 16: GREY, 17: TAN, 18: GREY}


def between(a, b, part):
    return tuple(p + (q - p) * part for p, q in zip(a, b))


class WallEdges:
    """Finds where windows and ledges begin in the picture of a wall, near the places that were read off by eye."""
    pixel = 4  # units of height

    def __init__(self, picture, top):
        self.picture, self.top = picture, top

    def color(self, x, y):
        return self.picture.colors.get((x, y), (0, 0, 0))

    def level(self, left, right, up):
        """How much the colors change at this height, on average along the way."""
        width, height = self.picture.width, self.picture.height
        found = []
        for x in range(math.ceil(left * width - .01), math.floor(right * width + .01)):
            y = round((1 - up / self.top((x + .5) / width)) * height)
            if 1 <= y < height:
                found.append(math.dist(self.color(x, y - 1), self.color(x, y)))
        return sum(found) / len(found) if found else 0

    def upright(self, part, low, high):
        x = round(part * self.picture.width)
        rows = [int((1 - up / self.top(part)) * self.picture.height) for up in range(int(low) + 4, int(high) - 3, 4)]
        return sum(math.dist(self.color(x - 1, y), self.color(x, y)) for y in rows) / max(len(rows), 1)

    @staticmethod
    def pair(change, first, last, step, pixel, fixed):
        """The two places with the greatest change, up to 5 pixels away, where each pixel counts against it.

        Neither goes to the other half, where it would find the edge of the other."""
        reach, half = round(5 * pixel / step), (last - first) / 2

        def place(at, stays, inwards):
            ways = [0] if stays else [i * step for i in range(-reach, reach + 1) if i * step * inwards < half]
            return at + max(ways, key=lambda way: change(at + way) * (1 - .05 * abs(way) / pixel))
        return place(first, fixed[0], 1), place(last, fixed[1], -1)

    def sides(self, left, right, low, high):
        width = self.picture.width
        return (round(part * width) / width for part in
                self.pair(lambda part: self.upright(part, low, high), left, right, 1 / width, 1 / width, (left <= 0, right >= 1)))

    def heights(self, left, right, low, high):
        return self.pair(lambda up: self.level(left, right, up), low, high, 1, self.pixel, (low <= 0, high >= max(self.top(0), self.top(1))))


def house(corners, front, picture, texture):
    """The front of half a house. Its ledges and windows stand out towards the road, or towards the player."""
    color, ledges, windows = front
    top_left, top_right, _, bottom = corners
    beside_road = top_left[0] == top_right[0]
    out = (1 if top_left[2] < top_right[2] else -1) if beside_road else 0
    ground = bottom[1]

    def top(part):
        return top_left[1] + (top_right[1] - top_left[1]) * part - ground

    def at(part, up, stands_out=0):
        x, _, ahead = between(top_left, top_right, part)
        return (x + out * stands_out, ground + up, ahead) if beside_road else (x, ground + up, ahead - stands_out * .35)

    def pictured(part, up, stands_out=0):
        return at(part, up, stands_out), texture.spot(part, top(part) - up, top(part))

    model = Model()
    ends = {part: [at(part, 0), at(part, top(part))] for part in (0, 1)}
    model.hull(color, ends[0][0], ends[1][0], ends[1][1], ends[0][1])
    model.picture(pictured(0, 0), pictured(1, 0), pictured(1, top(1)), pictured(0, top(0)))
    model.line("outline", color, ends[0][1], ends[1][1])
    model.line("outline", color, ends[0][0], ends[1][0])
    for part, end in ends.items():
        near = part == (0 if top_left[2] < top_right[2] else 1)
        model.line("outline" if not beside_road else "near end" if near else "far end", color, *end)

    edges = WallEdges(picture, top)

    def box(place, stands_out):
        """The corners of a flat box on the wall, and its faces."""
        left, right, low, high = place
        corners = (left, low), (right, low), (right, high), (left, high)
        near, back = ([at(*corner, out) for corner in corners] for out in (stands_out, 0))
        return corners, near, [(near[i], near[(i + 1) % 4], back[(i + 1) % 4], back[i]) for i in range(4)]

    def slab(place, pictured_place, stands_out, paint, role):
        """The box with the picture on it follows the edges in the picture, and the one for the lines does not."""
        corners, _, sides = box(pictured_place, stands_out)
        model.picture(*(pictured(*corner, stands_out) for corner in corners))
        shown = [c * .85 for c in picture.like(paint, 50)]
        for side in sides:
            model.paint(shown, *side)
        _, near, sides = box(place, stands_out)
        for face in (near, *sides):
            model.hull(paint, *face)
        if role:
            model.line(role, paint, *near, closed=True)

    def below_roof(up):
        """From where to where the wall is at least this high."""
        if top(0) == top(1) or up <= min(top(0), top(1)):
            return 0, 1
        meets = (up - top(0)) / (top(1) - top(0))
        return (meets, 1) if top(1) > top(0) else (0, meets)

    for low, high, paint in ledges:
        left, right = below_roof(high)
        if low < max(top(0), top(1)):
            high = min(high, max(top(0), top(1)))
            drawn = edges.heights(left, right, low, high)
            slab((left, right, low, high), (*below_roof(drawn[1]), *drawn), 8, paint, None)
            for up in (low, high):
                model.line("detail", paint, at(left, up, 8), at(right, up, 8))
    for left, right, low, high, paint, columns, rows in windows:
        ends = *edges.sides(left, right, low, high),
        slab((left, right, low, high), (*ends, *edges.heights(*ends, low, high)), 5, paint, "detail")
        for i in range(1, columns):
            part = left + (right - left) * i / columns
            model.line("fine", paint, at(part, low, 5.5), at(part, high, 5.5))
        for i in range(1, rows):
            up = low + (high - low) * i / rows
            model.line("fine", paint, at(left, up, 5.5), at(right, up, 5.5))
    return model


def roof(corners, color, texture):
    top_left, top_right, bottom_right, bottom_left = corners
    model = Model()
    model.hull(color, *corners)
    model.line("outline", color, *corners, closed=True)
    model.picture(*zip(corners, (texture.spot(x, y) for x, y in CORNERS)))
    for i in range(1, 5):
        model.line("detail" if i % 2 else "fine", color, between(top_left, bottom_left, i / 5), between(top_right, bottom_right, i / 5))
    return model


def banner(corners, picture, texture):
    """The start line, with the letters from the picture."""
    model = Model()
    top_left, _, bottom_right, _ = corners
    model.hull(WHITE, *corners)
    model.picture(*zip(corners, (texture.spot(x, y) for x, y in CORNERS)))
    model.line("outline", WHITE, *corners, closed=True)

    def place(p):
        return (top_left[0] + (bottom_right[0] - top_left[0]) * p[0] / picture.width,
                top_left[1] + (bottom_right[1] - top_left[1]) * p[1] / picture.height, top_left[2] - 1)
    letters = picture.where(lambda r, g, b: r > b + 60)
    inside = {(x, y) for x, y in picture.where(lambda r, g, b: r < 100) if 8 < y < picture.height - 5}
    for role, color, pixels, close in (("outline", (255, 110, 60), letters, 1.5), ("fine", TAN, inside, 1)):
        for loop in picture.loops({p for p in pixels if 8 < p[1] < picture.height - 5}, close, 20):
            model.line(role, color, *map(place, loop), closed=True)
    return model


def walls(pictures):
    source = (ROOT / "src/scenes/road/road_walls.inc").read_text()
    table = source[source.index(f"walls_{LEVEL}[]"):]
    for number, line in enumerate(table[:table.index("};")].splitlines()[1:]):
        _, texture, *numbers, _ = map(int, re.findall(r"-?\d+", line))
        corners = [(x, -y, ahead) for x, y, ahead in zip(*[iter(numbers)] * 3)]
        picture = pictures[texture]
        place = picture.texture
        if texture == BANNER:
            yield number, banner(corners, picture, place)
        elif texture in ROOFS:
            yield number, roof(corners, ROOFS[texture], place)
        else:
            yield number, house(corners, FRONTS[texture], picture, place)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    game, out = Path(sys.argv[1]) / "assets", Path(sys.argv[2])
    count = triangles = lines = 0
    things, houses = ({int(path.stem): Picture(path) for path in sorted((game / folder).glob("*.png"))} for folder in (f"OBJS/OBJS{LEVEL}", f"TEXT/TEXT{LEVEL}"))
    textures = Textures()
    side = along_wall(things[11], things[12])
    places = {}
    for name, image in sorted([*((picture, picture.image) for picture in (*things.values(), *houses.values())), ("side", side)], key=lambda entry: -entry[1].height):
        places[name] = textures.add(image)  # the high ones first, which leaves less room between them
    for picture in (*things.values(), *houses.values()):
        picture.texture = places[picture]
    for path, models in ((f"{LEVEL}/object-{{:02}}.glb", objects(things, places["side"])),
                         (f"{LEVEL}/wall-{{:02}}.glb", walls(houses)), ("car/{}.glb", car_parts())):
        for name, model in models:
            file = out / path.format(name)
            file.parent.mkdir(parents=True, exist_ok=True)
            model.save(file)
            count += 1
            for (mode, *_), points in model.parts.items():
                if mode == "LINES":
                    lines += len(points) // 2
                else:
                    triangles += len(points) // 3
    for name, faces in make_3d_car.game_cars():
        file = File()
        for (role, shades, both_sides), corners in faces.items():
            points, normals, shadows = zip(*corners)
            ahead_turned = [[(x, y, -z) for x, y, z in rows] for rows in (points, normals)]
            file.add("TRIANGLES", {"POSITION": ahead_turned[0], "NORMAL": ahead_turned[1], "_SHADOW": [(shadow,) for shadow in shadows]},
                     {"name": role, "doubleSided": both_sides, **({"extras": {"shades": shades}} if shades else {})})
            triangles += len(corners) // 3
        file.save(out / f"car/{name}.glb")
        count += 1
    textures.save(out / LEVEL / "textures.png")
    print(f"{count} models with {triangles} triangles and {lines} lines in {out}")


if __name__ == "__main__":
    main()
