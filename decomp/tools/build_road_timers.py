#!/usr/bin/env python3
"""Build the C race timers and transient flags into the prepared ROAD MZ+LE."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_powerup import build as build_powerup
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le


SPEED_ENTRY = 0x510d6
FLAGS_ENTRY = 0x51dd8
ICON_ENTRY = 0x51e64
COMMAND_ENTRY = 0x52f24
TARGET_ENTRY = 0x530bc
HOOKS = (
    (0x510dd, "7f7990909090", "road_timers_speed_abi", b"\xe9"),
    (FLAGS_ENTRY, "81a6cc000000ff7ff7ff", "road_timers_flags_abi", b"\xe9"),
    (ICON_ENTRY, "8b8614010000", "road_timers_icon_abi", b"\xe9"),
    (0x52f73, "6683be1801000000", "road_timers_command_abi", b"\xe9"),
    (0x6469b, "e81ceafeff", "road_timers_target_abi", b"\xe8"),
)
RESUMES = {"road_timers_speed_resume": 0x51177, "road_timers_flags_resume": 0x51df2,
           "road_timers_target_resume": 0x530e5}


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    base = build_powerup(road, output / "powerup", observe=observe)
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "timers.o"
    abi = output / "timers-abi.o"
    # The payload is appended as .text and runs at the LE loader's chosen base.
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-fno-jump-tables", "-c",
                    SOURCE / "road_timers.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_timers_abi.S"], check=True)
    offset = (layout.file_backed_bytes + 3) & ~3
    padding = offset - layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_timers_speed_abi",
                                    RESUMES)
    if symbols["road_timers_speed_abi"] != offset:
        raise ValueError("Unexpected placement of the C timer payload")
    # Cross the original moving-object loop without overwriting the following fixup.
    edits = [(layout.data_file_offset + 0x52f2c, "7445", "eb45")]
    for entry, before, symbol, opcode in HOOKS:
        file_hook = layout.data_file_offset + entry
        target = layout.data_file_offset + symbols[symbol]
        jump = branch(opcode, file_hook, target)
        edits.append((file_hook, before, jump + "90" * (len(before) // 2 - 5)))
    patched, edits = patch_road(reference, layout, edits)
    binary, layout_report = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    report = {"reference_sha256": ROAD_SHA256, "base_sha256": digest(base), "road_sha256": digest(target),
              "integrated": True, "observer": observe, "payload": layout_report,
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
