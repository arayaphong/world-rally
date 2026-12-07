#!/usr/bin/env python3
"""Install the C track-table initializers in the ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_track_input import build as build_track_input
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

HOOKS = (
    (0x67fc5, "66833eff7405", b"\xe9", "road_track_rows_abi"),
    (0x645f6, "e828340000", b"\xe8", "road_track_groups_abi"),
    (0x645fb, "e8954cffff", b"\xe8", "road_track_moving_abi"),
    (0x64600, "e83274ffff", b"\xe8", "road_track_triggers_abi"),
    (0x64605, "e89a87feff", b"\xe8", "road_track_elevation_abi"),
    (0x52946, "e809000000", b"\xe8", "road_track_oscillators_abi"),
)
LE_ENTRIES = {
    "road_track_map_format_error": 0x681a5,
    "road_track_groups_error": 0x67a59,
    "road_track_moving_error": 0x5939f,
}


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_track_input(road, output / "track-input", observe=observe)
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "track-tables.o"
    abi = output / "track-tables-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_track_tables.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_track_tables_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    offset = layout.file_backed_bytes + padding
    payload, symbols = link_payload(output, [abi, code], offset, "road_track_rows_abi", LE_ENTRIES)
    patches = []
    for address, before, opcode, symbol in HOOKS:
        at = layout.data_file_offset + address
        jump = branch(opcode, at, layout.data_file_offset + symbols[symbol])
        patches.append((at, before, jump + "90" * (len(before) // 2 - 5)))
    patched, edits = patch_road(reference, layout, patches)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith("road_track_")},
              "edits": edits}
    (output / "patch.json").write_text(json.dumps(report, indent=2) + "\n")
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(build(args.road, args.output))


if __name__ == "__main__":
    main()
