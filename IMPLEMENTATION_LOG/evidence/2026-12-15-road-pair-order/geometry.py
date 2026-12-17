"""Identify intersections of fixed non-deck contact volumes in the same MAP row."""
from collections import Counter, defaultdict
from itertools import combinations, product
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
MATRIX = HERE.parent / '2026-12-15-road-contact-matrix'
sys.path.insert(0, str(MATRIX))
from matrix import grid, inventory, signed_word, probe, inputs, verify
from verify_matrix import raw, require, write_csv, observe_grid


def volumes(p):
    depth = struct.unpack_from("<H", p.descriptor, 2)[0] // 2
    d = p.row*64 + p.local
    x = signed_word(p.side) - 400
    h = p.floor - signed_word(p.z)
    for left, bottom, right, top in p.boxes:
        yield ((d - 20 - depth, min(d + depth, p.row*64 + 63)),
               (x + left - 41, x + right + 41), (h - top - 46, h - bottom))


def rows(group):
    objects = defaultdict(list)
    for p in group:
        if not p.rest and p.kind != 3 and p.boxes:
            objects[p.row].append(p)
    return objects


def pairs(group):
    for objs in rows(group).values():
        for a, b in combinations(objs, 2):
            for av, bv in product(volumes(a), volumes(b)):
                bounds = tuple((max(l1, l2), min(r1, r2)) for (l1, r1), (l2, r2) in zip(av, bv))
                if all(l <= r for l, r in bounds):
                    yield a, b, bounds


def contains(p, pos):
    return any(all(lo <= v <= hi for v, (lo, hi) in zip(pos, bounds)) for bounds in volumes(p))


def survey(groups):
    for number, group in groups.items():
        combos = list(pairs(group))
        print(number, len(combos), len(set((a.key,b.key) for a,b,_ in combos)),
              Counter((a.group, b.group) for a,b,_ in combos),
              sum(a.sprite != b.sprite and min(a.sprite,b.sprite) >= 4096 for a,b,_ in combos))
    for drive in ('grids','repeat-grids','bump'):
        found = []
        for number, group in groups.items():
            folder = MATRIX / drive / (number+'-center')
            if not folder.exists():
                continue
            cars = {e['frame']: e['cars'][0] for e in grid.live.parse(raw(folder, 'BONUS.OUT'))}
            by_row = rows(group)
            for hit in observe_grid(folder, group):
                car = cars[hit['frame']]
                height = -((car['height_correction'] - car['height'] - car['height_offset']) >> 16)
                pos = (hit['distance'], hit['x'], height)
                active = [p for p in by_row[hit['object_distance']//64] if contains(p, pos)]
                require(active and any(p.key == hit['placement'] for p in active),hit)
                if len(active)>1:
                    found.append((hit['frame'],hit['placement'],pos,hit['changed_bits'],[(p.key,p.group) for p in active]))
        print(drive,len(found),Counter(tuple(p[1] for p in r[4]) for r in found))
        for v in found[:5]:print(v)


if __name__ == "__main__":
    survey(inventory(MATRIX/'grids'))
