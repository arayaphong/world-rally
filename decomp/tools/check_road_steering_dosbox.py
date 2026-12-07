#!/usr/bin/env python3
"""Check the four ROAD steering blocks and both steering update entry paths in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_steering import HOOKS, build as build_steering
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


CALL_SITE = 0x501c7
SHUTDOWN = 0x22b1b
CAPTURES = (
    (0x5077b, "0fb74f1e0fbae501"), (0x508f7, "66837f1200"),
    (0x50d58, "f7c50000900f"), (0x514e5, "83be0801000000"),
)
STAGES = dict(zip(("coefficients", "clamp", "decay", "update", "bypass"), range(5)))
PREAMBLE = struct.Struct("<5I")
CAR_SIZE = 0x10c
OUTPUT_SIZE = 4 + CAR_SIZE
ACCEL, LEFT, RIGHT = 0x20000000, 0x80000000, 0x40000000
SURFACE = 0x4d296
FIELDS = {
    "previous_surface": (0x14, "I"), "speed": (0x2c, "I"), "rate": (0x30, "I"),
    "base_speed": (0x34, "I"), "speed_limit": (0x3c, "I"), "drag": (0x40, "I"),
    "steering": (0x4c, "I"), "increment": (0x50, "I"), "base_turn_limit": (0x54, "I"),
    "base_increment": (0x58, "I"), "turn_limit": (0x5c, "I"), "force": (0x74, "I"),
    "adjustment": (0x8c, "I"), "target": (0x90, "I"), "timer": (0x94, "I"),
    "ticks": (0x98, "H"), "base_delay": (0x9a, "H"), "flags": (0xcc, "I"),
    "previous_flags": (0xd0, "I"), "effect": (0xf0, "I"), "special_timer": (0x108, "I"),
}
CAR = {
    "previous_surface": SURFACE, "speed": 0x40000, "rate": 0x1000, "base_speed": 0x80000,
    "speed_limit": 0x60000, "drag": 7, "steering": 10, "increment": 8, "base_turn_limit": 0x10000,
    "base_increment": 0x1000, "turn_limit": 40, "force": 12, "adjustment": 5, "target": 20,
    "timer": 0, "ticks": 1, "base_delay": 3, "flags": 3, "previous_flags": 0,
    "effect": 0x12345678, "special_timer": 0,
}
RESET = {"speed": 0x3fff9, "drag": 0, "force": 0, "ticks": 0}
NEW_DIRECTION = {**RESET, "adjustment": 0, "target": 15, "timer": 0x1e0000}


def case(name, stage, changes, *, live_flags=3, delta=1, delay_factor=0x10000, divisor=0x10000,
         expected_flags=None, **car):
    preamble = (STAGES[stage], live_flags, delta, delay_factor, divisor)
    before = {**CAR, **car}
    after = {**before, **changes}
    return name, preamble, before, after, live_flags if expected_flags is None else expected_flags


CASES = (
    case("coefficients_under_throttle", "coefficients", {"increment": 0x800, "turn_limit": 0x10000},
         live_flags=ACCEL | 3),
    case("coefficients_released", "coefficients", {"increment": 0x800, "turn_limit": 0x14000}),
    case("coefficients_limit_increment", "coefficients", {"increment": 0x1000, "turn_limit": 0x14000},
         speed=0x90000),
    case("coefficients_without_driver_flag", "coefficients", {"increment": 0x800}, live_flags=2),
    case("coefficients_negative_speed", "coefficients", {"increment": -0x800, "turn_limit": 0x10000},
         live_flags=ACCEL | 3, speed=-0x40000),
    case("clamp_drag_to_speed", "clamp", {"drag": 900}, speed=900, drag=1200),
    case("keep_drag_below_speed", "clamp", {}, speed=900, drag=700),
    case("clamp_signed_speed", "clamp", {"drag": -5}, speed=-5, drag=9),
    case("surface_change_clears_lateral_state", "decay",
         {"previous_surface": SURFACE, "timer": 0, "target": 0, "adjustment": 0},
         previous_surface=0x4d276, timer=0x20000),
    case("positive_lateral_timer", "decay", {"timer": 0x10000, "adjustment": 10}, timer=0x20000),
    case("positive_lateral_timer_clamps", "decay", {"timer": 0, "adjustment": 10}, timer=0x8000),
    case("negative_lateral_timer_clamps", "decay", {"timer": 0, "adjustment": 10}, timer=-0x8000),
    case("lateral_decay_fixed_step", "decay", {"adjustment": -0x1800}, adjustment=-0x3800, delta=4),
    case("lateral_decay_clamps", "decay", {"adjustment": 0}, adjustment=0x1100),
    case("stop_clears_only_steering", "update", {"steering": 0}, live_flags=LEFT | RIGHT | 3, speed=0),
    case("release_retains_positive_steering", "update", RESET),
    case("release_retains_negative_steering", "update", RESET, steering=-10),
    case("release_does_not_store_zero", "update", RESET, steering=-1),
    case("both_keys_clear_each_flag_word", "update", {**RESET, "flags": 0x80002},
         live_flags=LEFT | RIGHT | ACCEL | 3, flags=LEFT | RIGHT | 0x80002, expected_flags=ACCEL | 3),
    case("new_left", "update", {**NEW_DIRECTION, "steering": -6}, live_flags=LEFT | 3, delta=2),
    case("new_right", "update", {**NEW_DIRECTION, "steering": 26}, live_flags=RIGHT | 3, delta=2),
    case("new_turn_scales_lateral_timer", "update", {**NEW_DIRECTION, "steering": 18, "timer": 0xf00000},
         live_flags=RIGHT | 3, special_timer=1),
    case("held_right_below_delay", "update", {"ticks": 2}, live_flags=RIGHT | 3, previous_flags=RIGHT, steering=40),
    case("held_right_scales_delay_by_surface", "update", {"ticks": 3}, live_flags=RIGHT | 3,
         previous_flags=RIGHT, steering=40, ticks=2, delay_factor=0x18000),
    case("held_right_at_delay", "update", {"ticks": 3, "force": -40, "drag": 4103, "effect": 0},
         live_flags=RIGHT | 3, previous_flags=RIGHT, steering=40, ticks=2),
    case("held_left_caps_drag", "update", {"ticks": 3, "force": 40, "drag": 0x10000},
         live_flags=LEFT | 3, previous_flags=LEFT, steering=-40, ticks=2, drag=0xfff8),
    case("held_low_speed_resets_drag", "update", {**RESET, "speed": 0x37ff8},
         live_flags=RIGHT | 3, previous_flags=RIGHT, steering=40, speed=0x37fff),
    case("exact_turn_limit_resets_drag", "update", {**RESET, "steering": 40},
         live_flags=RIGHT | 3, previous_flags=RIGHT, steering=32),
    case("held_turn_uses_unsigned_rate_numerator", "update", {"ticks": 3, "force": -40, "drag": 0x20007, "effect": 0},
         live_flags=RIGHT | 3, previous_flags=RIGHT, steering=40, speed=0x100000, rate=0x80000000,
         divisor=0x40000000, ticks=2),
    case("bypass_can_steer_at_zero", "bypass", {**NEW_DIRECTION, "speed": -7, "steering": 18},
         live_flags=RIGHT | 3, speed=0),
)


def car_bytes(values):
    data = bytearray(CAR_SIZE)
    for name, value in values.items():
        at, fmt = FIELDS[name]
        mask = 0xffff if fmt == "H" else 0xffffffff
        struct.pack_into("<" + fmt, data, at, value & mask)
    return bytes(data)


def snapshot(data):
    flags, = struct.unpack_from("<I", data)
    values = {name: struct.unpack_from("<" + fmt, data, at + 4)[0] for name, (at, fmt) in FIELDS.items()}
    return {"live_flags": flags, **values}


def build_fixture(road, output):
    reference = road.read_bytes()
    layout = load_le(reference)
    definitions = {"steering_" + stage: hook[0] for stage, hook in zip(STAGES, HOOKS)}
    definitions["steering_shutdown"] = SHUTDOWN
    payload, symbols = assemble("road_steering_contract_probe.S", "steering-probe", output,
                                layout.file_backed_bytes, definitions)
    call = layout.data_file_offset + CALL_SITE
    hooks = [(call, "e8af030000", branch(b"\xe8", call, len(reference) + symbols["steering_seed"]))]
    for offset, before in CAPTURES:
        source = layout.data_file_offset + offset
        jump = branch(b"\xe9", source, len(reference) + symbols["steering_capture"])
        hooks.append((source, before, jump + "90" * (len(before) // 2 - 5)))
    patched, edits = patch_road(reference, layout, hooks)
    binary, append_report = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    return binary, {"append": append_report, "hooks": edits}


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
        road = build_steering(road, output / "steering-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    fixture = b"".join(PREAMBLE.pack(*header) + car_bytes(before) for _, header, before, _, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("STEERING.IN", fixture),))
    trace = work / "STEERING.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    stages = tuple(STAGES)
    for i, (name, header, before, after, flags) in enumerate(CASES):
        expected = struct.pack("<I", flags) + car_bytes(after)
        observed = data[i * OUTPUT_SIZE:(i + 1) * OUTPUT_SIZE]
        actual = snapshot(observed) if len(observed) == OUTPUT_SIZE else None
        results[name] = {"stage": stages[header[0]], "delta": header[2], "delay_factor": header[3], "divisor": header[4],
                         "inputs": {"live_flags": header[1], **before}, "expected": snapshot(expected),
                         "actual": actual, "passed": observed == expected}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * OUTPUT_SIZE and all(row["passed"] for row in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "steering_build": build_report, "reference_sha256": ROAD_SHA256,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    destination = output / "steering-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD steering DOSBox check failed; see {destination}")
    print(f"{len(results)} steering cases passed ({args.implementation}); {destination}")


if __name__ == "__main__":
    main()
