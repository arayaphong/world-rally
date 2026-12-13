#!/usr/bin/env python3
"""Build the C minimap and on-track notice renderers into ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_hud_race import build as build_race
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

MINIMAP_CALLS = ((0x49ec7, "e841030000"), (0x4982f, "e8d9090000"))
NOTICE_CALLS = ((0x49ecc, "e8f1010000"),)


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_race(road, output / "race-hud", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    shared = json.loads((base.parent / "patch.json").read_text())["symbols"]
    definitions = {"road_scene_text": int(shared["road_hud_text"], 16),
                   "road_scene_copy_outline": int(shared["road_hud_glyph"], 16)}
    code = output / "hud-scene.o"
    abi = output / "hud-scene-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_hud_scene.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_hud_scene_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_hud_minimap_abi", definitions)
    hooks = []
    for name, sites in (("road_hud_minimap_abi", MINIMAP_CALLS), ("road_hud_notices_abi", NOTICE_CALLS)):
        target_address = layout.data_file_offset + symbols[name]
        for site, before in sites:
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
                          if name.startswith(("road_hud_", "road_scene_"))},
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
