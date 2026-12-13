#!/usr/bin/env python3
"""Build ROAD's C row projection, sky compositor and road texture renderer into MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_hud_scene import build as build_hud
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

GROUND_CALLS = {
    0x646cd: ("e82debfeff", "road_prepare_rows_abi"),
    0x646f5: ("e8cab7fcff", "road_draw_sky_abi"),
    0x64706: ("e839eefeff", "road_draw_surface_abi"),
}


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_hud(road, output / "hud-scene", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    abi = output / "ground-abi.o"
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_ground_render_abi.S"], check=True)
    objects = [abi]
    for name in ("road_ground_render", "road_sky"):
        target = output / f"{name}.o"
        subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fwrapv", "-c", SOURCE / f"{name}.c", "-o", target],
                       check=True)
        objects.append(target)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, objects, layout.file_backed_bytes + padding, "road_prepare_rows_abi", {})
    hooks = []
    for site, (before, name) in GROUND_CALLS.items():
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
