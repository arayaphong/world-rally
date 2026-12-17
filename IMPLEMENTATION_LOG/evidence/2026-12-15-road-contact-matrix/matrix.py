"""Generate isolated, traceable contact cases from retail course records."""
from collections import Counter
import csv
from dataclasses import dataclass
import gzip
from pathlib import Path
import struct
import sys

from capture import grid, inputs, verify

HERE = Path(__file__).resolve().parent
OLD = HERE.parent / "2026-12-14-road-object-cases"
sys.path.insert(0, str(OLD))
from probe_course_contacts import course, probe, read_courses, signed_word


@dataclass(frozen=True)
class Placement:
    level: str
    row: int
    origin: str
    offset: int
    sprite: int
    side: int
    z: int
    local: int
    descriptor: bytes
    heights: tuple
    rest: tuple = ()

    @property
    def key(self):
        return f"{self.level}-{self.row:03}-{self.origin}{self.offset:05}"

    @property
    def kind(self):
        return self.descriptor[1] >> 4

    @property
    def group(self):
        return "wall" if self.sprite >= 4096 else str(self.kind)

    @property
    def floor(self):
        product = (self.heights[2] - self.heights[1]) * self.local
        if not self.rest:
            product = (product + 32768) % 65536 - 32768
        return self.heights[1] + product // 64

    @property
    def boxes(self):
        result = []
        # The retail course records for moving sprites also contain the
        # 0x8000 pair. Only select the authored geometry before that marker.
        # Pass the full unmodified descriptor to the DOS contact routine.
        end = -32768
        for box in probe.BOX.iter_unpack(self.descriptor[4:]):
            if box[:2] == (end, end) or (self.rest and box[:2] == (-1, -1)):
                break
            result.append(box)
        return result

    def fixture(self, x, height, **fields):
        slot = 4096 if self.sprite >= 4096 else 0
        car = dict(distance=64 + self.local, lateral=x, height=height << 16,
                   flags=2 if self.rest else 1 if self.kind == 8 else 0)
        car.update(fields)
        obj = slot, self.side, self.z, 64 + self.local if self.rest else self.local
        if self.rest:
            spec = dict(objects={0: probe.MOVING.pack(*obj, *self.rest)})
        else:
            spec = dict(rows={1: (obj,)})
        return probe.fixture(car=car, descriptors={slot: self.descriptor}, heights=self.heights, **spec)


def placements(number, data, track, special):
    level = "LEVEL" + number
    def heights(row):
        return tuple(track[i % len(track)][0] for i in range(row - 1, row + 4))

    for row in range(len(track)):
        group = course.WORD.unpack_from(data.rows, row * 14)[0]
        start = struct.unpack_from("<I", data.groups, group * 4)[0]
        for at, (sprite, side, z, fraction) in course.group_objects(data.objects, start):
            if sprite >= 4096:
                pos = (sprite - 4096) * 36
                desc = special[pos:pos + 36]
            else:
                desc = data.descriptor(sprite)
            if len(desc) != 36 or not 0 <= fraction < 64:
                raise ValueError((level, row, sprite, fraction))
            yield Placement(level, row, "F", at, sprite, side, z, fraction, desc, heights(row))
    for index, (sprite, side, z, distance, *rest) in enumerate(probe.MOVING.iter_unpack(data.moving)):
        if sprite == 65535:
            break
        row, fraction = divmod(distance, 64)
        yield Placement(level, row, "M", index * probe.MOVING.size, sprite, side, z, fraction,
                        data.descriptor(sprite), heights(row), tuple(rest))


def inventory(grids):
    tracks, targets, state = inputs()
    data = read_courses()
    verify.verify_binary(grids, fixed_contacts=True)
    result = {}
    for number, track in tracks.items():
        path = grids / (number + "-center")
        report = verify.read_report(path, state, track, targets[number])
        if not report["result"]["line_frame"] or report["result"]["max_distance"] < 1056:
            raise ValueError("incomplete drive " + number)
        table = gzip.decompress((path / "SPECIAL.OUT.gz").read_bytes())
        result[number] = list(placements(number, data["LEVEL" + number], track, table))
    with (OLD / "placement-coverage.csv").open() as stream:
        baseline = {(r["course"], r["descriptor_kind"]): int(r["placements"]) for r in csv.DictReader(stream)}
    counts = Counter((p.level, p.group) for group in result.values() for p in group)
    keys = {p.key for group in result.values() for p in group}
    if counts != baseline or len(counts) != 71 or len(keys) != 55269:
        raise ValueError(f"placement mismatch {counts - Counter(baseline)}")
    return result


def expected(p, hit, right=False):
    flags = 2 if p.rest else 1 if p.kind == 8 else 0
    result = dict(flags=flags, bonus=-1, event=0)
    if not hit:
        result.update(probe.NO_AUDIO)
        if p.rest:
            result.update(moving=list(p.rest[:4]))
        return result
    if p.kind in (0, 1):
        result.update(flags=(0x400000 if right else 0x200000) | (0x20000 if p.kind == 0 else 0))
    elif p.kind in (2, 9):
        result.update(flags=0x80000 if p.kind == 2 else 0x8000)
    elif p.kind == 8:
        result.update(bonus=2, bonus_timer=0, last_bonus=40, bonus_index=1)
    elif p.kind == 4:
        result.update(flags=0x40002, event=0x684ec, moving=[0, 255, 1920, 0x28000 * 70])
    elif p.kind == 5:
        result.update(flags=0x40002, event=0x684e6, moving=[1, p.descriptor[1] & 15, 0x28000, 0xffffffff])
    else:
        raise ValueError(p)
    return result


def edge_cases(p, extra):
    boxes = p.boxes
    x0 = signed_word(p.side) - 400
    h0 = p.floor - signed_word(p.z)
    if not boxes:
        yield "no_box", p.fixture(x0, h0), expected(p, False)
        return
    # Choose the outer boundary closest to the centre of the road.
    left = min(boxes, key=lambda b: b[0])
    right = max(boxes, key=lambda b: b[2])
    sides = [(-1, left, x0 + left[0] - 41), (1, right, x0 + right[2] + 41)]
    sides.sort(key=lambda item: abs(item[2]))
    for sign, box, edge in sides[:2 if extra else 1]:
        # Intersect with the 46-unit car interval before finding a sample.
        height = h0 - (box[1] + box[3] + 46) // 2
        label = "R" if sign == 1 else "L"
        for step, variant in ((-1, "inside"), (0, "edge"), (1, "outside")):
            yield label + "_" + variant, p.fixture(edge + sign * step, height), expected(p, step <= 0, sign == 1)
    if not extra:
        return
    # Test the longitudinal window once per course and sprite. A fixed
    # placement leaves the search as soon as its MAP row is behind the car.
    depth = struct.unpack_from("<H", p.descriptor, 2)[0]
    first = 64 + p.local - 20 - (depth if p.rest else depth // 2)
    last = 64 + p.local if p.rest else min(127, 64 + p.local + depth // 2)
    x = x0 + right[2] + 41
    h = h0 - (right[1] + right[3] + 46) // 2
    for side, bound, step in [("front", first, -1), ("back", last, 1)]:
        for dx, label in [(0, "edge"), (step, "outside")]:
            yield side + "_" + label, p.fixture(x, h, distance=bound + dx), expected(p, dx == 0, True)
    yield "recovering", p.fixture(x, h, previous=probe.RECOVER), expected(p, False)
    if p.kind in (0, 1):
        yield "surface_timer", p.fixture(x, h, surface_state=1), expected(p, p.sprite >= 4096, True)
        yield "stuck", p.fixture(x, h, contact_ticks=16), dict(flags=probe.RECOVER)
    if p.kind in (2, 9):
        yield "below_speed", p.fixture(x, h, speed=0x27fff), dict(flags=0)
        yield "in_air", p.fixture(x, h, flags=0x2000000), dict(flags=0x2000000)
    if p.rest:
        yield "protected", p.fixture(x, h, protected_ticks=1), dict(expected(p, True), flags=2)
    if p.kind == 8:
        yield "secondary", p.fixture(x, h, flags=2), dict(expected(p, False), flags=2)
        yield "held", p.fixture(x, h, bonus=5), dict(expected(p, False), bonus=5)
    # Use the outermost box at each vertical limit, away from other boxes.
    for sign, box in ((-1, min(boxes, key=lambda b: b[1])), (1, max(boxes, key=lambda b: b[3]))):
        x = x0 + (box[0] + box[2]) // 2
        end = box[1] if sign < 0 else box[3] + 46
        label = "Zmin" if sign < 0 else "Zmax"
        for step, variant in ((0, "edge"), (1, "outside")):
            z = end + sign * step
            hits = [b for b in boxes if b[0] - 41 <= x - x0 <= b[2] + 41 and b[1] <= z <= b[3] + 46]
            if bool(hits) != (step == 0):
                raise ValueError((p, hits))
            on_right = bool(hits) and x > x0 + (hits[0][0] + hits[0][2]) // 2
            yield label + "_" + variant, p.fixture(x, h0 - z), expected(p, bool(hits), on_right)


def bridge_cases(p, partner):
    # Preserve real order and spacing, including transitions to the following MAP row.
    before, after = sorted((p, partner), key=lambda q: (q.row, q.local))
    delta = (after.row - before.row) * 64 + after.local - before.local
    if delta != 16 or before.sprite != after.sprite:
        raise ValueError((before, after))
    rows = {}
    for obj in (before, after):
        rows.setdefault(1 + obj.row - before.row, []).append((0, obj.side, obj.z, obj.local))
    h = (before.floor - signed_word(before.z)) << 16
    slope = (((after.floor - signed_word(after.z)) << 16) - h) // delta
    edge = signed_word(after.side) - 400 + after.boxes[0][2] + 41
    # Use a different sample along the span for the final placement.
    step = 8 if p == before else 12
    for dx, label in [(-1, "inside"), (0, "edge"), (1, "outside")]:
        blob = probe.fixture(car={"distance": 64 + before.local + step, "lateral": edge + dx},
                             rows=rows, heights=before.heights, descriptors={0: after.descriptor})
        yield "deck_" + label, blob, dict(object_height=h + slope * step if dx <= 0 else probe.EMPTY_HEIGHT,
                                            object_slope=slope if dx <= 0 else 0)


def cases(group):
    decks = {(p.sprite, p.row * 64 + p.local): p for p in group if p.kind == 3}
    seen = set()
    for p in group:
        if p.kind == 3:
            d = p.row * 64 + p.local
            partner = decks.get((p.sprite, d + 16)) or decks[p.sprite, d - 16]
            variants = bridge_cases(p, partner)
        else:
            variants = edge_cases(p, p.sprite not in seen)
        seen.add(p.sprite)
        for label, blob, expect in variants:
            yield p, label, blob, expect
