#!/usr/bin/env python3
"""Install the C config, course handoff, and track file readers in the ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_result import build as build_result
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

HOOKS = (
    (0x233c6, "e800d2fdff", b"\xe9", "road_track_config_read_abi"),
    (0x23413, "0f8271020000", b"\xe9", "road_track_config_apply_abi"),
    (0x228eb, "e8f66a0300", b"\xe8", "road_track_course_abi"),
    (0x67ee9, "e8cc82f9ff", b"\xe9", "road_track_files_abi"),
)
LE_ENTRIES = {
    "road_track_config_read_resume": 0x233e8,
    "road_track_config_apply_resume": 0x23687,
    "road_track_config_error": 0x2368a,
    "road_track_le_check_access": 0x5cb,
    "road_track_le_open": 0x1ba,
    "road_track_le_read": 0x295,
    "road_track_le_close": 0x242,
    "road_track_le_size": 0x254,
}


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_result(road, output / "result", observe=observe)
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "track-input.o"
    abi = output / "track-input-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_track_input.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_track_input_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    offset = layout.file_backed_bytes + padding
    payload, symbols = link_payload(output, [abi, code], offset, "road_track_config_read_abi", LE_ENTRIES)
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
