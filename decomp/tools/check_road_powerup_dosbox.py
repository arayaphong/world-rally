#!/usr/bin/env python3
"""Check the ROAD car power-up dispatch in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_powerup import ENTRY, RESUME, build as build_powerup
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
INPUT_HEADER = OUTPUT_HEADER = struct.Struct("<7I")
OBJECT = struct.Struct("<3HI2BIHHIIHH")
CAR_SIZE = 0x148
CARS = 8
OBJECT_COUNT = 256
CAR_TABLE = 0x4f698
OBJECT_BYTES = OBJECT_COUNT * OBJECT.size
RECORD_SIZE = OUTPUT_HEADER.size + CARS * CAR_SIZE + OBJECT_BYTES
FIELDS = {
    "distance": (0x24, "I"), "speed": (0x2c, "I"), "lateral": (0x44, "i"),
    "height": (0x60, "I"), "ground": (0x70, "I"), "offset": (0x78, "I"), "correction": (0x7c, "I"),
    "flags": (0xcc, "I"), "cooldown": (0x10c, "i"), "selector": (0x114, "i"),
    "boost": (0x118, "H"), "protection": (0x11c, "H"),
    "sound": (0x124, "H"), "pitch": (0x126, "H"), "pan": (0x128, "H"), "level": (0x12a, "H"),
}
OBJECT_FIELDS = ("id", "lateral", "height", "distance", "type", "parameter", "motion",
                 "half", "aim", "target_car", "gap", "launch_height", "tail")
ACTIVE = 0x10000
CUE = {"sound": 0x33, "pitch": 0x116, "pan": 0, "level": 0x37}
QUIET = {"sound": 0xbeef, "pitch": 0xbeef, "pan": 0xbeef, "level": 0xbeef}
BASE_CAR = {"distance": 500, "speed": 0x60000, "lateral": 20, "height": 5 << 16, "ground": 16 << 16,
            "offset": 1 << 16, "correction": 2 << 16, "flags": ACTIVE, **QUIET}
DEFAULT_CAR = {"distance": 0, "selector": -1}


def thing(distance=0, *, id=12, lateral=400, type=0):
    return OBJECT.pack(id, lateral, 0, distance, type, 0, 0, 0, 0, 0, 0, 0, 0)


END = thing(0xffffffff, id=0xffff, lateral=0)
EMPTY = (END, END)
NONEMPTY = (thing(100), thing(800), END, thing(900), END)
FULL = (*[thing(i) for i in range(254)], END, END)
PARTIAL = (*[thing(i) for i in range(252)], END, END)


def scenario(name, selector, expected, *, live=2, seat=0, scheduled=0xffff, timer=0, bursts=0,
             pool=EMPTY, opponents=(), rows=128, **car):
    cars = [{**DEFAULT_CAR, **data} for data in ({},) * CARS]
    for i, values in opponents:
        cars[i].update(values)
    cars[seat] = {**BASE_CAR, "selector": selector, **car}
    header = (live, seat, rows, 0, scheduled, timer, bursts)
    return name, header, cars, pool, {"selector": -1, "canary": 0xd00dfeed, **expected}


CASES = (
    scenario("request_bit_absent_keeps_selector", 2, {"selector": 2, "boost": 0, **QUIET}, flags=0),
    scenario("positive_cooldown_clears_request_and_keeps_selector", 5,
             {"selector": 5, "flags": 0x200, "protection": 0, **QUIET}, flags=ACTIVE | 0x200, cooldown=1),
    scenario("negative_cooldown_allows_use", 2, {"boost": 0x1c2, **CUE}, cooldown=-1),
    scenario("empty_selector_silent", -1, {"spawned": [], "flags": ACTIVE, **QUIET}),
    scenario("selector_7_has_cue_but_no_effect", 7, {"spawned": [], "boost": 0, "protection": 0, **CUE}),
    scenario("selector_2_adds_to_boost", 2, {"boost": 0x1c5, **CUE}, boost=3),
    scenario("selector_2_wraps_boost_at_word_width", 2, {"boost": 0x1c1}, boost=0xffff),
    scenario("selector_5_adds_to_protection", 5, {"protection": 0x2c0, **CUE}, protection=4),
    scenario("selector_5_wraps_protection_at_word_width", 5, {"protection": 0x2bb}, protection=0xffff),
    scenario("opponent_uses_powerup_without_player_cue", 2, {"boost": 0x1c2, **QUIET}, live=0),
    scenario("selector_4_waits_while_airborne", 4, {"selector": 4, "scheduled": 0xffff, "timer": 0, **CUE},
             flags=ACTIVE | 0x2000000),
    scenario("selector_4_waits_while_another_car_owns_slot", 4, {"selector": 4, "scheduled": 2, "timer": 17},
             scheduled=2, timer=17),
    scenario("selector_4_schedules_the_correct_car_slot", 4, {"scheduled": 3, "timer": 0x78}, seat=3),
    scenario("selector_0_builds_projectile_behind_car", 0, {"spawned": [3], "object_distance": 499, "id": 0,
             "object_lateral": 420, "object_height": -58, "aim": 420, "motion": 0xa0000, "half": 30, **CUE}),
    scenario("selector_0_places_and_sorts_between_existing_objects", 0,
             {"spawned": [3], "active_distances": [100, 499, 800], "object_distance": 499}, pool=NONEMPTY),
    scenario("selector_0_wraps_when_car_is_at_start", 0, {"spawned": [3], "object_distance": 8191}, distance=0),
    scenario("selector_0_negative_position_uses_original_recovery_offset", 0,
             {"spawned": [3], "object_distance": 63}, distance=0xffffffff),
    scenario("selector_3_places_stationary_object", 3, {"spawned": [5], "id": 9, "object_distance": 499,
             "object_height": -18, "motion": 0xffee, "parameter": 0, **CUE}),
    scenario("selector_1_launches_without_target", 1, {"spawned": [4], "target": -1, "nearest": 800,
             "id": 4, "object_distance": 500, "object_lateral": 420, "object_height": -23, "motion": 800, "aim": 420}),
    scenario("selector_1_filters_close_target_and_uses_newer_slot_on_tie", 1,
             {"spawned": [4], "target": CAR_TABLE + 3 * CAR_SIZE, "nearest": 65,
              "aim": 370, "object_height": -28, "motion": 64},
             opponents=((1, {"distance": 548}), (2, {"distance": 566, "lateral": 40}),
                        (3, {"distance": 566, "lateral": -30, "ground": 10 << 16, "height": 3 << 16}))),
    scenario("selector_1_includes_near_boundary", 1,
             {"spawned": [4], "target": CAR_TABLE + CAR_SIZE, "nearest": 48, "motion": 48},
             opponents=((1, {"distance": 549}),)),
    scenario("selector_1_targets_across_track_wrap", 1,
             {"spawned": [4], "target": CAR_TABLE + CAR_SIZE, "nearest": 81, "motion": 80},
             distance=8150, opponents=((1, {"distance": 40}),)),
    scenario("selector_1_includes_far_boundary", 1,
             {"spawned": [4], "target": CAR_TABLE + CAR_SIZE, "nearest": 800},
             opponents=((1, {"distance": 1301}), (2, {"distance": 1302}))),
    scenario("selector_6_spawns_all_seven_in_list_order", 6,
             {"burst_count": 1, "cursor": 0x52f21, "spawned": [3] * 7,
              "aims": [420, 313, 526, 207, 632, 101, 738]}),
    scenario("selector_6_allows_fourth_burst", 6,
             {"burst_count": 4, "cursor": 0x52f21, "spawned": [3] * 7}, bursts=3),
    scenario("selector_6_refuses_fifth_burst", 6,
             {"burst_count": 4, "cursor": 0, "spawned": [], **CUE}, bursts=4),
)

LIMITS = (
    scenario("selector_0_with_full_list_preserves_all_objects", 0, {"spawned": [], "unchanged": True, **CUE}, pool=FULL),
    scenario("selector_1_with_full_list_preserves_all_objects", 1, {"spawned": [], "unchanged": True}, pool=FULL),
    scenario("selector_3_with_full_list_preserves_all_objects", 3, {"spawned": [], "unchanged": True}, pool=FULL),
    scenario("selector_6_with_full_list_has_no_stack_or_pool_damage", 6,
             {"spawned": [], "unchanged": True, "burst_count": 1, "cursor": 0x52f13}, pool=FULL),
    scenario("selector_6_stops_when_two_free_entries_are_used", 6,
             {"spawned": [3, 3], "burst_count": 1, "cursor": 0x52f17, "terminators": [254, 255]},
             distance=10, pool=PARTIAL),
    scenario("missing_second_terminator_refuses_insertion", 0,
             {"spawned": [], "unchanged": True}, pool=(END,)),
    scenario("invalid_selector_is_consumed_without_object_write", 8,
             {"spawned": [], "unchanged": True, **CUE}),
)


def pool_bytes(pool):
    data = b"".join(pool)
    return data.ljust(OBJECT_BYTES, b"\0")


def fixture(header, cars, pool):
    data = bytearray(CARS * CAR_SIZE)
    for i, fields in enumerate(cars):
        for name, value in fields.items():
            offset, fmt = FIELDS[name]
            mask = 0xffff if fmt == "H" else 0xffffffff
            struct.pack_into("<" + fmt.upper(), data, i * CAR_SIZE + offset, value & mask)
    return INPUT_HEADER.pack(*header) + data + pool_bytes(pool)


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_powerup_probe.S", "powerup-probe", output, layout.file_backed_bytes + padding,
                                {"powerup_entry": ENTRY, "powerup_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    resume = layout.data_file_offset + RESUME
    placed = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["powerup_probe"])),
        # End the fixture after the original POPAD, before updating timers.
        (resume + 1, "66", "c3"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data, seat, pool):
    keys = ("scheduled", "timer", "burst_count", "cursor", "nearest", "target", "canary")
    result = dict(zip(keys, OUTPUT_HEADER.unpack_from(data)))
    if result["target"] == 0xffffffff:
        result["target"] = -1
    car_at = OUTPUT_HEADER.size + seat * CAR_SIZE
    result.update({name: struct.unpack_from("<" + fmt, data, car_at + offset)[0]
                   for name, (offset, fmt) in FIELDS.items()})
    moving = data[OUTPUT_HEADER.size + CARS * CAR_SIZE:]
    objects = [dict(zip(OBJECT_FIELDS, item)) for item in OBJECT.iter_unpack(moving)]
    spawned = [item for item in objects if item["id"] in (0, 4, 9) and item["type"] in (3, 4, 5)]
    result.update(spawned=[item["type"] for item in spawned], aims=[item["aim"] for item in spawned],
                  unchanged=moving == pool_bytes(pool),
                  terminators=[i for i, item in enumerate(objects) if item["id"] == 0xffff and item["distance"] == 0xffffffff])
    first_end = result["terminators"][0] if result["terminators"] else len(objects)
    result["active_distances"] = [item["distance"] for item in objects[:min(first_end, 8)]]
    if spawned:
        for key in ("id", "aim", "motion", "half", "parameter"):
            result[key] = spawned[0][key]
        result["object_distance"] = spawned[0]["distance"]
        result["object_lateral"] = spawned[0]["lateral"]
        result["object_height"] = struct.unpack("<h", struct.pack("<H", spawned[0]["height"]))[0]
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    parser.add_argument("--limits", action="store_true", help="exercise full and malformed lists in the C build")
    args = parser.parse_args()
    if args.limits and args.implementation != "c":
        parser.error("--limits requires the C implementation")
    scenarios = LIMITS if args.limits else CASES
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
        road = build_powerup(road, output / "powerup-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, cars, pool) for _, header, cars, pool, _ in scenarios)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("POWERUP.IN", inputs),))
    trace = work / "POWERUP.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, cars, pool, expected) in enumerate(scenarios):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual = snapshot(row, header[1], pool) if len(row) == RECORD_SIZE else None
        passed = actual is not None and all(actual[key] == value for key, value in expected.items())
        results[name] = {"header": header, "car": cars[header[1]], "expected": expected, "actual": actual, "passed": passed}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(scenarios) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "limits": args.limits, "reference_sha256": ROAD_SHA256, "powerup_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "powerup-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD power-up DOSBox check failed; see {dest}")
    print(f"{len(results)} power-up cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
