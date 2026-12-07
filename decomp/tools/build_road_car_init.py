#!/usr/bin/env python3
"""Build the C car and starting-grid initialization into ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_road_track_tables import build as build_track_tables
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

HOOKS = (
    (0x645bf, "e8aae0feff", "road_init_templates_abi"),
    (0x645c4, "e80100fcff", "road_init_rally_abi"),
    (0x645c9, "e8c84effff", "road_init_laps_abi"),
    (0x645ce, "e8a6e1feff", "road_init_grid_abi"),
)
ERROR_ENTRIES = {"road_init_template_error": 0x5270c, "road_init_state_error": 0x248cf}


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_track_tables(road, output / "track-tables", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    code = output / "car-init.o"
    abi = output / "car-init-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_car_init.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_car_init_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_init_templates_abi", ERROR_ENTRIES)
    placements = [
        (layout.data_file_offset + address, before,
         branch(b"\xe8", layout.data_file_offset + address, layout.data_file_offset + symbols[label]))
        for address, before, label in HOOKS
    ]
    patched, edits = patch_road(source, layout, placements)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith("road_init_")},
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
