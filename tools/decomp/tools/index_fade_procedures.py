#!/usr/bin/env python3
"""Index Ghidra's FADE.EXE entries and mark the routines with matching test evidence."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
import struct


REPORTS = (
    ("palette-tests.json", 0x026d, "dosbox_register_and_vga_readback", "tools/fade-dos-probe/palette.c"),
    ("retrace-tests.json", 0x02a0, "dosbox_far_return_and_unchanged_vga", "tools/decomp/src/dos/vga_retrace.c"),
)
FAR_MEMORY = {"fill": (0x0309, 25), "copy": (0x0322, 38)}


def index(fade, bundle, report_paths, far_memory_report=None):
    source = fade.read_bytes()
    source_hash = sha256(source).hexdigest()
    records = json.loads(bundle.read_text())["records"]
    inventory, = (record for record in records if record["operation"] == "list_procedures")
    if inventory["subject"]["identity"]["sha256"] != source_hash:
        raise ValueError("REA inventory is for a different executable")
    base = int(inventory["analysis_profile"]["parameters"]["load_segment"], 16) << 4
    last_page_bytes, pages, _, header_paragraphs = struct.unpack_from("<4H", source, 2)
    image_file_start = header_paragraphs * 16
    image_file_end = min(len(source), (pages - 1) * 512 + (last_page_bytes or 512))
    verified = {}
    for path, (name, offset, result_key, c_source) in zip(report_paths, REPORTS, strict=True):
        report = json.loads(path.read_text())
        if (report["baseline_sha256"] != source_hash or report["routine_image_offset"] != offset
                or report["routine_file_offset"] != image_file_start + offset or report[result_key] != "pass"):
            raise ValueError(f"{path}: report does not verify the expected routine")
        verified[offset] = (c_source, name)

    if far_memory_report:
        report = json.loads(far_memory_report.read_text())
        if (report["baseline_sha256"] != source_hash
                or report["libx86emu_and_dosbox_far_return_and_memory"] != "pass"):
            raise ValueError(f"{far_memory_report}: report does not verify far memory routines")
        for name, (offset, size) in FAR_MEMORY.items():
            position = image_file_start + offset
            routine = report["routines"][name]
            if (routine["image_offset"] != offset or routine["file_offset"] != position
                    or routine["size"] != size or position + size > image_file_end
                    or routine["sha256"] != sha256(source[position:position + size]).hexdigest()):
                raise ValueError(f"{far_memory_report}: report does not verify the expected {name} routine")
            verified[offset] = ("tools/decomp/src/dos/far_memory.c", far_memory_report.name)

    entries = []
    used_addresses = set()
    for procedure in inventory["normalized_result"]:
        address = int(procedure["address"], 16)
        offset = address - base
        position = image_file_start + offset
        if position not in range(image_file_start, image_file_end) or address in used_addresses:
            raise ValueError(f"invalid or duplicate address {address:#x}")
        used_addresses.add(address)
        metadata = procedure["procedure"]
        c_source, report = verified.get(offset, ("", ""))
        entries.append((f"{address:#07x}", f"{offset:#06x}", f"{position:#06x}", procedure["value"],
                        "thunk" if metadata["thunk"] else "entry", metadata["thunk_target"],
                        "verified" if report else "listed", c_source, report))
    if not {base + offset for offset in verified}.issubset(used_addresses):
        raise ValueError("a verified routine is missing from the inventory")
    return sorted(entries)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("fade", type=Path)
    parser.add_argument("rea_bundle", type=Path)
    parser.add_argument("palette_report", type=Path)
    parser.add_argument("retrace_report", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--far-memory-report", type=Path)
    args = parser.parse_args()
    entries = index(args.fade, args.rea_bundle, (args.palette_report, args.retrace_report),
                    args.far_memory_report)
    with args.output.open("x", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow(("analysis_address", "image_offset", "file_offset", "symbol", "kind",
                         "thunk_target", "status", "c_source", "test_report"))
        writer.writerows(entries)
    print(f"Indexed {len(entries)} entries, {sum(row[4] == 'thunk' for row in entries)} thunks, "
          f"{sum(row[6] == 'verified' for row in entries)} verified routines")


if __name__ == "__main__":
    main()
