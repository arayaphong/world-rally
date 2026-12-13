#!/usr/bin/env python3
"""Build the C HUD lap-number renderer into ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_opponent_update import build as build_opponent_update
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

LAP_CALLS = ((0x49823, "e8a1050000"), (0x48964, "e860140000"))
CONTINUATION = 0x49ec1
LE_ENTRIES = {"road_le_lap_text": 0x1432d, "road_le_lap_number": 0x142a5,
              "road_hud_lap_continue": CONTINUATION}


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_opponent_update(road, output / "opponent-update", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    code = output / "hud-lap.o"
    abi = output / "hud-lap-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_hud_lap.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_hud_lap_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_hud_lap_abi", LE_ENTRIES)
    target_address = layout.data_file_offset + symbols["road_hud_lap_abi"]
    hooks = []
    for site, before in LAP_CALLS:
        at = layout.data_file_offset + site
        hooks.append((at, before, branch(b"\xe8", at, target_address)))
    patched, edits = patch_road(source, layout, hooks)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(offset) for name, offset in symbols.items()
                          if name.startswith(("road_hud_", "road_lap_draw_", "road_le_lap_"))},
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
