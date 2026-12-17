#!/usr/bin/env python3
"""Test the original surface selector with real lane codes from the stock course loader."""

import argparse
from collections import Counter
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools/decomp/tools"))
import check_road_surface_dosbox as surface
from check_road_track_tables_dosbox import COURSES, FIELD_BYTES, HEADER

CAPTURE = HERE.parent / "2026-12-07-road-track-tables-c"
LANES = ("left", "center", "right")
GROUND_BASE, AIR = 0x4D296, 0x4D276
TABLE_BYTES = 1024
HANDOFF = "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a"
SAVE_TABLE = r"""
    lea edx, [edi + table_name]
    xor ecx, ecx
    mov ax, 0x3c00
    int 0x21
    jc .Lfailure
    movzx ebx, ax
    lea edx, [edi + 0x4d276]
    mov ecx, 1024
    mov ax, 0x4000
    int 0x21
    jc .Lfailure
    cmp ax, 1024
    jne .Lfailure
    mov ax, 0x3e00
    int 0x21
    jc .Lfailure

"""


def ground_cases():
    raw = gzip.decompress((CAPTURE / "tables.bin.gz").read_bytes())
    metadata = json.loads((CAPTURE / "table-comparison.json").read_text())
    assert sha256(raw).hexdigest() == metadata["sha256"]
    index = {d["case"]: d for d in metadata["snapshots"]}
    map_offset = HEADER.size + sum(FIELD_BYTES[:4])
    inventory, representatives, cases = [], {}, []
    for course in COURSES:
        entry = index[f"LEVEL{course}"]
        snapshot = raw[entry["start"]:entry["start"] + entry["bytes"]]
        assert sha256(snapshot).hexdigest() == entry["sha256"]
        rows = HEADER.unpack_from(snapshot)[1]
        counts = {side: Counter() for side in LANES}
        for row in range(rows):
            height, *codes = struct.unpack_from("<h3H", snapshot, map_offset + 14 * row + 2)
            for lane, lateral, code in zip(LANES, (-401, 0, 401), codes, strict=True):
                counts[lane][code] += 1
                representatives.setdefault((course, lane, code), (course, row, height, tuple(codes), lateral, 0))
        inventory.append({"course": course, "rows": rows,
                          "lane_codes": {lane: dict(sorted(values.items())) for lane, values in counts.items()}})
        if course == "00":
            row = 12
            height, *codes = struct.unpack_from("<h3H", snapshot, map_offset + 14 * row + 2)
            for lateral in (-401, -400, 400, 401):
                cases.append((course, row, height, tuple(codes), lateral, 0))
            for offset in (0x1ffff, 0x20000):
                cases.append((course, row, height, tuple(codes), 0, offset))
    return inventory, [*(representatives[key] for key in sorted(representatives)), *cases]


def fixture(original, output):
    raw = original.read_bytes()
    layout = surface.load_le(raw)
    pad = -layout.file_backed_bytes % 4
    template = (surface.TESTS / "road_surface_contract_probe.S").read_text()
    start = template.index("    /* Two Scotland row fixtures and four descriptors")
    end = template.index("    lea edx, [edi + input_name]", start)
    assembly = output / "loaded-surface-probe.S"
    source = template[:start] + SAVE_TABLE + template[end:]
    source = source.replace(".section .note.GNU-stack", r'table_name: .asciz "C:\\SURFTAB.OUT"' + "\n\n.section .note.GNU-stack")
    assembly.write_text(source)
    payload, symbols = surface.assemble(
        assembly, "loaded-surface-probe", output, layout.file_backed_bytes + pad,
        {"road_surface_entry": surface.ENTRY, "road_surface_after_capture": surface.RESUME + 6,
         "road_surface_shutdown": surface.SHUTDOWN},
    )
    call = layout.data_file_offset + surface.CALL_SITE
    capture = layout.data_file_offset + surface.RESUME
    payload_at = len(raw) + pad
    patched, edits = surface.patch_road(raw, layout, [
        (call, "e8af030000", surface.branch(b"\xe8", call, payload_at + symbols["surface_seed"])),
        (capture, "8b462cc1c810", surface.branch(b"\xe9", capture, payload_at + symbols["surface_capture"]) + "90"),
    ])
    binary, appended = surface.append_payload(patched, bytes(pad) + payload)
    shift = surface.load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    details = {"sha256": sha256(binary).hexdigest(), "template_sha256": sha256(template.encode()).hexdigest(),
               "append": appended, "hooks": edits}
    return binary, details, layout.image


def describe(case, image):
    course, row, height, codes, lateral, above = case
    side = 0 if lateral < -400 else 2 if lateral > 400 else 1
    code = codes[side]
    descriptor = AIR if above >= 0x20000 else GROUND_BASE + (code >> 1) * 32
    factor = struct.unpack_from("<i", image, descriptor)[0]
    surface_id = struct.unpack_from("<H", image, descriptor + 8)[0]
    prepared = {"distance": row * 64, "lateral": lateral, "speed": 0x5000, "base_limit": 0x80000,
                "base_rate": 0x1000, "slope": 0, "height": height * 65536 + above, "ground": height * 65536,
                "height_offset": 0, "height_correction": 0, "flags": 0x20000003, "timer": 0, "phase": 0,
                "pulse": 0, "boost": 0, "mode": 1, "delta": 1}
    values = {"descriptor": descriptor, "surface_id": surface_id, "rate": (factor * 0x1000) >> 16,
              "limit": (factor * 0x80000) >> 16, "grounded": int(above < 0x20000)}
    return {"course": course, "track_row": row, "lane_codes": list(codes), "lane": LANES[side], "selected_code": code,
            "height_above_ground": above, "input": prepared, "executable_table_prediction": values}


def from_loaded_table(case, table):
    descriptor = case["executable_table_prediction"]["descriptor"]
    factor, = struct.unpack_from("<i", table, descriptor - AIR)
    surface_id, = struct.unpack_from("<H", table, descriptor - AIR + 8)
    return {"descriptor": descriptor, "surface_id": surface_id,
            "rate": (factor * case["input"]["base_rate"]) >> 16,
            "limit": (factor * case["input"]["base_limit"]) >> 16,
            "grounded": int(case["height_above_ground"] < 0x20000)}, factor


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = (getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output"))
    road = game / "WorldRal/ROAD.EXE"
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(road.read_bytes()).hexdigest() != surface.ROAD_SHA256 or sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected the prepared WAV build and captured Scotland handoff")
    output.mkdir(parents=True)
    launcher, _ = surface.build([surface.TESTS / "road_replay_probe.c"])
    binary, patch, image = fixture(road, output)
    inventory, selected = ground_cases()
    cases = [describe(case, image) for case in selected]
    runs = {}
    for course in sorted({case["course"] for case in cases}):
        samples = [case for case in cases if case["course"] == course]
        ready = bytearray(state)
        struct.pack_into("<I", ready, 0xc7, ~(int(course[0]) * 256 + int(course[1])) & 0xffffffff)
        packed = b"".join(surface.INPUT.pack(*(surface.bits(case["input"][field]) for field in surface.INPUT_FIELDS))
                          for case in samples)
        work = output / f"LEVEL{course}"
        status = surface.run_case(game, dosbox, work, binary, launcher, ready, False,
                                  fixture_files=(("SURFACE.IN", packed),))
        raw_path = work / "SURFACE.OUT"
        raw = raw_path.read_bytes() if raw_path.exists() else b""
        table_path = work / "SURFTAB.OUT"
        table = table_path.read_bytes() if table_path.exists() else b""
        record = {"run": status, "trace_sha256": {"SURFACE.IN": sha256(packed).hexdigest(),
                                                  "SURFACE.OUT": sha256(raw).hexdigest(),
                                                  "SURFTAB.OUT": sha256(table).hexdigest()},
                  "record_count": len(samples)}
        rows = list(surface.OUTPUT.iter_unpack(raw)) if len(raw) % surface.OUTPUT.size == 0 else []
        for index, case in enumerate(samples):
            actual = dict(zip(surface.OUTPUT_FIELDS, rows[index], strict=True)) if index < len(rows) else {}
            case["actual"] = actual
            case["passed"] = False
            if len(table) == TABLE_BYTES:
                case["expected"], case["loaded_factor"] = from_loaded_table(case, table)
                case["passed"] = len(rows) == len(samples) and all(
                    actual.get(field) == value for field, value in case["expected"].items())
            case["offset"] = index * surface.OUTPUT.size
        runs[course] = record
    success = (all(case["passed"] for case in cases)
               and all(r["run"]["dosbox_exit"] == r["run"]["dos_child_exit"] == 0
                       and not r["run"]["illegal_access"] for r in runs.values()))
    report = {"reference_sha256": surface.ROAD_SHA256, "handoff_sha256": HANDOFF, "patch": patch, "inventory": inventory,
              "courses_probed": list(runs), "cases": cases, "runs": runs, "passed": success}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    if not success:
        raise SystemExit(f"Loaded surface check failed, see {output / 'report.json'}")
    print(f"{len(cases)} loaded-surface cases passed across {len(runs)} courses")


if __name__ == "__main__":
    main()
