#!/usr/bin/env python3
"""Compare a generic VGA helper compiled from C with ROAD's original DOS helper."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import SOURCE, build
from check_boink_dosbox_handoff import digest
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


CALL_AT = 0x306f0
ORIGINAL_CALL = "e845dafdff"
BRANCH_AT = 0x306ff
ORIGINAL_BRANCH = "0f828a020000"


def build_payload(output, expected_mode):
    output.mkdir()
    c_obj = output / "check.o"
    asm_obj = output / "abi.o"
    linked = output / "payload.elf"
    raw = output / "payload.bin"
    subprocess.run([
        "gcc", "-m32", "-march=i386", "-Os", "-ffreestanding", "-fno-pic", "-fno-pie",
        "-fno-stack-protector", "-fno-asynchronous-unwind-tables", "-fno-unwind-tables",
        "-Wall", "-Wextra", "-Werror", f"-DVGA_EXPECTED_MODE={expected_mode:#x}",
        "-c", SOURCE / "vga_mode_check.c", "-o", c_obj,
    ], check=True)
    subprocess.run(["as", "--32", "-o", asm_obj, TESTS / "road_vga_call_probe.S"], check=True)
    subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "-Ttext=0", "-e", "road_vga_check_abi",
                    "-o", linked, asm_obj, c_obj], check=True)
    subprocess.run(["objcopy", "-O", "binary", "-j", ".text", linked, raw], check=True)
    symbols = {}
    for line in subprocess.check_output(["nm", "--defined-only", linked], text=True).splitlines():
        address, _, name = line.split()
        symbols[name] = int(address, 16)
    with (output / "payload.asm").open("w") as listing:
        subprocess.run(["objdump", "-d", "-Mintel", linked], stdout=listing, check=True)
    return raw.read_bytes(), symbols


def append_to_last_page(reference, payload):
    layout = load_le(reference)
    header, = struct.unpack_from("<I", reference, 0x3c)
    object_table = header + struct.unpack_from("<I", reference, header + 0x40)[0]
    last_page = header + 0x2c
    old_size, = struct.unpack_from("<I", reference, object_table)
    old_last_page, = struct.unpack_from("<I", reference, last_page)
    new_size = old_size + len(payload)
    new_last_page = old_last_page + len(payload)
    if (old_size != layout.file_backed_bytes or new_last_page > layout.page_size
            or layout.image_base + new_size > layout.stack_base):
        raise ValueError("ROAD has no room for the C payload in its existing final LE page")
    binary = bytearray(reference)
    struct.pack_into("<I", binary, object_table, new_size)
    struct.pack_into("<I", binary, last_page, new_last_page)
    binary.extend(payload)
    loaded = load_le(binary)
    if loaded.image[old_size:] != payload or loaded.fixups != layout.fixups:
        raise ValueError("The existing LE loader data does not describe the appended code")
    edits = [{"file_offset": hex(at), "before": reference[at:at + 4].hex(),
              "after": binary[at:at + 4].hex()} for at in (object_table, last_page)]
    return bytes(binary), {"file_offset": hex(len(reference)), "object_offset": hex(old_size),
                           "length": len(payload), "sha256": sha256(payload).hexdigest(),
                           "header_edits": edits}


def branch(opcode, at, target):
    return (opcode + struct.pack("<i", target - (at + 5))).hex()


def prepare(reference, payload, symbols, *, use_c, observe):
    binary, appended = append_to_last_page(reference, payload)
    layout = load_le(binary)
    entry = len(reference) + symbols["road_vga_check_abi"]
    observer = len(reference) + symbols["observe_vga_carry"]
    edits = []
    if use_c:
        edits.append((CALL_AT, ORIGINAL_CALL, branch(b"\xe8", CALL_AT, entry)))
    if observe:
        edits.append((BRANCH_AT, ORIGINAL_BRANCH, branch(b"\xe9", BRANCH_AT, observer) + "90"))
    patched, records = patch_road(binary, layout, edits)
    return patched, {"append": appended, "edits": records}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(argument, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    road = game / "WorldRal/ROAD.EXE"
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    reference = road.read_bytes()
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir()
    probe, _ = build([TESTS / "road_replay_probe.c"])
    payload, symbols = build_payload(output / "payload13", 0x13)
    control, control_symbols = build_payload(output / "payload12", 0x12)
    observed_reference = prepare(reference, payload, symbols, use_c=False, observe=True)
    observed_c = prepare(reference, payload, symbols, use_c=True, observe=True)
    observed_control = prepare(reference, control, control_symbols, use_c=True, observe=True)
    hook, hook_edits = prepare(reference, payload, symbols, use_c=True, observe=False)
    (output / "ROAD-C.EXE").write_bytes(hook)

    cases = {}
    for name, (image, edits), mode, expected in (
        ("reference_13", observed_reference, 0x13, 96),
        ("c_13", observed_c, 0x13, 96),
        ("reference_12", observed_reference, 0x12, 97),
        ("c_12", observed_c, 0x12, 97),
        ("altered_c_13", observed_control, 0x13, 97),
    ):
        observation = run_case(game, dosbox, output / name, image, probe, state, False, video_mode=mode)
        cases[name] = {"video_mode": hex(mode), "expected_dos_child_exit": expected, **edits, **observation}
        print(name, observation["dos_child_exit"], flush=True)
    report = {"reference_sha256": ROAD_SHA256, "dosbox":
              subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "patched_without_observer": {"road_sha256": sha256(hook).hexdigest(), **hook_edits}, "cases": cases}
    (output / "c-call.json").write_text(json.dumps(report, indent=2) + "\n")
    if any(case["dosbox_exit"] != 0 or case["illegal_access"] or
           case["dos_child_exit"] != case["expected_dos_child_exit"] for case in cases.values()):
        raise SystemExit("ROAD C call comparison failed")


if __name__ == "__main__":
    main()
