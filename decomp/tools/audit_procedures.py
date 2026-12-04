#!/usr/bin/env python3
"""Audit procedure evidence against the prepared DOS executable inventory."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct

from index_fade_procedures import index
from inventory import executable_header


TABLE_OFFSET = 0x04F3
TABLE = struct.Struct("<16H")
FADE = "WorldRal/LOGO/FADE.EXE"
RALLY = "WorldRal/RALLY.EXE"


def rally_procedures(data, baseline, evidence_path):
    records = json.loads(evidence_path.read_text())["records"]
    evidence, = (record for record in records if record["operation"] == "list_procedures")
    table, = (record for record in records if record["operation"] == "read_bytes")
    for record in (evidence, table):
        if record["subject"]["identity"]["sha256"] != baseline["sha256"]:
            raise ValueError("RALLY evidence does not match the prepared executable")

    base = int(evidence["analysis_profile"]["parameters"]["load_segment"], 16) << 4
    header = baseline["mz_header_bytes"]
    table_start = header + TABLE_OFFSET
    table_bytes = data[table_start:table_start + TABLE.size]
    observation = table["normalized_result"]
    if (not observation["complete"] or int(observation["address"], 16) != base + TABLE_OFFSET
            or bytes.fromhex(observation["bytes_hex"]) != table_bytes):
        raise ValueError("RALLY dispatch table does not match REA evidence")

    symbols = {}
    for row in evidence["normalized_result"]:
        offset = int(row["address"], 16) - base
        if row["procedure"]["external"] or offset in symbols or not 0 <= offset < len(data) - header:
            raise ValueError(f"unexpected RALLY procedure address: {row['address']}")
        symbols[offset] = row["value"]

    dispatch = TABLE.unpack(table_bytes)
    if any(not 0 <= offset < len(data) - header for offset in dispatch):
        raise ValueError("RALLY dispatch points outside the executable")
    return {
        "procedure_inventory_evidence": evidence["evidence_id"],
        "provider_entries": len(symbols),
        "verified_c_entries": 0,
        "dispatch_evidence": table["evidence_id"],
        "dispatch_table_file_offset": table_start,
        "dispatch_table_only_entries": len(set(dispatch) - symbols.keys()),
        "dispatch_slots": [
            {"stage": stage, "analysis_address": f"{base + offset:#x}", "image_offset": offset,
             "file_offset": header + offset, "provider_symbol": symbols.get(offset)}
            for stage, offset in enumerate(dispatch)
        ],
    }


def audit(game, baseline, fade_evidence, rally_evidence, report_paths):
    records = json.loads(baseline.read_text())["executables"]
    results = []
    seen = set()
    for entry in records:
        primary, *copies = entry["paths"]
        data = (game / primary).read_bytes()
        for relative in (primary, *copies):
            candidate = data if relative == primary else (game / relative).read_bytes()
            if (relative in seen or len(candidate) != entry["bytes"]
                    or sha256(candidate).hexdigest() != entry["sha256"]):
                raise ValueError(f"duplicate path or baseline mismatch: {relative}")
            seen.add(relative)

        header = executable_header(data)
        if any(entry.get(key) != value for key, value in header.items()):
            raise ValueError(f"executable header differs from the baseline: {primary}")
        result = {"paths": entry["paths"], "sha256": entry["sha256"], **header}
        if primary == FADE:
            procedures = index(game / primary, fade_evidence, report_paths)
            result.update(
                inventory_status="provider_entries",
                provider_entries=len(procedures),
                verified_c_entries=sum(row[6] == "verified" for row in procedures),
            )
        elif primary == RALLY:
            result.update(inventory_status="provider_entries_and_dispatch_table",
                          **rally_procedures(data, entry, rally_evidence))
        elif header["format"] == "DOS MZ + LE":
            result.update(inventory_status="le_entry_only", provider_entries=None, verified_c_entries=None)
        else:
            result.update(inventory_status="mz_entry_only", provider_entries=None, verified_c_entries=None)
        results.append(result)

    return {
        "checked_paths": len(seen),
        "distinct_executables": len(results),
        "inventory_status_counts": dict(Counter(exe["inventory_status"] for exe in results)),
        "executables": results,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("fade_evidence", type=Path)
    parser.add_argument("rally_evidence", type=Path)
    parser.add_argument("palette_report", type=Path)
    parser.add_argument("retrace_report", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    report = audit(args.game, args.baseline, args.fade_evidence, args.rally_evidence,
                   (args.palette_report, args.retrace_report))
    with args.output.open("x", encoding="utf-8") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print(f"Checked {report['checked_paths']} paths for {report['distinct_executables']} executables")


if __name__ == "__main__":
    main()
