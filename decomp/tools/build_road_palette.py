#!/usr/bin/env python3
"""Build ROAD's C DAC setup, fades and track palette into its DOS MZ+LE executable."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_present import build as build_present
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

PALETTE_CALLS = {
    0x64628: ("e8974effff", "road_enter_palette_abi"),
    0x6462d: ("e8d24effff", "road_setup_palette_abi"),
    0x64632: ("e841bdf9ff", "road_wait_palette_abi"),
    0x64637: ("e89055ffff", "road_seed_palette_abi"),
    0x64664: ("e8eb4effff", "road_exit_palette_abi"),
}
TRACK_PATCH = 0x530fd, "66bac803b0c0ee"


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_present(road, output / "present", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    inherited = json.loads((base.parent / "patch.json").read_text())
    code = output / "palette.o"
    abi = output / "palette-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fwrapv", "-minline-all-stringops",
                    "-c", SOURCE / "road_palette.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_palette_abi.S"], check=True)
    pad = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + pad, "road_enter_palette_abi",
                                    {"road_publish_result": 0x59583, "road_resume_track_palette": 0x53143})
    hooks = [(layout.data_file_offset + site, before, branch(b"\xe8", site, symbols[name]))
             for site, (before, name) in PALETTE_CALLS.items()]
    track_site, track_before = TRACK_PATCH
    track_jump = branch(b"\xe9", track_site, symbols["road_track_palette_abi"]) + "9090"
    hooks.append((layout.data_file_offset + track_site, track_before, track_jump))
    patched, edits = patch_road(source, layout, hooks)
    binary, append = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append, "hud_calls": inherited["hud_calls"],
              "symbols": {**inherited["symbols"], **{name: hex(offset) for name, offset in symbols.items()
                                                    if name.startswith("road_")}}, "edits": edits}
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
