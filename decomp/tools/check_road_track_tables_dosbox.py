#!/usr/bin/env python3
"""Verify ROAD builds race tables from each prepared track's MAP and OBJ in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_surface import append_payload
from build_road_track_input import build as build_track_input
from build_road_track_tables import build as build_track_tables
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

OBSERVE_CALL = 0x6460a
GROUP_CALL = 0x645f6
HEADER = struct.Struct("<9I")
FIELD_BYTES = (1024, 128, 128, 8192, 0x20d0, 0x3800, 39 * 36)
OUTPUT_BYTES = HEADER.size + sum(FIELD_BYTES)
WORD = struct.Struct("<H")
OBJECT = struct.Struct("<4H")
PAIR = struct.Struct("<2I")
COURSES = tuple(f"{cup}{leg}" for cup in range(4) for leg in range(4))


def build_fixture(road, output, *, type_override=0):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    linker = {"track_probe_oscillators_setup": 0x5291a}
    definitions = ()
    placements = [
        (OBSERVE_CALL, "e80be3feff", b"\xe8", "observe_track_tables"),
        (0x681c8, "bf00500a00", b"\xe9", "track_probe_map_error"),
        (0x67a59, "bf00000a00", b"\xe9", "track_probe_groups_error"),
        (0x5939f, "bf00000a00", b"\xe9", "track_probe_moving_error"),
    ]
    if type_override:
        call = layout.image[GROUP_CALL:GROUP_CALL + 5]
        if call[0] != 0xe8:
            raise ValueError("Expected the call that indexes object groups")
        linker["track_probe_group_entry"] = GROUP_CALL + 5 + int.from_bytes(call[1:], "little", signed=True)
        definitions = (f"TRACK_OVERRIDE_TYPE={type_override}",)
        placements.append((GROUP_CALL, call.hex(), b"\xe8", "track_probe_override_type"))
    payload, symbols = assemble("road_track_tables_probe.S", "track-tables-probe", output,
                                layout.file_backed_bytes + padding, linker, defines=definitions)
    edits = []
    for address, before, opcode, label in placements:
        site = layout.data_file_offset + address
        dest = len(source) + padding + symbols[label]
        edits.append((site, before, branch(opcode, site, dest)))
    patched, report = patch_road(source, layout, edits)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in report:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"type_override": type_override, "append": append, "hooks": report}


def group_objects(group_data, start):
    while WORD.unpack_from(group_data, start)[0] != 0xffff:
        yield start, OBJECT.unpack_from(group_data, start)
        start += OBJECT.size


def split_groups(data):
    groups = [0]
    cursor = 0
    while True:
        objects = list(group_objects(data, cursor))
        end = cursor + OBJECT.size * len(objects)
        cursor = end + WORD.size
        if WORD.unpack_from(data, cursor)[0] == 0xffff:
            return groups
        groups.append(cursor)


def check_snapshot(raw, map_file, object_file, selector):
    if len(raw) != OUTPUT_BYTES:
        raise ValueError(f"Unexpected track table snapshot size {len(raw)}")
    values = HEADER.unpack_from(raw)
    course, row_count, map_end, num_groups, num_moving, moving_cursor, num_triggers, trigger_cursor, num_osc = values
    offset = HEADER.size
    fields = []
    for size in FIELD_BYTES:
        fields.append(raw[offset:offset + size])
        offset += size
    groups, triggers, oscillators, moving, loaded_map, loaded_objects, descriptors = fields
    expected_groups = split_groups(object_file)
    rows = []
    for start in range(0, len(map_file) - 1, 14):
        group, = WORD.unpack_from(map_file, start)
        if group == 0xffff:
            break
        rows.append(group)
    else:
        raise ValueError("Expected a terminated map reference")

    def kind(sprite):
        return 0 if sprite >= 0x1000 else WORD.unpack_from(descriptors, sprite * 36)[0] >> 12

    expected_moving = []
    for i, group in enumerate(rows):
        for _, (sprite, lateral, height, distance) in group_objects(object_file, expected_groups[group]):
            if kind(sprite) in (4, 5):
                expected_moving.append(struct.pack("<3HI", sprite, lateral, height, 64 * i + distance) + b"\xff" * 22)

    objects = bytearray(object_file)
    for group in expected_groups:
        entries = list(group_objects(objects, group))
        cursor = group
        limit = group + len(entries) * OBJECT.size
        for _, (sprite, _, _, _) in entries:
            if kind(sprite) in (4, 5):
                objects[cursor:limit] = objects[cursor + OBJECT.size:limit + OBJECT.size]
                limit -= OBJECT.size
            else:
                cursor += OBJECT.size

    expected_triggers = []
    for i, group in enumerate(rows):
        for at, (sprite, _, height, distance) in group_objects(objects, expected_groups[group]):
            if len(expected_triggers) >= 16:
                break
            if kind(sprite) == 6 and (height if height < 0x8000 else height - 0x10000) < 1000:
                WORD.pack_into(objects, at + 4, (height + 0x4000) & 0xffff)
                expected_triggers.append((64 * i + distance, at))
    elevated = 0
    for group in expected_groups:
        for at, (sprite, _, height, _) in group_objects(objects, group):
            if kind(sprite) == 9:
                WORD.pack_into(objects, at + 4, (height + 200) & 0xffff)
                elevated += 1
    expected_osc = [(at, 0) for group in rows
                    for at, (sprite, _, _, _) in group_objects(objects, expected_groups[group])
                    if kind(sprite) == 8][:16]

    group_values = [item[0] for item in struct.iter_unpack("<I", groups)][:num_groups + 1]
    checks = {
        "selector": course == selector,
        "map_rows": row_count == len(rows) and map_end == 14 * len(rows) and loaded_map[:len(map_file)] == map_file,
        "object_groups": num_groups == len(expected_groups) and group_values == [*expected_groups, 0xffffffff],
        "moving_pool": (moving_cursor == 0 and num_moving == len(expected_moving)
                        and moving == b"".join(expected_moving).ljust(len(moving), b"\xff")),
        "triggers": (trigger_cursor == 0 and num_triggers == len(expected_triggers)
                     and list(PAIR.iter_unpack(triggers))[:num_triggers] == expected_triggers),
        "oscillators": num_osc == len(expected_osc) and list(PAIR.iter_unpack(oscillators))[:num_osc] == expected_osc,
        "static_objects": loaded_objects[:len(objects)] == objects,
    }
    details = {"rows": row_count, "groups": num_groups, "moving": num_moving, "triggers": num_triggers,
               "oscillators": num_osc, "elevated": elevated, "map_length": row_count * 64,
               "snapshot_bytes": len(raw), "snapshot_sha256": sha256(raw).hexdigest()}
    return checks, details


def boundary_cases():
    record = OBJECT.pack(0, 0, 0, 0)
    return (
        ("map_without_terminator", "00", 0x74, (("wrf/MAP/LEVEL00.MAP", bytes(0x20ce)),), 0),
        ("obj_without_terminator", "00", 0x75, (("wrf/MAP/LEVEL00.OBJ", bytes(0x3800)),), 0),
        ("group_table_full", "00", 0x75, (("wrf/MAP/LEVEL00.OBJ", (record + b"\xff\xff") * 256 + b"\xff\xff"),), 0),
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    parser.add_argument("--limits", action="store_true", help="also check the C table bounds with malformed assets")
    args = parser.parse_args()
    if args.limits and args.implementation != "c":
        parser.error("--limits requires the C implementation")
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    ready_state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(ready_state) != 219 or ready_state[0xc7:0xcb] != b"\xff" * 4 or ready_state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    builder = build_track_tables if args.implementation == "c" else build_track_input
    road = builder(original, output / "build")
    fixtures = {kind: build_fixture(road, output, type_override=kind) for kind in (0, 4, 6)}
    cases = [(f"LEVEL{number}", number, 0, (), 0) for number in COURSES]
    cases.extend((("trigger_table_full", "00", 0, (), 6), ("moving_table_full", "00", 0x76, (), 4)))
    if args.limits:
        cases.extend(boundary_cases())
    results = {}
    for name, number, expected_exit, extras, kind in cases:
        work = output / name
        binary, _ = fixtures[kind]
        selector = ~(int(number[0]) * 256 + int(number[1])) & 0xffffffff
        state = bytearray(ready_state)
        struct.pack_into("<I", state, 0xc7, selector)
        run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=extras)
        trace = work / "TABLES.OUT"
        checks = {"exit": run["dosbox_exit"] == 0 and run["dos_child_exit"] == expected_exit,
                  "road_sha256": run["road_sha256"] == sha256(binary).hexdigest(),
                  "no_illegal_memory_access": not run["illegal_access"],
                  "snapshot": trace.is_file() == (expected_exit == 0)}
        details = {}
        if expected_exit == 0 and trace.is_file():
            try:
                prefix = game / "wrf/MAP" / f"LEVEL{number}"
                extra_checks, details = check_snapshot(trace.read_bytes(), prefix.with_suffix(".MAP").read_bytes(),
                                                       prefix.with_suffix(".OBJ").read_bytes(), selector)
                checks.update(extra_checks)
                if kind == 6:
                    checks["reaches_trigger_capacity"] = details["triggers"] == 16
            except (ValueError, struct.error, IndexError) as error:
                details["snapshot_error"] = str(error)
                checks["snapshot_valid"] = False
        results[name] = {**run, **details, "expected_dos_child_exit": expected_exit,
                         "type_override": kind, "checks": checks, "passed": all(checks.values())}
        print(f"{name}: {'pass' if all(checks.values()) else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "implementation": args.implementation,
              "build": json.loads((road.parent / "patch.json").read_text()),
              "fixtures": {kind: patch for kind, (_, patch) in fixtures.items()},
              "cases": results, "passed": all(case["passed"] for case in results.values())}
    dest = output / "track-tables-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD track table DOSBox check failed; see {dest}")
    print(dest)


if __name__ == "__main__":
    main()
