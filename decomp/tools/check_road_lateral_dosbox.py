#!/usr/bin/env python3
"""Check the ROAD lateral motion and curve compensation in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_lateral import ENTRY, RESUME, build as build_lateral
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
INPUT_HEADER = struct.Struct("<6I")
OUTPUT_HEADER = struct.Struct("<iiiIIIiii")
HISTORY = struct.Struct("<20i")
ROW = struct.Struct("<10xh2x")
CAR_SIZE = 0x148
RECORD_SIZE = OUTPUT_HEADER.size + HISTORY.size + CAR_SIZE
FIELDS = {
    "previous": (0, "I"), "curve": (0x10, "i"), "distance": (0x24, "I"),
    "lateral": (0x44, "i"), "fraction": (0x48, "I"), "steering": (0x4c, "i"),
    "force": (0x74, "i"), "adjustment": (0x8c, "i"), "stored": (0xcc, "I"),
}
BASE_CAR = {"previous": 10, "distance": 10, "lateral": 10, "curve": 0x123456, "stored": 1}
SEED_HISTORY = tuple(range(1, 21))


def scenario(name, expected, *, live=1, delta=1, angles=(0, 0, 0, 0), scale=3, camera=5, **car):
    values = {**BASE_CAR, **car}
    header = (live, delta, scale, 9, camera & 0xffffffff, 0xbeef)
    checks = {"ebp": live, "edx": 800, **expected}
    return name, header, angles, values, checks


CASES = (
    scenario("unchanged_on_straight", {"lateral": 10, "fraction": 0, "curve": 0, "edi": 0x6850c}),
    scenario("positive_fraction_carries", {"lateral": 11, "fraction": 0x60000000, "curve": 0},
             steering=0x8000, fraction=0xe0000000),
    scenario("negative_fraction_changes_integer", {"lateral": 9, "fraction": 0xa0000000},
             steering=-0x8000, fraction=0x20000000),
    scenario("negative_fraction_carry_cancels_integer", {"lateral": 10, "fraction": 0x60000000},
             steering=-0x8000, fraction=0xe0000000),
    scenario("combined_steering_terms_and_delta", {"lateral": 11, "fraction": 0},
             delta=2, force=0x10000, steering=-0x4000, adjustment=-0x4000),
    scenario("positive_curve_subtracts_whole_units", {"curve": 0xa0000, "lateral": 0},
             distance=20, angles=(0, -256, 0, 0)),
    scenario("negative_curve_adds_whole_units", {"curve": -0xa0000, "lateral": 20},
             distance=20, angles=(0, 256, 0, 0)),
    scenario("curve_fraction_borrows_from_position", {"curve": 0x8000, "lateral": 9, "fraction": 0xa0000000},
             distance=42, fraction=0x20000000, angles=(0, -4, 0, 0)),
    scenario("curve_fraction_without_borrow", {"curve": 0x8000, "lateral": 10, "fraction": 0x60000000},
             distance=42, fraction=0xe0000000, angles=(0, -4, 0, 0)),
    scenario("negative_curve_fraction", {"curve": -0x8000, "lateral": 11, "fraction": 0x60000000},
             distance=42, fraction=0xe0000000, angles=(0, 4, 0, 0)),
    scenario("stored_motion_bit_only_subtracts_curve", {"curve": 0x10000, "lateral": 9},
             live=0, distance=11, steering=0x10000, angles=(0, -256, 0, 0)),
    scenario("live_motion_bit_only_adds_steering", {"curve": 0x10000, "lateral": 11},
             stored=0, distance=11, steering=0x10000, angles=(0, -256, 0, 0)),
    scenario("negative_headings_use_arithmetic_shift", {"curve": 0x400, "ecx": 1},
             distance=11, angles=(0, -1, 0, 0)),
    scenario("positive_half_turn_wraps", {"curve": -0x168000}, distance=11, angles=(0, -5760, 0, 0)),
    scenario("negative_half_turn_wraps", {"curve": 0x168000}, distance=11, angles=(0, 5760, 0, 0)),
    scenario("heading_just_below_full_turn", {"curve": -0x400}, distance=11, angles=(0, -11516, 0, 0)),
    scenario("first_span_uses_original_mask", {"curve": 0x1b000, "lateral": 8, "fraction": 0x50000000,
             "edi": 0x6851a, "ecx": 20}, previous=32, distance=120, angles=(0, -4, -12, -12)),
    scenario("exact_span_uses_only_first_heading_pair", {"curve": 0x11000, "edi": 0x6850c, "ecx": 68},
             previous=32, distance=100, angles=(0, -4, -12, -12)),
    scenario("three_spans_accumulate_heading_differences", {"curve": 0x40000, "lateral": 6,
             "edi": 0x68528, "ecx": 21}, previous=63, distance=213, angles=(0, -4, -12, -24)),
    scenario("track_wrap_uses_first_row_again", {"curve": 0x400, "edi": 0x6850c, "ecx": 7},
             previous=250, distance=3, angles=(0, -4, -8, -12)),
    scenario("zero_ticks_still_accounts_for_passed_track", {"curve": 0x10000, "lateral": 9},
             delta=0, distance=11, steering=0x10000, angles=(0, -256, 0, 0)),
    scenario("clamps_below_left_boundary", {"lateral": -800, "fraction": 0}, lateral=-801, fraction=3),
    scenario("clamps_at_left_boundary", {"lateral": -800, "fraction": 0}, lateral=-800, fraction=3),
    scenario("clamps_above_right_boundary", {"lateral": 800, "fraction": 0}, lateral=801, fraction=3),
    scenario("clamps_at_right_boundary", {"lateral": 800, "fraction": 0}, lateral=800, fraction=3),
    scenario("position_just_inside_boundaries_keeps_fraction", {"lateral": 799, "fraction": 3},
             lateral=799, fraction=3),
    scenario("player_history_shifts_and_camera_eases", {"history": (*range(2, 13), 0x8000),
             "yaw": 45, "camera": -3, "reset": 0, "eax": -10, "ebx": -8, "ecx": 0},
             live=2, steering=0x8000),
    scenario("three_ticks_interpolate_player_history", {"history": (*range(4, 13), 44, 72, 100),
             "yaw": 21, "camera": 4, "reset": 0}, live=2, delta=3, scale=1, camera=0, lateral=-9, steering=100),
    scenario("negative_interpolation_rounds_towards_zero", {"history": (*range(3, 13), 4, -4),
             "yaw": 9, "reset": 0}, live=2, delta=2, scale=0, steering=-4),
    scenario("camera_centres_using_clamped_lateral", {"lateral": -800, "fraction": 0, "camera": 400, "reset": 0},
             live=2, camera=0, lateral=-810, fraction=0xff),
    scenario("opponent_leaves_player_history_and_camera", {"history": SEED_HISTORY[:12],
             "yaw": 9, "camera": 5, "reset": 0xbeef}, live=0, steering=123),
)


def fixture(header, angles, values):
    car = bytearray(CAR_SIZE)
    for name, value in values.items():
        offset, fmt = FIELDS[name]
        struct.pack_into("<" + fmt.upper(), car, offset, value & 0xffffffff)
    track = b"".join(ROW.pack(heading) for heading in angles)
    return INPUT_HEADER.pack(*header) + track + HISTORY.pack(*SEED_HISTORY) + car


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_lateral_probe.S", "lateral-probe", output, layout.file_backed_bytes + padding,
                                {"lateral_entry": ENTRY, "lateral_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    resume = layout.data_file_offset + RESUME
    placed = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["lateral_probe"])),
        # Stop before the next block even if the integrated image jumps to C there.
        (resume, "e9" if layout.image[RESUME] == 0xe9 else "8b", "c3"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data):
    keys = ("eax", "ebx", "ecx", "edx", "ebp", "edi", "yaw", "camera", "reset")
    result = dict(zip(keys, OUTPUT_HEADER.unpack_from(data)))
    result["history"] = HISTORY.unpack_from(data, OUTPUT_HEADER.size)[:12]
    start = OUTPUT_HEADER.size + HISTORY.size
    result.update({name: struct.unpack_from("<" + fmt, data, start + offset)[0]
                   for name, (offset, fmt) in FIELDS.items()})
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
        road = build_lateral(road, output / "lateral-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, angles, car) for _, header, angles, car, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("LATERAL.IN", inputs),))
    trace = work / "LATERAL.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, angles, car, expected) in enumerate(CASES):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual = snapshot(row) if len(row) == RECORD_SIZE else None
        passed = actual is not None and all(actual[key] == value for key, value in expected.items())
        results[name] = {"header": header, "angles": angles, "car": car, "expected": expected, "actual": actual, "passed": passed}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "lateral_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "lateral-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD lateral DOSBox check failed; see {dest}")
    print(f"{len(results)} lateral cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
