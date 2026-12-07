#!/usr/bin/env python3
"""Build the C speed update and keyboard reader into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import build as build_keyboard, link_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import append_to_last_page, branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


ENTRY = 0x5ef77
RESUME = 0x5f03d
BRAKE_EFFECT = 0x319fe


def build(road, output, *, keyboard=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not keyboard:
        raise ValueError("The motion observer requires the C keyboard reader")
    output.mkdir(parents=True)
    base = build_keyboard(road, output / "keyboard", observe=observe) if keyboard else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "speed.o"
    abi = output / "speed-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-mpreferred-stack-boundary=2",
                    "-mincoming-stack-boundary=2", "-c", SOURCE / "road_speed.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_speed_abi.S"], check=True)
    offset = layout.file_backed_bytes
    file_base = layout.data_file_offset
    definitions = {"road_speed_resume": RESUME - file_base, "road_brake_effect": BRAKE_EFFECT - file_base}
    payload, symbols = link_payload(output, [abi, code], offset, "road_speed_abi", definitions)
    if symbols["road_speed_abi"] != offset or not offset <= symbols["road_speed_update"] < offset + len(payload):
        raise ValueError("Unexpected placement of the C speed payload")
    appended_image, layout_report = append_to_last_page(reference, payload)
    edit = (ENTRY, "0fbae51d7369", branch(b"\xe9", ENTRY, len(reference)) + "90")
    binary, edits = patch_road(appended_image, load_le(appended_image), [edit])
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "keyboard": keyboard, "observer": observe, "payload": layout_report,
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
