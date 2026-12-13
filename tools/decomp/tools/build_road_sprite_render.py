#!/usr/bin/env python3
"""Build ROAD's C sprite-list preparation and two-pass dispatcher into MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_ground_render import build as build_ground
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

SPRITE_CALLS = {
    0x646d2: ("e84d320000", "road_stationary_sprites_abi"),
    0x646d7: ("e858ebfdff", "road_car_sprites_abi"),
    0x646dc: ("e8f349ffff", "road_moving_sprites_abi"),
    0x64701: ("e810050000", "road_sprite_pass_abi"),
    0x64717: ("e8fa040000", "road_sprite_pass_abi"),
}


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_ground(road, output / "ground", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    code = output / "sprite-render.o"
    abi = output / "sprite-render-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fwrapv", "-c", SOURCE / "road_sprite_render.c", "-o", code],
                   check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_sprite_render_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_stationary_sprites_abi", {})
    hooks = []
    for site, (before, name) in SPRITE_CALLS.items():
        at = layout.data_file_offset + site
        dest = layout.data_file_offset + symbols[name]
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
              "symbols": {name: hex(offset) for name, offset in symbols.items() if name.startswith("road_")},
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
