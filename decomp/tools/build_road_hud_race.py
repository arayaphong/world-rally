#!/usr/bin/env python3
"""Build ROAD with C rank, clock, speed, credit and nearby-driver HUD rendering."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_hud_lap import build as build_lap
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

RANK_CALLS = ((0x4981e, "e85e000000"), (0x4892d, "e84f0f0000"))
SPEED_CALLS = ((0x49828, "e8a5060000"), (0x4899d, "e830150000"))


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_lap(road, output / "lap", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    lap_report = json.loads((base.parent / "patch.json").read_text())
    definitions = {"road_le_hud_number": 0x142a5,
                   "road_hud_text": int(lap_report["symbols"]["road_lap_draw_text"], 16)}
    code = output / "hud-race.o"
    abi = output / "hud-race-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_hud_race.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_hud_race_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_hud_rank_abi", definitions)
    hooks = []
    for name, sites in (("road_hud_rank_abi", RANK_CALLS), ("road_hud_speed_abi", SPEED_CALLS)):
        dest = layout.data_file_offset + symbols[name]
        for site, before in sites:
            at = layout.data_file_offset + site
            hooks.append((at, before, branch(b"\xe8", at, dest)))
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
                          if name.startswith(("road_hud_", "road_le_hud_"))},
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
