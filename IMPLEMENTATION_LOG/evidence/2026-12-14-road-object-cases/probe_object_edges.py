#!/usr/bin/env python3
"""Run additional ROAD object-contact fixtures on the original LE routine."""

from pathlib import Path
import sys


ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
import check_road_object_contact_dosbox as probe


AIRBORNE = 0x02000000
BUMP = 0x00080000
LEFT_OF_CENTER = 0x00200000
BUMP_SPEED = 0x28000
BUMP_OBJECT = (0, 400, 0, 10)
SOLID_OBJECT = (1, 400, 0, 10)
WALL_OBJECT = (0x1000, 400, 0, 10)
DESCRIPTORS = {0: probe.descriptor(2), 1: probe.descriptor(1), 0x1000: probe.descriptor(1)}


def overlap(name, objects, expected, *, car=None):
    return name, probe.fixture(car=car, rows={1: objects}, descriptors=DESCRIPTORS), expected


def main():
    probe.CASES = (
        probe.fixed("bump_one_speed_unit_below_threshold", 2, {"flags": 0, **probe.AUDIO},
                    car={"speed": BUMP_SPEED - 1}),
        probe.fixed("bump_one_speed_unit_above_threshold", 2, {"flags": BUMP, **probe.AUDIO},
                    car={"speed": BUMP_SPEED + 1}),
        probe.fixed("bump_airborne_suppresses_bump_flag", 2, {"flags": AIRBORNE, **probe.AUDIO},
                    car={"flags": AIRBORNE}),
        probe.fixed("bump_surface_state_suppresses_contact", 2, {"flags": 0, **probe.NO_AUDIO},
                    car={"surface_state": 1}),
        overlap("overlap_bump_before_solid", (BUMP_OBJECT, SOLID_OBJECT), {"flags": BUMP, **probe.AUDIO}),
        overlap("overlap_solid_before_bump", (SOLID_OBJECT, BUMP_OBJECT),
                {"flags": LEFT_OF_CENTER, **probe.AUDIO}),
        overlap("overlap_suppressed_bump_before_wall", (BUMP_OBJECT, WALL_OBJECT),
                {"flags": 0, **probe.NO_AUDIO}, car={"surface_state": 1}),
        overlap("overlap_wall_before_suppressed_bump", (WALL_OBJECT, BUMP_OBJECT),
                {"flags": LEFT_OF_CENTER, **probe.AUDIO, "effect": 0x25}, car={"surface_state": 1}),
    )
    sys.argv.extend(("--implementation", "le"))
    probe.main()


if __name__ == "__main__":
    main()
