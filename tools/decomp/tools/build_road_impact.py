#!/usr/bin/env python3
"""Build the C collision response into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_object_contact import build as build_object_contact
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


ENTRY = 0x5156e
RESUME = 0x5182a
ORIGINAL = "0fbae5160f83a7000000"


def build(road, output, *, integrated=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not integrated:
        raise ValueError("The motion observer requires the integrated build")
    output.mkdir(parents=True)
    base = build_object_contact(road, output / "object-contact", observe=observe) if integrated else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "impact.o"
    abi = output / "impact-abi.o"
    # The payload is appended as .text and runs at the LE loader's chosen base.
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fno-jump-tables", "-c",
                    SOURCE / "road_impact.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_impact_abi.S"], check=True)
    offset = (layout.file_backed_bytes + 3) & ~3
    padding = offset - layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_impact_abi",
                                    {"road_impact_resume": RESUME})
    if symbols["road_impact_abi"] != offset or not offset <= symbols["road_impact_update"] < offset + len(payload):
        raise ValueError("Unexpected placement of the C impact response payload")
    file_hook = layout.data_file_offset + ENTRY
    jump = branch(b"\xe9", file_hook, len(reference) + padding)
    edit = (file_hook, ORIGINAL, jump + "90" * (len(ORIGINAL) // 2 - 5))
    patched, edits = patch_road(reference, layout, [edit])
    binary, layout_report = append_payload(patched, bytes(padding) + payload)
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
