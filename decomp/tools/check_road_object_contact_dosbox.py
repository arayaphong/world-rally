#!/usr/bin/env python3
"""Validate the ROAD track-object contact routine in DOSBox with fixed inputs."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_object_contact import ENTRY, build as build_object_contact
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
CAR_SIZE = 0x148
CAR_COUNT = 8
OBJECT = struct.Struct("<4H")
MOVING = struct.Struct("<HHHIBBIIHHiI")
BOX = struct.Struct("<4h")
ROW = struct.Struct("<Hh10x")
SERVICES = struct.Struct("<IIHH3B")
RANGE = struct.Struct("<3I")
SCRATCH = struct.Struct("<H12i")
IMPACT = struct.Struct("<3i")
FIELDS = {
    "distance": (0x24, "I"), "speed": (0x2c, "I"), "rate": (0x34, "I"), "lateral": (0x44, "i"),
    "steering": (0x4c, "i"), "height": (0x60, "i"), "object_slope": (0x68, "i"),
    "lap": (0xa2, "H"), "contact_ticks": (0xa6, "h"), "flags": (0xcc, "I"), "previous": (0xd0, "I"),
    "object_height": (0xec, "i"), "bonus_timer": (0x10c, "I"), "last_bonus": (0x110, "i"), "bonus": (0x114, "i"),
    "reverse_ticks": (0x11a, "H"), "protected_ticks": (0x11c, "h"), "effect": (0x134, "H"),
    "pitch": (0x136, "H"), "pan": (0x138, "H"), "level": (0x13a, "H"), "surface_state": (0x13c, "i"),
}
OUTPUT_BYTES = SERVICES.size + RANGE.size + SCRATCH.size + IMPACT.size + 6 * MOVING.size + 20 * OBJECT.size + CAR_COUNT * CAR_SIZE
NO_OBJECT = (0xffff, 0, 0, 0)
EMPTY_HEIGHT = 0x7fffffff
RECOVER = 0x800000
DEFAULT_CAR = {"distance": 70, "speed": 0x28000, "rate": 0x70000, "lap": 1, "steering": 3,
               "last_bonus": -1, "bonus": -1, "bonus_timer": 7, "object_height": 1234,
               "effect": 0xbeef, "pitch": 0xbeef, "pan": 0xbeef, "level": 0xbeef}
AUDIO = {"effect": 0x2c, "pitch": 0x168, "pan": 0, "level": 0x20}
NO_AUDIO = {"effect": 0xbeef, "pitch": 0xbeef, "pan": 0xbeef, "level": 0xbeef}


def descriptor(kind, param=0, depth=20, boxes=((0, 0, 20, 20),), *, dynamic=False, sound=1):
    end = -1 if dynamic else -0x8000
    return struct.pack("<HH", kind * 0x1000 + param * 0x100 + sound * 16, depth) + b"".join(
        BOX.pack(*box) for box in (*boxes, *((end, end, 0, 0),) * (4 - len(boxes)))
    )


def moving(id=0, lateral=400, height=0, distance=80, *, velocity=0, progress=0):
    return MOVING.pack(id, lateral & 0xffff, height & 0xffff, distance, 0x7f, 0x7f, velocity, 77, 66, 55, progress, 0)


def row_objects(*objects):
    return b"".join(OBJECT.pack(*(value & 0xffff for value in obj))
                    for obj in (*objects, *((NO_OBJECT,) * (5 - len(objects)))))


def fixture(*, car=None, rows=None, heights=(0, 0, 0, 0, 0), descriptors=None, objects=None,
            bonus_index=-1, seed=0, mode=0, gate_lap=1, last_bonus=-1, palette_entry=1):
    header = struct.pack("<6i", bonus_index, seed, mode, gate_lap, last_bonus, palette_entry)
    track = b"".join(ROW.pack(index, height) for index, height in enumerate(heights))
    desc = b"".join((descriptors or {}).get(index, descriptor(1)) for index in (0, 1, 2, 3, 0x1000))
    sentinel = moving(id=0xffff)
    moving_list = b"".join((objects or {}).get(index, sentinel) for index in range(6))
    list_data = b"".join(row_objects(*(rows or {}).get(index, (NO_OBJECT, (0, 400, 200, 4)) if index == 3 else ()))
                         for index in range(4))
    cars = bytearray(CAR_COUNT * CAR_SIZE)
    for i in range(CAR_COUNT):
        fields = {**DEFAULT_CAR, **(car or {})} if i == CAR_COUNT - 1 else {
            "previous": RECOVER, "distance": 145, "last_bonus": -1
        }
        for name, value in fields.items():
            offset, fmt = FIELDS[name]
            struct.pack_into("<" + fmt.upper(), cars, i * CAR_SIZE + offset,
                             value & (0xffff if fmt.upper() == "H" else 0xffffffff))
    return header + track + desc + moving_list + list_data + cars


def fixed(name, kind, expected, *, car=None, position=(0, 400, 0, 10), row=1, boxes=None,
          depth=20, sound=1, **settings):
    options = {"boxes": boxes} if boxes is not None else {}
    desc = descriptor(kind, depth=depth, sound=sound, **options)
    return name, fixture(car=car, rows={row: (position,)}, descriptors={position[0]: desc}, **settings), expected


def dynamic(name, kind, expected, *, car=None, param=0, index=0, depth=20, **obj):
    return name, fixture(car=car, descriptors={0: descriptor(kind, param, depth, dynamic=True)},
                         objects={index: moving(**obj)}), expected


CASES = (
    fixed("left_of_center", 1, {"flags": 0x200000, **AUDIO}, car={"lateral": 0}),
    fixed("right_of_center", 1, {"flags": 0x400000, **AUDIO}, car={"lateral": 20}),
    fixed("center_tie_is_left", 1, {"flags": 0x200000}, car={"lateral": 10}),
    fixed("longitudinal_front_edge_inclusive", 1, {"flags": 0x200000}, position=(0, 400, 0, 36)),
    fixed("longitudinal_front_edge_excluded", 1, {"flags": 0, "bonus": -1, **NO_AUDIO}, position=(0, 400, 0, 37)),
    fixed("longitudinal_back_edge_inclusive", 1, {"flags": 0x200000}, car={"distance": 84}),
    fixed("longitudinal_back_edge_excluded", 1, {"flags": 0, **NO_AUDIO}, car={"distance": 85}),
    fixed("lateral_edge_inclusive", 1, {"flags": 0x400000}, car={"lateral": 61}),
    fixed("lateral_edge_excluded", 1, {"flags": 0, **NO_AUDIO}, car={"lateral": 62}),
    fixed("vertical_edge_inclusive", 1, {"flags": 0x200000}, car={"height": -(66 << 16)}),
    fixed("vertical_edge_excluded", 1, {"flags": 0, **NO_AUDIO}, car={"height": -(67 << 16)}),
    fixed("later_box_is_checked", 1, {"flags": 0x200000}, boxes=((100, 0, 110, 20), (0, 0, 20, 20))),
    fixed("fixed_contact_wraps_to_next_row", 1, {"flags": 0x200000, "offset": 64},
          car={"distance": 251}, position=(0, 400, 0, 2), row=0),
    fixed("recovering_skips_contact", 1, {"flags": 0, "object_height": EMPTY_HEIGHT, **NO_AUDIO},
          car={"previous": RECOVER}),
    fixed("implicit_collision_recovery_timer", 1, {"flags": RECOVER}, car={"contact_ticks": 16}),
    fixed("surface_state_suppresses_ordinary_object", 1, {"flags": 0, **NO_AUDIO}, car={"surface_state": 1}),
    fixed("special_descriptor_uses_different_audio", 1, {"flags": 0x200000, **AUDIO, "effect": 0x25},
          car={"surface_state": 1}, position=(0x1000, 400, 0, 10)),
    fixed("frontal_type_zero_goes_to_recovery", 0, {"flags": RECOVER, **AUDIO}, car={"rate": 0x30000}),
    fixed("side_type_zero_sets_soft_contact_pan", 0, {"flags": 0x420000, **AUDIO, "pan": 0xc20},
          car={"lateral": 30}),
    fixed("player_impact_coordinates", 1, {"flags": 0x200002, "impact": (0, 110, 187)}, car={"flags": 2}),
    fixed("fixed_height_uses_interpolated_row", 1, {"flags": 0x200000},
          position=(0, 400, 10, 10), heights=(0, 0, 64, 0, 0)),
    fixed("stationary_type_two_suppresses_audio", 2, {"flags": 0, **NO_AUDIO}, car={"speed": 0}),
    fixed("fast_type_two_queues_bump", 2, {"flags": 0x80000, **AUDIO}),
    fixed("fast_type_nine_queues_its_flag", 9, {"flags": 0x8000, **AUDIO}),
    fixed("grounded_only_type_nine", 9, {"flags": 0x2000000, **AUDIO}, car={"flags": 0x2000000}),
    fixed("gate_advances_matching_lap", 6, {"gate": 8, "gate_heights": (0x4000, (200 - 0x4000) & 0xffff)},
          car={"flags": 2}),
    fixed("gate_ignores_wrong_lap", 6, {"gate": 0, "gate_heights": (0, 200)}, car={"flags": 2, "lap": 2}),
    fixed("primary_bonus_sets_selector_and_flashes", 8,
          {"bonus": 2, "bonus_timer": 0, "bonus_index": 1, "palette": (63, 0, 0), "last_bonus": 40},
          car={"flags": 1}),
    fixed("bonus_mode_skips_disallowed_choice", 8,
          {"bonus": 5, "bonus_index": 2, "palette": (0, 0, 0)}, car={"flags": 1}, mode=1, palette_entry=41),
    fixed("bonus_index_wraps", 8, {"bonus": 1, "bonus_index": 0}, car={"flags": 1}, bonus_index=255),
    fixed("repeat_bonus_is_ignored", 8, {"bonus": -1, "bonus_timer": 7, **NO_AUDIO},
          car={"flags": 1}, last_bonus=40),
    fixed("secondary_car_cannot_take_bonus", 8, {"bonus": -1, **NO_AUDIO}, car={"flags": 2}),
    fixed("pending_bonus_is_not_replaced", 8, {"bonus": 6, "bonus_timer": 7, **NO_AUDIO},
          car={"flags": 1, "bonus": 6}),
    ("object_pair_interpolates_surface", fixture(rows={1: ((0, 400, 10, 0), (0, 400, 2, 16))},
                                                descriptors={0: descriptor(3)}),
     {"object_slope": 0x8000, "object_height": -(7 << 16)}),
    ("object_pair_rejects_gap_32", fixture(rows={1: ((0, 400, 10, 0), (0, 400, 2, 32))},
                                          descriptors={0: descriptor(3)}),
     {"object_slope": 0, "object_height": EMPTY_HEIGHT}),
    ("object_pair_checks_lateral_bounds", fixture(car={"lateral": 62}, rows={1: ((0, 400, 10, 0), (0, 400, 2, 16))},
                                                   descriptors={0: descriptor(3)}),
     {"object_slope": 0, "object_height": EMPTY_HEIGHT}),
    ("object_pair_across_track_wrap", fixture(car={"distance": 252}, rows={3: ((0, 400, 10, 56),),
                                                                           0: ((0, 400, 2, 8),)},
                                               descriptors={0: descriptor(3)}),
     {"object_slope": 0x8000, "object_height": -(8 << 16)}),
    dynamic("moving_four_writes_impulse", 4, {"flags": 0x40002, "event": 0x684ec, "moving": (0, 0x7f, 1920, 0xaf0000)},
            car={"flags": 2}),
    dynamic("moving_four_primary_multiplier", 4, {"flags": 0x40001, "moving": (0, 0x7f, 120, 0xaf0000)},
            car={"flags": 1}),
    dynamic("moving_five_changes_state_and_parameter", 5,
            {"flags": 0x40002, "moving": (1, 6, 0x28000, 77), "event": 0x684e6}, car={"flags": 2}, param=6),
    dynamic("moving_seven_zero_queues_recovery", 7, {"flags": RECOVER, "moving": (1, 0, 0x14000, 77)}),
    dynamic("moving_seven_one_checks_progress", 7, {"flags": RECOVER}, param=1, velocity=12, progress=6),
    dynamic("moving_seven_one_threshold_can_trigger_three", 7, {"flags": 0, "reverse_ticks": 0x13b},
            param=1, velocity=6, progress=4),
    dynamic("moving_seven_three_reverses_controls", 7, {"flags": 0, "reverse_ticks": 0x13b}, param=3),
    dynamic("moving_seven_three_protection_changes_pitch", 7, {"flags": 0, "pitch": 0xaa, "reverse_ticks": 0},
            car={"protected_ticks": 1}, param=3),
    dynamic("moving_contact_checks_wrap_pass", 5, {"flags": 0x40000}, car={"distance": 252}, index=1, distance=3),
    dynamic("moving_height_outside_box", 5, {"flags": 0, **NO_AUDIO}, height=100),
    ("moving_height_uses_interpolated_row",
     fixture(heights=(0, 0, 64, 0, 0), descriptors={0: descriptor(5, dynamic=True)},
             objects={0: moving(height=16)}), {"flags": 0x40000, **AUDIO}),
    dynamic("moving_four_protected_car_keeps_flags", 4,
            {"flags": 0, "moving": (0, 0x7f, 1920, 0xaf0000)}, car={"protected_ticks": 1}),
    dynamic("stationary_moving_three_skips_audio", 3, {"flags": 0, **NO_AUDIO}, car={"speed": 0}),
)


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    pad = -layout.file_backed_bytes % 4
    code, symbols = assemble("road_object_contact_probe.S", "object-contact-probe", output,
                             layout.file_backed_bytes + pad,
                             {"object_contact_entry": ENTRY, "object_contact_shutdown": SHUTDOWN})
    hook = layout.data_file_offset + SCENE_CALL
    target = len(source) + pad + symbols["object_contact_probe"]
    patched, edits = patch_road(source, layout, [(hook, "e8a67bfeff", branch(b"\xe8", hook, target))])
    binary, extension = append_payload(patched, bytes(pad) + code)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data):
    event, gate, sound_pitch, sound_pan, red, green, blue = SERVICES.unpack_from(data)
    offset, _, _ = RANGE.unpack_from(data, SERVICES.size)
    scratch_start = SERVICES.size + RANGE.size
    scratch = SCRATCH.unpack_from(data, scratch_start)
    impact_start = scratch_start + SCRATCH.size
    moving_start = impact_start + IMPACT.size
    object_start = moving_start + 6 * MOVING.size
    car_start = object_start + 20 * OBJECT.size + (CAR_COUNT - 1) * CAR_SIZE
    result = {name: struct.unpack_from("<" + fmt, data, car_start + at)[0] for name, (at, fmt) in FIELDS.items()}
    active = MOVING.unpack_from(data, moving_start)
    gate_heights = (OBJECT.unpack_from(data, object_start + 15 * OBJECT.size)[2],
                    OBJECT.unpack_from(data, object_start + 16 * OBJECT.size)[2])
    result.update(event=event, gate=gate, gate_heights=gate_heights, palette=(red, green, blue),
                  offset=offset, bonus_index=scratch[-1], impact=IMPACT.unpack_from(data, impact_start),
                  sound_pitch=sound_pitch, sound_pan=sound_pan, moving=active[4:8])
    return result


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
        road = build_object_contact(road, output / "object-contact-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    work = output / "dosbox"
    inputs = b"".join(data for _, data, _ in CASES)
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("OBJTEST.IN", inputs),))
    trace = work / "OBJTEST.OUT"
    raw = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, _, expected) in enumerate(CASES):
        row = raw[i * OUTPUT_BYTES:(i + 1) * OUTPUT_BYTES]
        actual = snapshot(row) if len(row) == OUTPUT_BYTES else None
        passed = actual is not None and all(actual[key] == value for key, value in expected.items())
        results[name] = {"expected": expected, "actual": actual, "passed": passed}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(raw) == len(CASES) * OUTPUT_BYTES and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "object_contact_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(raw), "cases": results, "passed": passed}
    dest = output / "object-contact-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD object contact DOSBox check failed; see {dest}")
    print(f"{len(results)} object contact cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
