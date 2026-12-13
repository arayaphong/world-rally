#!/usr/bin/env python3
"""Exercise the ROAD moving-object update and its LE list helpers in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_moving import ENTRY, SCENE_CALL, build as build_moving
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

PROBE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
SLOT_SIZE = 32
SLOT_COUNT = 256
END = b"\xff" * SLOT_SIZE
INPUT_HEADER = struct.Struct("<6I3H2x")
CURSOR = struct.Struct("<i")
RECORD_SIZE = CURSOR.size + (SLOT_COUNT + 1) * SLOT_SIZE
CAR = 0x4f698
FRAME = 0x56abe
FIELDS = {
    "id": (0, "H"), "lateral": (2, "h"), "height": (4, "h"), "distance": (6, "i"),
    "type": (10, "B"), "parameter": (11, "B"),
    "lateral_motion": (12, "I"), "base_height": (12, "h"), "wave_phase": (14, "H"),
    "frames_left": (12, "B"), "animation_half": (13, "B"), "frame_ticks": (14, "B"),
    "forward_motion": (16, "I"), "next_frame": (16, "I"), "half_height": (16, "H"), "target_lateral": (18, "h"),
    "link": (20, "I"), "lateral_fraction": (20, "H"), "forward_fraction": (22, "H"),
    "gap": (24, "i"), "height_limit": (24, "H"), "arc_span": (26, "B"), "arc_frame": (27, "B"),
    "origin_height": (28, "h"), "hidden_ticks": (30, "B"), "visible_ticks": (31, "B"),
}


def obj(type, *, id=9, distance=100, **fields):
    return {"type": type, "id": id, "distance": distance, **fields}


def slot_bytes(fields):
    slot = bytearray(SLOT_SIZE)
    for name, value in fields.items():
        offset, fmt = FIELDS[name]
        fmt = fmt.upper()
        mask = (1 << (8 * struct.calcsize(fmt))) - 1
        struct.pack_into("<" + fmt, slot, offset, value & mask)
    return slot


def scenario(name, pool, checks, *, active=None, ids=None, cursor=0, expected_cursor=None, ticks=1,
             rows=64, target=80, effect=40, passes=1, lanes=(0, 0, 0)):
    header = (ticks, rows, target, effect, cursor, passes, *lanes)
    expected = {"slots": checks, "active": len(pool) if active is None else active,
                "cursor": cursor if expected_cursor is None else expected_cursor}
    if ids is not None:
        expected["ids_sorted"] = sorted(ids)
    return name, header, pool, expected


def wave(**fields):
    return obj(5, **{"base_height": -5, "wave_phase": 0x7f0, **fields})


def fragment(**fields):
    return obj(2, **{"parameter": 3, "visible_ticks": 3, "arc_span": 8, "origin_height": -8,
                     "height_limit": 8, **fields})


def homing(**fields):
    return obj(4, **{"gap": 20, "lateral_motion": 20, "origin_height": -10, "link": 0xffffffff, **fields})


def effect(**fields):
    return obj(6, **{"parameter": 6, "frames_left": 4, "next_frame": FRAME, "link": 0xffec0064, **fields})


CASES = (
    scenario("empty_pool", (), {}),
    scenario("drag_one_tick", (obj(0, distance=500, lateral=100, lateral_motion=0x200000, forward_motion=0x400000),),
             {0: {"lateral": 101, "distance": 502, "lateral_motion": 0x1f0000, "forward_motion": 0x3e0000,
                  "lateral_fraction": 0, "forward_fraction": 0}}),
    scenario("fraction_carry_and_two_ticks",
             (obj(0, lateral=100, lateral_motion=0x1000, lateral_fraction=65500, forward_motion=0x400000),),
             {0: {"lateral": 101, "lateral_fraction": 216, "distance": 103, "forward_fraction": 61440,
                  "forward_motion": 0x3c1000}}, ticks=2),
    scenario("slow_object_is_marked_and_still_moves",
             (obj(0, forward_motion=0x7fff),),
             {0: {"type": 255, "parameter": 255, "forward_motion": 0x7c00, "forward_fraction": 1023}}),
    scenario("forward_track_wrap", (obj(0, distance=4095, forward_motion=0x400000),), {0: {"distance": 1}}),
    scenario("negative_track_wrap_and_signed_drag", (obj(0, distance=0, forward_motion=-0x200000,
                                                          lateral_motion=-0x200001, lateral_fraction=1),),
             {0: {"distance": 4095, "lateral": -1, "lateral_fraction": 0, "type": 255}}),
    scenario("forward_reorder_keeps_original_iteration_slot",
             (obj(0, distance=100, forward_motion=0x400000), obj(255, id=10, distance=101)),
             {0: {"type": 255, "distance": 101}, 1: {"type": 0, "distance": 103, "forward_fraction": 61440}}),
    scenario("backward_reorder_after_wrapping",
             (obj(255, id=10, distance=100), obj(0, distance=4095, forward_motion=0x400000)),
             {0: {"type": 0, "distance": 1}, 1: {"type": 255, "distance": 100}}),
    scenario("single_fragment", (obj(1, id=0, lateral=100, height=-60, parameter=2),),
             {0: {"type": 2, "id": 1, "parameter": 4, "lateral": 98, "height": -65, "visible_ticks": 8}}),
    scenario("split_into_eight_fragments", (obj(1, id=0, height=-60),), {0: {"type": 2}}, active=8,
             ids=(1, 1, 1, 2, 2, 2, 3, 3)),
    scenario("fragment_expiry_compacts_list_and_skips_shifted_slot",
             (fragment(parameter=0), wave(id=10, distance=200)),
             {0: {"id": 10, "type": 5, "wave_phase": 0x7f0}}, active=1, cursor=2, expected_cursor=1),
    scenario("fragment_bounce_and_forward_cap", (fragment(forward_motion=0x2000000),),
             {0: {"height": -8, "gap": 0x40008, "parameter": 2, "arc_span": 4, "arc_frame": 0,
                  "origin_height": -9, "distance": 108, "forward_motion": 0x1f80000, "visible_ticks": 2}}),
    scenario("fragment_becomes_hidden", (fragment(visible_ticks=1, hidden_ticks=2),),
             {0: {"height": 0x4000, "visible_ticks": 16, "hidden_ticks": 3}}),
    scenario("fragment_hidden_counter_rejects_over_limit", (fragment(visible_ticks=1, hidden_ticks=15),),
             {0: {"height": 0x4000, "visible_ticks": 16, "hidden_ticks": 15}}),
    scenario("sliding_seeks_lateral_and_clamps_clear_floor",
             (obj(3, distance=16, height=-11, half_height=10, target_lateral=160, lateral_motion=0x1c000),),
             {0: {"lateral": 10, "height": -10, "lateral_motion": 0x20000, "type": 3}}),
    scenario("sliding_uses_center_lane_and_starts_split",
             (obj(3, distance=16, height=48, half_height=10, lateral_motion=0x1c000),),
             {0: {"type": 1, "height": 50, "lateral_motion": 0, "parameter": 0}}, lanes=(0, 24, 0)),
    scenario("sliding_uses_left_lane",
             (obj(3, distance=16, lateral=-100, height=48, lateral_motion=0x1c000, target_lateral=-100),),
             {0: {"type": 1, "lateral": -100, "height": 50}}, lanes=(24, 0, 0)),
    scenario("sliding_uses_right_lane",
             (obj(3, distance=16, lateral=801, height=48, lateral_motion=0x1c000, target_lateral=801),),
             {0: {"type": 1, "lateral": 801, "height": 50}}, lanes=(0, 0, 24)),
    scenario("unlinked_homing_advances_and_wraps", (homing(distance=4089),),
             {0: {"distance": 1, "gap": 12, "height": -10}}, ticks=2),
    scenario("linked_homing_trails_target", (homing(link=CAR),),
             {0: {"distance": 64, "link": CAR, "gap": 16}}),
    scenario("linked_homing_keeps_its_negative_distance_rule", (homing(link=CAR),),
             {0: {"distance": 4095, "link": CAR, "gap": 16}}, target=14),
    scenario("expired_homing_emits_six_effects", (homing(gap=0, lateral=100, height=-20),),
             {0: {"type": 6, "id": 46, "parameter": 6, "lateral": 67, "height": 12,
                  "next_frame": FRAME, "link": 0xffec0064, "frame_ticks": 6},
              1: {"type": 6, "lateral": 100, "height": -13, "frame_ticks": 3}},
             active=6, ids=(46,) * 6),
    scenario("wave_height_and_phase_wrap", (wave(),), {0: {"height": 4, "wave_phase": 48}}),
    scenario("wave_on_first_half", (wave(wave_phase=0),), {0: {"height": 3, "wave_phase": 64}}),
    scenario("wave_removal_preserves_remaining_order", (wave(parameter=1), obj(255, id=12, distance=110)),
             {0: {"id": 12, "distance": 110}}, active=1),
    scenario("effect_timer_can_reach_exact_zero", (effect(frame_ticks=1),),
             {0: {"id": 46, "frame_ticks": 0, "animation_half": 0, "next_frame": FRAME}}),
    scenario("effect_first_half_changes_sprite_only", (effect(frame_ticks=0),),
             {0: {"id": 47, "frame_ticks": 6, "animation_half": 1, "next_frame": FRAME, "frames_left": 4}}),
    scenario("effect_second_half_uses_next_coordinate_pair", (effect(frame_ticks=0, animation_half=1),),
             {0: {"id": 46, "frame_ticks": 6, "animation_half": 0, "next_frame": FRAME + 2,
                  "lateral": 140, "height": -42, "frames_left": 3}}),
    scenario("last_effect_frame_removes_object", (effect(frame_ticks=0, animation_half=1, frames_left=1),),
             {}, active=0),
    scenario("unknown_type_is_unchanged", (obj(7, lateral=345, height=-123, distance=15),),
             {0: {"type": 7, "lateral": 345, "height": -123, "distance": 15}}),
)
FULL = tuple(obj(255, id=12, distance=201 + i) for i in range(253))
LIMITS = (
    scenario("full_pool_refuses_split", (obj(1, id=0), *FULL), {0: {"id": 0, "type": 1}}),
    scenario("full_pool_refuses_effect_spawn", (homing(gap=0), *FULL), {0: {"type": 4, "gap": 0}}),
    scenario("zero_ticks_do_not_underflow_drift_iteration", (obj(0, forward_motion=0x400000),),
             {0: {"distance": 100, "forward_motion": 0x400000}}, ticks=0),
)


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    assert layout.image[SCENE_CALL] == 0xe8
    displacement, = struct.unpack_from("<i", layout.image, SCENE_CALL + 1)
    target = SCENE_CALL + 5 + displacement
    payload, symbols = assemble("road_moving_probe.S", "moving-probe", output, layout.file_backed_bytes + padding,
                                {"moving_entry": target, "moving_shutdown": SHUTDOWN})
    site = layout.data_file_offset + PROBE_CALL
    patched, edits = patch_road(source, layout, [
        (site, "e8a67bfeff", branch(b"\xe8", site, len(source) + padding + symbols["moving_probe"])),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(site + shift)
    return binary, {"moving_target": hex(target), "append": extension, "hooks": edits}


def snapshot(data, expected):
    cursor, = CURSOR.unpack_from(data)
    pool = data[CURSOR.size:]
    slots = [pool[i:i + SLOT_SIZE] for i in range(0, SLOT_COUNT * SLOT_SIZE, SLOT_SIZE)]
    ids = [int.from_bytes(slot[:2], "little") for slot in slots]
    active = ids.index(0xffff) if 0xffff in ids else len(ids)
    actual = {"active": active, "cursor": cursor, "slots": {}}
    for index, fields in expected["slots"].items():
        actual["slots"][index] = {key: struct.unpack_from("<" + FIELDS[key][1], slots[index], FIELDS[key][0])[0]
                                  for key in fields}
    if "ids_sorted" in expected:
        actual["ids_sorted"] = sorted(ids[:active])
    terminators_intact = active + 1 < SLOT_COUNT and slots[active:active + 2] == [END, END]
    return actual, terminators_intact and pool[-SLOT_SIZE:] == END


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    parser.add_argument("--limits", action="store_true", help="exercise C guards for malformed or saturated input")
    args = parser.parse_args()
    if args.limits and args.implementation != "c":
        parser.error("--limits requires the C implementation")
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
        road = build_moving(road, output / "moving-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    expected_target = ENTRY if build_report is None else int(build_report["symbols"]["road_moving_abi"], 16)
    if int(patch["moving_target"], 16) != expected_target:
        raise ValueError("The fixture did not resolve the expected live scene call")
    scenarios = LIMITS if args.limits else CASES
    inputs = b"".join(INPUT_HEADER.pack(*header) + b"".join(map(slot_bytes, pool)) + END * (SLOT_COUNT - len(pool))
                      for _, header, pool, _ in scenarios)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("MOVING.IN", inputs),))
    trace = work / "MOVING.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, pool, expected) in enumerate(scenarios):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual, intact = snapshot(row, expected) if len(row) == RECORD_SIZE else ({}, False)
        results[name] = {"header": header, "seed_count": len(pool), "seed_slots": pool[:8], "expected": expected,
                         "actual": actual, "terminators_intact": intact, "passed": actual == expected and intact}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(scenarios) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "limits": args.limits, "reference_sha256": ROAD_SHA256,
              "moving_build": build_report, "patch": patch, "run": run, "trace_bytes": len(data),
              "cases": results, "passed": passed}
    dest = output / "moving-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD moving-object DOSBox check failed; see {dest}")
    print(f"{len(results)} moving-object cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
