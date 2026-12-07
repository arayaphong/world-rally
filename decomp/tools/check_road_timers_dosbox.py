#!/usr/bin/env python3
"""Check the ROAD race timers and transient flags in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_timers import (COMMAND_ENTRY, FLAGS_ENTRY, ICON_ENTRY, SPEED_ENTRY,
                               TARGET_ENTRY, build as build_timers)
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
INPUT_HEADER = struct.Struct("<18I")
OUTPUT_HEADER = struct.Struct("<IIIIIIiiIIIiiiI")
CAR_SIZE = 0x148
OBJECT_SIZE = 32
RECORD_SIZE = OUTPUT_HEADER.size + CAR_SIZE + 3 * OBJECT_SIZE
FIELDS = {
    "distance": (0x24, "I"), "distance_fraction": (0x28, "I"),
    "lateral": (0x44, "I"), "lateral_fraction": (0x48, "I"), "height": (0x60, "I"),
    "flags": (0xcc, "I"), "previous": (0xd0, "I"), "finish": (0xe4, "i"),
    "cooldown": (0x10c, "i"), "selector": (0x114, "i"),
    "boost": (0x118, "H"), "reverse": (0x11a, "H"), "protection": (0x11c, "H"),
}
STAGES = ("speed", "flags", "icon", "command", "target")
SEED_EAX = 0x11223344
REQUEST = 0x10000
ACCELERATE = 0x20000000
REVERSE = 0x08000000
BASE_CAR = {"finish": -1, "flags": REQUEST, "selector": -1}


def scenario(name, stage, expected, *, seat=0, live=3, delta=2, countdown=0, preview=0, fast=0, slow=0,
             target=0xffff, duration=0, scale=3, objects=(), **car):
    padded = (*objects, *((0, 0),) * (3 - len(objects)))
    header = (STAGES.index(stage), seat, live, delta, countdown, preview, fast, slow,
              target, duration, scale, len(objects), *(field for obj in padded for field in obj))
    return name, header, {**BASE_CAR, **car}, {"ebp": live, **expected}


MIX = {"distance": 100, "distance_fraction": 18, "lateral": 48, "lateral_fraction": 2, "height": 20}
CASES = (
    scenario("positive_start_timers_decrement", "speed", {"fast": 3, "slow": 1, "eax": 2}, fast=5, slow=3),
    scenario("start_timer_can_go_negative", "speed", {"fast": -1, "slow": -3},
             fast=1, slow=-3, countdown=-2),
    scenario("countdown_blocks_start_timer_updates", "speed", {"fast": 5, "slow": 3, "eax": SEED_EAX},
             fast=5, slow=3, countdown=1),
    scenario("ai_does_not_consume_preview_speed", "speed", {"preview": 0x11000, "fast": 5},
             live=1, fast=5, preview=0x11000),
    scenario("preview_below_minimum_is_kept", "speed", {"preview": 0xefff, "fast": 3},
             fast=5, preview=0xefff),
    scenario("preview_at_lower_boundary_loads_fast_timer", "speed", {"preview": 0, "fast": 200, "slow": 1},
             fast=5, slow=3, preview=0xf000),
    scenario("preview_at_upper_boundary_loads_fast_timer", "speed", {"preview": 0, "fast": 200, "slow": -1},
             slow=1, preview=0x12000),
    scenario("preview_above_upper_boundary_loads_slow_timer", "speed", {"preview": 0, "fast": 3, "slow": 200},
             fast=5, preview=0x12001),
    scenario("finished_car_loses_acceleration_in_both_flag_stores", "speed",
             {"flags": REQUEST, "ebp": 3}, live=ACCELERATE | 3, flags=ACCELERATE | REQUEST,
             finish=2, countdown=1),
    scenario("finished_car_with_motion_flag_clear_keeps_acceleration", "speed",
             {"flags": ACCELERATE | REQUEST}, live=ACCELERATE | 2, flags=ACCELERATE | REQUEST, finish=2),
    scenario("flags_cleanup_and_snapshot_are_separate", "flags", {"flags": 0xf7f77fff, "previous": 0xa5088003},
             live=0xa5088003, flags=0xffffffff),
    scenario("zero_cooldown_uses_selector_icon", "icon", {"cooldown": 0, "icon": 11, "eax": 11}, selector=2),
    scenario("negative_cooldown_uses_empty_icon", "icon", {"cooldown": -1, "icon": 8, "eax": 8}, cooldown=-1),
    scenario("active_cooldown_decrements_and_selects_mixed_icon", "icon",
             {"cooldown": 3, "icon": 12, "eax": 12, "ebx": 252}, cooldown=5, **MIX),
    scenario("cooldown_crosses_zero_and_preserves_upper_icon_bits", "icon",
             {"cooldown": -1, "icon": 12, "eax": 0x1234560c}, cooldown=1, selector=0x12345678, **MIX),
    scenario("cooldown_icon_uses_both_low_bytes", "icon", {"icon": 11, "ebx": 258}, cooldown=3,
             distance=86, scale=3),
    scenario("empty_post_command_clears_request", "command", {"flags": 0, "eax": SEED_EAX}),
    scenario("word_timers_wrap_and_nonpositive_timers_stay", "command",
             {"boost": 3, "reverse": 0xffff, "protection": 0x8000, "flags": 0},
             boost=5, reverse=1, protection=0x8000),
    scenario("protection_decrements_after_reverse_selection", "command",
             {"boost": 0, "reverse": 0, "protection": 4, "eax": 2, "flags": REVERSE},
             boost=2, reverse=2, protection=6, duration=7, target=1),
    scenario("targeted_car_is_excluded_from_reverse_flag", "command",
             {"flags": 0, "eax": 3, "ebx": 0x148, "edx": 0}, seat=3, duration=10, target=3),
    scenario("reverse_flag_is_added_to_other_car", "command", {"flags": REVERSE, "eax": 3},
             seat=3, duration=10, target=2),
    scenario("expired_target_does_not_add_reverse_flag", "command", {"flags": 0},
             duration=0xffff, target=1),
    scenario("objects_bounce_at_both_exact_edges", "command",
             {"positions": (1200, -400, 1245), "velocities": (-5, 5, -5), "ebx": 0x570f4},
             delta=1, objects=((1195, 5), (-395, -5), (1250, -5))),
    scenario("objects_cross_edges_and_keep_the_overshoot", "command",
             {"positions": (1204, -404, -400), "velocities": (-5, 5, 5)},
             delta=1, objects=((1199, 5), (-399, -5), (-405, 5))),
    scenario("lateral_position_wraps_as_a_signed_word", "command",
             {"positions": (-32765, 0, 0), "velocities": (5, 0, 0)}, delta=1,
             objects=((32766, 5),)),
    scenario("missing_target_leaves_timer_alone", "target", {"target": 0xffff, "duration": 120, "eax": SEED_EAX},
             duration=120),
    scenario("active_target_keeps_its_slot", "target", {"target": 1, "duration": 3, "eax": 2},
             target=1, duration=5),
    scenario("target_expires_exactly_at_zero", "target", {"target": 0xffff, "duration": 0}, target=1, duration=2),
    scenario("target_expiry_keeps_negative_word", "target", {"target": 0xffff, "duration": 0xffff},
             target=1, duration=1),
    scenario("target_expiry_uses_low_word_of_delta", "target", {"target": 1, "duration": 3, "eax": 0x10002},
             target=1, duration=5, delta=0x10002),
)


def fixture(header, car):
    data = bytearray(CAR_SIZE)
    for name, value in car.items():
        offset, fmt = FIELDS[name]
        mask = 0xffff if fmt == "H" else 0xffffffff
        struct.pack_into("<" + fmt.upper(), data, offset, value & mask)
    return INPUT_HEADER.pack(*(value & 0xffffffff for value in header)) + data


def build_fixture(road, output, target_entry):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    definitions = {"timers_speed": SPEED_ENTRY, "timers_flags": FLAGS_ENTRY,
                   "timers_icon": ICON_ENTRY, "timers_command": COMMAND_ENTRY,
                   "timers_target": target_entry, "timers_shutdown": SHUTDOWN}
    payload, symbols = assemble("road_timers_probe.S", "timers-probe", output,
                                layout.file_backed_bytes + padding, definitions)
    scene = layout.data_file_offset + SCENE_CALL
    placed = len(source) + padding
    edits = [(scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["timers_probe"]))]
    for offset, opcode in ((0x51177, "e9" if layout.image[0x51177] == 0xe9 else "0f"),
                           (0x51df2, "0f"), (0x530e5, "c7")):
        edits.append((layout.data_file_offset + offset, opcode, "c3"))
    patched, changes = patch_road(source, layout, edits)
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in changes:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": changes}


def snapshot(data):
    names = ("eax", "ebx", "ecx", "edx", "ebp", "preview", "fast", "slow", "target", "duration", "icon")
    values = OUTPUT_HEADER.unpack_from(data)
    result = dict(zip(names, values))
    result["velocities"] = values[11:14]
    result["count"] = values[14]
    result.update({name: struct.unpack_from("<" + fmt, data, OUTPUT_HEADER.size + offset)[0]
                   for name, (offset, fmt) in FIELDS.items()})
    start = OUTPUT_HEADER.size + CAR_SIZE + 2
    result["positions"] = tuple(struct.unpack_from("<h", data, start + i * OBJECT_SIZE)[0] for i in range(3))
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
    target_entry = TARGET_ENTRY
    if args.implementation == "c":
        road = build_timers(road, output / "timers-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
        target_entry = int(build_report["symbols"]["road_timers_target_abi"], 16)
    binary, patch = build_fixture(road, output, target_entry)
    inputs = b"".join(fixture(header, car) for _, header, car, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("TIMERS.IN", inputs),))
    trace = work / "TIMERS.OUT"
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
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "timers_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "timers-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD timers DOSBox check failed; see {dest}")
    print(f"{len(results)} timer cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
