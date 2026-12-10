#!/usr/bin/env python3
"""Account for known HISCORE entries, redirects, and indirect transfers in a DOS build."""

import argparse
from collections import Counter, defaultdict
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess

from build_hiscore import CALL_REDIRECTS, ENTRY_JUMPS, REFERENCE_SHA256
from le_image import load_le


INVENTORY = (Path(__file__).resolve().parents[2] / "IMPLEMENTATION_LOG/evidence/2026-12-05-modern-os-port-1-3-le")
DIRECT_CALL = re.compile(r"^[ \t]*([0-9a-f]+):[^\n]*\tcall[ \t]+0x([0-9a-f]+)(?:[ \t]+[^\n]*)?$", re.MULTILINE)
SCENE = {
    0x22b79: "LE entry register setup and setup version check surrounding the C calls",
}
SCENE_REPLACED = {
    0x607: "keyboard state reset in hiscore_run_scene",
    0x72c: "hiscore_timer_stop",
    0x88d: "hiscore_timer_wait",
    0x1461c: "glyph map in hiscore_load_fonts",
    0x14818: "hiscore_load_fonts",
    0x22075: "hiscore_music_start",
    0x22092: "hiscore_music_stop",
    0x222f9: "gain reset in hiscore_music_fade and hiscore_music_stop",
    0x22d87: "hiscore_music_fade",
    0x23b66: "hiscore_palette_seed",
    0x23bbd: "hiscore_palette_tick",
    0x242e9: "hiscore_begin_scene",
    0x2430f: "hiscore_end_scene",
    0x4492d: "hiscore_load_portraits",
    0x449c3: "hiscore_load_scores",
    0x44bdc: "hiscore_compose",
    0x458ea: "hiscore_index_rows",
    0x45a4a: "hiscore_prepare_scene",
    0x45a86: "hiscore_palette_start",
    0x45b0f: "hiscore_update",
    0x45bca: "hiscore_load_background",
    0x45c32: "hiscore_background",
    0x4e5bc: "hiscore_present",
    0x4e5db: "hiscore_clear_frame",
    0x4e69c: "hiscore_prepare_scene",
    0x4e701: "frame sequence in hiscore_run_scene",
    0x4e740: "WAV start in hiscore_music_start",
    0x4e770: "WAV gain in hiscore_music_fade and hiscore_music_stop",
    0x4e796: "WAV polling in hiscore_run_scene",
    0x4e7a9: "WAV stop in hiscore_music_stop",
}
RUNTIME = {
    0x348: "PMODE/W LE entry",
    0x4ec: "DOS memory service",
    0x502: "DOS asset open and error exit",
    0x561: "DOS close",
    0x573: "DOS seek and length",
    0x5b4: "DOS read for remaining LE resource loaders",
    0x5c6: "DOS write wrapper",
    0x5d8: "DPMI vector lookup",
    0x5ea: "DPMI vector installation",
    0x697: "VGA retrace wait, called by the C music fade",
    0x81e: "IRQ1 PIC acknowledgement and IRET, called by the C entry adapter",
    0x826: "IRQ1 installation helper",
    0x86a: "IRQ1 restoration helper",
    0x8cb: "DOS text on error exit",
    0x8ea: "legacy DOS read/write open check in the original setup and score paths",
    0x21a0a: "16-bit GrIP driver link, DPMI DOS memory and code descriptor",
    0x21c37: "16-bit GrIP driver unlink and DPMI resource cleanup",
    0x22db1: "IRQ0 entry used for installation retry, split retrace and optional input devices",
}
RUNTIME_REPLACED = {0x365: "hiscore_start_runtime", 0x4d3: "hiscore_exit_runtime",
                    0x5fc: "DOS termination in hiscore_exit_runtime", 0x600: "DOS service in hiscore_exit_runtime",
                    0x659: "BIOS video mode query and comparison in hiscore_run_scene",
                    0x6e0: "hiscore_timer_start, including fallback to the original IRQ0 handler",
                    0x757: "PIT calibration after successful installation in hiscore_timer_start",
                    0x21d08: "hiscore_grip_start",
                    0x21e3d: "hiscore_grip_stop",
                    0x21e58: "hiscore_grip_poll",
                    0x23370: "bounded root_line_end scan before reading SETUP.CFG",
                    0x233fe: "PIT measurement of VGA retrace and copy duration in hiscore_measure_display",
                    0x234fc: "hiscore_directory used by hiscore_read_setup",
                    0x2352d: "hiscore_directory used by hiscore_load_scores",
                    0x2354b: "ROOTS.DIR loading in hiscore_read_setup",
                    0x2359b: "hiscore_read_setup",
                    0x237c6: "split delay calculation in hiscore_configure_split"}
EXTRA_RANGES = {0x5fc: 0x5ff, 0x7b0: 0x823, 0x81e: 0x823, 0x826: 0x869,
                0x86a: 0x88c, 0x22d45: 0x22d86, 0x22db1: 0x22f42}
VECTORS = {0x10: "BIOS video", 0x21: "DOS", 0x31: "DPMI"}


def csv_rows(path):
    with path.open(newline="") as file:
        return list(csv.DictReader(file))


def disassemble(image, first, end):
    return subprocess.check_output(["objdump", "-D", "-b", "binary", "-m", "i386", "-Mintel",
                                    "--insn-width=16", f"--start-address={first}",
                                    f"--stop-address={end + 1}", image], text=True)


def branch_target(image, site):
    return site + 5 + struct.unpack_from("<i", image, site + 1)[0]


def audit(reference, candidate, patch, output):
    if (sha256(reference).hexdigest() != REFERENCE_SHA256 or patch["reference_sha256"] != REFERENCE_SHA256 or
            sha256(candidate).hexdigest() != patch["hiscore_sha256"]):
        raise ValueError("expected the prepared reference and its verified C build")
    output.mkdir(parents=True)
    original, rebuilt = load_le(reference), load_le(candidate)
    if original.fixups != rebuilt.fixups:
        raise ValueError("LE object fixups changed")
    image = output / "reference-image.bin"
    image.write_bytes(original.image)
    symbols = {name: int(value, 16) for name, value in patch["symbols"].items()}
    redirected = {}
    for site, (before, name) in (ENTRY_JUMPS | CALL_REDIRECTS).items():
        file_offset = original.data_file_offset + site
        opcode = 0xe8 if site in CALL_REDIRECTS else 0xe9
        if (reference[file_offset:file_offset + len(before) // 2].hex() != before or
                rebuilt.image[site] != opcode or branch_target(rebuilt.image, site) != symbols[name] or
                not original.file_backed_bytes <= symbols[name] < rebuilt.file_backed_bytes):
            raise ValueError(f"redirect at {site:#x} differs from the build contract")
        entry = 0x14649 if site == 0x14653 else site
        redirected[entry] = {"site": hex(site), "c_entry": name, "c_offset": hex(symbols[name])}

    declared = csv_rows(INVENTORY / "HISCORE-procedures.csv")
    ranges = {int(row["object_offset"], 16): [tuple(int(value, 16) for value in part.split("-"))
              for part in row["body_object_ranges_inclusive"].split()] for row in declared}
    ranges.update({entry: [(entry, end)] for entry, end in EXTRA_RANGES.items()})
    incoming = defaultdict(set)
    with (output / "retained-sites.asm").open("w") as listing:
        for entry, segments in sorted(ranges.items()):
            for start, end in segments:
                assembly = disassemble(image, start, end)
                if entry in SCENE or entry in EXTRA_RANGES:
                    listing.write(assembly)
                for site, target in DIRECT_CALL.findall(assembly):
                    incoming[int(target, 16)].add(int(site, 16))

    entries = []
    for entry in sorted(ranges):
        note = "coverage of this entry is still open"
        status = "open"
        if entry in redirected:
            status = "redirected-entry"
            note = redirected[entry]["c_entry"]
        elif entry in SCENE_REPLACED:
            status, note = "replaced-on-scene-path", SCENE_REPLACED[entry]
        elif entry in RUNTIME_REPLACED:
            status, note = "replaced-on-runtime-path", RUNTIME_REPLACED[entry]
        elif entry in SCENE:
            status, note = "retained-scene-LE", SCENE[entry]
        elif entry in RUNTIME:
            status, note = "retained-runtime-LE", RUNTIME[entry]
        elif 0x4e7d6 <= entry <= 0x4f303:
            status, note = "embedded-WAV-C", "shared wav.c and solo.c payload"
        elif original.image[entry] == rebuilt.image[entry] == 0xc3:
            status, note = "ret-stub", "RET at the indexed entry in both images"
        kept_calls = [site for site in incoming[entry] if rebuilt.image[site:site + 5] == original.image[site:site + 5]]
        entries.append({"object_offset": hex(entry), "status": status, "note": note,
                        "reference_direct_call_sites": " ".join(map(hex, sorted(incoming[entry]))),
                        "unchanged_direct_call_sites": " ".join(map(hex, sorted(kept_calls)))})

    transfers = {int(row["instruction_object_offset"], 16): int(row["procedure_object_offset"], 16)
                 for row in csv_rows(INVENTORY / "HISCORE-indirect.csv")}
    transfers.update({0x22dcb: 0x22db1, 0x22f06: 0x22db1, 0x82b: 0x826, 0x866: 0x826, 0x86f: 0x86a,
                      0x889: 0x86a})
    indirect = []
    for site, entry in sorted(transfers.items()):
        code = original.image[site:site + 2]
        target = "open"
        if code[0] == 0xcd:
            target = f"INT {code[1]:02X}h ({VECTORS.get(code[1], 'other')})"
        elif site == 0x14693 and code == b"\xff\xd3":
            target = "reference glyph code in resource; C text entry interprets glyph commands"
        elif site == 0x22dcb and original.image[site:site + 3] == b"\xff\x24\x85":
            table = struct.unpack_from("<I", original.image, site + 3)[0] - original.image_base
            targets = [address - original.image_base for address in struct.unpack_from("<5I", original.image, table)]
            target = f"IRQ0 table {table:#x}: " + " ".join(map(hex, targets))
        elif site == 0x22f06 and code == b"\xff\x2d":
            target = "previous IRQ0 vector saved by DPMI lookup at 0x6ea"
        indirect.append({"object_offset": hex(site), "procedure": hex(entry), "target": target})

    for filename, rows in (("procedures.csv", entries), ("indirect.csv", indirect)):
        with (output / filename).open("w", newline="") as file:
            writer = csv.DictWriter(file, fieldnames=rows[0], lineterminator="\n")
            writer.writeheader()
            writer.writerows(rows)
    summary = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": patch["hiscore_sha256"],
               "original_inventory_entries": len(declared), "original_fixups": len(original.fixups),
               "extra_entries": len(EXTRA_RANGES), "redirects": {hex(k): v for k, v in sorted(redirected.items())},
               "scene_dispatch": redirected[0x22bc2],
               "timer_vector_entry": hex(symbols["hiscore_timer_irq_abi"]),
               "entry_status_counts": dict(Counter(row["status"] for row in entries)),
               "indirect_targets": len(indirect), "unresolved_indirect_operands": sum(row["target"] == "open" for row in indirect)}
    (output / "coverage.json").write_text(json.dumps(summary, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "patch", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    audit(args.reference.read_bytes(), args.candidate.read_bytes(), json.loads(args.patch.read_text()), args.output)


if __name__ == "__main__":
    main()
