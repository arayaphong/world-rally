#!/usr/bin/env python3
"""Make the car of the solid style, and a page that shows it beside the pictures of the DOS game.

    python3 -B scripts/make_3d_car.py build/native-game build/car-preview

It makes the car three times: in full as it was designed, and with fewer triangles for near and for far cars in the game.
OUTPUT_DIR/index.html then has everything in it. It shows pictures of the game, so it does not belong in Git.
make_3d_models.py puts the two light cars into the files of the game, and wireframe has a simpler one there.

Everything is a real shape without a picture on it. Lengths are pixels of the pictures, to the right, up and ahead of
the middle of the rear axle, as in car_parts of make_3d_models.py. Each point has a material and a normal, and the game
and the page turn the light on it into one of the shades that the pictures have for that material.
"""
import base64
import io
import json
import math
from pathlib import Path
import struct
import sys

from PIL import Image

MATERIALS = PAINT, STEEL, RED, YELLOW, RUBBER, BLACK, SKIN, HELMET, SHIRT, CHROME, INSIDE, LAMP, VISOR = range(13)
# The shades that the pictures have for each material, from dark to light. The paint, the helmet and the shirt have
# those of any color, as shades_of in detailed_car.cpp and "shades" in car_preview.html make them.
SHADES = {
    STEEL: ((23, 0, 0), (35, 35, 35), (52, 52, 52), (71, 71, 71), (107, 103, 103), (143, 139, 139), (179, 171, 171), (219, 207, 207), (255, 243, 243)),
    RED: ((87, 23, 0), (135, 39, 0), (195, 51, 0), (225, 57, 0), (255, 63, 0), (255, 63, 0), (255, 111, 63), (255, 159, 127), (255, 207, 191)),
    YELLOW: ((87, 35, 0), (127, 63, 7), (171, 99, 15), (191, 120, 23), (211, 143, 31), (255, 191, 51), (255, 211, 115), (255, 231, 179), (255, 243, 243)),
    RUBBER: ((14, 0, 0), (23, 0, 0), (35, 35, 35), (35, 35, 35), (71, 71, 71), (82, 79, 79), (107, 103, 103), (179, 171, 171), (255, 243, 243)),
    BLACK: ((10, 0, 0), (16, 0, 0), (23, 0, 0), (23, 0, 0), (28, 14, 14), (35, 35, 35), (35, 35, 35), (71, 71, 71), (71, 71, 71)),
    SKIN: ((87, 35, 0), (119, 43, 11), (151, 75, 27), (187, 107, 55), (223, 171, 115), (235, 185, 130), (255, 207, 170), (255, 227, 203), (255, 243, 243)),
    CHROME: ((23, 0, 0), (35, 35, 35), (107, 103, 103), (143, 139, 139), (179, 171, 171), (219, 207, 207), (255, 243, 243), (255, 243, 243), (255, 243, 243)),
    INSIDE: ((23, 0, 0), (60, 14, 0), (87, 23, 0), (110, 30, 0), (135, 39, 0), (135, 39, 0), (165, 45, 0), (195, 51, 0), (195, 51, 0)),
    LAMP: ((87, 10, 0), (110, 14, 4), (135, 18, 8), (160, 22, 12), (185, 28, 18), (205, 36, 24), (222, 48, 34), (236, 66, 48), (245, 86, 64)),  # shines by itself, the most in its middle
    VISOR: ((10, 5, 10), (16, 10, 18), (23, 18, 30), (35, 35, 55), (45, 55, 85), (60, 80, 120), (95, 125, 170), (150, 180, 215), (225, 238, 250)),  # dark glass that shows the sky in its upper part
}
TINTED = {PAINT: "car", HELMET: "helmet", SHIRT: "shirt"}
TURN = 2 * math.pi
FULL, NEAR, FAR = range(3)  # the car as designed, and lighter ones for near and far cars in the game
level = FULL  # which of them the shapes below make


def by(full, near, far):
    return (full, near, far)[level]



def power(value, exponent):
    return math.copysign(abs(value) ** exponent, value)


def mix(a, b, part):
    return a + (b - a) * part


def along(table, at):
    """Smoothly through (place, values...)."""
    if at <= table[0][0]:
        return table[0][1:]
    for a, b in zip(table, table[1:]):
        if at <= b[0]:
            part = (at - a[0]) / (b[0] - a[0])
            return tuple(mix(p, q, part * part * (3 - 2 * part)) for p, q in zip(a[1:], b[1:]))
    return table[-1][1:]


class Mesh:
    def __init__(self):
        self.triangles = []  # of a material, whether its edges are sharp, and three points

    def add(self, material, *points, sharp=False):
        for i in range(1, len(points) - 1):
            self.triangles.append((material, sharp, (points[0], points[i], points[i + 1])))

    def grid(self, material, rows, *, around=False, away_from=None, inwards=False):
        """A skin through rows of points. It faces away from a point, or from the middle of each two rows."""
        new, sides = [], 0
        for a, b in zip(rows, rows[1:]):
            middle = away_from or [sum(p[k] for p in a + b) / len(a + b) for k in range(3)]
            for i in range(len(a) - (not around)):
                j = (i + 1) % len(a)
                p, q, o, s = a[i], a[j], b[j], b[i]
                u, v = [y - x for x, y in zip(p, o)], [y - x for x, y in zip(q, s)]  # both diagonals
                normal = u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]
                sides += sum(n * (x - m) for n, x, m in zip(normal, p, middle))
                new.append((p, q, o, s))
        for corners in new:
            self.add(material, *(corners if (sides > 0) != inwards else corners[::-1]))

    def points(self):
        """Position, normal and material of each corner, with one normal where faces meet at less than 50 degrees."""
        faces, meeting = [], {}
        for material, sharp, corners in self.triangles:
            a, b, c = corners
            u, v = [q - p for p, q in zip(a, b)], [q - p for p, q in zip(a, c)]
            normal = u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]
            size = math.hypot(*normal)
            if size < 1e-6:
                continue
            face = material, sharp, corners, normal, tuple(n / size for n in normal)
            faces.append(face)
            for corner in corners:
                meeting.setdefault((material, *(round(p, 2) for p in corner)), []).append(face)
        for material, sharp, corners, normal, unit in faces:
            for corner in corners:
                near = [f[3] for f in meeting[(material, *(round(p, 2) for p in corner))]
                        if not sharp and abs(sum(p * q for p, q in zip(f[4], unit))) > .64]
                total = [0, 0, 0]
                for other in near or [normal]:
                    side = 1 if sum(p * q for p, q in zip(other, unit)) > 0 else -1
                    total = [t + side * o for t, o in zip(total, other)]
                size = math.hypot(*total) or 1
                yield corner, [t / size for t in total], material, sharp


# ---- shapes

def box(mesh, material, x0, x1, y0, y1, z0, z1, unseen=()):
    """The lighter cars leave out the sides that nobody sees."""
    unseen = unseen if level else ()
    near, far = ([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)] for z in (z0, z1))
    if "back" not in unseen:
        mesh.add(material, *near, sharp=True)
    if "front" not in unseen:
        mesh.add(material, *far, sharp=True)
    for i, side in enumerate(("bottom", "right", "top", "left")):
        j = (i + 1) % 4
        if side not in unseen:
            mesh.add(material, near[i], near[j], far[j], far[i], sharp=True)


def tube(mesh, material, *points, radius=1.5, sides=6, closed=False):
    """Through all points, with the same ring turned at each of them."""
    sides = by(sides, max(3, round(sides * .65)), 3)
    rows, up = [], None
    count = len(points)
    for i, p in enumerate(points):
        a, b = (points[i - 1], points[(i + 1) % count]) if closed else (points[max(0, i - 1)], points[min(count - 1, i + 1)])
        way = [q - o for o, q in zip(a, b)]
        size = math.hypot(*way)
        way = [w / size for w in way]
        up = up or ([0, 1, 0] if abs(way[1]) < .8 else [0, 0, 1])
        inside = sum(u * w for u, w in zip(up, way))
        up = [u - inside * w for u, w in zip(up, way)]
        size = math.hypot(*up)
        up = [u / size for u in up]
        side = [way[1] * up[2] - way[2] * up[1], way[2] * up[0] - way[0] * up[2], way[0] * up[1] - way[1] * up[0]]
        rows.append([tuple(p[k] + radius * (up[k] * math.cos(TURN * n / sides) + side[k] * math.sin(TURN * n / sides)) for k in range(3))
                     for n in range(sides)])
    mesh.grid(material, rows + rows[:1] if closed else rows, around=True)
    if not closed:
        for end in (rows[0], rows[-1]):
            mesh.add(material, *end, sharp=True)


def egg(mesh, material, middle, half, *, power_of=2.0, sides=12, rows=6, bottom=-1.0, top=1.0):
    """An ellipsoid, or with a higher power a box with round edges, between two of its heights."""
    sides, rows = by(sides, max(8, 4 * round(sides * .15)), 8 if sides > 12 else 4), by(rows, math.ceil(rows * .6), 3 if rows > 5 else 2)
    e = 2 / power_of
    lines = []
    for r in range(rows + 1):
        up = mix(math.asin(bottom), math.asin(top), r / rows)
        lines.append([(middle[0] + half[0] * power(math.cos(up), e) * power(math.cos(TURN * i / sides), e),
                       middle[1] + half[1] * power(math.sin(up), e),
                       middle[2] + half[2] * power(math.cos(up), e) * power(math.sin(TURN * i / sides), e)) for i in range(sides)])
    mesh.grid(material, lines, around=True)


def disc(mesh, material, x, y, z, radius, sides=10):
    mesh.add(material, *((x + radius * math.cos(TURN * i / sides), y + radius * math.sin(TURN * i / sides), z) for i in range(sides)), sharp=True)


def pipe(mesh, x, y, z0, z1, radius, hole, sides=10):
    """Of steel, open to the back."""
    sides = by(sides, 7, 4)
    rings = [[(x + r * math.cos(TURN * i / sides), y + r * math.sin(TURN * i / sides), z) for i in range(sides)]
             for r, z in by(((radius, z1), (radius, z0 + .6), (radius - .5, z0), (hole, z0), (hole, z0 + 2)), ((radius, z1), (radius, z0), (hole, z0)), ((radius, z1), (radius, z0)))]
    mesh.grid(STEEL, rings, around=True)
    disc(mesh, BLACK, x, y, z0 + by(.4, .1, -.1), hole, sides)


# ---- the parts of the car

HULL = (  # ahead, half width, low, high
    (-15, 31, -19, 6), (8, 32, -19, 9), (40, 31, -19, 10), (72, 29, -18, 10), (92, 25, -17, 8), (112, 19, -16, 4), (128, 11, -14, -3), (134, 3, -11, -8))
HULL_POWER = 3.6
LAMPS = 17.2, 27.6, 2.2, 5.2  # the tail lights, from the middle and up
ENGINE_UP = 4  # it stands out of the body by this much more than in the pictures
# This is also in detailed_car.cpp.
TURBO = 9, -1.6 + ENGINE_UP, -29.6, 4.6  # aside, up and the mouth of the two turbos, and the radius of their fans
COCKPIT = 15, 73, 18.5  # from, to and half width of its square opening


def rear_end(x, y):
    """How far ahead the back of the car is there: a round belly over a panel that goes in."""
    _, half, low, high = HULL[0]
    middle = (low + high) / 2, (high - low) / 2
    out = min(1, (abs(x / half) ** HULL_POWER + abs((y - middle[0]) / middle[1]) ** HULL_POWER) ** (1 / HULL_POWER))
    belly = 4.5 * math.exp(-((y + 2.5) / 4.6) ** 2)
    under = 3.5 * min(1, max(0, (-8 - y) / 4))
    return HULL[0][0] - (5 + belly - under) * (1 - out ** 6)


def back_patch(mesh, material, x0, x1, y0, y1, before):
    columns, rows = by((8, 4), (4, 2), (1, 1))
    mesh.grid(material, [[(x, y, rear_end(x, y) - before) for x in (mix(x0, x1, i / columns) for i in range(columns + 1))] for y in (mix(y0, y1, i / rows) for i in range(rows + 1))], away_from=(x0, y0, 0))


def hull(mesh):
    e = 2 / HULL_POWER
    near, far, wide = COCKPIT
    rows, decks = [], []  # around the sides and the bottom, and across the top
    around, across = by(30, 16, 8), by(8, 4, 2)
    for z in by((-15, -8, 0, 8, near, 25, 35, 45, 55, 64, far, 82, 92, 102, 112, 120, 128, 132, 134),
                (-15, 0, near, 35, 55, far, 92, 104, 116, 128, 134), (-15, near, far, 100, 122, 134)):
        half, low, high = along(HULL, z)
        middle, up = (low + high) / 2, (high - low) / 2

        def at(turn):
            return half * power(math.cos(turn), e), middle + up * power(math.sin(turn), e), z

        first = math.acos((min(wide, .62 * half) / half) ** (1 / e))
        rows.append([at(first - i / around * (math.pi + 2 * first)) for i in range(around + 1)])
        decks.append([at(first + i / across * (math.pi - 2 * first)) for i in range(across + 1)])
    mesh.grid(PAINT, rows, away_from=(0, -5, 50))
    first, last = (next(i for i, row in enumerate(rows) if row[0][2] == z) for z in (near, far))
    for part in (decks[:first + 1], decks[last:]):
        mesh.grid(PAINT, part, away_from=(0, -5, 50))
    mesh.add(PAINT, *rows[-1])
    # The cockpit is a box with a rim.
    sides = [[row[end] for row in rows[first:last + 1]] for end in (0, -1)]
    for edge in (*sides, decks[first], decks[last]):
        mesh.grid(INSIDE, [edge, [(x, -8, z) for x, _, z in edge]], away_from=(0, 0, (near + far) / 2), inwards=True)
    mesh.add(INSIDE, *((x, -8, z) for x, z in ((-wide, near), (wide, near), (wide, far), (-wide, far))), sharp=True)
    rim = []  # around it, along the body, with the corners cut
    for edge in (sides[0], decks[last], sides[1][::-1], decks[first][::-1]):
        for end, beside in ((0, 1), (-1, -2)):
            size = math.dist(edge[end], edge[beside])
            cut = [mix(p, q, 1.2 / size) for p, q in zip(edge[end], edge[beside])]
            rim += [cut, *edge[1:-1]] if end == 0 else [cut]
    if level != FAR:
        tube(mesh, PAINT, *rim, radius=1.2, sides=8, closed=True)
    # The back, from its edge to its middle.
    _, half, low, high = HULL[0]
    mesh.grid(PAINT, [[(x, y, rear_end(x, y)) for x, y in ((p[0] * part, (low + high) / 2 + (p[1] - (low + high) / 2) * part) for p in rows[0] + decks[0][::-1][1:])]
                      for part in by((1, .97, .92, .85, .76, .66, .55, .44, .33, .22, .11, 0), (1, .95, .86, .72, .55, .36, 0), (1, .88, .55, 0))], away_from=(0, -6, 20))


def engine(car):
    mesh, up = Mesh(), ENGINE_UP
    box(mesh, by(BLACK, BLACK, STEEL), -12, 12, -5 - up, 6.5, -21, 4, unseen=("bottom", "front"))
    for i in range(by(6, 6, 0)):  # the fins
        y = -1.2 + i * 1.5
        wide = 11 + 2.5 * math.sin(math.pi * (i + 1) / 7)
        for side in (-1, 1):
            x0, x1 = sorted((side * 2.6, side * wide))
            box(mesh, STEEL, x0, x1, y, y + .8, -22.6, -4, unseen=("front", "bottom", "left" if side > 0 else "right"))
    egg(mesh, CHROME, (0, 8.2, -8), (12, 1.1, 12), power_of=6, sides=by(16, 20, 12), rows=4, bottom=by(-1, -.4, -.4))
    for i in range(by(7, 7, 0)):
        box(mesh, BLACK, -10.6 + i * 3.1, -8.8 + i * 3.1, 7.6, 8.9, -20.6, -19, unseen=("front", "bottom"))
    box(mesh, STEEL, -1.9, 1.9, -5, 7.2, -24.5, -20, unseen=("front", "bottom"))
    box(mesh, BLACK, -1.1, 1.1, -4, 5.6, -25, -24, unseen=("front", *by((), (), ("top", "bottom", "left", "right"))))
    car.triangles += [(material, sharp, tuple((x, y + up, z) for x, y, z in points)) for material, sharp, points in mesh.triangles]
    # The housings of the turbos: a round lip, and dark behind the fan.
    aside, height, mouth, radius = TURBO
    sides = by(20, 12, 7)
    for x in (-aside, aside):
        rings = [[(x + r * math.cos(TURN * i / sides), height + r * math.sin(TURN * i / sides), mouth + z) for i in range(sides)]
                 for r, z in by(((radius + .5, 15), (radius + .5, 2.2), (radius + 1.1, 1.2), (radius + 1, .3), (radius + .5, 0), (radius + .1, .5), (radius + .1, 4)),
                                ((radius + .5, 15), (radius + .5, 2.2), (radius + 1.1, .8), (radius + .4, 0), (radius + .1, 4)), ((radius + .8, 15), (radius + .8, 0), (radius - .3, 0)))]
        car.grid(STEEL, rings, around=True)
        disc(car, BLACK, x, height, mouth + by(3.6, 3.6, .2), radius + .2, sides)
    # The body rises to a hump below it and has a light rim beside it.
    egg(car, PAINT, (0, -6.5, -17.5), (9.5, 8, 8), power_of=5, sides=18, rows=8)
    edge = [(-15, 6.6), (-15.6, 2), (-15, -3), (-12.5, -7), (-8, -8.6)]
    for side in (-1, 1):
        tube(car, PAINT, *((side * x, y, rear_end(x, y) - .4) for x, y in edge), radius=1.3, sides=8)


def cage(mesh):
    for side in (-1, 1):
        def at(x, y, z):
            return side * x, y, z
        bends = at(21, 6.5, 5), at(19.5, 16, 14), at(17, 27, 26), at(16, 28.5, 30), at(16, 29.5, 55), at(17.5, 26, 60), at(23, 9, 77)
        tube(mesh, RED, *by(bends, bends, (bends[0], bends[3], bends[4], bends[6])))
        # The spring of the wheel, with its yellow head on top, which an arm holds to the body.
        egg(mesh, YELLOW, at(32.6, 7.6, -9), (3.2, 2.3, 3.2), sides=12, rows=6)
        tube(mesh, STEEL, at(27, 2, -9), at(32.6, 7, -9), radius=1.1)
        if level == FAR:
            tube(mesh, RED, at(32.6, 6.5, -9), at(32.6, -3.5, -9), radius=2.8)
            tube(mesh, STEEL, at(16, -8, 105), at(37, -8, 105), radius=2.4)
            continue
        turns, corners = 5, by(7, 5, 0)
        tube(mesh, RED, *(at(32.6 + 2.3 * math.cos(TURN * i / corners), 6.5 - 10 * i / (corners * turns), -9 + 2.3 * math.sin(TURN * i / corners)) for i in range(corners * turns + 1)),
             radius=.75, sides=4)
        tube(mesh, CHROME, at(32.6, 6, -9), at(32.6, -5, -9), radius=1, sides=6)
        tube(mesh, STEEL, at(32.6, -3.5, -9), at(32.6, -13, -9), radius=2.6, sides=8)
        tube(mesh, STEEL, at(28, -8, 0), at(37, -8, 0), radius=3, sides=8)
        tube(mesh, STEEL, at(16, -8, 105), at(37, -8, 105), radius=2.4, sides=6)
        tube(mesh, STEEL, at(20, -2, 98), at(36, -6, 104), radius=1.2, sides=5)
    tube(mesh, RED, (-17, 27.6, 27.5), (17, 27.6, 27.5), radius=1.6)
    tube(mesh, RED, (-16.6, 28.6, 57), (16.6, 28.6, 57), radius=1.4)
    # The roof is black.
    mesh.grid(BLACK, [[(x, 29.6 + 1.2 * math.cos(x / 16 * 1.5), z) for x in by((-15.5, -8, 0, 8, 15.5), (-15.5, 0, 15.5), (-15.5, 15.5))] for z in (30, 55)], away_from=(0, 0, 44))
    mesh.grid(BLACK, [[(x, 28.2, z) for x in (-15.5, 15.5)] for z in (30, 55)], away_from=(0, 40, 44))
    for x in (-9, 9):
        egg(mesh, CHROME, (x, 31.6, 56), (4.8, 4.2, 3.4), sides=12, rows=6)
        if level == FULL:  # hidden by the lamp
            tube(mesh, STEEL, (x, 28, 56), (x, 31, 56), radius=1.2)


def helmet(mesh, middle, half):
    egg(mesh, HELMET, middle, half, power_of=2.2, sides=20, rows=10, bottom=-.82)

    def at(aside, up, out):  # both in turns, from straight ahead and from level
        flat = math.cos(TURN * up)
        return tuple(m + h * out * way for m, h, way in zip(middle, half, (flat * math.sin(TURN * aside), math.sin(TURN * up), flat * math.cos(TURN * aside))))

    parts = by(12, 6, 4)
    # The visor in its dark frame, a stripe over the top to the back, and the edge at the neck.
    for material, aside, low, high, out in ((BLACK, .235, -.035, .085, 1.1), (VISOR, .215, -.02, .07, 1.12)):
        mesh.grid(material, [[at(mix(-aside, aside, i / parts), up, out + by(0, 0, .06)) for i in range(parts + 1)] for up in by((low, mix(low, high, .5), high), (low, high), (low, high))], away_from=middle)
    mesh.grid(RED, [[(x, *at(0, mix(.1, .56, i / parts), by(1.06, 1.08, 1.14))[1:]) for x in (-1.5, 1.5)] for i in range(parts + 1)], away_from=middle)
    if level != FULL:
        return
    neck = [(middle[0] + half[0] * .6 * math.cos(TURN * i / 16), middle[1] - half[1] * .84, middle[2] + half[2] * .6 * math.sin(TURN * i / 16)) for i in range(16)]
    tube(mesh, BLACK, *neck, radius=1, sides=6, closed=True)


def driver(mesh):
    egg(mesh, SHIRT, (0, 3.5, 32), (12.5, 8.5, 6), power_of=2.6, sides=14, rows=6, bottom=-.5)
    for side in by((-1, 1), (-1, 1), ()):
        tube(mesh, SHIRT, (side * 10.5, 7, 33), (side * 12.5, 4, 40), radius=2.6, sides=7)
        tube(mesh, SKIN, (side * 12.5, 4, 40), (side * 7, 6, 53), radius=1.8, sides=6)
    tube(mesh, SKIN, (0, 9, 32), (0, 13, 32.5), radius=3, sides=8)
    helmet(mesh, (0, 16.4, 32.5), (7.4, 7.8, 8.2))
    egg(mesh, YELLOW, (0, 10.6, 13.5), (14.5, 2.1, 3), power_of=3.2, sides=14, rows=5)
    if level == FAR:
        return
    wheel_corners = by(14, 10, 0)
    ring = [(8 * math.cos(TURN * i / wheel_corners), 8 + 6.5 * math.sin(TURN * i / wheel_corners), 54 + 3 * math.sin(TURN * i / wheel_corners)) for i in range(wheel_corners)]
    tube(mesh, BLACK, *ring, radius=.9, sides=5, closed=True)
    egg(mesh, INSIDE, (0, 2, 21), (13, 9, 3), power_of=4, sides=14, rows=5)


def body():
    mesh = Mesh()
    hull(mesh)
    for side in (-1, 1):
        egg(mesh, PAINT, (side * 32, -5.5, 53), (17, 11.5, 33), power_of=2.9, sides=20, rows=9)
        box(mesh, BLACK, *sorted((side * 30, side * 34.5)), -18, 1, -10, 14, unseen=("front",))  # dark between the wheel and the body
        x0, x1 = side * LAMPS[0], side * LAMPS[1]
        back_patch(mesh, LAMP, x0, x1, *LAMPS[2:], 1)  # a tail light with a lip over it
        parts = by(4, 2, 1)
        tube(mesh, PAINT, *((x, 5.5, rear_end(x, 5.2) - .8) for x in (mix(side * 16.4, side * 28.4, i / parts) for i in range(parts + 1))), radius=.9, sides=5)
        for x in (14.5, 20.5):
            pipe(mesh, side * x, -15, -24, -10, 3, 2)
        box(mesh, STEEL, *sorted((side * 16, side * 19)), -14, -12.4, -23, -12, unseen=("front", "left", "right", "bottom"))
    egg(mesh, PAINT, (0, 1.5, 109), (32, 5.6, 13), power_of=3.4, sides=22, rows=7)
    tube(mesh, RED, (-31, -17.5, -13), (-28, -18.6, -17), (28, -18.6, -17), (31, -17.5, -13), radius=1.2, sides=5)
    tube(mesh, CHROME, (-34, -19, -8), (-32, -19.6, -17), (-27, -19.8, -20), (27, -19.8, -20), (32, -19.6, -17), (34, -19, -8), radius=1.2)
    box(mesh, BLACK, -29, 29, -20, -18, -14, 88, unseen=by((), (), ("top",)))
    engine(mesh)
    cage(mesh)
    driver(mesh)
    return mesh


def fan(radius, blades):
    """Of a turbo, around its own middle: bent blades on a hub with a nut, open to the back."""
    mesh = Mesh()

    def at(r, part, z):
        return r * math.cos(TURN * part), r * math.sin(TURN * part), z

    for i in range(blades):
        # From the hub to the tip. The edge at the mouth is ahead of the one behind it, and the tip is ahead of the hub.
        steps, depths = by((((0, 1), (.35, 1.4), (.7, 1.6), (1, 1.7)), ((0, 0), (.5, .034), (1, .072))),
                           (((0, 1), (.5, 1.5), (1, 1.7)), ((0, 0), (1, .072))), (((0, -.3), (1, -.3)), ((0, 0), (0, .09))))
        rows = [[at(mix(1.2, radius, s), i / blades + .05 * s * s + turn, mix(front, 3, d)) for d, turn in depths] for s, front in steps]
        for a, b in zip(rows, rows[1:]):
            for n in range(len(a) - 1):
                mesh.add(STEEL, a[n], a[n + 1], b[n + 1], b[n], sharp=True)
    if level == FAR:
        return mesh
    sides = by(12, 6, 0)
    mesh.grid(STEEL, [[at(r, n / sides, z) for n in range(sides)] for r, z in by(((1.9, 3.4), (1.6, 1.4), (1.2, .4), (.9, .2)), ((1.9, 3.4), (1.2, .4)), ())], around=True)
    mesh.grid(YELLOW, [[at(r, n / 6, z) for n in range(6)] for r, z in by(((.9, .4), (.9, -.5), (.01, -.6)), ((1.2, .4), (.01, -.6)), ())], around=True)
    return mesh


def wheel(half, radius, lugs):
    """Around its own middle, with a tread like an arrow."""
    mesh = Mesh()
    sides = lugs
    core = radius - 1.6

    def at(x, r, part):
        return x, -r * math.cos(TURN * part), r * math.sin(TURN * part)

    profile = [(-half, core - 5), (-half, core - 2.5), (-half + 2.2, core), (half - 2.2, core), (half, core - 2.5), (half, core - 5)]
    mesh.grid(BLACK, [[at(x, r, i / sides) for i in range(sides)] for x, r in profile], around=True, away_from=(0, 0, 0))
    reach, wide = 1.05 / lugs, .56 / lugs  # how far the middle of a bar is ahead of its ends, and how wide it is
    for i in range(lugs):
        for side in (-1, 1):
            ends = [[at(x, r, (i + turn) / lugs + ahead) for r, turn in ((low, 0), (high, 0), (high, wide * lugs), (low, wide * lugs))]
                    for x, low, high, ahead in ((0, core - .3, radius, reach), (side * (half - 2.4), core - .3, radius, 0),
                                                (side * half, core - 3.4, radius - 2.6, -.1 / lugs))]
            for a, b in zip(ends, ends[1:]):
                for n in range(3):
                    mesh.add(RUBBER, a[n], a[n + 1], b[n + 1], b[n], sharp=True)
    # The rim of steel on both sides, with a hub.
    for side in (-1, 1):
        rings = ((half - .2, core - 4.4), (half + .5, core - 5.2), (half - .2, core - 6), (half - 4, core - 7), (half - 4, 3), (half - .8, 2.4), (half - .8, .01))
        mesh.grid(CHROME, [[at(side * x, r, n / 16) for n in range(16)] for x, r in rings], around=True, away_from=(0, 0, 0))
        for n in range(5):
            turn = n / 5
            mesh.add(BLACK, *(at(side * (half - 3.8), r, turn + a) for r, a in ((core - 7.4, -.05), (core - 7.4, .05), (3.6, .05), (3.6, -.05))), sharp=True)
    return mesh


def light_wheel(half, radius, lugs, out):
    """The same wheel with fewer corners, whose rim is only on its outer side: out is -1 for the left and 1 for the right."""
    mesh = Mesh()
    core = radius - by(0, 1.6, .5)

    def at(x, r, part):
        return x, -r * math.cos(TURN * part), r * math.sin(TURN * part)

    def skin(material, sides, profile):
        mesh.grid(material, [[at(x, r, i / sides) for i in range(sides)] for x, r in profile], around=True, away_from=(0, 0, 0))

    if level == FAR:
        # The bars are only flat stripes of light and dark there.
        skin(BLACK, lugs, ((-half, core - 5), (-half + 1, core), (half - 1, core), (half, core - 5)))
        for i in range(lugs):
            for side in (-1, 1):  # from its middle, over a corner of the wheel, so that no end stands out
                mesh.add(RUBBER, *(at(x, radius - .2, (i + a) / lugs) for x, a in ((0, .5), (side * (half - 1), 0), (side * (half - 1), .5), (0, 1))), sharp=True)
        skin(CHROME, 7, ((out * (half + .3), core - 4.6), (out * (half - 3), 3), (out * (half - 3), .01)))
        return mesh
    skin(BLACK, lugs, ((-half, core - 5), (-half + 1, core), (half - 1, core), (half, core - 5)))
    reach, wide = 1.05 / lugs, .56 / lugs
    for i in range(lugs):
        for side in (-1, 1):
            inner, outer = ([at(x, r, (i + turn) / lugs + ahead) for r, turn in ((core - .3, 0), (radius, 0), (radius, .56), (core - .3, .56))]
                            for x, ahead in ((0, reach), (side * (half - 2.4), 0)))
            for n in range(3):
                mesh.add(RUBBER, inner[n], inner[n + 1], outer[n + 1], outer[n], sharp=True)
            mesh.add(RUBBER, outer[1], outer[2], *(at(side * half, radius - 2.6, (i + turn) / lugs - .1 / lugs) for turn in (.56, 0)), sharp=True)
    skin(CHROME, 12, [(out * x, r) for x, r in ((half - .2, core - 4.4), (half + .5, core - 5.2), (half - 4, core - 7), (half - 4, 3), (half - .8, 2.4), (half - .8, .01))])
    for n in range(5):
        mesh.add(BLACK, *(at(out * (half - 3.8), r, n / 5 + a) for r, a in ((core - 7.4, -.05), (core - 7.4, .05), (3.6, .05), (3.6, -.05))), sharp=True)
    mesh.add(BLACK, *(at(-out * (half - .3), core - 4.8, n / 8) for n in range(8)), sharp=True)
    return mesh


def car(which):
    """The parts of the car: its body, the wheels on the left and on the right, and the fan of a turbo."""
    global level
    level = which
    wheels = [light_wheel(13, 15, by(0, 14, 9), side) for side in (-1, 1)] if level else [wheel(13, 15, 16)] * 2
    return {"body": body(), "left": wheels[0], "right": wheels[1], "fan": fan(TURBO[3], by(9, 9, 5))}


# ---- the page

def shadow(point, material):
    """How much darker it is there, in 255ths of all shades: low on the body, and at the edges of the lamps."""
    if material == PAINT:
        return round(255 * .2 * min(1, max(0, (-6 - point[1]) / 7)))
    if material == LAMP:
        x0, x1, y0, y1 = LAMPS
        aside, up = abs(2 * abs(point[0]) - x0 - x1) / (x1 - x0), abs(2 * point[1] - y0 - y1) / (y1 - y0)
        return round(255 * .5 * min(1, max(aside ** 3, up ** 2)))
    return 0


def packed(points):
    """Positions in twentieths, normals in 127ths, the material, whether it is flat and its shadow, 12 bytes each."""
    data = b"".join(struct.pack("<3h3bBBB", *(round(p * 20) for p in point), *(round(n * 127) for n in normal), material, sharp, shadow(point, material)) for point, normal, material, sharp in points)
    return base64.b64encode(data).decode()


def game_cars():
    """The two light cars for make_3d_models.py: the name of each part, and its triangles by material and whether they show both sides."""
    for name, which in (("near", NEAR), ("far", FAR)):
        for part, mesh in car(which).items():
            faces = {}
            for point, normal, material, sharp in mesh.points():
                faces.setdefault((TINTED.get(material, "lamp" if material == LAMP else "shaded"), SHADES.get(material), sharp), []).append(
                    (point, normal, shadow(point, material) / 255))
            yield f"{name}-{part}", faces


# The middle of a car in its picture and the seat of the driver from there, as in sprite_renderer.cpp.
ANCHORS = ((3, 2, -5, 0), (6, 1, -5, 0), (7, 0, -4, 1), (5, 0, -3, 1), (0, 0, 0, 1), (-4, 0, 2, 1), (-7, 0, 3, 1), (-5, 1, 5, 0), (-3, 2, 4, 0),
           (3, 2, -3, -2), (6, 1, -6, 0), (7, 0, -6, 0), (5, 0, -3, 0), (0, 0, 0, 0), (-4, 0, 3, 0), (-7, 0, 5, 0), (-5, 1, 5, 0), (-3, 2, 2, -2),
           (4, 2, -2, -2), (7, 1, -6, 0), (6, 0, -6, 0), (5, 0, -4, 0), (0, 0, 0, 0), (-4, 0, 3, 0), (-6, 0, 6, 0), (-6, 1, 5, 0), (-4, 2, 2, -2))
CELL = 160, 100


def sprites(game):
    """All 27 poses with each driver, nine in a row, as the DOS game puts them together."""
    folder = game / "assets/DATA"

    def picture(path):
        image = Image.open(path)
        shown = image.convert("RGBA")
        shown.putalpha(Image.frombytes("L", image.size, bytes(255 if pixel else 0 for pixel in image.tobytes())))
        return shown

    sheet = Image.new("RGBA", (9 * CELL[0], 3 * CELL[1] * 4))
    for hero in range(4):
        for pose, (x, y, seat_x, seat_y) in enumerate(ANCHORS):
            left, top = pose % 9 * CELL[0], (hero * 3 + pose // 9) * CELL[1]
            for image, right, down in ((picture(folder / f"CARS/engine0/{pose:02}.png"), x, y), (picture(folder / f"HERO{hero}/{pose:02}.png"), x + seat_x, y + seat_y - 24)):
                sheet.alpha_composite(image, (left + CELL[0] // 2 + right - image.width // 2, top + 60 + down - image.height // 2))
    file = io.BytesIO()
    sheet.quantize(255).save(file, "PNG", optimize=True)
    return base64.b64encode(file.getvalue()).decode()


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    game, out = map(Path, sys.argv[1:])
    out.mkdir(parents=True, exist_ok=True)
    cars = [car(which) for which in (FULL, NEAR, FAR)]
    counts = [sum(len(mesh.triangles) * (1 if name == "body" else 2) for name, mesh in parts.items()) for parts in cars]
    data = {"cars": [{name: packed(mesh.points()) for name, mesh in parts.items()} for parts in cars], "turbo": TURBO[:3], "triangles": counts,
            "shades": [SHADES.get(material) for material in MATERIALS]}
    page = (Path(__file__).parent / "car_preview.html").read_text()
    page = page.replace("/*DATA*/", json.dumps(data, separators=(",", ":"))).replace("SPRITES", "data:image/png;base64," + sprites(game))
    (out / "index.html").write_text(page)
    print("\n".join(f"{name}: {count} triangles, {parts}" for name, count, parts in zip(
        ("full", "near", "far"), counts, [{name: len(mesh.triangles) for name, mesh in parts.items()} for parts in cars])))
    print(f"{len(page) // 1024} KB in {out / 'index.html'}")


if __name__ == "__main__":
    main()
