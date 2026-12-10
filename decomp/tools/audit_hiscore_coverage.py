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
DIRECT_BRANCH = re.compile(
    r"^[ \t]*([0-9a-f]+):[^\n]*\t(?:call|jmp)[ \t]+0x([0-9a-f]+)[ \t]*$", re.MULTILINE)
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
    0x23b81: "reset fade state in hiscore_palette_start",
    0x23bbd: "hiscore_palette_tick",
    0x242e9: "hiscore_begin_scene",
    0x2430f: "hiscore_end_scene",
    0x24535: "create and write initial score records in hiscore_load_scores",
    0x4492d: "hiscore_load_portraits",
    0x449c3: "hiscore_load_scores",
    0x44bdc: "hiscore_compose",
    0x458ea: "hiscore_index_rows",
    0x4594c: "copy opaque runs in hiscore_overlay",
    0x459d7: "page hold, four-row scroll and end-of-table state in hiscore_update",
    0x45a4a: "hiscore_prepare_scene",
    0x45a86: "hiscore_palette_start",
    0x45b0f: "hiscore_update",
    0x45bca: "hiscore_load_background",
    0x45c32: "hiscore_background",
    0x45c42: "advance and wrap the four pointers in shift_wave",
    0x45ca7: "repeat the 64-row texture in the output loop of hiscore_background",
    0x45ce2: "copy each selected texture row in hiscore_background",
    0x45d0f: "generate the 384 by 64 texture in hiscore_background",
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
    0x697: "VGA retrace wait, called by the C music fade",
    0x81e: "IRQ1 PIC acknowledgement and IRET, called by the C entry adapter",
    0x21a0a: "16-bit GrIP driver link, DPMI DOS memory and code descriptor",
    0x21c37: "16-bit GrIP driver unlink and DPMI resource cleanup",
    0x22db1: "IRQ0 entry used for installation retry, split retrace and optional input devices",
}
LEGACY_BYPASSED = {
    0x4ec: "DOS create helper called by the replaced original score writer",
    0x502: "DOS open/error helper called from replaced LE loaders",
    0x561: "DOS close helper called from replaced LE loaders",
    0x573: "DOS seek helper called from replaced LE loaders",
    0x5b4: "DOS read helper called from replaced LE loaders",
    0x5c6: "DOS write helper called by the replaced original score writer",
    0x5d8: "DPMI vector lookup used by legacy IRQ0/IRQ1 installation",
    0x5ea: "DPMI vector installation used by legacy IRQ0/IRQ1 setup and teardown",
    0x826: "legacy IRQ1 installation helper bypassed by the IRQ0 keyboard path",
    0x86a: "legacy IRQ1 restoration helper bypassed by the IRQ0 keyboard path",
    0x8cb: "DOS text helper reached from the replaced exit path",
    0x8ea: "DOS read/write probe called from replaced setup, GrIP and score loaders",
}
ANALOG_JOYSTICK = {
    0x213d5: "game-port button and direction mapping guarded by JOYSTICK_ENABLED",
    0x21587: "read game port 201h while calibrating the joystick",
    0x21615: "joystick calibration gated by JOYSTICK_ENABLED in hiscore_run_scene",
    0x2178b: "trigger game-port sampling from the gated IRQ0 path",
    0x2183a: "first game-port sampling phase in the IRQ0 table",
    0x2188e: "second game-port sampling phase in the IRQ0 table",
    0x218e2: "third game-port sampling phase in the IRQ0 table",
    0x21975: "fourth game-port sampling phase in the IRQ0 table",
}
DATA_ENTRIES = {
    0x21caf: "m16:32 GrIP far-pointer storage filled by the DOS link routine",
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
                0x86a: 0x88c, 0x2183a: 0x2188d, 0x2188e: 0x218e1,
                0x218e2: 0x21974, 0x21975: 0x21a09, 0x22d45: 0x22d86, 0x22db1: 0x22f42}
GRIP_FAR_CALLS = {0x21c11: 0x21a0a, 0x21c4b: 0x21c37,
                  0x21d6d: 0x21d08, 0x21d81: 0x21d08, 0x21de0: 0x21d08,
                  0x21e4b: 0x21e3d, 0x21e7c: 0x21e58, 0x21e92: 0x21e58,
                  0x21eb0: 0x21e58, 0x21ece: 0x21e58}
PAYLOAD_LE_TARGETS = {0x697, 0x81e, 0x21615, 0x21a0a, 0x21c37, 0x22d45, 0x22db1, 0x22f06}
PAYLOAD_WAV_TARGETS = {0x4eafb, 0x4eb50, 0x4edcc, 0x4ee22}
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


def audit(reference, candidate, patch, output, *, require_closed=False):
    if (sha256(reference).hexdigest() != REFERENCE_SHA256 or patch["reference_sha256"] != REFERENCE_SHA256 or
            sha256(candidate).hexdigest() != patch["hiscore_sha256"]):
        raise ValueError("expected the prepared reference and its verified C build")
    output.mkdir(parents=True)
    original, rebuilt = load_le(reference), load_le(candidate)
    if original.fixups != rebuilt.fixups:
        raise ValueError("LE object fixups changed")
    image = output / "reference-image.bin"
    image.write_bytes(original.image)
    candidate_image = output / "candidate-image.bin"
    candidate_image.write_bytes(rebuilt.image)
    symbols = {name: int(value, 16) for name, value in patch["symbols"].items()}
    payload = disassemble(candidate_image, original.file_backed_bytes, rebuilt.file_backed_bytes - 1)
    payload_calls = defaultdict(set)
    for site, target in DIRECT_BRANCH.findall(payload):
        site = int(site, 16)
        target = int(target, 16)
        if rebuilt.image[site] in (0xe8, 0xe9) and 0 <= target < original.file_backed_bytes:
            payload_calls[target].add(site)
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
            if entry in DATA_ENTRIES:
                continue
            for start, end in segments:
                assembly = disassemble(image, start, end)
                if (entry in SCENE or entry in EXTRA_RANGES or entry in SCENE_REPLACED
                        or entry in ANALOG_JOYSTICK or entry in LEGACY_BYPASSED):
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
        elif entry in LEGACY_BYPASSED:
            status, note = "bypassed-legacy", LEGACY_BYPASSED[entry]
        elif entry in ANALOG_JOYSTICK:
            status, note = "out-of-scope-joystick", ANALOG_JOYSTICK[entry]
        elif entry in DATA_ENTRIES:
            status, note = "data", DATA_ENTRIES[entry]
        elif 0x4e7d6 <= entry <= 0x4f303:
            status, note = "embedded-WAV-C", "shared wav.c and solo.c payload"
        elif original.image[entry] == rebuilt.image[entry] == 0xc3:
            status, note = "ret-stub", "RET at the indexed entry in both images"
        kept_calls = [site for site in incoming[entry] if rebuilt.image[site:site + 5] == original.image[site:site + 5]]
        entries.append({"object_offset": hex(entry), "status": status, "note": note,
                        "reference_direct_call_sites": " ".join(map(hex, sorted(incoming[entry]))),
                        "unchanged_direct_call_sites": " ".join(map(hex, sorted(kept_calls))),
                        "candidate_payload_sites": " ".join(map(hex, sorted(payload_calls[entry])))})

    transfers = {int(row["instruction_object_offset"], 16): int(row["procedure_object_offset"], 16)
                 for row in csv_rows(INVENTORY / "HISCORE-indirect.csv")}
    transfers.update({0x22dcb: 0x22db1, 0x22f06: 0x22db1, 0x82b: 0x826, 0x866: 0x826, 0x86f: 0x86a,
                      0x889: 0x86a})
    transfers.update(GRIP_FAR_CALLS)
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
            target = "previous IRQ0 vector at 0x1450a, saved after C DPMI installation"
        elif site in GRIP_FAR_CALLS and code == b"\xff\x1d":
            pointer, = struct.unpack_from("<I", original.image, site + 2)
            if pointer == original.image_base + 0x21caf:
                target = "GrIP entry from descriptor at 0x21caf, linked by 0x21a0a"
        indirect.append({"object_offset": hex(site), "procedure": hex(entry), "target": target})
    grip_start = symbols["hiscore_grip_call"]
    grip_end = symbols["hiscore_grip_poll_abi"]
    grip_sites = [site for site in range(grip_start, grip_end)
                  if rebuilt.image[site:site + 2] == b"\xff\x1e"]
    if len(grip_sites) == 1:
        indirect.append({"object_offset": hex(grip_sites[0]), "procedure": hex(grip_start),
                         "target": "candidate GrIP far call via ESI loaded from the C descriptor argument"})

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
               "indirect_targets": len(indirect), "unresolved_indirect_operands": sum(row["target"] == "open" for row in indirect),
               "candidate_payload_LE_transfers": {hex(target): sorted(map(hex, sites))
                                                  for target, sites in sorted(payload_calls.items()) if sites}}
    (output / "coverage.json").write_text(json.dumps(summary, indent=2) + "\n")
    if require_closed:
        observed_targets = {target for target, sites in payload_calls.items() if sites}
        if (summary["entry_status_counts"].get("open") or summary["unresolved_indirect_operands"]
                or len(grip_sites) != 1 or observed_targets != PAYLOAD_LE_TARGETS | PAYLOAD_WAV_TARGETS):
            raise ValueError(f"HISCORE closure audit has unresolved coverage or altered LE transfers: {output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "patch", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--require-closed", action="store_true")
    args = parser.parse_args()
    audit(args.reference.read_bytes(), args.candidate.read_bytes(), json.loads(args.patch.read_text()), args.output,
          require_closed=args.require_closed)


if __name__ == "__main__":
    main()
