#!/usr/bin/env python3
"""Build ROAD's C VGA presentation path into the DOS MZ+LE executable."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_conditional_render import build as build_conditional
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

PRESENT_CALL = 0x64683
LE_PRESENTER = 0x49729
HUD_SITES = {"rank": (0x4981e, 0x4892d), "lap": (0x49823, 0x48964), "speed": (0x49828, 0x4899d)}


def direct_call(layout, site):
    call = layout.image[site:site + 5]
    target = site + len(call) + int.from_bytes(call[1:], "little", signed=True)
    if len(call) != 5 or call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
        raise ValueError(f"Unexpected CALL at {site:#x}")
    return call, target


def build(road, output, *, observe=False):
    output.mkdir(parents=True)
    base = build_conditional(road, output / "conditional", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    targets = {}
    for name, (direct, sampled) in HUD_SITES.items():
        _, first = direct_call(layout, direct)
        _, second = direct_call(layout, sampled)
        if first != second:
            raise ValueError(f"Conflicting HUD targets for {name}")
        targets[f"road_{name}_renderer"] = first

    code = output / "present.o"
    abi = output / "present-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fwrapv", "-minline-all-stringops",
                    "-c", SOURCE / "road_present.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_present_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_present_abi", targets)
    call, original = direct_call(layout, PRESENT_CALL)
    if original != LE_PRESENTER:
        raise ValueError("Expected the LE presentation call in the base build")
    address = layout.data_file_offset + PRESENT_CALL
    hook = branch(b"\xe8", PRESENT_CALL, symbols["road_present_abi"])
    patched, edits = patch_road(source, layout, [(address, call.hex(), hook)])
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(address + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(offset) for name, offset in symbols.items() if name.startswith("road_")},
              "hud_calls": {name: hex(symbols[f"road_present_{name}_call"]) for name in HUD_SITES}, "edits": edits}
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
