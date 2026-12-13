#!/usr/bin/env python3
"""Build the C race result writer into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_road_moving import build as build_moving
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import RESULT_CALL
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

ENTRY = 0x2471d
BEFORE = "e895b1fcff"


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_moving(road, output / "moving", observe=observe)
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "result.o"
    abi = output / "result-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_result.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_result_abi.S"], check=True)
    padding = -layout.file_backed_bytes % 4
    offset = layout.file_backed_bytes + padding
    payload, symbols = link_payload(output, [abi, code], offset, "road_result_abi",
                                    {"road_result_rank_entry": 0x5c285})
    at = layout.data_file_offset + RESULT_CALL
    call = branch(b"\xe8", at, layout.data_file_offset + symbols["road_result_abi"])
    patched, edits = patch_road(reference, layout, [(at, BEFORE, call)])
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(at + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": append,
              "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith("road_result_")},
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
