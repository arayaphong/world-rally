#!/usr/bin/env python3
"""Verify the ROAD height, takeoff, landing, and recovery blocks in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_height import HOOKS, build as build_height
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


STAGES = ("contact", "recover", "prepare", "air", "counter", "integrate")
OUTPUT_AT = (0x50579, 0x50c32, 0x50d73, 0x510d6, 0x5156e, 0x51dd8)
CAPTURES = (
    (0x50c32, "8b462cf72d", "recover"), (0x50d73, "0fbae512731a", "prepare"),
    (0x510dd, "7f7990909090", "speed"), (0x5124f, "8bc525000000c0", "steering"),
    (0x514e5, "83be0801000000", "after_steering"), (0x5156e, "0fbae5160f83a7000000", "counter"),
    (0x51dd8, "81a6cc000000ff7ff7ff", "integrate"),
)
INPUT_HEADER = struct.Struct("<9I")
CAR_SIZE = 0x148
OUTPUT_HEADER = struct.Struct("<3I")
OUTPUT_SIZE = OUTPUT_HEADER.size + CAR_SIZE
PLAYER = 2
LOW, SURFACE, LAUNCH, OFFSET = 1 << 15, 1 << 17, 1 << 19, 1 << 20
RECOVER, CONTACT, DOWN, UP, RAMP = (1 << n for n in range(23, 28))
AFTER_STEER, STEER = 0x514e5, 0x5124f
FIELDS = {
    "distance": (0x24, "I"), "distance_fraction": (0x28, "I"), "speed": (0x2c, "I"), "base_speed": (0x34, "I"),
    "drag": (0x40, "I"), "lateral": (0x44, "I"), "lateral_fraction": (0x48, "I"), "steering": (0x4c, "I"),
    "height": (0x60, "I"), "height_rate": (0x64, "I"), "motion": (0x68, "I"), "ground": (0x70, "I"),
    "force": (0x74, "I"), "offset": (0x78, "I"), "correction": (0x7c, "I"), "arc": (0x80, "I"),
    "base_launch": (0x84, "I"), "arc_initial": (0x88, "I"), "lateral_adjustment": (0x8c, "I"),
    "lateral_target": (0x90, "I"), "lateral_timer": (0x94, "I"), "turn_ticks": (0x98, "H"),
    "bounces": (0x9c, "H"), "visual_hold": (0xa0, "H"), "animation": (0xa4, "H"), "surface_ticks": (0xa6, "H"),
    "surface_id": (0xac, "H"), "delay": (0xae, "H"), "recovery_aux": (0xb0, "H"), "ramp_height": (0xb8, "I"),
    "vertical_effect": (0xc4, "I"), "flags": (0xcc, "I"), "previous": (0xd0, "I"), "obstacle": (0xec, "I"),
    "cycle": (0xf8, "H"), "blink": (0xfa, "H"), "remaining": (0xfc, "I"), "pending_contact": (0x100, "I"),
    "pending_speed": (0x104, "I"), "special_timer": (0x108, "I"), "boost": (0x118, "H"),
    "steering_timer": (0x11a, "H"), "contact_timer": (0x11c, "H"), "bounce_timer": (0x122, "H"),
    "effect": (0x134, "H"), "effect_pitch": (0x136, "H"), "effect_pan": (0x138, "H"), "effect_level": (0x13a, "H"),
}
DEFAULTS = {
    "speed": 0x40000, "base_speed": 0x80000, "drag": 0x1000, "steering": 5,
    "height": 0x100000, "ground": 0x100000, "base_launch": 0x200000,
    "bounces": 2, "visual_hold": 7, "animation": 8, "surface_id": 17,
    "flags": 3, "previous": 3, "obstacle": 0x7fffffff, "effect": 0xbeef,
    "boost": 6, "steering_timer": 5, "contact_timer": 4,
}


def scenario(name, stage, expected, *, live=3, delta=1, sampled=0x100000, ramp=0, countdown=0, mode=1,
             slot_timer=0, slot_delta=0, rows=(), resume=None, expected_live=None, cue=0, **car):
    index = STAGES.index(stage)
    header = (index, live, delta, sampled, ramp, countdown, mode, slot_timer, slot_delta)
    checks = {"resume": OUTPUT_AT[index] if resume is None else resume,
              "live_flags": live if expected_live is None else expected_live, "cue": cue, **expected}
    return name, header, rows, {**DEFAULTS, **car}, checks


CASES = (
    scenario("previous_recovery_offset_snaps_height", "contact", {"height": 0x234000, "offset": 7, "correction": 8},
             previous=OFFSET | 3, sampled=0x234000, offset=7, correction=8),
    scenario("descending_hits_obstacle", "contact", {"height": 0x200000, "offset": 0, "correction": 0,
             "flags": DOWN | CONTACT | 3}, flags=DOWN | 3, height=0x200000, obstacle=0x200000, offset=4, correction=4),
    scenario("descending_above_obstacle", "contact", {"height": 0x200001, "flags": DOWN | 3},
             flags=DOWN | 3, height=0x200001, obstacle=0x200000),
    scenario("descending_lands_and_queues_player_cue", "contact", {"height": 0x100000, "correction": 0,
             "flags": DOWN | CONTACT | 3}, flags=DOWN | 3, correction=0x200000, cue=0x684ee),
    scenario("descending_requests_recovery", "contact", {"flags": DOWN | RECOVER | OFFSET | 3, "effect": 0x24,
             "effect_pitch": 0x1ac, "effect_level": 0x1c}, flags=DOWN | 3, height=0,
             correction=0x100000, vertical_effect=-0x50000),
    scenario("ascending_eases_towards_ground", "contact", {"height": 0x140000}, flags=UP | 3, ground=0x200000),
    scenario("ascending_marks_obstacle_contact", "contact", {"height": 0x100000, "flags": UP | CONTACT | 3},
             flags=UP | 3, obstacle=0x280000),
    scenario("grounded_car_uses_obstacle_height", "contact", {"height": 0x280000}, height=0x300000, obstacle=0x280000),
    scenario("fall_resets_arc", "contact", {"bounces": 4, "arc": 0, "motion": 0, "flags": DOWN | 3},
             vertical_effect=-1, arc=0x1234, motion=17),
    scenario("crest_starts_two_bounce_fall", "contact", {"bounces": 2, "flags": DOWN | 3},
             distance=64, speed=0x70000, rows=((5, 0, 0), (2, 0, 0), (3, 0, 0))),
    scenario("ground_sample_without_crest", "contact", {"height": 0x200000, "offset": 0, "correction": 0},
             sampled=0x200000, offset=7, correction=9),
    scenario("ramp_rises_by_minimum_step", "recover", {"ramp_height": 0x4000, "visual_hold": 0},
             ramp=2, speed=0x10000),
    scenario("ramp_decays_to_zero", "recover", {"ramp_height": 0, "visual_hold": 0x12}, ramp_height=0x3000),
    scenario("recovery_sets_delay_and_cue", "recover", {"delay": 0x4f, "remaining": 0x400000, "speed": 0,
             "drag": 0, "steering": 0, "pending_speed": -1, "boost": 0}, live=RECOVER | 3, flags=RECOVER | 3, cue=0x684de),
    scenario("recovery_scan_wraps_track", "recover", {"delay": 0x4f, "remaining": 0xc00000},
             live=RECOVER | 3, distance=6*64, rows=((0, 2, 0), *((0, 0, 0),)*6, (0, 2, 0)), cue=0x684de),
    scenario("recovery_moves_in_fixed_point", "recover", {"distance": 3, "distance_fraction": 0xf0000000,
             "remaining": 0x3c1000, "lateral": -2, "cycle": 0, "blink": 0xffff}, live=RECOVER | 3,
             flags=RECOVER | 3, previous=RECOVER | 3, delay=-1, remaining=0x400000, cycle=7,
             rows=((0, 0, -30),), delta=2),
    scenario("recovery_completes_near_target", "recover", {"flags": CONTACT | 3, "blink": 0, "delay": 0xffff},
             live=RECOVER | OFFSET | 3, expected_live=RECOVER | OFFSET | CONTACT | 3,
             flags=RECOVER | OFFSET | 3, previous=RECOVER | OFFSET | 3, blink=1),
    scenario("recovery_waits_while_airborne", "recover", {"distance": 0, "remaining": 0x400000, "speed": 0},
             live=RECOVER | DOWN | 3, flags=RECOVER | DOWN | 3, previous=RECOVER | 3, remaining=0x400000),
    scenario("prepare_sets_grounded_defaults", "prepare", {"bounces": 3, "flags": DOWN | 3}),
    scenario("prepare_keeps_existing_flight", "prepare", {"bounces": 2, "flags": UP | 3}, live=UP | 3, flags=UP | 3),
    scenario("ascending_arc_updates_offset", "air", {"offset": 0xc000, "arc": 0x8000, "surface_id": 0},
             live=UP | 3, flags=UP | 3, arc=0x10000, arc_initial=0x20000, resume=AFTER_STEER),
    scenario("ascending_arc_sets_visual_hold", "air", {"arc": 0x30000, "visual_hold": 0x12},
             live=UP | 3, flags=UP | 3, arc=0x38000, arc_initial=0x40000, resume=AFTER_STEER),
    scenario("ascending_apex_routes_to_recovery_steering", "air", {"arc": 0, "flags": DOWN | RECOVER | 3},
             live=UP | RECOVER | 3, flags=UP | RECOVER | 3, arc=0x2000, arc_initial=0x20000, resume=STEER),
    scenario("descending_arc_updates_correction", "air", {"correction": 0x4000, "arc": 0x18000, "visual_hold": 0},
             live=DOWN | 3, flags=DOWN | 3, arc=0x10000, resume=AFTER_STEER),
    scenario("landing_bounces", "air", {"height": 0x100002, "offset": 0, "correction": 0,
             "arc": 0xc0000, "arc_initial": 0xc0000, "flags": UP | 3, "effect": 0x27, "effect_pan": 0xc34},
             live=DOWN | CONTACT | 3, expected_live=CONTACT | 3, flags=DOWN | CONTACT | 3,
             offset=5, correction=3, arc=0x200000, resume=AFTER_STEER),
    scenario("final_ramp_landing_resumes_speed", "air", {"bounces": 0, "animation": 72, "flags": CONTACT | PLAYER},
             live=DOWN | CONTACT | PLAYER, expected_live=CONTACT | PLAYER, flags=DOWN | CONTACT | PLAYER,
             ramp=1, arc=0x100000, cue=0x684f0),
    scenario("launch_halves_speed_and_queues_cue", "air", {"speed": 0x20000, "drag": 0x800, "arc": 0x100000,
             "animation": 64, "flags": UP | 3}, live=LAUNCH | 3, expected_live=LAUNCH | UP | 3, cue=0x684ec),
    scenario("low_launch_keeps_speed", "air", {"speed": 0x40000, "arc": 0x80000, "flags": UP | 3},
             live=LOW | 3, expected_live=LOW | UP | 3),
    scenario("ramp_launch_uses_matching_slot", "air", {"arc": 0x120000, "effect": 0x26},
             live=RAMP | 3, expected_live=RAMP | UP | 3, speed=0x20000, mode=0, slot_timer=1),
    scenario("ramp_launch_uses_alternate_slot_factor", "air", {"arc": 0x900000, "effect": 0x26},
             live=RAMP | 3, expected_live=RAMP | UP | 3, speed=0x20000, mode=0, slot_timer=1, slot_delta=1),
    scenario("animation_saturates", "air", {"animation": 0xc00}, animation=0xbf0),
    scenario("surface_tick_continues", "counter", {"surface_ticks": 14},
             flags=SURFACE | 3, previous=SURFACE | 3, surface_ticks=13),
    scenario("surface_tick_resets", "counter", {"surface_ticks": 0}, flags=SURFACE | 3, surface_ticks=13),
    scenario("integrate_positive_height", "integrate", {"height": 0x130000}, height_rate=0x10000, delta=3),
    scenario("integrate_clamps_below_zero", "integrate", {"height": 0}, height=10, height_rate=-6, delta=2),
)


def fixture_row(header, rows, car):
    track = bytearray(8 * 14)
    for i, (height, surface, lateral) in enumerate(rows):
        struct.pack_into("<h", track, i * 14 + 2, height)
        struct.pack_into("<H", track, i * 14 + 6, surface)
        struct.pack_into("<H", track, i * 14 + 12, lateral & 0xffff)
    record = bytearray(CAR_SIZE)
    for name, value in car.items():
        offset, fmt = FIELDS[name]
        struct.pack_into("<" + fmt, record, offset, value & (0xffff if fmt == "H" else 0xffffffff))
    return INPUT_HEADER.pack(*header) + track + record


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    symbols = {"height_" + stage: hook[0] for stage, hook in zip(STAGES, HOOKS)}
    symbols["height_shutdown"] = 0x22b1b
    pad = -layout.file_backed_bytes % 4
    payload, entries = assemble("road_height_contract_probe.S", "height-probe", output,
                                layout.file_backed_bytes + pad, symbols)
    probe_file = len(source) + pad
    hook = layout.data_file_offset + 0x501c7
    edits = [(hook, "e8af030000", branch(b"\xe8", hook, probe_file + entries["height_seed"]))]
    for offset, before, destination in CAPTURES:
        at = layout.data_file_offset + offset
        jump = branch(b"\xe9", at, probe_file + entries["height_capture_" + destination])
        edits.append((at, before, jump + "90" * (len(before) // 2 - 5)))
    patched, edits = patch_road(source, layout, edits)
    binary, append = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    return binary, {"append": append, "hooks": edits}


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
        road = build_height(road, output / "height-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    fixture = b"".join(fixture_row(header, rows, car) for _, header, rows, car, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("HEIGHT.IN", fixture),))
    trace = work / "HEIGHT.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, rows, car, expected) in enumerate(CASES):
        observed = data[i * OUTPUT_SIZE:(i + 1) * OUTPUT_SIZE]
        actual = None
        if len(observed) == OUTPUT_SIZE:
            resume, flags, cue = OUTPUT_HEADER.unpack_from(observed)
            actual = {"resume": resume, "live_flags": flags, "cue": cue}
            for field, (offset, fmt) in FIELDS.items():
                actual[field], = struct.unpack_from("<" + fmt, observed, OUTPUT_HEADER.size + offset)
        normalized = {key: value & (0xffff if FIELDS.get(key, (0, "I"))[1] == "H" else 0xffffffff)
                      for key, value in expected.items()}
        results[name] = {"stage": STAGES[header[0]], "header": header, "rows": rows, "car": car,
                         "expected": normalized, "actual": actual,
                         "passed": actual is not None and all(actual[k] == value for k, value in normalized.items())}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * OUTPUT_SIZE and all(row["passed"] for row in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "height_build": build_report, "reference_sha256": ROAD_SHA256,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    destination = output / "height-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD height DOSBox check failed; see {destination}")
    print(f"{len(results)} height cases passed ({args.implementation}); {destination}")


if __name__ == "__main__":
    main()
