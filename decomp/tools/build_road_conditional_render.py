#!/usr/bin/env python3
"""Build the conditional ROAD renderers into the DOS MZ+LE executable."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_sprite_render import build as build_sprites
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

CONDITIONAL_CALLS = {
    0x6470b: ("e88013feff", "road_shadow_abi"),
    0x6471c: ("e827000000", "road_impact_draw_abi"),
    0x64721: ("e8e1fafbff", "road_driver_draw_abi"),
}


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_sprites(road, output / "sprites", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    code = output / "conditional-render.o"
    abi = output / "conditional-render-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fwrapv", "-c", SOURCE / "road_conditional_render.c", "-o", code],
                   check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_conditional_render_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding, "road_shadow_abi", {})
    hooks = []
    for site, (before, name) in CONDITIONAL_CALLS.items():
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
