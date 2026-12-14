#!/usr/bin/env python3
"""Pass objects created by the original power-up routine to the contact probe."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools/decomp/tools"))
import check_road_object_contact_dosbox as contact
import check_road_moving_dosbox as movement
import check_road_powerup_dosbox as power
from probe_course_contacts import read_courses, signed_word


SPAWNERS = (
    (0, "selector_0_builds_projectile_behind_car", 0, 3),
    (1, "selector_1_launches_without_target", 4, 4),
    (3, "selector_3_places_stationary_object", 9, 5),
)


def run_probe(module, game, dosbox, handoff, output):
    previous_args = sys.argv
    sys.argv = [module.__file__, str(game), str(dosbox), str(handoff), str(output), "--implementation", "le"]
    try:
        module.main()
    finally:
        sys.argv = previous_args


def first_object(record):
    moving_start = power.OUTPUT_HEADER.size + power.CARS * power.CAR_SIZE
    return power.OBJECT.unpack_from(record, moving_start)


def spawn_cases(base):
    original = {name: (header, cars, pool) for name, header, cars, pool, _ in power.CASES}
    for _, name, offset, movement_type in SPAWNERS:
        header, cars, pool = original[name]
        with_base = (*header[:3], base, *header[4:])
        yield name, with_base, cars, pool, {"object_id": base + offset, "movement_type": movement_type}


def summarize_spawn(snapshot, record, seat, pool):
    base = snapshot(record, seat, pool)
    item = first_object(record)
    return {**base, "object_id": item[0], "movement_type": item[4], "spawned_record": list(item)}


def move_homing(base, record):
    entry = power.OBJECT.pack(*first_object(record))
    fields = ("id", "lateral", "height", "distance", "type", "parameter", "lateral_motion",
              "forward_motion", "link", "gap", "origin_height", "hidden_ticks", "visible_ticks")
    seeded = {}
    for key in fields:
        offset, kind = movement.FIELDS[key]
        seeded[key] = struct.unpack_from("<" + kind, entry, offset)[0]
    if bytes(movement.slot_bytes(seeded)) != entry:
        raise ValueError("moving probe seed did not preserve the spawned record")
    expected = {0: {"id": base + 4, "gap": 400, "distance": 900, "height": -1276, "type": 4}}
    return movement.scenario("selector_1_travels_to_half_span", (seeded,), expected,
                             ticks=1, passes=100, effect=base)


def contact_fixture(entry, data, *, protected_ticks=0):
    sprite, lateral, height, _, *rest = contact.MOVING.unpack(entry)
    object_state = {0: contact.MOVING.pack(0, lateral, height, 64, *rest)}
    descriptors = {0: data.descriptor(sprite)}
    car = {"distance": 64, "lateral": lateral - 400, "height": -signed_word(height) << 16,
           "flags": 2, "protected_ticks": protected_ticks}
    return contact.fixture(car=car, descriptors=descriptors, objects=object_state)


def contact_cases(data, original, advanced_homing):
    for index, (selector, _, _, _) in enumerate(SPAWNERS):
        start = index * power.RECORD_SIZE
        record = original[start:start + power.RECORD_SIZE]
        if selector == 0:
            expected = {"flags": contact.RECOVER | 2, "event": 0x684E6}
        elif selector == 1:
            expected = {"flags": 2, "event": 0, **contact.NO_AUDIO}
        else:
            expected = {"flags": 2, "reverse_ticks": 0x13B}
        entry = power.OBJECT.pack(*first_object(record))
        yield f"selector_{selector}_spawn_then_contact", contact_fixture(entry, data), expected
        if selector == 3:
            yield ("selector_3_spawn_then_contact_during_protection",
                   contact_fixture(entry, data, protected_ticks=1),
                   {"flags": 2, "reverse_ticks": 0, "pitch": 0xAA})
    yield ("selector_1_advanced_to_half_span_then_contact", contact_fixture(advanced_homing, data),
           {"flags": contact.RECOVER | 2, "event": 0})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    data = read_courses()["LEVEL00"]
    provenance = (HERE / "effect-base-report.json").read_bytes()
    observed = json.loads(provenance)["courses"]["LEVEL00"]
    base = observed["base"]
    for (_, _, offset, _), tag in zip(SPAWNERS, observed["tags"], strict=True):
        if data.descriptor(base + offset)[:2] != int(tag, 16).to_bytes(2, "little"):
            raise ValueError("live object tag differs from the archived loader capture")
    args.output.mkdir(parents=True)
    power.CASES = tuple(spawn_cases(base))
    snapshot = power.snapshot
    power.snapshot = lambda record, seat, pool: summarize_spawn(snapshot, record, seat, pool)
    spawn_dir = args.output / "spawn"
    run_probe(power, args.game, args.dosbox, args.handoff, spawn_dir)
    original = (spawn_dir / "dosbox/POWERUP.OUT").read_bytes()
    movement.CASES = (move_homing(base, original[power.RECORD_SIZE:2 * power.RECORD_SIZE]),)
    advance_dir = args.output / "advance"
    run_probe(movement, args.game, args.dosbox, args.handoff, advance_dir)
    advanced = (advance_dir / "dosbox/MOVING.OUT").read_bytes()
    first = movement.CURSOR.size
    contact.CASES = tuple(contact_cases(data, original, advanced[first:first + movement.SLOT_SIZE]))
    run_probe(contact, args.game, args.dosbox, args.handoff, args.output / "contact")
    (args.output / "input-provenance.json").write_text(json.dumps({
        "effect_base_report_sha256": sha256(provenance).hexdigest(),
        "original_spawn_output_sha256": sha256(original).hexdigest(),
        "original_moving_output_sha256": sha256(advanced).hexdigest(),
        "course": "LEVEL00", "base": base,
    }, indent=2) + "\n")


if __name__ == "__main__":
    main()
