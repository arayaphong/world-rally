#!/usr/bin/env python3
"""Build the C height and recovery blocks into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_steering import build as build_steering
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


HOOKS = (
    (0x502b7, "0fbaa6d000000014", "road_height_contact_abi"),
    (0x508f7, "66837f1200", "road_height_recover_abi"),
    (0x50d58, "f7c50000900f", "road_height_prepare_abi"),
    (0x50d93, "0fbae51a0f83d2000000", "road_height_air_abi"),
    (0x51541, "668b86a6000000", "road_height_surface_ticks_abi"),
    # The unused relocation of the second instruction starts at byte five.
    (0x51dbd, "8b46648b1d", "road_height_integrate_abi"),
)
RESUMES = {
    "road_height_contact_resume": 0x50579,
    "road_height_recover_resume": 0x50c32,
    "road_height_prepare_resume": 0x50d73,
    "road_height_speed_resume": 0x510d6,
    "road_height_steering_resume": 0x5124f,
    "road_height_after_steering_resume": 0x514e5,
    "road_height_surface_ticks_resume": 0x5156e,
    "road_height_integrate_resume": 0x51dd8,
    "road_le_recovery_effect": 0x23b54,
    "road_le_landing_effect": 0x23afe,
    "road_le_takeoff_effect": 0x23b84,
}


def build(road, output, *, integrated=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not integrated:
        raise ValueError("The motion observer requires the integrated build")
    output.mkdir(parents=True)
    base = build_steering(road, output / "steering", observe=observe) if integrated else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "height.o"
    abi = output / "height-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_height.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_height_abi.S"], check=True)
    offset = layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_height_contact_abi", RESUMES)
    if any(not offset <= symbols[symbol] < offset + len(payload) for _, _, symbol in HOOKS):
        raise ValueError("Unexpected placement of the C height payload")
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
