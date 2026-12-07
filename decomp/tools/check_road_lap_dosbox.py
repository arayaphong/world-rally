#!/usr/bin/env python3
"""Check the ROAD lap timing and ranking in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_lap import LAP_ENTRY, RANK_ENTRY, RESUME, build as build_lap
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

SCENE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
INPUT_HEADER = struct.Struct("<6I")
OUTPUT_HEADER = struct.Struct("<8I")
PAIR = struct.Struct("<II")
CAR_SIZE = 0x148
CARS = 8
RANK_BYTES = PAIR.size * CARS
RECORD_SIZE = OUTPUT_HEADER.size + RANK_BYTES + CARS * CAR_SIZE
FIELDS = {
    "distance": (0x24, "I"), "fraction": (0x28, "I"), "lap": (0xa2, "H"), "flags": (0xcc, "I"),
    "total": (0xd4, "I"), "ticks": (0xd8, "I"), "best": (0xe0, "I"), "finish": (0xe4, "i"),
    "bonus": (0x110, "I"), "effect": (0x134, "H"), "pitch": (0x136, "H"), "pan": (0x138, "H"), "level": (0x13a, "H"),
}
EMPTY_RANK = tuple((i, -1) for i in range(CARS))
BASE_CAR = {"distance": 100, "fraction": 0x80000000, "total": 100, "ticks": 15, "finish": -1,
            "bonus": 0x1234, "effect": 0xbeef, "pitch": 0xbeef, "pan": 0xbeef, "level": 0xbeef}
SOUND = {"effect": 0x23, "pitch": 0x1ac, "pan": 0, "level": 0x1c}


def lap(name, expected, *, flags=2, delta=2, track_bytes=224, limit=4, status=0, ranking=EMPTY_RANK, **car):
    fields = ({**BASE_CAR, **car}, *({"finish": -1} for _ in range(CARS - 1)))
    return name, (0, flags, delta, track_bytes, limit, status), ranking, fields, expected


def rank(name, order, scores, hud, *, status=0, distances=range(100, 801, 100), laps=(0,) * CARS,
         player=4, prior=EMPTY_RANK, finished=-1, edx=0, ebp=1024):
    fields = tuple({"distance": distance, "lap": lap_number, "flags": 2 if i == player else 0,
                    "finish": finished if i == player else -1}
                   for i, (distance, lap_number) in enumerate(zip(distances, laps)))
    expected = {"order": tuple(order), "scores": tuple(scores), "hud": hud, "edx": edx, "ebp": ebp}
    return name, (1, 0, 2, 224, 4, status), prior, fields, expected


CASES = (
    rank("descending_progress_and_hud_place", range(7, -1, -1), range(800, 99, -100), 3),
    rank("hud_uses_frozen_finish_place", range(7, -1, -1), range(800, 99, -100), 2, finished=2),
    rank("equal_progress_keeps_order", range(8), (100,) * 8, 4, distances=(100,) * 8),
    rank("lap_progress_outranks_position", (1, 0, 7, 6, 5, 4, 3, 2), (2058, 2023, 800, 700, 600, 500, 400, 300), 1,
         distances=(999, 10, 300, 400, 500, 600, 700, 800), laps=(1, 2, 0, 0, 0, 0, 0, 0), player=0),
    rank("rank_status_one_preserves_table_and_hud", range(8), (-1,) * 8, 99, status=1, ebp=0),
    rank("rank_status_two_preserves_table_and_hud", range(8), tuple(range(900, 908)), 99, status=2, ebp=0,
         prior=tuple((i, 900+i) for i in range(8))),
    rank("first_score_reset_preserves_other_slots_for_negative_progress", range(8), (-1, 901, 902, 903, 904, 905, 906, -224), 4,
         laps=(-1,) * 8, prior=tuple((i, 900+i) for i in range(8))),
    rank("no_player_uses_end_of_grid_fallback", range(7, -1, -1), range(800, 99, -100), 8, player=-1),
    rank("player_in_last_slot", range(7, -1, -1), range(800, 99, -100), 7, player=0),
    lap("before_start_line_does_not_count_time", {"distance": 1023, "lap": 0, "ticks": 15, "total": 100, "eax": 1024},
        distance=1023),
    lap("first_crossing_starts_lap_one", {"distance": 0, "lap": 1, "ticks": 2, "total": 102, "best": 0,
        "bonus": 0xffffffff, "effect": 0xbeef, "fraction": 0x80000000, "best_notice": 0x111}, distance=1024),
    lap("regular_crossing_updates_best_and_cue", {"distance": 3, "lap": 2, "ticks": 2, "total": 102, "best": 24,
        "best_notice": 0x15e, **SOUND}, distance=1027, lap=1, ticks=24, best=30),
    lap("slower_lap_keeps_best", {"lap": 2, "ticks": 2, "best": 20, "best_notice": 0x111, **SOUND},
        distance=1024, lap=1, ticks=24, best=20),
    lap("equal_lap_time_does_not_repeat_notice", {"best": 24, "best_notice": 0x111}, distance=1024, lap=1, ticks=24, best=24),
    lap("opponent_crossing_updates_best_without_cue", {"lap": 2, "best": 24, "best_notice": 0x111,
        "effect": 0xbeef}, flags=0, distance=1024, lap=1, ticks=24, best=30),
    lap("entering_final_lap_sets_notice", {"lap": 4, "ticks": 2, "total": 102, "final_notice": 0x8c, **SOUND},
        distance=1028, lap=3),
    lap("opponent_does_not_set_player_final_notice", {"lap": 4, "final_notice": 0x222}, flags=0, distance=1024, lap=3),
    lap("final_line_stores_rank_from_table_and_stops_timer", {"lap": 5, "ticks": 0, "total": 100, "best": 15,
        "finish": 2, "eax": 2, "ebx": 0x5c374, "ecx": 6, "effect": 0xbeef, "final_notice": 0x222},
        ranking=tuple((i,-1) for i in (2,1,0,3,4,5,6,7)), distance=1024, lap=4),
    lap("existing_finish_place_is_not_rewritten", {"lap": 5, "finish": 6, "total": 100, "ticks": 0, "eax": 15},
        distance=1024, lap=4, finish=6),
    lap("race_status_two_allows_time_past_limit", {"lap": 5, "finish": -1, "ticks": 2, "total": 102, "eax": 2},
        distance=1024, lap=4, status=2),
    lap("unranked_final_car_returns_grid_size", {"lap": 5, "finish": 8, "eax": 8, "ebx": 0x5c3a4, "ecx": 0},
        ranking=((1,-1),) * 8, distance=1024, lap=4),
    lap("one_track_length_is_subtracted_per_update", {"distance": 1035, "lap": 3}, distance=2059, lap=2),
    lap("running_clock_only_adds_delta_between_lines", {"distance": 99, "lap": 1, "ticks": 20, "total": 105,
        "best": 8, "bonus": 0x1234, "effect": 0xbeef}, distance=99, lap=1, delta=5, best=8),
    lap("timing_dwords_wrap", {"total": 1, "ticks": 0}, lap=1, total=0xffffffff, ticks=0xfffffffe),
    lap("signed_negative_position_does_not_wrap", {"distance": 0xffffffff, "lap": 1, "ticks": 17},
        distance=0xffffffff, lap=1),
    lap("track_length_uses_whole_rows", {"distance": 0, "lap": 1, "edx": 1}, distance=1024, track_bytes=225),
    lap("final_lap_can_latch_rank_on_later_update", {"lap": 5, "finish": 0, "ticks": 15, "total": 100},
        distance=19, lap=5),
)


def fixture(header, ranking, fields):
    cars = bytearray(CARS * CAR_SIZE)
    for i, car in enumerate(fields):
        for name, value in car.items():
            offset, fmt = FIELDS[name]
            mask = 0xffff if fmt.upper() == "H" else 0xffffffff
            struct.pack_into("<" + fmt.upper(), cars, i * CAR_SIZE + offset, value & mask)
    entries = b"".join(PAIR.pack(slot, score & 0xffffffff) for slot, score in ranking)
    return INPUT_HEADER.pack(*header) + entries + cars


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble("road_lap_probe.S", "lap-probe", output, layout.file_backed_bytes + padding,
                                {"lap_entry": LAP_ENTRY, "rank_entry": RANK_ENTRY, "lap_shutdown": SHUTDOWN})
    scene = layout.data_file_offset + SCENE_CALL
    resume = layout.data_file_offset + RESUME
    placed = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, placed + symbols["lap_probe"])),
        # Stop before the longitudinal result is used by the lateral-position update.
        (resume, "8b", "c3"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "hooks": edits}


def snapshot(data):
    header = dict(zip(("eax", "ebx", "ecx", "edx", "ebp", "hud", "best_notice", "final_notice"),
                      OUTPUT_HEADER.unpack_from(data)))
    car_start = OUTPUT_HEADER.size + RANK_BYTES
    pairs = list(struct.iter_unpack("<Ii", data[OUTPUT_HEADER.size:car_start]))
    header["order"] = tuple((offset - 0x4f698) // CAR_SIZE for offset, _ in pairs)
    header["scores"] = tuple(score for _, score in pairs)
    return {**header, **{name: struct.unpack_from("<" + fmt, data, car_start + at)[0]
                         for name, (at, fmt) in FIELDS.items()}}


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
        road = build_lap(road, output / "lap-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    inputs = b"".join(fixture(header, ranking, cars) for _, header, ranking, cars, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("LAPTEST.IN", inputs),))
    trace = work / "LAPTEST.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, header, ranking, cars, expected) in enumerate(CASES):
        row = data[i * RECORD_SIZE:(i + 1) * RECORD_SIZE]
        actual = snapshot(row) if len(row) == RECORD_SIZE else None
        passed = actual is not None and all(actual[key] == value for key, value in expected.items())
        results[name] = {"header": header, "ranking": ranking, "cars": cars, "expected": expected, "actual": actual, "passed": passed}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * RECORD_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256, "lap_build": build_report,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    dest = output / "lap-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD lap DOSBox check failed; see {dest}")
    print(f"{len(results)} lap and ranking cases passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
