#!/usr/bin/env python3
"""Check the ROAD longitudinal distance update in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_distance import ENTRY, RESUME, build as build_distance
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
HEADER = struct.Struct("<5I")
CAR_SIZE = 0x148
RECORD_SIZE = HEADER.size + CAR_SIZE
FIELDS = {
    "curve": (0x10, "I"), "distance": (0x24, "I"), "fraction": (0x28, "I"),
    "speed": (0x2c, "I"), "limit": (0x3c, "I"), "drag": (0x40, "I"),
    "steering": (0x4c, "I"), "turn_force": (0x74, "I"), "lateral_adjustment": (0x8c, "I"),
    "travel": (0xc8, "I"),
}
BASE_CAR = {"distance": 100, "fraction": 0, "speed": 0x18000, "limit": 0x30000, "travel": 10}


def scenario(name, expected_distance, expected_fraction, expected_travel, *, live=0, ticks=1, ranked=False, ahead=0,
             last=0, ebx=0, ecx=None, edx=0, **car):
    fields = {**BASE_CAR, **car}
    inputs = (live, ticks, int(ranked), ahead & 0xffffffff, last & 0xffffffff)
    checks = {"distance": expected_distance, "fraction": expected_fraction,
              "travel": expected_travel, "eax": expected_travel,
              "ebx": ebx, "ecx": ticks if ecx is None else ecx, "edx": edx, "live": live}
    return name, inputs, fields, checks


CASES = (
    scenario("stopped_car_preserves_distance", 100, 0xe0000000, 10, speed=0, fraction=0xe0000000),
    scenario("half_unit_fraction_is_retained", 101, 0x80000000, 11, ebx=1),
    scenario("fraction_carry_moves_position_only", 102, 0x60000000, 11, fraction=0xe0000000, ebx=1),
    scenario("exact_unsigned_fraction_wrap", 102, 0, 11, fraction=0x80000000, ebx=1),
    scenario("two_ticks_at_constant_speed", 103, 0, 13, ticks=2, ebx=3),
    scenario("zero_ticks_no_travel", 100, 0, 10, ticks=0),
    scenario("rolling_drag_reduces_net_speed", 101, 0x40000000, 11, drag=0x4000, ebx=1),
    scenario("drag_can_cancel_speed", 100, 0, 10, drag=0x18000),
    scenario("negative_net_speed_clamps_to_zero", 100, 0, 10, drag=0x28000, edx=-1),
    scenario("curve_reduces_travel", 101, 0x40000000, 11, curve=0x80000, ebx=1),
    scenario("subtracts_steering_terms_scaled_by_ticks", 102, 0xc0000000, 12, ticks=2, ebx=2,
             turn_force=0x10000, lateral_adjustment=0x20000, steering=0x10000),
    scenario("steering_compensates_curve", 103, 0, 13, ticks=2, ebx=3, curve=0x80000,
             turn_force=0x10000, lateral_adjustment=0x20000, steering=0x10000),
    scenario("curve_penalty_uses_integer_net_speed", 100, 0xffff0000, 10, speed=0xffff, curve=0x400000),
    scenario("penalty_can_clamp_travel_to_zero", 100, 0x20000000, 10, curve=0x400000, fraction=0x20000000),
    scenario("penalty_product_discards_high_dword", 132, 0, 42, speed=0x200000, curve=0x10000000, ebx=32),
    scenario("speed_delta_low_dword_can_be_zero", 100, 0, 10, speed=0x40000000, ticks=4, edx=1),
    scenario("negative_wrapped_travel_clamps_to_zero", 100, 0, 10, speed=0x7fff0000, ticks=2),
    scenario("position_and_counter_wrap_independently", 1, 0x60000000, 0,
             distance=0xffffffff, fraction=0xe0000000, travel=0xffffffff, ebx=1),
    scenario("rank_adjustment_requires_eligible_flag", 101, 0x80000000, 11,
             ranked=True, ahead=144, last=80, limit=0, ebx=1),
    scenario("rank_adjustment_requires_car_in_tail_slot", 101, 0x80000000, 11,
             live=1, ahead=144, last=80, limit=0, ebx=1),
    scenario("rank_gap_adds_fraction_after_base_calculation", 102, 0x64000000, 11,
             live=1, ranked=True, ahead=144, last=80, fraction=0xe0000000, ebx=1, ecx=0x400),
    scenario("negative_rank_gap_clamps_to_zero", 101, 0x80000000, 11,
             live=1, ranked=True, ahead=80, last=81, ebx=1, ecx=0),
    scenario("zero_rank_gap_adds_no_distance", 101, 0x80000000, 11,
             live=1, ranked=True, ahead=80, last=80, ebx=1, ecx=0),
    scenario("rank_gap_is_limited_to_0x680", 102, 0x50000000, 12,
             live=1, ranked=True, ahead=2100, last=100, limit=0x18000, ebx=2, ecx=0xd000),
    scenario("rank_product_uses_full_width_and_exact_cap", 102, 0xd0000000, 12,
             live=1, ranked=True, ahead=0x680, last=0, speed=0x20000, limit=0x20000, ebx=2, ecx=0xd000),
    scenario("rank_division_preserves_signed_remainder", 101, 0x230000, 11,
             live=1, ranked=True, ahead=3, last=0, speed=0x10003, ebx=1, ecx=32, edx=288),
    scenario("rank_adjustment_applies_after_net_speed_clamp", 100, 0x04000000, 10,
             live=1, ranked=True, ahead=32, last=0, speed=0x10000, drag=0x10000, limit=0x10000, ecx=0x400),
    scenario("rank_adjustment_with_zero_ticks", 100, 0x04000000, 10,
             live=1, ranked=True, ticks=0, ahead=32, last=0, speed=0x10000, limit=0x10000, ecx=0x400),
    scenario("signed_rank_divisor_can_yield_negative_advance", 99, 0xfc000000, 9,
             live=1, ranked=True, ticks=0, ahead=32, last=0, speed=0x10000, limit=-0x10000, ebx=-1, ecx=-0x400),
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
    payload, symbols = assemble("road_distance_probe.S", "distance-probe", output, layout.file_backed_bytes + padding,
                                {"distance_entry": ENTRY, "distance_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    resume = layout.data_file_offset + RESUME
    placed = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["distance_probe"])),
        # Turn the first instruction into RET while leaving its LE fixup at +1 intact.
        (resume, "a1", "c3"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data):
    eax, ebx, ecx, edx, live = struct.unpack_from("<IiiiI", data)
    result = {name: struct.unpack_from("<" + fmt, data, HEADER.size + at)[0]
              for name, (at, fmt) in FIELDS.items()}
    return {**result, "eax": eax, "ebx": ebx, "ecx": ecx, "edx": edx, "live": live}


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
        road = build_distance(road, output / "distance-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, car) for _, header, car, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("DISTANCE.IN", inputs),))
    trace = work / "DISTANCE.OUT"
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
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "distance_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "distance-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD distance DOSBox check failed; see {dest}")
    print(f"{len(results)} distance cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
