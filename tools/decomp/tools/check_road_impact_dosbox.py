#!/usr/bin/env python3
"""Check the ROAD collision response and queued speed in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_impact import ENTRY, RESUME, build as build_impact
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
HEADER = struct.Struct("<3I")
CAR_SIZE = 0x148
RECORD_SIZE = HEADER.size + CAR_SIZE
FIELDS = {
    "speed": (0x2c, "i"), "drag": (0x40, "i"), "lateral": (0x44, "i"), "fraction": (0x48, "I"),
    "steering": (0x4c, "i"), "turn_limit": (0x54, "i"), "force": (0x74, "I"),
    "adjustment": (0x8c, "I"), "turn_ticks": (0x98, "H"), "target": (0xbc, "i"),
    "progress": (0xc0, "i"), "flags": (0xcc, "I"), "pending_contact": (0x100, "i"),
    "pending_speed": (0x104, "i"), "special_timer": (0x108, "I"), "protected_ticks": (0x11c, "h"),
}
RIGHT, LEFT, PLAYER, CAR, SURFACE = 0x400000, 0x200000, 2, 0x4000, 0x20000
CUE = 0x684ea
BASE_CAR = {"speed": 100, "drag": 9, "lateral": 100, "turn_limit": 1, "force": 9,
            "adjustment": 7, "turn_ticks": 5, "special_timer": 11,
            "pending_contact": -1, "pending_speed": -1, "flags": 1}
RESET_MOTION = {"force": 0, "adjustment": 0, "turn_ticks": 0, "special_timer": 0}
PUSH_RIGHT = {"target": 0x3c0000, "progress": 0x60000, "lateral": 106, **RESET_MOTION}
PUSH_LEFT = {"target": -0x3c0000, "progress": -0x60000, "lateral": 94, **RESET_MOTION}
HALF_SPEED = {"speed": 50, "drag": 5}


def scenario(name, expected, *, live=0, ticks=1, cue=0, **car):
    values = {**BASE_CAR, **car}
    checks = {"live": live, "cue": cue, "eax": -1, "pending_contact": -1,
              "pending_speed": -1, **expected}
    return name, (live, ticks, cue), values, checks


CASES = (
    scenario("idle_keeps_motion_and_speed", {"speed": 100, "drag": 9, "lateral": 100, "force": 9,
             "progress": 0, "target": 0, "flags": 1}),
    scenario("rightward_hit_halves_speed", {**PUSH_RIGHT, **HALF_SPEED, "flags": 1}, live=RIGHT, flags=RIGHT | 1),
    scenario("leftward_hit_halves_speed", {**PUSH_LEFT, **HALF_SPEED, "flags": 1}, live=LEFT, flags=LEFT | 1),
    scenario("both_directions_are_applied_in_order",
             {**PUSH_LEFT, "speed": 25, "drag": 3, "lateral": 100, "flags": 1},
             live=RIGHT | LEFT, flags=RIGHT | LEFT | 1),
    scenario("both_directions_keep_protected_speed",
             {**PUSH_LEFT, "speed": 100, "drag": 9, "lateral": 100, "flags": PLAYER | 1, "cue": CUE},
             live=RIGHT | LEFT | CAR, flags=RIGHT | LEFT | PLAYER | CAR | 1, protected_ticks=4),
    scenario("player_hit_overwrites_old_cue", {**PUSH_RIGHT, "cue": CUE, "flags": PLAYER | 1},
             live=RIGHT, cue=0x684ec, flags=RIGHT | PLAYER | 1),
    scenario("live_player_bit_alone_does_not_queue_cue", {**PUSH_RIGHT, "flags": 1},
             live=RIGHT | PLAYER, cue=0x684ec),
    scenario("protected_car_contact_keeps_speed_and_drag", {**PUSH_RIGHT, "speed": 100, "drag": 9},
             live=RIGHT | CAR, protected_ticks=1),
    scenario("protected_surface_hit_still_halves_speed", {**PUSH_RIGHT, **HALF_SPEED},
             live=RIGHT, protected_ticks=1),
    scenario("expired_protection_halves_speed", {**PUSH_RIGHT, **HALF_SPEED}, live=RIGHT | CAR, protected_ticks=-1),
    scenario("signed_halving_rounds_towards_positive", {**PUSH_RIGHT, "speed": -50, "drag": -4},
             live=RIGHT, speed=-101, drag=-9),
    scenario("surface_contact_fixes_negative_steering", {**PUSH_RIGHT, "steering": 0x10000},
             live=RIGHT | SURFACE, steering=-0x2000, turn_limit=0),
    scenario("surface_contact_fixes_positive_steering", {**PUSH_LEFT, "steering": -0x10000},
             live=LEFT | SURFACE, steering=0x2000, turn_limit=0),
    scenario("surface_contact_keeps_aligned_steering", {**PUSH_RIGHT, "steering": 0x2000},
             live=RIGHT | SURFACE, steering=0x2000, turn_limit=0),
    scenario("steering_ratio_uses_magnitude", {"target": -0x780000, "progress": -0xc0000,
             "lateral": 88, "steering": -0x10000}, live=LEFT, steering=-0x10000, turn_limit=0x40000),
    scenario("steering_ratio_keeps_fractional_quotient", {"target": 0x43ff80, "progress": 0x6ccc0, "lateral": 106,
             "fraction": 0xccc00000}, live=RIGHT, steering=1, turn_limit=30),
    scenario("negative_divisor_uses_signed_quotient", {"target": 0x1e0000, "progress": 0x30000, "lateral": 103},
             live=RIGHT, steering=0x10000, turn_limit=-0x80000),
    scenario("full_width_magnitude_caps_impulse", {"target": 0x1680000, "progress": 0x240000, "lateral": 136},
             live=RIGHT, steering=-0x80000000, turn_limit=0x20000),
    scenario("pending_contact_adds_force_and_is_consumed", {"target": 0xc333 * 240, **HALF_SPEED},
             live=RIGHT, pending_contact=0),
    scenario("pending_contact_caps_with_steering", {"target": -0x1680000, "progress": -0x240000, "lateral": 64},
             live=LEFT, pending_contact=0x80000, steering=0x10000, turn_limit=0x10000),
    scenario("two_ticks_accumulate_displacement", {"progress": 0xb6666, "lateral": 111, "fraction": 0x66660000},
             live=RIGHT, ticks=2),
    scenario("ongoing_rightward_impulse_carries_fraction", {"progress": 0x28ccd1, "lateral": 101,
             "fraction": 0x0ccc0000, "speed": 100, **RESET_MOTION},
             target=0x300000, progress=0x280005, fraction=0x40000000),
    scenario("ongoing_leftward_impulse_sign_extends_fraction", {"progress": -0x28ccd1, "lateral": 99,
             "fraction": 0x73340000, "speed": 100, **RESET_MOTION},
             target=-0x300000, progress=-0x280005, fraction=0x40000000),
    scenario("rightward_end_threshold_is_inclusive", {"target": 0, "progress": 0x2e0000, **RESET_MOTION},
             target=0x300000, progress=0x300000 - 145635, ticks=8),
    scenario("leftward_end_threshold_is_inclusive", {"target": 0, "progress": -0x2e0000, **RESET_MOTION},
             target=-0x300000, progress=-0x300000 + 145635),
    scenario("zero_ticks_still_applies_first_step", {"target": 0, "progress": 6553, "fraction": 6553 << 16},
             ticks=0, target=0x10000),
    scenario("clears_stored_contact_flags_even_without_live_hit", {"flags": 0x10000000 | PLAYER | 1,
             "speed": 100, "pending_contact": -1}, flags=RIGHT | LEFT | SURFACE | CAR | 0x10000000 | PLAYER | 1,
             pending_contact=0x80000),
    scenario("queued_speed_caps", {"speed": 0xa0000, "drag": 0, "eax": 0xa0000}, pending_speed=0xa1000),
    scenario("queued_speed_at_cap", {"speed": 0xa0000, "drag": 0, "eax": 0xa0000}, pending_speed=0xa0000),
    scenario("queued_speed_overrides_hit_reduction", {"speed": 123456, "drag": 0, "eax": 123456, **PUSH_RIGHT},
             live=RIGHT, pending_speed=123456),
    scenario("queued_zero_is_valid", {"speed": 0, "drag": 0, "eax": 0}, pending_speed=0),
    scenario("negative_queue_other_than_sentinel_is_preserved",
             {"speed": 100, "drag": 9, "pending_speed": -2, "eax": -2}, pending_speed=-2),
)


def fixture(header, values):
    car = bytearray(CAR_SIZE)
    for name, value in values.items():
        offset, fmt = FIELDS[name]
        mask = 0xffff if fmt.upper() == "H" else 0xffffffff
        struct.pack_into("<" + fmt.upper(), car, offset, value & mask)
    return HEADER.pack(*header) + car


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_impact_probe.S", "impact-probe", output, layout.file_backed_bytes + padding,
                                {"impact_entry": ENTRY, "impact_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    resume = layout.data_file_offset + RESUME
    placed = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["impact_probe"])),
        (resume, "837e2c007453", branch(b"\xe9", resume, placed + symbols["impact_capture"]) + "90"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data):
    eax, live, cue = struct.unpack_from("<iII", data)
    result = {name: struct.unpack_from("<" + fmt, data, HEADER.size + at)[0]
              for name, (at, fmt) in FIELDS.items()}
    return {**result, "eax": eax, "live": live, "cue": cue}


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
        road = build_impact(road, output / "impact-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, car) for _, header, car, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("IMPACT.IN", inputs),))
    trace = work / "IMPACT.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, car, expected) in enumerate(CASES):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual = snapshot(row) if len(row) == RECORD_SIZE else None
        passed = actual is not None and all(actual[key] == value for key, value in expected.items())
        results[name] = {"header": header, "car": car, "expected": expected, "actual": actual, "passed": passed}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "impact_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "impact-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD impact DOSBox check failed; see {dest}")
    print(f"{len(results)} impact cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
