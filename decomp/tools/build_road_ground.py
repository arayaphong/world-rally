#!/usr/bin/env python3
"""Build the C ground sampler into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload, build as build_surface
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


ENTRY = 0x501e7
RESUME = 0x502b7


def build(road, output, *, integrated=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not integrated:
        raise ValueError("The motion observer requires the integrated build")
    output.mkdir(parents=True)
    base = build_surface(road, output / "surface", observe=observe) if integrated else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "ground.o"
    abi = output / "ground-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_ground.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_ground_abi.S"], check=True)
    offset = layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_ground_abi", {"road_ground_resume": RESUME})
    if symbols["road_ground_abi"] != offset or not offset <= symbols["road_ground_update"] < offset + len(payload):
        raise ValueError("Unexpected placement of the C ground payload")
    entry_file = layout.data_file_offset + ENTRY
    patched, edits = patch_road(reference, layout, [(entry_file, "608b462499", branch(b"\xe9", entry_file, len(reference)))])
    binary, layout_report = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": integrated, "observer": observe, "payload": layout_report,
              "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith("road_")},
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
