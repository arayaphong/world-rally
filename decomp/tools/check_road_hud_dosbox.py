#!/usr/bin/env python3
"""Check the ROAD player HUD publisher and its continuation in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_hud import ENTRY, build as build_hud
from build_road_surface import append_payload
from build_road_timers import ICON_ENTRY
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
REGISTERS = struct.Struct("<iIIiI")
HUD = struct.Struct("<HHIiHIII")
CAR_SIZE = 0x148
RECORD_SIZE = REGISTERS.size + HUD.size + CAR_SIZE
FIELDS = {
    "speed": (0x2c, "I"), "drag": (0x40, "I"), "lap": (0xa2, "H"), "lap_status": (0xa4, "H"),
    "distance": (0xc8, "I"), "total_time": (0xd4, "I"), "lap_time": (0xd8, "I"), "best_time": (0xe0, "I"),
}
BASE_CAR = {"speed": 14568, "drag": 500, "lap": 1, "lap_status": 0x0520, "distance": 200,
            "total_time": 100, "lap_time": 25, "best_time": 50}
INITIAL_HUD = (0x6666, 0x7777, 0x87654321, -191, 0x5a3c, 0xaaaaaaaa, 0xbbbbbbbb, 0xcccccccc)
INITIAL_REGISTERS = (0x10203040, 0x11223344, 0x12345678, 0x23456789)


def scenario(name, quotient=4, remainder=0, *, live=2, **fields):
    car = {**BASE_CAR, **fields}
    registers = (*INITIAL_REGISTERS, live)
    hud = INITIAL_HUD
    if live & 2:
        registers = (quotient, 0xdbd, INITIAL_REGISTERS[2], remainder, live)
        hud = (car["lap"], car["lap_status"] >> 8, car["distance"], quotient, INITIAL_HUD[4],
               car["total_time"], car["lap_time"], car["best_time"])
    return name, live, car, registers, hud


CASES = (
    scenario("plan_example_lap_one"),
    scenario("idle", 0, lap=0, lap_status=0x00ff, speed=0, drag=0, distance=0,
             total_time=0, lap_time=0, best_time=0),
    scenario("ai_with_no_flags_leaves_player_hud_alone", live=0),
    scenario("ai_with_motion_and_accelerator_flags_skips_hud", live=0x20000001),
    scenario("player_bit_with_other_live_flags", live=0x88080003),
    scenario("lap_counter_and_timing_at_finish", lap=5, distance=0x8000, total_time=504, lap_time=0, best_time=212),
    scenario("unsigned_lap_status_and_raw_counter_bits", lap=0xffff, lap_status=0xff7f, distance=0xffffffff,
             total_time=0x80000000, lap_time=0xffffffff, best_time=0x7fffffff),
    scenario("below_positive_division_boundary", 0, 3516, speed=4016),
    scenario("at_positive_division_boundary", 1, 0, speed=4017),
    scenario("above_positive_division_boundary", 1, 1, speed=4018),
    scenario("below_negative_magnitude_boundary", 0, -3516, speed=500, drag=4016),
    scenario("at_negative_division_boundary", -1, 0, speed=500, drag=4017),
    scenario("above_negative_magnitude_boundary", -1, -1, speed=500, drag=4018),
    scenario("maximum_signed_net_speed", 610600, 3447, speed=0x7fffffff, drag=0),
    scenario("minimum_signed_net_speed", -610600, -3448, speed=0x80000000, drag=0),
    scenario("positive_difference_wraps_negative", -610600, -3448, speed=0x7fffffff, drag=0xffffffff),
    scenario("negative_difference_wraps_positive", 610600, 3447, speed=0x80000000, drag=1),
    scenario("equal_large_raw_values_cancel", 0, speed=0xffffffff, drag=0xffffffff),
)


def car_bytes(car):
    data = bytearray(CAR_SIZE)
    for name, value in car.items():
        offset, fmt = FIELDS[name]
        struct.pack_into("<" + fmt, data, offset, value)
    return data


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_hud_probe.S", "hud-probe", output, layout.file_backed_bytes + padding,
                                {"hud_entry": ENTRY, "hud_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    icon_opcode = "e9" if layout.image[ICON_ENTRY] == 0xe9 else "8b"
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, len(source) + padding + symbols["hud_probe"])),
        (layout.data_file_offset + ICON_ENTRY, icon_opcode, "c3"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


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
        road = build_hud(road, output / "hud-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(struct.pack("<I", live) + HUD.pack(*INITIAL_HUD) + car_bytes(car)
                      for _, live, car, _, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("HUD.IN", inputs),))
    trace = work / "HUD.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, live, car, expected_registers, expected_hud) in enumerate(CASES):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual = {}
        if len(row) == RECORD_SIZE:
            actual = {"registers": REGISTERS.unpack_from(row), "hud": HUD.unpack_from(row, REGISTERS.size),
                      "car_unchanged": row[REGISTERS.size + HUD.size:] == car_bytes(car)}
        expected = {"registers": expected_registers, "hud": expected_hud, "car_unchanged": True}
        results[name] = {"live_flags": live, "car": car, "expected": expected, "actual": actual,
                         "passed": actual == expected}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "hud_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "initial_hud": INITIAL_HUD,
              "register_order": ["eax", "ebx", "ecx", "edx", "ebp"],
              "hud_order": ["lap", "lap_status", "distance", "speed", "rank", "total_time", "lap_time", "best_time"],
              "cases": results, "passed": passed}
    dest = output / "hud-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD HUD DOSBox check failed; see {dest}")
    print(f"{len(results)} HUD cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
