#!/usr/bin/env python3
"""Build the C opponent initialization into ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_car_init import build as build_car_init
from build_road_keyboard import link_payload
from build_road_lap import RANK_ENTRY
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

OPPONENT_INIT_CALL = 0x645d3
OPPONENT_INIT_BEFORE = "e8dc78ffff"


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_car_init(road, output / "car-init", observe=observe)
    source = base.read_bytes()
    layout = load_le(source)
    code = output / "opponent-init.o"
    abi = output / "opponent-init-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_opponent_init.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_opponent_init_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = link_payload(output, [abi, code], layout.file_backed_bytes + padding,
                                    "road_opponents_init_abi", {"road_opponents_rank_entry": RANK_ENTRY})
    address = layout.data_file_offset + OPPONENT_INIT_CALL
    target_address = layout.data_file_offset + symbols["road_opponents_init_abi"]
    hook = (address, OPPONENT_INIT_BEFORE, branch(b"\xe8", address, target_address))
    patched, edits = patch_road(source, layout, [hook])
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(address + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(offset) for name, offset in symbols.items() if name.startswith("road_opponents_")},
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
