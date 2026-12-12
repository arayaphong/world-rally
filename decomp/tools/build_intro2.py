#!/usr/bin/env python3
"""Build the INTRO2 handoff and platform adapters into a prepared DOS LE."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, compile_dos_leaf
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from compile_scene_objects import compile_scene_objects
from le_image import load_le
from patch_scene_copy import C_COPY, patch_copy_sites

REFERENCE_SHA256 = "e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c"
LINEUP = 0x2ee68
END = 0x2eec5
STATE = 0x2ec60
COPY_SITES = (0x2ed52, 0x2ed78)


def build_handoff(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("expected the prepared WorldRal/GO/INTRO2.EXE")
    le = load_le(reference)
    offset = le.data_file_offset + LINEUP
    length = END - LINEUP
    fixups = {(record.source_offset, record.target_offset) for record in le.fixups
              if LINEUP - 3 <= record.source_offset < END}
    if fixups != {(LINEUP + 2, STATE)} or reference[offset:offset + 2] != b"\x60\xbe":
        raise ValueError("unexpected original lineup procedure or its pointer relocation")

    with TemporaryDirectory(prefix="wrf-intro2-") as directory:
        code = compile_dos_leaf(Path(directory), SOURCE / "intro2.c")
    # Keep PUSHAD and the existing relocated dword. MOV EDX supplies the second
    # regparm argument. CALL skips the POPAD and RET of the assembly wrapper.
    wrapper = b"\x60\xba" + reference[offset + 2:offset + 6] + b"\xe8" + struct.pack("<i", 2) + b"\x61\xc3"
    patch = wrapper + code
    if not code or len(patch) > length:
        raise ValueError(f"lineup needs {len(patch)} bytes in its {length}-byte procedure")
    payload = patch.ljust(length, b"\x90")
    binary = reference[:offset] + payload + reference[offset + length:]
    binary, _ = patch_copy_sites(binary, COPY_SITES)
    return binary, offset, length


def build_image(reference, work, modules):
    binary, offset, length = build_handoff(reference)
    layout = load_le(binary)
    sources, definitions, flags, prune = {}, {}, {}, {}
    for module in modules:
        sources.update(dict.fromkeys(module.SOURCES))
        definitions.update(module.DEFINITIONS)
        for name, options in getattr(module, "CPPFLAGS", {}).items():
            flags.setdefault(name, {}).update(dict.fromkeys(options))
        for name, names in getattr(module, "PRUNE", {}).items():
            prune.setdefault(name, {}).update(dict.fromkeys(names))
    objects = compile_scene_objects(work, sources, flags, prune)
    code, symbols = link_payload(work, objects, layout.file_backed_bytes,
                                 "intro2_frame_copy_abi", definitions)
    inline = [(LINEUP, offset, length),
              *((site, layout.data_file_offset + site, len(C_COPY)) for site in COPY_SITES)]
    records = [{"object_offset": hex(site), "file_offset": hex(at),
                "before": reference[at:at + size].hex(), "after": binary[at:at + size].hex()}
               for site, at, size in inline]
    patches = [(layout.data_file_offset + site, before, after) for module in modules
               for site, before, after in getattr(module, "RAW_EDITS", ())]
    for module in modules:
        for site, before, opcode, target in module.HOOKS:
            address = symbols[target]
            if not layout.file_backed_bytes <= address < layout.file_backed_bytes + len(code):
                raise ValueError(f"{target} is outside the compiled INTRO2 payload")
            patches.append((layout.data_file_offset + site, before,
                            branch(bytes([opcode]), site, address) + "90" * (len(bytes.fromhex(before)) - 5)))
    binary, edits = patch_road(binary, layout, patches)
    binary, growth = append_payload(binary, code)
    output_layout = load_le(binary)
    for record in records + edits:
        record["output_file_offset"] = hex(output_layout.data_file_offset + int(record["object_offset"], 16))
    return binary, {
        "input_sha256": REFERENCE_SHA256,
        "output_sha256": sha256(binary).hexdigest(),
        "bytes": len(binary),
        "patches": records + edits,
        "payload": growth,
        "symbols": {name: hex(addr) for name, addr in symbols.items()
                    if name.startswith(("intro2_", "hiscore_"))},
    }


def modules_for_release():
    import intro2_font_patch
    import intro2_lifecycle_patch
    import intro2_name_patch
    import intro2_platform_patch
    import intro2_selection_patch
    import intro2_settings_patch
    import intro2_vga_patch
    return (intro2_vga_patch, intro2_font_patch, intro2_platform_patch, intro2_settings_patch,
            intro2_selection_patch, intro2_name_patch, intro2_lifecycle_patch)


def build(reference):
    with TemporaryDirectory(prefix="wrf-intro2-") as tmp:
        binary, _ = build_image(reference, Path(tmp), modules_for_release())
    return binary, load_le(binary).data_file_offset + LINEUP, END - LINEUP


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help="prepared WorldRal/GO/INTRO2.EXE")
    parser.add_argument("output", type=Path, help="new locally patched INTRO2.EXE")
    parser.add_argument("--report", type=Path, help="new JSON report with all patched byte ranges")
    parser.add_argument("--link-dir", type=Path, help="new directory for the linked ELF and disassembly")
    args = parser.parse_args()
    reference = args.reference.read_bytes()
    with TemporaryDirectory(prefix="wrf-intro2-") as tmp:
        work = args.link_dir or Path(tmp)
        if args.link_dir:
            work.mkdir(parents=True)
        binary, report = build_image(reference, work, modules_for_release())
    with args.output.open("xb") as output:
        output.write(binary)
    if args.report:
        with args.report.open("x") as stream:
            json.dump(report, stream, indent=2)
            stream.write("\n")
    print(f"INTRO2 sha256={report['output_sha256']} bytes={len(binary)} edits={len(report['patches'])}")


if __name__ == "__main__":
    main()
