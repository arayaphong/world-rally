#!/usr/bin/env python3
"""Export control transfers from the ROAD Scotland driving routines in LE coordinates."""

import argparse
from collections import Counter
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess

from le_image import load_le


ROAD_SHA256 = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
IMPACT_SHA256 = "8723c3c35e94c18a91883041bb204fb7f11aa4dc0372fabe534f29b9c5538a95"
ROOTS = (
    ("Wait for race ticks", 0xe36e, 0xe3ac),
    ("Outer race loop", 0x308f0, 0x30918),
    ("WAV wrapper", 0xa6a62, 0xa6a75),
    ("Update race scene", 0x7244c, 0x7253c),
    ("Update eight cars", 0x5ded8, 0x5dfe7),
    ("Reset two per-car outputs", 0x31881, 0x31894),
    ("Update car motion and lap", 0x5e37b, 0x5fca6),
    ("Sample track at updated position", 0x5dfe7, 0x5e37b),
    ("Dispatch car action and update timers", 0x6084c, 0x60dec),
    ("Brake effect request", 0x319fe, 0x31a2a),
    ("Detect contact between cars", 0x5ada6, 0x5b066),
    ("Detect contact with track objects", 0x5a06e, 0x5ab98),
    ("Draw impact effect", 0x72548, 0x7260e),
)
ROW = re.compile(r"^\s*([\da-f]+):\t([\da-f ]+)\t(\S.*?)\s*$")
OBJDUMP = ("objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel", "--insn-width=15")


def disassemble(path, start, stop):
    command = [*OBJDUMP, f"--start-address={start:#x}", f"--stop-address={stop:#x}", path]
    return subprocess.check_output(command, text=True)


def evidence_listing(path, start, stop):
    return "\n".join(line.rstrip() for line in disassemble(path, start, stop).splitlines()) + "\n"


def direct_target(operand):
    first = operand.split(" ", 1)[0]
    return int(first, 16) if re.fullmatch(r"0x[\da-f]+", first) else None


def walk(path, start, stop, jump_tables):
    """Follow in-range branches and retain the edges to routines outside the range."""
    pending = [start]
    instructions = {}
    edges = []
    while pending:
        pc = pending.pop()
        if pc in instructions:
            continue
        listing = disassemble(path, pc, stop)
        for line in listing.splitlines():
            match = ROW.match(line)
            if match is None:
                continue
            address, encoding, instruction = match.groups()
            address = int(address, 16)
            if address != pc:
                raise ValueError(f"Instruction gap at {pc:#x} in the routine at {start:#x}")
            if address in instructions:
                break
            raw = bytes.fromhex(encoding)
            if instruction.startswith(("(bad)", ".byte")):
                raise ValueError(f"Unrecognized instruction reached at {pc:#x} in the routine at {start:#x}")
            instructions[pc] = (raw.hex(), instruction)
            mnemonic, _, operand = instruction.partition(" ")
            operand = operand.strip()
            pc += len(raw)
            if mnemonic.startswith("ret") or mnemonic in ("iret", "iretd", "hlt", "ud2"):
                break
            if mnemonic.startswith("call"):
                target = direct_target(operand)
                edges.append((address, "call" if target is not None else "indirect_call", target, operand))
            elif mnemonic.startswith(("j", "loop")):
                target = direct_target(operand)
                if target is None:
                    cases = jump_tables.get(address)
                    if cases:
                        for target in cases:
                            edges.append((address, "table_jump", target, operand))
                            if start <= target < stop:
                                pending.append(target)
                    else:
                        edges.append((address, "indirect_jump", None, operand))
                else:
                    edges.append((address, "jump" if mnemonic == "jmp" else "conditional", target, operand))
                    if start <= target < stop:
                        pending.append(target)
                if mnemonic != "jmp" and pc < stop:
                    pending.append(pc)
                break
            if pc >= stop:
                raise ValueError(f"No terminating instruction before {stop:#x} in the routine at {start:#x}")
        else:
            raise ValueError(f"Disassembly stopped at {pc:#x} in the routine at {start:#x}")
    return instructions, sorted(edges)


def read_action_table(road, layout):
    base = layout.data_file_offset
    fixups = {item.source_offset: item.target_offset for item in layout.fixups}
    slots = []
    for index in range(-1, 8):
        slot = 0x52a9a + index * 4
        target, = struct.unpack_from("<I", road, base + slot)
        if fixups.get(slot) != target or not 0x52aba <= target <= 0x52f23:
            raise ValueError(f"Unexpected action table pointer at object 1 {slot:#x}")
        slots.append({"selector": index, "slot_le": hex(slot), "target_le": hex(target),
                      "target_file": hex(base + target)})
    return slots


def read_impact_table(path, output):
    data = path.read_bytes()
    if sha256(data).hexdigest() != IMPACT_SHA256:
        raise ValueError("Unexpected Scotland fixture IMPACT1.COD")
    slots = []
    with (output / "impact-code-sites.asm").open("w") as listing:
        for index, (draw_data, offset) in enumerate(struct.iter_unpack("<II", data[:0x20])):
            target = 0x20 + offset
            if not 0x20 <= target < len(data):
                raise ValueError(f"Invalid IMPACT1.COD frame target {target:#x}")
            instructions, edges = walk(path, target, len(data), {})
            if edges or not any(item[1] == "ret" for item in instructions.values()):
                raise ValueError(f"Unexpected transfer in IMPACT1.COD frame {index}")
            slots.append({"frame": index, "draw_data_file_offset": hex(0x20 + draw_data),
                          "entry_file_offset": hex(target), "return_file_offset": hex(max(instructions))})
            listing.write(f"\n# IMPACT1.COD frame {index}, entry and return\n")
            for address in (target, max(instructions)):
                encoding, instruction = instructions[address]
                listing.write(f"{address:05x}: {encoding:30} {instruction}\n")
    return slots


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("impact", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    data = args.road.read_bytes()
    if sha256(data).hexdigest() != ROAD_SHA256:
        raise SystemExit("Expected the prepared WAV ROAD.EXE")
    layout = load_le(data)
    base = layout.data_file_offset
    filename = b"data\\impact1.cod\0"
    if data[base + 0x68441:base + 0x68441 + len(filename)] != filename:
        raise SystemExit("Unexpected impact asset filename in ROAD.EXE")
    args.output.mkdir(parents=True, exist_ok=True)
    action = read_action_table(data, layout)
    impact = read_impact_table(args.impact, args.output)
    selector_counts = Counter(data[base + 0x4cea6:base + 0x4cea6 + 0x100])
    jump_tables = {0x60894: [int(slot["target_file"], 16) for slot in action]}
    report = {"road_sha256": ROAD_SHA256, "impact_sha256": IMPACT_SHA256, "object_1_file_start": hex(base),
              "routines": [], "action_table": action, "impact_table": impact, "indirect_sites": [],
              "track_object_selector_table": {"le_start": "0x4cea6", "counts": dict(sorted(selector_counts.items()))},
              "impact_asset": {"filename_le": "0x68441", "base_pointer_le": "0x64572",
                               "dos_read_call_file": "0x75f63"}}
    analyzed_entries = {start for _, start, _ in ROOTS}
    with ((args.output / "call-edges.csv").open("w", newline="") as csv_file,
          (args.output / "call-sites.asm").open("w") as listing):
        writer = csv.writer(csv_file, lineterminator="\n")
        writer.writerow(("caller_file", "caller_le", "site_file", "site_le", "kind", "target_file",
                         "target_le", "target_scope", "operand", "bytes"))
        for label, start, stop in ROOTS:
            instructions, edges = walk(args.road, start, stop, jump_tables)
            report["routines"].append({"name": label, "file_entry": hex(start), "le_entry": hex(start - base),
                                       "instructions": len(instructions),
                                       "edges": dict(sorted(Counter(edge[1] for edge in edges).items()))})
            listing.write(f"\n# {label} · LE object 1 {start - base:#x}, file {start:#x}\n")
            for address, (encoding, instruction) in sorted(instructions.items()):
                listing.write(f"{address:05x}: {encoding:30} {instruction}\n")
            for address, kind, target, operand in edges:
                if target is None:
                    resolution = "impact_asset_table" if address == 0x725d4 else "unresolved"
                    report["indirect_sites"].append({"file": hex(address), "le": hex(address - base),
                                                     "kind": kind, "operand": operand, "resolution": resolution})
                    scope = resolution
                elif start <= target < stop:
                    scope = "same_routine"
                else:
                    scope = "analyzed_entry" if target in analyzed_entries else "outside_routine_set"
                writer.writerow((hex(start), hex(start - base), hex(address), hex(address - base), kind,
                                 hex(target) if target is not None else "",
                                 hex(target - base) if target is not None else "", scope, operand,
                                 instructions[address][0]))
        listing.write("\n# Load the impact asset · file offsets\n")
        listing.write(evidence_listing(args.road, 0x75f4b, 0x75f79))
        listing.write(f"\n# Filename at file {base + 0x68441:#x}: {filename[:-1].decode('ascii')}\n")
        listing.write("\n# Effects and lap helper boundaries · file offsets\n")
        for start, stop in ((0x31894, 0x318eb), (0x318ef, 0x319fe), (0x31a2a, 0x31aad),
                            (0x31ad9, 0x31b6a), (0x31b6e, 0x31ba2), (0x31bd0, 0x31bf8),
                            (0x6491c, 0x6494a), (0x6496f, 0x64995)):
            listing.write(evidence_listing(args.road, start, stop))
    (args.output / "call-map.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
