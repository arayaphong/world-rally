#!/usr/bin/env python3
"""Build the C surface update into the prepared ROAD MZ+LE."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import sys

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_speed import build as build_speed
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, patch_road
from le_image import load_le

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from apply_wav_patch import extend_le


ENTRY = 0x5057b
RESUME = 0x50739
HEADER_FIELDS = {
    0x14: "module_pages", 0x2c: "last_page_bytes", 0x30: "fixup_bytes", 0x38: "loader_bytes",
    0x50: "resource_table", 0x58: "resident_names", 0x5c: "entry_table",
    0x68: "fixup_pages", 0x6c: "fixup_records", 0x70: "import_modules",
    0x78: "import_procedures", 0x80: "file_data",
}


def append_payload(reference, payload):
    old = load_le(reference)
    original_data = reference[old.data_file_offset:]
    binary = extend_le(reference, original_data + payload)
    new = load_le(binary)
    image_end = old.image_base + len(original_data) + len(payload)
    # The LE extender moves the separate stack object if code reaches its base.
    stack_base = max(old.stack_base, (image_end + 0xffff) & ~0xffff)
    if (new.fixups != old.fixups or new.duplicate_fixups != old.duplicate_fixups
            or new.stack_base != stack_base or new.stack_size != old.stack_size or new.image_base != old.image_base
            or binary[new.data_file_offset:] != original_data + payload):
        raise ValueError("Appending code changed the existing ROAD LE image or stack")
    header, = struct.unpack_from("<I", reference, 0x3c)
    obj, = struct.unpack_from("<I", reference, header + 0x40)
    fields = {**HEADER_FIELDS, obj: "object_1_bytes", obj + 16: "object_1_pages", obj + 28: "object_2_base",
              obj + 36: "object_2_page_index"}
    edits = []
    for at, name in fields.items():
        before = reference[header + at:header + at + 4]
        after = binary[header + at:header + at + 4]
        if before != after:
            edits.append({"field": name, "file_offset": hex(header + at), "before": before.hex(), "after": after.hex()})
    report = {"object_offset": hex(old.file_backed_bytes), "file_offset": hex(new.data_file_offset + old.file_backed_bytes),
              "length": len(payload), "sha256": sha256(payload).hexdigest(), "header_edits": edits,
              "added_pages": new.page_count - old.page_count}
    return binary, report


def build(road, output, *, integrated=True, observe=False):
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    if observe and not integrated:
        raise ValueError("The motion observer requires the integrated keyboard and speed build")
    output.mkdir(parents=True)
    base = build_speed(road, output / "speed", observe=observe) if integrated else road
    reference = base.read_bytes()
    layout = load_le(reference)
    code = output / "surface.o"
    abi = output / "surface-abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", SOURCE / "road_surface.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, SOURCE / "road_surface_abi.S"], check=True)
    offset = layout.file_backed_bytes
    payload, symbols = link_payload(output, [abi, code], offset, "road_surface_abi", {"road_surface_resume": RESUME})
    if symbols["road_surface_abi"] != offset or not offset <= symbols["road_surface_update"] < offset + len(payload):
        raise ValueError("Unexpected placement of the C surface payload")
    entry_file = layout.data_file_offset + ENTRY
    edit = (entry_file, "8baecc000000", branch(b"\xe9", entry_file, len(reference)) + "90")
    patched, edits = patch_road(reference, layout, [edit])
    binary, layout_report = append_payload(patched, payload)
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
