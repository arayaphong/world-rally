#!/usr/bin/env python3
"""Build the C steering update into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_ground import build as build_ground
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


HOOKS = (
    (0x50739, "8b462cc1c810", "road_steering_coefficients_abi"),
    (0x508ec, "8b462c3b4640", "road_steering_clamp_abi"),
    (0x50c5f, "397e14741e", "road_steering_decay_abi"),
    (0x5123d, "837e2c00750c", "road_steering_abi"),
    (0x5124f, "8bc525000000c0", "road_steering_bypass_abi"),
)
RESUMES = {"road_steering_coefficients_resume": 0x5077b, "road_steering_clamp_resume": 0x508f7,
           "road_steering_decay_resume": 0x50d58, "road_steering_resume": 0x514e5}


def build(road, output, *, integrated=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not integrated:
        raise ValueError("The motion observer requires the integrated build")
    output.mkdir(parents=True)
    base = build_ground(road, output / "ground", observe=observe) if integrated else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "steering.o"
    abi = output / "steering-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_steering.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_steering_abi.S"], check=True)
    offset = layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_steering_abi", RESUMES)
    needed = [symbol for _, _, symbol in HOOKS] + ["road_steering_update"]
    if any(not offset <= symbols[symbol] < offset + len(payload) for symbol in needed):
        raise ValueError("Unexpected placement of the C steering payload")
    old_file_base = layout.data_file_offset
    edits = []
    for entry, before, symbol in HOOKS:
        source = old_file_base + entry
        target = old_file_base + symbols[symbol]
        jump = branch(b"\xe9", source, target)
        edits.append((source, before, jump + "90" * (len(before) // 2 - 5)))
    patched, edits = patch_road(reference, layout, edits)
    binary, layout_report = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - old_file_base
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
