#!/usr/bin/env python3
"""Build the incremental ROAD function index in LE object coordinates."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path

from le_image import load_le


EVIDENCE = Path(__file__).resolve().parents[2] / "IMPLEMENTATION_LOG/evidence"
SEED = EVIDENCE / "2026-12-05-modern-os-port-1-3-le/ROAD-procedures.csv"
NOTES = EVIDENCE / "2026-12-06-road-le-functions/function-notes.json"
FIELDS = ("le_object", "object_offset", "file_offset", "kind", "function", "verification",
          "entry_bytes", "evidence", "dosbox_cases")


def reference_signatures(reference, layout, notes):
    for offset, note in notes.items():
        start = layout.file_offset(layout.image_base + offset)
        signature = bytes.fromhex(note["entry_bytes"])
        if start is None or not signature or reference[start:start + len(signature)] != signature:
            raise ValueError(f"Unexpected ROAD function entry at object offset {offset:#x}")


def verified_cases(note, report):
    names = []
    for test in note.get("dosbox", []):
        name = test["case"]
        case = report["cases"][name]
        marker = bytes.fromhex("66 b8 00 4c cd 21")
        marker = (marker[:2] + bytes([test["exit"]]) + marker[3:]).hex()
        matches = any(edit["file_offset"] == test["marker_file_offset"] and edit["after"] == marker
                      for edit in case["edits"])
        if (not matches or case["dosbox_exit"] != 0 or case["illegal_access"]
                or case["dos_child_exit"] != test["exit"]):
            raise ValueError(f"Unexpected DOSBox evidence for {name}")
        names.append(name)
    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("road", "dosbox_report", "output"):
        parser.add_argument(argument, type=Path)
    args = parser.parse_args()
    reference = args.road.read_bytes()
    layout = load_le(reference)
    annotation = json.loads(NOTES.read_text())
    report = json.loads(args.dosbox_report.read_text())
    if sha256(reference).hexdigest() != annotation["road_sha256"] or report["reference_sha256"] != annotation["road_sha256"]:
        raise ValueError("The ROAD file and evidence must describe the same LE image")
    notes = {int(offset, 16): note for offset, note in annotation["functions"].items()}
    reference_signatures(reference, layout, notes)

    entries = {}
    with SEED.open(newline="") as source:
        for row in csv.DictReader(source):
            offset = int(row["object_offset"], 16)
            if offset in entries or layout.file_offset(layout.image_base + offset) != int(row["file_offset"], 16):
                raise ValueError(f"Invalid seed entry at object offset {offset:#x}")
            entries[offset] = row["kind"]
    with args.output.open("x", newline="") as output:
        writer = csv.DictWriter(output, FIELDS, lineterminator="\n")
        writer.writeheader()
        for offset in sorted(entries.keys() | notes.keys()):
            note = notes.get(offset)
            cases = verified_cases(note, report) if note else []
            writer.writerow({
                "le_object": 1, "object_offset": hex(offset),
                "file_offset": hex(layout.file_offset(layout.image_base + offset)),
                "kind": entries.get(offset, "entry"),
                "function": note["label"] if note else "",
                "verification": "dosbox" if cases else "static" if note else "candidate",
                "entry_bytes": note["entry_bytes"] if note else "",
                "evidence": note["evidence"] if note else "../2026-12-05-modern-os-port-1-3-le/ROAD-procedures.csv",
                "dosbox_cases": " ".join(cases),
            })


if __name__ == "__main__":
    main()
