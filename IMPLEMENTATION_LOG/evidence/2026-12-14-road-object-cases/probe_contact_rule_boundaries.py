#!/usr/bin/env python3
"""Check remaining contact guards at adjacent values and when rules interact."""

from pathlib import Path
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools/decomp/tools"))
import check_road_object_contact_dosbox as probe


def type_zero(rate, expected):
    return probe.fixed(f"type_zero_frontal_rate_{rate:05x}", 0, expected, car={"rate": rate})


def moving_four(speed, flags):
    return probe.dynamic(f"moving_four_speed_{speed:05x}", 4,
                         {"flags": flags, "event": 0x684EC, "moving": (0, 0x7F, 1920, speed * 70)},
                         car={"flags": 2, "speed": speed})


def overlap(kind_a, kind_b, event, expected_state):
    return (f"moving_overlap_{kind_a}_before_{kind_b}",
            probe.fixture(car={"flags": 2}, descriptors={0: probe.descriptor(kind_a, dynamic=True),
                                                         1: probe.descriptor(kind_b, dynamic=True)},
                          objects={0: probe.moving(), 1: probe.moving(id=1)}),
            {"flags": 0x40002, "event": event, "moving": expected_state})


def main():
    side = {"flags": 0x220000, **probe.AUDIO, "pan": 0xC20}
    near_floor = ((0, 400, 10, 0), (0, 400, 2, 16))
    slope = (8 << 16) // 31
    probe.CASES = (
        type_zero(0x4FFFF, {"flags": probe.RECOVER, **probe.AUDIO}),
        type_zero(0x50000, side),
        type_zero(0x50001, side),
        probe.fixed("ordinary_object_contact_ticks_15", 1, {"flags": 0x200000, **probe.AUDIO},
                    car={"contact_ticks": 15}),
        moving_four(0x17FFF, 2),
        moving_four(0x18000, 0x40002),
        probe.dynamic("moving_five_protected_vehicle_has_no_launch_flag", 5,
                      {"flags": 2, "event": 0x684E6, "moving": (1, 6, 0x28000, 77)},
                      car={"flags": 2, "protected_ticks": 1}, param=6),
        probe.fixed("gate_ignores_non_player_at_matching_lap", 6, {"gate": 0, "gate_heights": (0, 200)},
                    car={"flags": 1}),
        ("recovery_skips_contact_but_still_samples_object_surface",
         probe.fixture(car={"previous": probe.RECOVER}, rows={1: near_floor},
                       descriptors={0: probe.descriptor(3), 1: probe.descriptor(4, dynamic=True)},
                       objects={0: probe.moving(id=1)}),
         {"flags": 0, "event": 0, "moving": (0x7F, 0x7F, 0, 77), **probe.NO_AUDIO,
          "object_slope": 0x8000, "object_height": -(7 << 16)}),
        ("object_pair_gap_31_is_used",
         probe.fixture(rows={1: ((0, 400, 10, 0), (0, 400, 2, 31))}, descriptors={0: probe.descriptor(3)}),
         {"object_slope": slope, "object_height": -(10 << 16) + slope * 6}),
        overlap(4, 5, 0x684EC, (0, 0x7F, 1920, 0x28000 * 70)),
        overlap(5, 4, 0x684E6, (1, 0, 0x28000, 77)),
    )
    sys.argv.extend(("--implementation", "le"))
    probe.main()


if __name__ == "__main__":
    main()
