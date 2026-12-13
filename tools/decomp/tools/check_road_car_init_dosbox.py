#!/usr/bin/env python3
"""Check car templates, the RALLY handoff, lap limits and the starting grid in DOSBox."""

import argparse
from dataclasses import dataclass
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_car_init import build as build_car_init
from build_road_surface import append_payload
from build_road_track_tables import build as build_track_tables
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

CARS = 8
CAR_BYTES = 0x148
CAR_TABLE = 0x4f698
TEMPLATES = 0x4ec38
HEADER = struct.Struct("<15I")
GRID = struct.Struct("<8I")
METADATA = struct.Struct("<4I")
ROW = struct.Struct("<6I")
WORD = struct.Struct("<H")
DWORD = struct.Struct("<I")
OBSERVE = 0x645d3
OVERRIDES = {
    "bad_magic": (0x645c4, "override_rally_magic", "probe_rally_entry", "OVERRIDE_MAGIC=1"),
    "bad_lap_selector": (0x645c9, "override_lap_selector", "probe_lap_entry", "OVERRIDE_COURSE=1"),
}


@dataclass(frozen=True)
class Case:
    name: str
    course: str
    state: bytes
    exit_code: int = 0
    fixture: str = ""
    compare: bool = True


def make_cases(ready):
    for cup in range(4):
        for leg in range(4):
            course = f"{cup}{leg}"
            for name, options in (("options_set", 0xfffffffe), ("options_clear", 0xffffffff)):
                state = bytearray(ready)
                struct.pack_into("<I", state, 0xc7, ~(cup * 256 + leg) & 0xffffffff)
                struct.pack_into("<I", state, 0xcf, options)
                yield Case(f"LEVEL{course}_{name}", course, bytes(state))

    reordered = bytearray(ready)
    for slot, car in enumerate((5, 3, 2, 4, 7, 1, 0, 6)):
        flags = 0xffffff00 | (3 if car == 5 else 0)
        ROW.pack_into(reordered, slot * ROW.size, car, flags, 0x81230000 + 19 * slot, 10, 20, 30)
    reordered[0xc0:0xc3] = b"RWR"
    DWORD.pack_into(reordered, 0xc3, 0x81f30304)
    yield Case("reordered_rally_grid", "00", bytes(reordered))
    for slot in range(CARS):
        DWORD.pack_into(reordered, slot * ROW.size + 4, int(slot == 2))
    yield Case("rally_without_type_display_flag", "00", bytes(reordered))

    yield Case("bad_template", "00", ready, 0x73, "bad_template")
    yield Case("bad_rally_magic", "00", ready, 0x74, "bad_magic")
    yield Case("bad_lap_selector", "00", ready, 0x74, "bad_lap_selector", False)
    for name, car in (("duplicate_rally_car", 2), ("out_of_range_rally_car", 8)):
        state = bytearray(ready)
        DWORD.pack_into(state, 0, car)
        yield Case(name, "00", bytes(state), 0x74, compare=False)


def build_fixture(road, output, kind):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    linker = {}
    defines = ()
    placements = [
        (OBSERVE, "e8dc78ffff", b"\xe8", "observe_car_init"),
        (0x5272c, "b800000000", b"\xe9", "probe_car_template_error"),
        (0x248ef, "b864000000", b"\xe9", "probe_rally_state_error"),
    ]
    if kind in OVERRIDES:
        address, label, entry, define = OVERRIDES[kind]
        call = layout.image[address:address + 5]
        if call[0] != 0xe8:
            raise ValueError(f"Expected a CALL at LE {address:#x}")
        linker[entry] = address + 5 + int.from_bytes(call[1:], "little", signed=True)
        defines = (define,)
        placements.append((address, call.hex(), b"\xe8", label))

    payload, symbols = assemble("road_car_init_probe.S", "car-init-probe", output,
                                layout.file_backed_bytes + padding, linker, defines=defines)
    edits = []
    for address, before, opcode, label in placements:
        site = layout.data_file_offset + address
        dest = len(source) + padding + symbols[label]
        edits.append((site, before, branch(opcode, site, dest)))
    if kind == "bad_template":
        first_signature = TEMPLATES + CAR_BYTES
        edits.append((layout.data_file_offset + first_signature, "6d656c00", "00000000"))
    patched, report = patch_road(source, layout, edits)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in report:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": append, "edits": report}


def check_snapshot(raw, state, course, map_file, original):
    car_table_start = HEADER.size
    grid_start = car_table_start + CARS * CAR_BYTES
    metadata_start = grid_start + GRID.size
    if len(raw) != metadata_start + CARS * METADATA.size:
        raise ValueError(f"Unexpected car snapshot size {len(raw)}")
    selector, rows, laps, driver, selection, options, magic, player, display, *defaults = HEADER.unpack_from(raw)
    map_data = map_file.read_bytes()
    expected_rows = next(i // 14 for i in range(0, len(map_data) - 1, 14)
                         if WORD.unpack_from(map_data, i)[0] == 0xffff)
    expected_options = ~DWORD.unpack_from(state, 0xcf)[0] & 0xff
    lap_limits = ((4, 4, 5, 5), (4, 5, 5, 5), (5, 5, 5, 5), (5, 5, 5, 5))
    if not expected_options:
        lap_limits = ((3, 4, 5, 5), (5, 5, 5, 5), (5, 5, 5, 5), (5, 5, 5, 5))
    expected_laps = lap_limits[int(course[0])][int(course[1])]
    expected_grid = [0] * CARS
    expected_player = DWORD.unpack_from(original, 0x52775)[0]
    expected_display = original[0x4660d]
    car_checks = []
    metadata_checks = []
    car_by_slot = []
    for slot, (car, flags, value, _, _, _) in enumerate(ROW.iter_unpack(state[:CARS * ROW.size])):
        data = TEMPLATES + car * (CAR_BYTES + 4)
        template = bytearray(original[data:data + CAR_BYTES])
        for source, dest in ((0x54, 0x5c), (0x34, 0x3c), (0xcc, 0xd0)):
            template[dest:dest + 4] = template[source:source + 4]
        if flags & 2:
            expected_player = WORD.unpack_from(template, 0xb6)[0]
            expected_display = (ord("0") + expected_player) & 0xff
        DWORD.pack_into(template, 0xcc, (DWORD.unpack_from(template, 0xcc)[0] & ~3) | (flags & 3))
        DWORD.pack_into(template, 0xc8, value)
        struct.pack_into("<i", template, 0x44, -128 if slot % 2 else 128)
        expected_grid[car] = 64 * (CARS - 1 - slot)
        distance = expected_rows * 64 - 1000 + expected_grid[car]
        struct.pack_into("<i", template, 0x24, distance)
        offset = car_table_start + CAR_BYTES * car
        car_checks.append(raw[offset:offset + CAR_BYTES] == template)
        meta = METADATA.unpack_from(raw, metadata_start + slot * METADATA.size)
        metadata_checks.append(meta == (CAR_TABLE + car * CAR_BYTES, value, 0, 0))
        car_by_slot.append({"car": car, "distance": distance, "lateral": -128 if slot % 2 else 128,
                            "flags": flags & 3, "value": value})

    checks = {
        "loaded_track": rows == expected_rows and selector == DWORD.unpack_from(state, 0xc7)[0],
        "lap_limit": laps == expected_laps,
        "driver": driver.to_bytes(4, "little")[:3] == state[0xc0:0xc3],
        "selection_options_and_consumed_magic": (selection, options, magic) ==
        (DWORD.unpack_from(state, 0xc3)[0], expected_options, 0),
        "player_type_and_display": (player, display) == (expected_player, expected_display),
        "initial_globals": defaults == [0, 0, 0, 0, 0, 0xffffffff],
        "car_records": all(car_checks),
        "grid_offsets": GRID.unpack_from(raw, grid_start) == tuple(expected_grid),
        "grid_metadata": all(metadata_checks),
    }
    return checks, {"rows": rows, "laps": laps, "options": options, "player_type": player,
                    "cars_by_slot": car_by_slot, "car_record_checks": car_checks,
                    "metadata_checks": metadata_checks, "snapshot_sha256": sha256(raw).hexdigest()}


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
    probe, _ = build([TESTS / "road_replay_probe.c"])
    builder = build_car_init if args.implementation == "c" else build_track_tables
    road = builder(original, output / "build")
    cases = [case for case in make_cases(ready) if args.implementation == "c" or case.compare]
    fixtures = {kind: build_fixture(road, output, kind) for kind in sorted({case.fixture for case in cases})}
    results = {}
    for case in cases:
        work = output / case.name
        binary, _ = fixtures[case.fixture]
        run = run_case(game, dosbox, work, binary, probe, case.state, False)
        trace = work / "CARS.OUT"
        checks = {"exit": run["dosbox_exit"] == 0 and run["dos_child_exit"] == case.exit_code,
                  "road_sha256": run["road_sha256"] == sha256(binary).hexdigest(),
                  "no_illegal_memory_access": not run["illegal_access"],
                  "snapshot": trace.is_file() == (case.exit_code == 0)}
        details = {}
        if case.exit_code == 0 and trace.is_file():
            fields, details = check_snapshot(trace.read_bytes(), case.state, case.course,
                                             game / "wrf/MAP" / f"LEVEL{case.course}.MAP", stock_image)
            checks.update(fields)
        passed = all(checks.values())
        results[case.name] = {**run, **details, "expected_exit": case.exit_code, "fixture": case.fixture,
                              "checks": checks, "passed": passed}
        failures = [name for name, ok in checks.items() if not ok]
        print(f"{case.name}: {'pass' if passed else 'fail ' + ', '.join(failures)}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "implementation": args.implementation,
              "build": json.loads((road.parent / "patch.json").read_text()),
              "fixtures": {kind or "normal": patch for kind, (_, patch) in fixtures.items()},
              "cases": results, "passed": all(case["passed"] for case in results.values())}
    dest = output / "car-init-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD car initialization DOSBox check failed; see {dest}")
    print(dest)


if __name__ == "__main__":
    main()
