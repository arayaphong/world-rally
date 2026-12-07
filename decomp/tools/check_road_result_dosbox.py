#!/usr/bin/env python3
"""Check ROAD's complete outgoing VGA state for seeded race results in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_result import ENTRY, build as build_result
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import STATE_SIZE, assemble, result_writer_call
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

PROBE_CALL = 0x646c3
SHUTDOWN = 0x22b1b
CARS = 8
CAR_SIZE = 0x148
RANK = struct.Struct("<II")
ROW = struct.Struct("<6I")
HEADER = struct.Struct("<BBHII3sx")
OUTPUT_HEADER = struct.Struct("<2H")
OUTPUT_SIZE = OUTPUT_HEADER.size + CARS * (CAR_SIZE + RANK.size) + STATE_SIZE + 2
FIELDS = {"distance": (0x24, "I"), "lap": (0xa2, "H"), "type": (0xb6, "H"), "flags": (0xcc, "I"),
          "total": (0xd4, "I"), "best": (0xe0, "I"), "rank": (0xe4, "I")}
SEED_RANKING = (4, 1, 7, 3, 0, 6, 2, 5)
SEED_STATE = bytes((i * 73 + 0x21) & 0xff for i in range(STATE_SIZE + 2))
NORMAL_RANKS = (5, 2, 4, 1, 7, 0, 6, 3)
NORMAL_ORDER = (5, 3, 1, 7, 2, 0, 6, 4)


def aux_value(slot):
    return 0x10000000 + slot * 0x23


def car_bytes(cars):
    result = bytearray(CARS * CAR_SIZE)
    for slot, fields in enumerate(cars):
        for key, value in fields.items():
            offset, fmt = FIELDS[key]
            struct.pack_into("<" + fmt, result, slot * CAR_SIZE + offset, value)
    return result


def rank_bytes(order, distances):
    return b"".join(RANK.pack(i * CAR_SIZE, distances[i]) for i in order)


def scenario(name, *, ranks=NORMAL_RANKS, order=NORMAL_ORDER, player=0, times=None, adjusted=None,
             quit_flag=0, options=0x13, selection=0x23456789, course=0xffffffff, driver=b"Q7X"):
    race = 2 if quit_flag else 1
    times = times or {}
    adjusted = adjusted or {}
    cars = [{"distance": 600 + i * 21, "lap": 2, "type": 0x1100 + i, "flags": 0x20000000 | (i << 8),
             "total": times.get(i, 1000 + i * 5), "best": 500 + i, "rank": rank & 0xffffffff}
            for i, rank in enumerate(ranks)]
    cars[player]["flags"] |= 3
    input_ranking = b"".join(RANK.pack(i, 0xffffffff) for i in SEED_RANKING)
    aux = b"".join(struct.pack("<4I", i, aux_value(i), 0x11223344, 0x55667788) for i in reversed(range(CARS)))
    inputs = (HEADER.pack(quit_flag, options, race, selection, course, driver)
              + car_bytes(cars) + input_ranking + aux + SEED_STATE)

    state = bytearray(SEED_STATE)
    struct.pack_into("<3I", state, 1 + 0xcb, 1 if quit_flag else 6, ~options & 0xffffffff, 0x12345678)
    output_cars = [dict(fields) for fields in cars]
    status, hud_rank = race, 0x6123
    ranking_order = SEED_RANKING
    ranking_distances = [0xffffffff] * CARS
    if not quit_flag:
        status = 1
        hud_rank = ranks[player] if ranks[player] != -1 else order.index(player)
        ranking_order = order
        state[1 + 0xc0:1 + 0xc3] = driver
        struct.pack_into("<II", state, 1 + 0xc3, selection, course)
        for position, slot in enumerate(order):
            car = output_cars[slot]
            car["distance"] = 100 - 10 * position
            car["lap"] = 0
            car["total"] = 0 if ranks[slot] == -1 else adjusted.get(slot, car["total"])
            ranking_distances[slot] = car["distance"]
            at = 1 + position * ROW.size
            struct.pack_into("<3I", state, at, car["type"], car["flags"], aux_value(slot))
            struct.pack_into("<2I", state, at + 16, car["total"], car["best"])
    expected = (OUTPUT_HEADER.pack(status, hud_rank) + car_bytes(output_cars)
                + rank_bytes(ranking_order, ranking_distances) + state)
    return name, inputs, expected


CASES = (
    scenario("finished_cars_follow_finish_rank"),
    scenario("different_name_options_and_selection", driver=b"ABC", options=255, selection=0, course=4),
    scenario("same_time_adjusts_only_first_already_finished_rival",
             times={0: 1200, 1: 1200, 2: 1200}, adjusted={1: 1199}),
    scenario("same_time_keeps_rival_when_player_finished_ahead",
             ranks=(0, 2, 4, 1, 7, 5, 6, 3), order=(0, 3, 1, 7, 2, 5, 6, 4), times={0: 1200, 1: 1200}),
    scenario("zero_time_adjustment_wraps_as_a_dword", times={0: 0, 1: 0}, adjusted={1: 0xffffffff}),
    scenario("unfinished_cars_use_prior_order_and_zero_total",
             ranks=(2, -1, 1, 0, -1, -1, 4, 3), order=(3, 2, 0, 7, 6, 4, 1, 5)),
    scenario("unfinished_player_keeps_tied_finished_rival_time",
             ranks=(-1, -1, 2, 1, -1, 3, 0, 4), order=(6, 3, 2, 5, 7, 4, 1, 0), times={0: 1200, 2: 1200}),
    scenario("active_driver_can_be_in_another_slot", player=4, times={1: 1500, 4: 1500}, adjusted={1: 1499}),
    scenario("quit_leaves_rows_and_unrelated_control_bytes_alone", quit_flag=1, options=0),
    scenario("nonzero_quit_with_extreme_configuration", quit_flag=128, options=255),
)


def build_fixture(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    target, _ = result_writer_call(layout)
    payload, symbols = assemble("road_result_probe.S", "result-probe", output, layout.file_backed_bytes + padding,
                                {"result_entry": target, "result_shutdown": SHUTDOWN})
    site = layout.data_file_offset + PROBE_CALL
    patched, edits = patch_road(source, layout, [
        (site, "e8a67bfeff", branch(b"\xe8", site, len(source) + padding + symbols["result_probe"])),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    edits[0]["output_file_offset"] = hex(load_le(binary).data_file_offset + PROBE_CALL)
    return binary, {"result_writer": hex(target), "append": extension, "hooks": edits}


def snapshot(data):
    status, hud_rank = OUTPUT_HEADER.unpack_from(data)
    start = OUTPUT_HEADER.size + CARS * CAR_SIZE
    ranking = list(RANK.iter_unpack(data[start:start + CARS * RANK.size]))
    before = data[-STATE_SIZE - 2]
    after = data[-1]
    block = data[-STATE_SIZE - 1:-1]
    return {"race_status": status, "hud_rank": hud_rank, "ranking": ranking,
            "transition": struct.unpack_from("<I", block, 0xcb)[0],
            "block_hex": block.hex(), "vga_boundary_bytes": [before, after]}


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
    if len(state) != STATE_SIZE or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    build_report = None
    if args.implementation == "c":
        road = build_result(road, output / "result-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    target = ENTRY if build_report is None else int(build_report["symbols"]["road_result_abi"], 16)
    if int(patch["result_writer"], 16) != target:
        raise ValueError("The fixture did not use the expected live result writer")
    inputs = b"".join(data for _, data, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("RESULT.IN", inputs),))
    trace = work / "RESULT.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    results = {}
    for i, (name, _, expected) in enumerate(CASES):
        row = data[i * OUTPUT_SIZE:(i + 1) * OUTPUT_SIZE]
        actual = snapshot(row) if len(row) == OUTPUT_SIZE else None
        results[name] = {"expected": snapshot(expected), "actual": actual, "passed": row == expected,
                         "first_difference": next((offset for offset, (x, y) in enumerate(zip(row, expected))
                                                   if x != y), None)}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(data) == len(CASES) * OUTPUT_SIZE and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256,
              "result_build": build_report, "patch": patch, "run": run, "trace_bytes": len(data),
              "cases": results, "passed": passed}
    dest = output / "result-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD result DOSBox check failed; see {dest}")
    print(f"{len(results)} ROAD results passed ({args.implementation}); {dest}")


if __name__ == "__main__":
    main()
