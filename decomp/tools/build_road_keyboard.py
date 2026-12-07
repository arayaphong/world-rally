#!/usr/bin/env python3
"""Build the C keyboard reader into the prepared ROAD MZ+LE executable."""

import argparse
import json
from pathlib import Path
import subprocess

from build_rally import CC_FLAGS, SOURCE
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import append_to_last_page, branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road
from le_image import load_le


KEY_BRANCH = 0x5df13
RESUME = 0x5dfb1
MOTION_HOOK = 0x5dfd6


def link_payload(output, objects, offset, entry, definitions):
    linked = output / "payload.elf"
    raw = output / "payload.bin"
    subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", f"-Ttext={offset:#x}",
                    *[f"--defsym={name}={value:#x}" for name, value in definitions.items()],
                    "-e", entry, "-o", linked, *objects], check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", linked, raw], check=True)
    symbols = {}
    for line in subprocess.check_output(["nm", "-g", "--defined-only", linked], text=True).splitlines():
        address, _, name = line.split()
        symbols[name] = int(address, 16)
    with (output / "payload.asm").open("w") as listing:
        subprocess.run(["objdump", "-d", "-Mintel", linked], stdout=listing, check=True)
    return raw.read_bytes(), symbols


def build(road, output, *, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    reference = road.read_bytes()
    layout = load_le(reference)
    output.mkdir(parents=True)
    code = output / "keyboard.o"
    abi = output / "keyboard-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_keyboard.c", "-o", code], check=True)
    defines = ["--defsym", "ROAD_TRACE_KEYS=1"] if observe else []
    subprocess.run(["as", "--32", *defines, "-o", abi, SOURCE / "road_keyboard_abi.S"], check=True)
    objects = [abi, code]
    if observe:
        observer = output / "keyboard-observer.o"
        subprocess.run(["as", "--32", "-o", observer, TESTS / "road_keyboard_observer.S"], check=True)
        objects.append(observer)
    offset = layout.file_backed_bytes
    payload, symbols = link_payload(output, objects, offset, "road_keyboard_abi",
                                    {"road_resume_controls": RESUME - layout.data_file_offset})
    binary, appended = append_to_last_page(reference, payload)
    entry = layout.data_file_offset + symbols["road_keyboard_abi"]
    if entry != len(reference) or not offset <= symbols["road_keyboard_read"] < offset + len(payload):
        raise ValueError("Unexpected placement of the C keyboard payload")
    edits = [(KEY_BRANCH, "0f8398000000", branch(b"\xe9", KEY_BRANCH, entry) + "90")]
    if observe:
        observer = layout.data_file_offset + symbols["road_observe_motion"]
        edits.append((MOTION_HOOK, "81c648010000", branch(b"\xe8", MOTION_HOOK, observer) + "90"))
    binary, records = patch_road(binary, load_le(binary), edits)
    target = output / "ROAD.EXE"
    target.write_bytes(binary)
    result = {"reference_sha256": ROAD_SHA256, "road_sha256": digest(target), "observer": observe,
              "payload": appended, "symbols": {name: hex(symbols[name]) for name in symbols if name.startswith("road_")},
              "edits": records}
    (output / "patch.json").write_text(json.dumps(result, indent=2) + "\n")
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(build(args.road, args.output))


if __name__ == "__main__":
    main()
