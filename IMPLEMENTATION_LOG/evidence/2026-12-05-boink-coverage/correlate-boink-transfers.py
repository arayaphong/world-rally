#!/usr/bin/env python3
"""Compare the static BOINK transfer model with one or more address traces."""

import argparse
from collections import Counter
import csv
import json
import mmap
from pathlib import Path
import re
import struct

RECORD = struct.Struct("<QIIIHBB")
HDR = b"WRFPC1\0\0"
SCANLINE_CALL = 0x23DF5
BOINK_SHA256 = "7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25"
PROCEDURES = Path(__file__).resolve().parent.parent / "2026-12-05-modern-os-port-1-3-le/BOINK-procedures.csv"


def direct_scanline_targets(path, base, object_size):
    targets = Counter()
    count = 0
    previous = False
    with path.open("rb") as stream, mmap.mmap(stream.fileno(), 0, access=mmap.ACCESS_READ) as trace:
        if trace[:len(HDR)] != HDR:
            raise ValueError(f"invalid address trace {path}")
        partial = (len(trace) - len(HDR)) % RECORD.size
        with memoryview(trace)[len(HDR):len(trace) - partial] as body:
            for _, linear, ip, prefix, segment, mode, irq in RECORD.iter_unpack(body):
                if previous:
                    in_image = mode == 3 and base <= linear < base + object_size
                    dest = f"le+{linear - base:x}" if in_image else f"{segment:04x}:{ip:08x}"
                    targets[dest] += 1
                    previous = False
                if irq == 0 and mode == 3 and linear == base + SCANLINE_CALL:
                    if prefix != 0x16E8:
                        raise ValueError("unexpected recorded opcode at the direct scanline CALL")
                    previous = True
                    count += 1
    return count, targets


def observed(path):
    coverage = json.loads(path.read_text())
    if coverage["image_sha256"] != BOINK_SHA256:
        raise ValueError(f"trace does not match the original BOINK image: {path}")
    found = {}
    for site in coverage["original_sites"]:
        offsets = Counter()
        for edge in site["observed"]:
            offsets.update(edge["targets"])
        found[int(site["instruction_object_offset"], 16)] = (site["hits"], offsets)
    for site in coverage["additional_transfers"]:
        found[int(site["offset"], 16)] = (site["hits"], Counter(site["targets"]))
    raw = path.parent / "addresses.pc"
    if raw.is_file() and coverage["load_base"]:
        found[SCANLINE_CALL] = direct_scanline_targets(
            raw, int(coverage["load_base"], 16), coverage["object_size"])
    return found


def verdict(row, targets, found, hits):
    if not found:
        return "unobserved" if hits == 0 else "no observed successor"
    if row["kind"] == "software interrupt" or row["kind"] == "saved IRQ handler":
        return "runtime vector observed"
    literal = [int(value[3:], 16) + 0x10000 for value in found if value.startswith("le+")]
    if len(literal) != len(found):
        return "outside LE"
    if row["elf_address"] == "0x24987":
        return "dynamic font descriptor observed"
    if row["kind"] == "calculated loop entry":
        rule = re.fullmatch(r"(0x[0-9a-f]+) - (\d+)\*N, N=0\.\.(\d+)", targets)
        end, stride, limit = int(rule[1], 16), int(rule[2]), int(rule[3])
        valid = all(end - stride * limit <= address <= end and (end-address) % stride == 0
                    for address in literal)
    else:
        valid = set(literal) <= {int(value, 16) for value in targets.split()}
    return "matches static destinations" if valid else "outside static destinations"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inventory", type=Path, help="static transfers.csv from resolve.py")
    parser.add_argument("output", type=Path)
    parser.add_argument("coverage", type=Path, nargs="+", help="reference coverage.json with adjacent addresses.pc")
    args = parser.parse_args()
    with args.inventory.open(newline="") as source:
        expected = list(csv.DictReader(source))
    with PROCEDURES.open(newline="") as source:
        procedure_entries = {int(row["object_offset"], 16) for row in csv.DictReader(source)}
    cases = {}
    all_addresses = set()
    transfers = set()
    failed_transfers = []
    with args.output.open("w", newline="") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow(("run", "source", "object_offset", "elf_address", "kind", "hits",
                         "runtime_targets", "comparison"))
        for coverage in args.coverage:
            name = coverage.parent.parent.name
            seen = observed(coverage)
            with coverage.with_name("executed-le-addresses.csv").open(newline="") as source:
                all_addresses.update(int(row["object_offset"], 16) for row in csv.DictReader(source))
            summary = Counter()
            for row in expected:
                hits, found = seen.get(int(row["object_offset"], 16), (0, {}))
                result = verdict(row, row["static_targets"], found, hits)
                if hits:
                    transfers.add(row["object_offset"])
                if "outside" in result:
                    failed_transfers.append({"run": name, "elf_address": row["elf_address"], "targets": dict(found)})
                summary[f"{row['source']}: {result}"] += 1
                writer.writerow((name, row["source"], row["object_offset"], row["elf_address"], row["kind"],
                                 hits, " ".join(f"{target}={count}" for target, count in sorted(found.items())),
                                 result))
            cases[name] = dict(summary)
    report = {
        "reference_sha256": BOINK_SHA256,
        "unique_le_addresses": len(all_addresses),
        "procedure_entries_executed": len(procedure_entries & all_addresses),
        "procedure_entries_in_inventory": len(procedure_entries),
        "unobserved_procedure_entry_offsets": [hex(offset) for offset in sorted(procedure_entries - all_addresses)],
        "transfer_sites_observed": dict(Counter((row["source"] + ": " + row["kind"]) for row in expected
                                               if row["object_offset"] in transfers)),
        "unexplained_transfers": failed_transfers,
        "cases": cases,
    }
    summary_path = args.output.with_suffix(".json")
    summary_path.write_text(json.dumps(report, indent=2) + "\n")
    print(summary_path)
    if failed_transfers:
        raise SystemExit("unexplained destination in recorded trace")


if __name__ == "__main__":
    main()
