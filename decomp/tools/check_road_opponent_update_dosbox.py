#!/usr/bin/env python3
"""Check opponent pace, event selection and delivery through the actual ROAD scene."""

import argparse
from dataclasses import dataclass, replace
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_opponent_init import build as build_opponent_init
from build_road_opponent_update import UPDATE_CALL, build as build_opponent_update
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_car_init_dosbox import CAR_BYTES, CAR_TABLE, CARS
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from check_road_opponent_init_dosbox import build_probe as build_start_probe, check_start, rows_in, signed
from le_image import load_le

MASK = 0xffffffff
HEADER = struct.Struct("<14I")
EVENT = struct.Struct("<7I")
META = struct.Struct("<4I")
RANK = struct.Struct("<2I")
GRID = struct.Struct("<8I")
LIVE = struct.Struct("<IiIIiIIIII")
WORD = struct.Struct("<H")
DWORD = struct.Struct("<I")
CUE = struct.Struct("<4H")
OUTPUT_BYTES = EVENT.size + CARS * META.size + CARS * CAR_BYTES
OPPONENT_ORDER = (4, 2, 0, 7, 5, 3, 1, 6)
GRID_OFFSETS = (0, 448, 384, 320, 256, 192, 128, 64)
PACE = (0x35000, 0x60000, 0x53000, 0x45180, 0x11111, 0x6fff0, 0x3aa80, 0x40000)


@dataclass(frozen=True)
class Case:
    name: str
    humans: tuple = (3,)
    rank: tuple = tuple(range(CARS))
    scores: tuple = (18500, 18375, 18250, 18125, 18000, 17875, 17750, 17625)
    elapsed: int = 2
    delta: int = 2
    delay: int = 45
    pending: int = 0
    index: int = -1
    timer: int = -1
    target: int = 1
    command: int = 3
    bias: int = 0
    factor: int = 490
    finished: int = 0
    course: int = 0
    pace: tuple = PACE
    steps: int = 1
    only_c: bool = False


def make_cases():
    ready = Case("default_pace_and_refresh")
    expire = replace(ready, delay=0)
    yield ready
    yield replace(expire, name="leader_leaves_event_pending", humans=(0,), bias=0x30000)
    for gap in (127, 128, 255, 256, 640, 641):
        scores = (*ready.scores[:3], *(18250 - gap - step * 128 for step in range(5)))
        yield replace(expire, name=f"midfield_gap_{gap}", scores=scores)

    yield replace(expire, name="last_place_allowed", humans=(7,),
                  scores=(*ready.scores[:-1], 17450), bias=-0x22000)
    yield replace(expire, name="last_place_too_far", humans=(7,),
                  scores=(*ready.scores[:-1], 16500), bias=-0x28000)
    yield replace(expire, name="first_human_sets_target", humans=(2, 5), delay=-1,
                  scores=(18500, 18450, 18180, 18100, 18000, 17800, 17700, 17000))
    yield replace(expire, name="pending_latch_outlives_positive_delay", pending=1, delay=40,
                  scores=(18400, 18300, 18200, 17800, 17700, 17600, 17500, 17400))
    yield replace(ready, name="other_latch_does_not_arm", pending=2,
                  scores=(18500, 18400, 18300, 18150, 18000, 17900, 17800, 17700))
    yield replace(expire, name="event_index_seeded_from_low_four_ticks", elapsed=0x7f,
                  scores=(18400, 18300, 18200, 18050, 17700, 17600, 17500, 17400))
    yield replace(expire, name="wrap_command_index_and_reload_other_course", index=18, course=0x102,
                  scores=(18400, 18300, 18200, 17800, 17700, 17600, 17500, 17400))
    yield replace(expire, name="finished_still_advances_index", finished=1, index=5,
                  scores=(18400, 18300, 18200, 18050, 17700, 17600, 17500, 17400))
    yield replace(expire, name="other_finish_status_blocks_cue_without_speed_bonus", finished=2, index=8,
                  scores=(18400, 18300, 18200, 17950, 17700, 17600, 17500, 17400))
    yield replace(ready, name="timer_still_positive", timer=8, delta=3)
    yield replace(ready, name="timer_hits_zero_without_dispatch", timer=2)
    yield replace(ready, name="timer_starts_at_zero", timer=0, target=6, command=5)
    yield replace(ready, name="timer_crosses_zero_after_finish", timer=1, target=4, command=0, finished=1)
    yield replace(expire, name="queues_then_dispatches_once", index=2, delta=35, steps=4,
                  scores=(18400, 18300, 18200, 17900, 17700, 17600, 17500, 17400))
    yield replace(ready, name="correction_below_inside_and_above_bounds",
                  scores=(18360, 18300, 18225, 18100, 17981, 17875, 17775, 17600))
    yield replace(ready, name="fractional_scaled_pace", elapsed=73, factor=3700,
                  scores=(19501, 19172, 19034, 18139, 18100, 18001, 17991, 17901))
    yield replace(ready, name="signed_product_and_wrapping_factor", elapsed=-29, factor=0xf023c200,
                  pace=(0x80553000, 0x7e123456, 0x12345678, 0x20100, 0x50505, 0xb0000030, 0xfefffff0, 0x12345))
    yield replace(ready, name="rank_lookup_uses_last_slot_on_miss", rank=(0, 0, 2, 3, 4, 5, 6, 7))
    yield replace(expire, name="no_human_does_not_queue_command", humans=(), only_c=True)


def pack_car_table(case):
    cars = bytearray(CARS * CAR_BYTES)
    for i in range(CARS):
        offset = i * CAR_BYTES
        DWORD.pack_into(cars, offset + 0xcc, 0x200 | (3 if i in case.humans else 0))
        DWORD.pack_into(cars, offset + 0x34, 0x111100 + i)
        DWORD.pack_into(cars, offset + 0x114, MASK)
    return cars


def inputs(case):
    globals_ = (case.steps, ~case.course, case.elapsed, case.delta, case.delay, case.pending, case.index,
                case.timer, case.target, case.command, case.bias, case.factor, 7, case.finished)
    rank = b"".join(RANK.pack(i, score & MASK) for i, score in zip(case.rank, case.scores))
    meta = b"".join(META.pack(car, 900 + car, 10000 + car, case.pace[car]) for car in OPPONENT_ORDER)
    return (HEADER.pack(*(value & MASK for value in globals_)) + GRID.pack(*GRID_OFFSETS)
            + rank + meta + pack_car_table(case))


def expected_steps(case, image, rows):
    cars = pack_car_table(case)
    pending, index, delay = case.pending, case.index, case.delay
    timer, target, command = case.timer, case.target, case.command
    player = next((i for i, car in enumerate(case.rank) if car in case.humans), None)
    score_by_car = dict(zip(reversed(case.rank), reversed(case.scores)))
    for _ in range(case.steps):
        if timer >= 0:
            timer = signed((timer - case.delta) & MASK)
            if timer < 0:
                at = target * CAR_BYTES
                DWORD.pack_into(cars, at + 0x114, command)
                DWORD.pack_into(cars, at + 0xcc, DWORD.unpack_from(cars, at + 0xcc)[0] | 0x10000)
        if delay <= 0:
            pending = 1
        if pending == 1 and player is not None and player > 0:
            gap = case.scores[player - 1] - case.scores[player]
            if 128 <= gap <= 640:
                index = ((case.elapsed % 16 if index == -1 else index) + 1) % 19
                if not case.finished:
                    car = case.rank[player]
                    CUE.pack_into(cars, car * CAR_BYTES + 0x134, 0x2b, 0x1ac, 0, 0x20)
                    course_index = 5 * (case.course // 256) + case.course % 256
                    delay = DWORD.unpack_from(image, 0x5ca70 + course_index * 4)[0]
                    command = image[(0x5c587 if gap < 256 else 0x5c574) + index]
                    target, timer, pending = case.rank[player - 1], 35, 0

        meta = bytearray()
        for car in OPPONENT_ORDER:
            progress = score_by_car.get(car, case.scores[-1])
            pace = case.pace[car]
            meta.extend(META.pack(CAR_TABLE + car * CAR_BYTES, 900 + car, progress & MASK, pace))
            if car not in case.humans:
                predicted = (rows * 64 - 1000 + GRID_OFFSETS[car] + signed(pace) * case.elapsed // 65536
                             + ((case.factor * pace) & MASK) // 65536)
                correction = signed(((predicted - progress) * 1024) & MASK)
                limited = max(-0x20000, min(0x20000, correction))
                final = max(0x30000, signed((pace + limited + case.bias) & MASK))
                if case.finished == 1:
                    final += 0x50000
                DWORD.pack_into(cars, car * CAR_BYTES + 0x34, final & MASK)
        state = (delay, pending, index, timer, CAR_TABLE + target * CAR_BYTES, command, 0)
        yield EVENT.pack(*(value & MASK for value in state)) + meta + cars


def fixture(road, output, live):
    source = road.read_bytes()
    layout = load_le(source)
    call = layout.image[UPDATE_CALL:UPDATE_CALL + 5]
    if call[0] != 0xe8:
        raise ValueError("Expected the scene CALL to the opponent update")
    entry = UPDATE_CALL + len(call) + int.from_bytes(call[1:], "little", signed=True)
    pad = -layout.file_backed_bytes % 4
    link = {"opponent_update_entry": entry}
    definitions = ("LIVE_EVENT=1",) if live else ()
    name = "opponent-event-probe" if live else "opponent-update-probe"
    payload, symbols = assemble("road_opponent_update_probe.S", name, output,
                                layout.file_backed_bytes + pad, link, defines=definitions)
    site = layout.data_file_offset + UPDATE_CALL
    stop = branch(b"\xe8", site, len(source) + pad + symbols["observe_opponent_update"])
    patched, edits = patch_road(source, layout, [(site, call.hex(), stop)])
    binary, extension = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(site + shift)
    return binary, {"append": extension, "edits": edits, "entry": hex(entry)}


def check_live_event(raw):
    if len(raw) != 3 * LIVE.size:
        raise ValueError(f"Unexpected opponent event trace length {len(raw)}")
    names = ("frame", "countdown", "delay", "index", "timer", "target", "command", "selector", "flags", "cue")
    queued, issued, consumed = [dict(zip(names, sample)) for sample in LIVE.iter_unpack(raw)]
    target = queued["target"] - CAR_TABLE
    checks = {
        "scheduled_after_green": queued["countdown"] <= 0 and queued["timer"] == 35 and queued["delay"] == 800
        and 0 < target < CARS * CAR_BYTES and target % CAR_BYTES == 0 and queued["cue"] == 0x1ac002b,
        "command_issued_at_timer_expiry": issued["frame"] > queued["frame"] and issued["timer"] < 0
        and issued["target"] == queued["target"] and issued["selector"] == queued["command"]
        and bool(issued["flags"] & 0x10000),
        "car_loop_consumes_the_command": consumed["frame"] > issued["frame"]
        and consumed["target"] == queued["target"] and consumed["selector"] == MASK,
    }
    return checks, {"queued": queued, "issued": issued, "consumed": consumed, "target_car": target // CAR_BYTES}


def check_batch(raw, cases, image, rows):
    results = {}
    position = 0
    for case in cases:
        records = tuple(expected_steps(case, image, rows))
        expected = b"".join(records)
        observed = raw[position:position + len(expected)]
        position += len(expected)
        match = observed == expected
        results[case.name] = {
            "passed": match, "steps": case.steps, "snapshot_sha256": sha256(observed).hexdigest(),
            "first_difference": next((i for i, (a, b) in enumerate(zip(observed, expected)) if a != b), None),
            "expected_state": [EVENT.unpack_from(record) for record in records],
            "observed_state": [EVENT.unpack_from(observed, offset)
                               for offset in range(0, len(observed), OUTPUT_BYTES)
                               if offset + EVENT.size <= len(observed)],
        }
        print(f"{case.name}: {'pass' if match else 'fail'}", flush=True)
    return results, position == len(raw)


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
    image = load_le(original.read_bytes()).image
    ready = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(ready) != 219 or ready[0xc7:0xcb] != b"\xff" * 4 or ready[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected a valid Scotland state captured from RALLY")
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    builder = build_opponent_update if args.implementation == "c" else build_opponent_init
    road = builder(original, output / "build")
    cases = [case for case in make_cases() if args.implementation == "c" or not case.only_c]
    batch = b"".join(inputs(case) for case in cases)
    rows = rows_in(game / "wrf/MAP/LEVEL00.MAP")
    results = {}
    for name, live in (("scenarios", False), ("live_event", True), ("live_start", True)):
        work = output / name
        binary, edits = (build_start_probe(road, output, live=True) if name == "live_start"
                         else fixture(road, output, live))
        files = () if live else (("OPPTEST.IN", batch),)
        run = run_case(game, dosbox, work, binary, launcher, ready, False, fixture_files=files)
        data = work / ("OPPONENT.OUT" if name == "live_start" else "OPPTEST.OUT")
        checks = {"exit": run["dosbox_exit"] == 0 and run["dos_child_exit"] == 0,
                  "no_illegal_memory_access": not run["illegal_access"],
                  "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
                  "snapshot": data.is_file()}
        details = {}
        if checks["snapshot"]:
            raw = data.read_bytes()
            if name == "scenarios":
                entries, exact_size = check_batch(raw, cases, image, rows)
                details["cases"] = entries
                checks.update(exact_size=exact_size, scenario_checks=all(row["passed"] for row in entries.values()))
            else:
                live_checks, details = (check_live_event(raw) if name == "live_event" else check_start(raw))
                checks.update(live_checks)
            details["snapshot_sha256"] = sha256(raw).hexdigest()
        passed = all(checks.values())
        print(f"{name}: {'pass' if passed else 'fail'}", flush=True)
        results[name] = {**run, **details, "fixture": edits, "checks": checks, "passed": passed}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256,
              "build": json.loads((road.parent / "patch.json").read_text()),
              "tests": results, "passed": all(item["passed"] for item in results.values())}
    report_path = output / "opponent-update-report.json"
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD opponent update DOSBox check failed; see {report_path}")
    print(report_path)


if __name__ == "__main__":
    main()
