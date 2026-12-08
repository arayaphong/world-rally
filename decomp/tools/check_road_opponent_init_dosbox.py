#!/usr/bin/env python3
"""Verify opponent initialization and their first line crossing in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_car_init import build as build_car_init
from build_road_opponent_init import build as build_opponent_init
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_car_init_dosbox import CAR_BYTES, CAR_TABLE, CARS, DWORD, ROW, TEMPLATES, WORD
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

HEADER = struct.Struct("<13I")
RANK = struct.Struct("<Ii")
META = struct.Struct("<IiiI")
LIVE_HEADER = struct.Struct("<2IiI")
LIVE_CAR = struct.Struct("<4I")
COURSES = tuple(f"{cup}{leg}" for cup in range(4) for leg in range(4))


def cases(ready):
    for course in COURSES:
        for option in (1, 0):
            state = bytearray(ready)
            DWORD.pack_into(state, 0xc7, ~(int(course[0]) * 256 + int(course[1])) & 0xffffffff)
            DWORD.pack_into(state, 0xcf, ~option & 0xffffffff)
            yield f"LEVEL{course}_option{option}", course, state, False

    for name, course, human in (("first_leg_resets_values", "10", {5}),
                                ("signed_values_and_ties", "01", {5}),
                                ("two_humans_skipped_in_pace", "23", {3, 5}),
                                ("all_slots_occupied_by_opponents", "31", set())):
        state = bytearray(ready)
        DWORD.pack_into(state, 0xc7, ~(int(course[0]) * 256 + int(course[1])) & 0xffffffff)
        for slot, car in enumerate((5, 3, 2, 4, 7, 1, 0, 6)):
            flags = int(car in human) | (2 if car == 5 else 0)
            value = (-0x80000000, 50, 200, -20, 50, -20, 200, 0)[slot]
            ROW.pack_into(state, slot * ROW.size, car, flags, value & 0xffffffff, 0, 0, 0)
        yield name, course, state, False
    yield "scotland_opponents_cross_start", "00", ready, True


def build_probe(road, output, *, live):
    source = road.read_bytes()
    layout = load_le(source)
    pad = -layout.file_backed_bytes % 4
    address, old, label = ((0x6471c, "e827000000", "observe_opponent_start") if live
                           else (0x645d8, "e8c23a0000", "observe_opponent_init"))
    symbols_to_link = {"opponent_start_continue": 0x64748} if live else {}
    definitions = ("LIVE_START=1",) if live else ()
    target = "opponent-start-probe" if live else "opponent-init-probe"
    payload, symbols = assemble("road_opponent_init_probe.S", target, output,
                                layout.file_backed_bytes + pad, symbols_to_link, defines=definitions)
    site = layout.data_file_offset + address
    patched, edits = patch_road(source, layout, [(site, old,
                                branch(b"\xe8", site, len(source) + pad + symbols[label]))])
    binary, append = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(site + shift)
    return binary, {"append": append, "edits": edits}


def signed(value):
    return value - (1 << 32) if value & 0x80000000 else value


def rows_in(map_file):
    raw = map_file.read_bytes()
    return next(i // 14 for i in range(0, len(raw) - 1, 14) if WORD.unpack_from(raw, i)[0] == 0xffff)


def check_initial(raw, state, course, original, expected_rows):
    rank_at = HEADER.size + CARS * CAR_BYTES
    meta_at = rank_at + CARS * RANK.size
    if len(raw) != meta_at + CARS * META.size:
        raise ValueError(f"Unexpected opponent startup snapshot size {len(raw)}")
    selector, rows, laps, option, mode, event_index, event_timer, pending, delay, adjust, pace, factor, hud = (
        HEADER.unpack_from(raw))
    course_index = int(course[0]) * 5 + int(course[1])
    expected_option = ~DWORD.unpack_from(state, 0xcf)[0] & 0xff
    expected_pace = DWORD.unpack_from(original, 0x5ca00 + 4 * course_index)[0]
    expected_pace -= 0 if expected_option else 0x8000
    expected_delay = DWORD.unpack_from(original, 0x5ca70 + 4 * course_index)[0] + expected_rows - 10
    expected_factor = DWORD.unpack_from(original, 0x5cac5 + 4 * course_index)[0]
    records = list(ROW.iter_unpack(state[:CARS * ROW.size]))
    progress = {car: expected_rows * 64 - 1000 + 64 * (CARS - 1 - slot)
                for slot, (car, *_) in enumerate(records)}
    rank = list(RANK.iter_unpack(raw[rank_at:meta_at]))
    expected_rank = [(CAR_TABLE + car * CAR_BYTES, progress[car]) for car, *_ in records]
    player = next(car for car, flags, *_ in records if flags & 2)
    expected_hud = next(i for i, (car, *_) in enumerate(records) if car == player)

    prior_values = {car: signed(value) if course[1] != "0" else 0 for car, _, value, *_ in records}
    flags_by_car = {car: flags for car, flags, *_ in records}
    order = sorted(progress, key=lambda car: (prior_values[car], progress[car]), reverse=True)
    meta = list(META.iter_unpack(raw[meta_at:]))
    expected_meta = []
    drops = iter(DWORD.iter_unpack(original[0x5ca50:0x5ca6c]))
    car_checks = []
    current_pace = expected_pace
    for slot, car in enumerate(order):
        human = flags_by_car[car] & 1
        defaults = TEMPLATES + (CAR_BYTES + 4) * car
        offsets = (0x34, 0x38, 0x54, 0x58, 0x84)
        if human:
            fields = tuple(DWORD.unpack_from(original, defaults + address)[0] for address in offsets)
            meta_pace = 0
        else:
            fields = (current_pace & 0xffffffff, 0xa00, 0x70000, 0x8000, 0x100000)
            meta_pace = fields[0]
            current_pace -= next(drops, (0,))[0]
        expected_meta.append((CAR_TABLE + car * CAR_BYTES, prior_values[car], progress[car], meta_pace))
        start = HEADER.size + CAR_BYTES * car
        observed = tuple(DWORD.unpack_from(raw, start + address)[0] for address in offsets)
        car_checks.append(observed == fields and meta[slot] == expected_meta[-1])

    checks = {
        "track_and_options": (selector, rows, option) == (DWORD.unpack_from(state, 0xc7)[0], expected_rows, expected_option),
        "event_defaults": (event_index, event_timer, pending, adjust) == (0xffffffff, 0xffffffff, 0, 0),
        "course_tables": (mode, delay, pace, factor) == (original[0x5c9e8 + course_index],
                                                       expected_delay & 0xffffffff, expected_pace, expected_factor),
        "ranking_and_hud": rank == expected_rank and hud == expected_hud,
        "opponent_order_and_pace": all(car_checks),
    }
    details = {"course": course, "rows": rows, "laps": laps, "options": option, "tactics_byte": mode,
               "delay": delay, "base_pace": pace, "pace_factor": factor, "hud_place": hud,
               "order": [(address - CAR_TABLE) // CAR_BYTES for address, *_ in meta],
               "pace_in_order": [value for *_, value in meta]}
    return checks, details


def check_start(raw):
    size = LIVE_HEADER.size + CARS * LIVE_CAR.size
    if len(raw) != 2 * size:
        raise ValueError(f"Unexpected opponent start sample size {len(raw)}")

    def decode(frame):
        tick, timer, countdown, rows = LIVE_HEADER.unpack_from(frame)
        cars = [{"distance": distance, "speed": speed, "human": bool(flags & 1), "lap": lap}
                for distance, speed, flags, lap in LIVE_CAR.iter_unpack(frame[LIVE_HEADER.size:])]
        return {"frame": tick, "timer": timer, "countdown": countdown, "rows": rows, "cars": cars}

    before, after = decode(raw[:size]), decode(raw[size:])
    lap_length = before["rows"] * 64
    humans = [car for car in after["cars"] if car["human"]]
    ai_pairs = [(a, b) for a, b in zip(before["cars"], after["cars"]) if not b["human"]]
    checks = {
        "real_countdown_and_green": before["frame"] == 2 and before["countdown"] > 0 >= after["countdown"]
        and after["timer"] > before["timer"],
        "all_seven_opponents_crossed": len(ai_pairs) == 7 and all(
            a["lap"] == 0 and b["lap"] == 1 and b["speed"] > 0
            and lap_length + b["distance"] > a["distance"] for a, b in ai_pairs),
        "no_manual_input": len(humans) == 1 and humans[0]["lap"] == 0 and humans[0]["speed"] == 0,
    }
    return checks, {"before": before, "after": after}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("c", "le"), default="c")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    stock_image = load_le(original.read_bytes()).image
    ready = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(ready) != 219 or ready[0xc7:0xcb] != b"\xff" * 4 or ready[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    builder = build_opponent_init if args.implementation == "c" else build_car_init
    road = builder(original, output / "build")
    probes = {live: build_probe(road, output, live=live) for live in (False, True)}
    results = {}
    for name, course, state, live in cases(ready):
        work = output / name
        binary, _ = probes[live]
        run = run_case(game, dosbox, work, binary, launcher, state, False)
        snapshot = work / "OPPONENT.OUT"
        checks = {"exit": run["dosbox_exit"] == 0 and run["dos_child_exit"] == 0,
                  "road_sha256": run["road_sha256"] == sha256(binary).hexdigest(),
                  "no_illegal_memory_access": not run["illegal_access"], "snapshot": snapshot.is_file()}
        details = {}
        if snapshot.is_file():
            raw = snapshot.read_bytes()
            if live:
                captured, details = check_start(raw)
            else:
                rows = rows_in(game / "wrf/MAP" / f"LEVEL{course}.MAP")
                captured, details = check_initial(raw, state, course, stock_image, rows)
            checks.update(captured)
            details["snapshot_sha256"] = sha256(raw).hexdigest()
        passed = all(checks.values())
        results[name] = {**run, **details, "live": live, "checks": checks, "passed": passed}
        failures = [key for key, ok in checks.items() if not ok]
        print(f"{name}: {'pass' if passed else 'fail ' + ', '.join(failures)}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256,
              "build": json.loads((road.parent / "patch.json").read_text()),
              "probes": {name: probes[live][1] for live, name in ((False, "init"), (True, "live"))},
              "cases": results, "passed": all(case["passed"] for case in results.values())}
    dest = output / "opponent-init-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD opponent startup DOSBox check failed; see {dest}")
    print(dest)


if __name__ == "__main__":
    main()
