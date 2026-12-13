#!/usr/bin/env python3
"""Verify the ROAD car-pair detector and its queued collision results in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_car_contact import ENTRY, build as build_car_contact
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


SCENE_CALL = 0x646be
SHUTDOWN = 0x22b1b
CAR_SIZE = 0x148
CAR_COUNT = 8
HEADER = struct.Struct("<10I")
CURVE = struct.Struct("<39h")
OUTPUT_HEADER = struct.Struct("<7I")
OUTPUT_SIZE = OUTPUT_HEADER.size + CAR_COUNT * CAR_SIZE
FIELDS = {
    "distance": (0x24, "I"), "speed": (0x2c, "I"), "drag": (0x40, "I"), "lateral": (0x44, "I"),
    "height": (0x60, "I"), "force": (0x74, "I"), "height_offset": (0x78, "I"), "height_correction": (0x7c, "I"),
    "adjustment": (0x8c, "I"), "target": (0x90, "I"), "lateral_timer": (0x94, "I"), "ticks": (0x98, "H"),
    "flags": (0xcc, "I"), "previous_flags": (0xd0, "I"), "pending_contact": (0x100, "I"),
    "pending_speed": (0x104, "I"), "special_timer": (0x108, "I"), "contact_timer": (0x11c, "H"),
    "effect": (0x134, "H"), "pitch": (0x136, "H"), "pan": (0x138, "H"), "level": (0x13a, "H"),
}
PLAYER, RECOVER = 2, 0x800000
HIT_RIGHT, HIT_LEFT = 0x204000, 0x404000
QUIET = {"flags": 0, "pending_speed": -1, "pending_contact": -1, "effect": 0xbeef}
MOTION = {"drag": 0, "force": 0, "adjustment": 0, "target": 0, "lateral_timer": 0, "ticks": 0, "special_timer": 0}
BASE_CAR = {
    "speed": 0x70000, "drag": 0x10000, "force": 9, "adjustment": 7, "target": 11, "lateral_timer": 13,
    "ticks": 17, "pending_contact": -1, "pending_speed": -1, "special_timer": 19,
    "effect": 0xbeef, "pitch": 0xbeef, "pan": 0xbeef, "level": 0xbeef,
}
CAR_A = {**BASE_CAR, "distance": 500}
CAR_B = {**BASE_CAR, "distance": 502, "lateral": 10, "speed": 0x40000, "drag": 0x4000}
SOUND = {"effect": 0x2a, "pitch": 0x1ac, "pan": 0, "level": 0x20}
A_HIT = {"flags": HIT_RIGHT, "pending_speed": 0x2d000, **SOUND}
B_HIT = {"flags": HIT_LEFT, "pending_speed": 0x54000, **SOUND}
PAIR_INITIAL = (0x11223344, 0x55667788, 0x25476901, 0x10293840)
IMPACT_INITIAL = (-1, 0x55, 0x66)


def scenario(name, checks=(A_HIT, B_HIT), *, a=None, b=None, corrections=None, extra=None, slots=(0, 1),
             frame=-1, pair=None, impact=None):
    cars = {slots[0]: {**CAR_A, **(a or {})}, slots[1]: {**CAR_B, **(b or {})}, **(extra or {})}
    header = (128, 100, 200, frame, *IMPACT_INITIAL[1:], *PAIR_INITIAL)
    checks = {slot: check for slot, check in zip(slots, checks)}
    return name, header, corrections or {}, cars, checks, pair, impact


CASES = (
    scenario("near_pair_sets_opposite_sides", pair=(502, 500, 10, 0), impact=IMPACT_INITIAL),
    scenario("distant_pair_is_rejected", (QUIET, QUIET), b={"distance": 548},
             pair=(548, 500, *PAIR_INITIAL[2:])),
    scenario("longitudinal_19_is_inside", b={"distance": 519}),
    scenario("longitudinal_20_is_outside", (QUIET, QUIET), b={"distance": 520}),
    scenario("lateral_82_is_inside", b={"lateral": 82}),
    scenario("lateral_83_is_outside", (QUIET, QUIET), b={"lateral": 83}),
    scenario("negative_lateral_boundary", ({**A_HIT, "flags": HIT_LEFT}, {**B_HIT, "flags": HIT_RIGHT}),
             b={"lateral": -82}),
    scenario("height_46_is_inside", b={"height": 46 << 16}),
    scenario("height_47_is_outside", (QUIET, QUIET), b={"height": 47 << 16}),
    scenario("height_offsets_take_part", a={"height_offset": 1 << 16},
             b={"height": 49 << 16, "height_correction": 2 << 16}),
    scenario("wrap_pair_over_start_line", a={"distance": 8188}, b={"distance": 3}, pair=(8195, 8188, 10, 0)),
    scenario("wrap_still_checks_distance", (QUIET, QUIET), a={"distance": 8160}, b={"distance": 6},
             pair=(8198, 8160, *PAIR_INITIAL[2:])),
    scenario("exact_tie_uses_ahead_speed_formula",
             ({**A_HIT, "pending_speed": 0x6f000}, {**B_HIT, "flags": HIT_RIGHT}),
             b={"distance": 500, "lateral": 0}),
    scenario("recovering_car_skips_both_directions", (QUIET, QUIET), b={"previous_flags": RECOVER},
             pair=PAIR_INITIAL),
    scenario("current_recovery_flag_alone_allows_contact", (A_HIT, {**B_HIT, "flags": HIT_LEFT | RECOVER}),
             b={"flags": RECOVER}),
    scenario("player_projection_uses_positive_distance", ({**A_HIT, "flags": HIT_RIGHT | PLAYER}, B_HIT),
             a={"flags": PLAYER}, corrections={2: 5}, impact=(0, 107, 177)),
    scenario("player_projection_uses_negative_distance", (A_HIT, {**B_HIT, "flags": HIT_LEFT | PLAYER}),
             b={"flags": PLAYER}, corrections={-2: -7}, frame=5, impact=(5, 101, 177)),
    scenario("player_projection_can_reject_one_direction", ({**QUIET, "flags": PLAYER}, B_HIT),
             a={"flags": PLAYER}, b={"lateral": 82}, corrections={2: 1}, impact=IMPACT_INITIAL),
    scenario("stationary_player_keeps_impact_state",
             ({**A_HIT, "flags": HIT_RIGHT | PLAYER, "pending_speed": 0}, {**B_HIT, "pending_speed": 0x3c000}),
             a={"flags": PLAYER, "speed": 0, "drag": 0}, impact=IMPACT_INITIAL),
    scenario("protected_car_ahead_queues_stop", ({**A_HIT, "pending_contact": 0x80000, "pending_speed": 0},
             {**B_HIT, "pending_speed": -1}), b={"contact_timer": 1}),
    scenario("protected_car_behind_queues_half_speed", ({**A_HIT, "pending_speed": -1},
             {**B_HIT, "pending_contact": 0x80000, "pending_speed": 0x1e000}), a={"contact_timer": 1}),
    scenario("both_protected_preserve_pending_speed", ({**A_HIT, "pending_contact": 0x80000, "pending_speed": -1},
             {**B_HIT, "pending_contact": 0x80000, "pending_speed": -1}), a={"contact_timer": 1}, b={"contact_timer": 1}),
    scenario("negative_timers_are_inactive", a={"contact_timer": -1}, b={"contact_timer": -1}),
    scenario("half_speed_shift_is_logical", ({**A_HIT, "pending_speed": -1},
             {**B_HIT, "pending_contact": 0x80000, "pending_speed": 0x7ffffffe}),
             a={"contact_timer": 1}, b={"speed": 0, "drag": 4}),
    scenario("trailing_speed_uses_signed_minimum", ({**A_HIT, "pending_speed": -3}, {**B_HIT, "pending_speed": 0x4003bfff}),
             a={"speed": 0, "drag": 4}),
    scenario("rejected_pair_still_clears_pending_motion", ({**QUIET, **MOTION, "pending_contact": 0}, QUIET),
             a={"pending_contact": 0}, b={"distance": 548}),
    scenario("skipped_recovering_pair_does_not_clear_motion",
             ({**QUIET, "drag": 0x10000, "ticks": 17, "pending_contact": 0}, QUIET),
             a={"pending_contact": 0}, b={"previous_flags": RECOVER}, pair=PAIR_INITIAL),
    scenario("earlier_rejection_changes_drag_before_later_pair",
             ({**A_HIT, **MOTION, "pending_contact": 0, "pending_speed": 0x54000}, QUIET),
             a={"pending_contact": 0}, b={"distance": 548},
             extra={2: {**CAR_B, "speed": 0x78000, "drag": 0}}),
    scenario("eighth_slot_is_checked", slots=(0, 7)),
)


def fixture(header, corrections, cars):
    raw = bytearray(CAR_COUNT * CAR_SIZE)
    for i in range(CAR_COUNT):
        fields = cars.get(i, {"previous_flags": RECOVER})
        for field, value in fields.items():
            offset, fmt = FIELDS[field]
            mask = 0xffff if fmt == "H" else 0xffffffff
            struct.pack_into("<" + fmt, raw, i * CAR_SIZE + offset, value & mask)
    return HEADER.pack(*(value & 0xffffffff for value in header)) + CURVE.pack(
        *(corrections.get(i, 0) for i in range(-19, 20))
    ) + raw


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    pad = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_car_contact_probe.S", "car-contact-probe", output, layout.file_backed_bytes + pad,
                                {"car_contact_entry": ENTRY, "car_contact_shutdown": SHUTDOWN})
    hook = layout.data_file_offset + SCENE_CALL
    destination = len(source) + pad + symbols["car_contact_probe"]
    patched, edits = patch_road(source, layout, [(hook, "e8e388feff", branch(b"\xe8", hook, destination))])
    binary, append_report = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    return binary, {"append": append_report, "hooks": edits}


def snapshot(row):
    values = OUTPUT_HEADER.unpack_from(row)
    cars = []
    for i in range(CAR_COUNT):
        car = {}
        for name, (offset, fmt) in FIELDS.items():
            car[name], = struct.unpack_from("<" + fmt, row, OUTPUT_HEADER.size + i * CAR_SIZE + offset)
        cars.append(car)
    return {"pair": values[:4], "impact": values[4:], "cars": cars}


def check_case(actual, checks, pair, impact):
    if actual is None:
        return False
    for slot, fields in checks.items():
        for name, expected in fields.items():
            mask = 0xffff if FIELDS[name][1] == "H" else 0xffffffff
            if actual["cars"][slot][name] != expected & mask:
                return False
    return all(expected is None or actual[field] == tuple(n & 0xffffffff for n in expected)
               for field, expected in (("pair", pair), ("impact", impact)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    road = game / "WorldRal/ROAD.EXE"
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    build_report = None
    if args.implementation == "c":
        road = build_car_contact(road, output / "car-contact-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, corrections, cars) for _, header, corrections, cars, _, _, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("CARPAIR.IN", inputs),))
    trace = work / "CARPAIR.OUT"
    raw = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, corrections, cars, checks, pair, impact) in enumerate(CASES):
        row = raw[i * OUTPUT_SIZE:(i + 1) * OUTPUT_SIZE]
        actual = snapshot(row) if len(row) == OUTPUT_SIZE else None
        results[name] = {"header": header, "corrections": corrections, "cars": cars,
                         "expected": {"cars": checks, "pair": pair, "impact": impact}, "actual": actual,
                         "passed": check_case(actual, checks, pair, impact)}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(raw) == len(CASES) * OUTPUT_SIZE and all(row["passed"] for row in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "car_contact_build": build_report, "reference_sha256": ROAD_SHA256,
              "patch": patch, "run": run, "trace_bytes": len(raw), "cases": results, "passed": passed}
    destination = output / "car-contact-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD car-pair DOSBox check failed; see {destination}")
    print(f"{len(results)} car-pair cases passed ({args.implementation}); {destination}")


if __name__ == "__main__":
    main()
