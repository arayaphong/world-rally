#!/usr/bin/env python3
"""Build the C opening scene and its audio engine in the prepared DOS BIGI LE."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import bigi_audio_patch
import bigi_scene_patch
import bigi_runtime_patch
from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le
from patch_scene_copy import C_COPY, ORIGINAL_COPY, patch_copy_sites

BIGI = Path("WorldRal/BIGI/BIGI.EXE")
REFERENCE_SHA256 = "6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb"
COPIES = (0x6b85e, 0x6b884)
HOOKS = (
    (0x6b974, "b800000000", 0xe9, "bigi_prepare_abi"),
)
SOURCES = ("bigi_prepare_abi.S", "bigi_assets.c", "bigi_scale.c")
DEFINITIONS = {"bigi_copy_from_vga": 0x6b847, "bigi_dos_open": 0x4fd,
               "bigi_dos_size": 0x56e, "bigi_dos_read": 0x5af, "bigi_dos_close": 0x55c}


def build_image(reference, work):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError(f"expected the prepared {BIGI}")
    layout = load_le(reference)
    binary = bigi_audio_patch.rebuild_wav(reference)
    if binary != reference:
        raise ValueError("WAV rebuild differs from the accepted image; verify its layout before applying scene hooks")
    binary, copy_offsets = patch_copy_sites(binary, COPIES)
    modules = (bigi_scene_patch, bigi_audio_patch, bigi_runtime_patch)
    sources = (*SOURCES, *(name for module in modules for name in module.SOURCES))
    objects = []
    for name in sources:
        obj = work / (name + ".o")
        flags = bigi_runtime_patch.CPPFLAGS.get(name, ())
        roots = bigi_runtime_patch.PRUNE.get(name, ())
        if name.endswith(".S") and not flags:
            command = ["as", "--32", "-o", obj, SOURCE / name]
        else:
            sections = ("-ffunction-sections", "-fdata-sections") if roots else ()
            command = ["gcc", "-m32", *CC_FLAGS[1:], "-fno-jump-tables", "-fno-tree-switch-conversion",
                       *flags, *sections, "-c", SOURCE / name, "-o", obj]
        subprocess.run(command, check=True)
        if roots:
            pruned = work / (name + ".used.o")
            subprocess.run(["ld", "-m", "elf_i386", "-r", "--gc-sections",
                            *[f"--undefined={symbol}" for symbol in roots], "-o", pruned, obj], check=True)
            obj = pruned
        objects.append(obj)

    definitions = dict(DEFINITIONS)
    for module in modules:
        definitions.update(module.DEFINITIONS)
    payload, symbols = link_payload(work, objects, layout.file_backed_bytes, "bigi_prepare_abi", definitions)
    edits = []
    for offset, before, opcode, name in (*HOOKS, *(hook for module in modules for hook in module.HOOKS)):
        target = symbols[name]
        if not layout.file_backed_bytes <= target < layout.file_backed_bytes + len(payload):
            raise ValueError(f"{name} is outside the appended code")
        after = branch(bytes([opcode]), offset, target) + "90" * (len(bytes.fromhex(before)) - 5)
        edits.append((layout.data_file_offset + offset, before, after))
    binary, records = patch_road(binary, layout, edits)
    binary, growth = append_payload(binary, payload)
    new_start = load_le(binary).data_file_offset
    for offset, at in zip(COPIES, copy_offsets):
        records.append({"object_offset": hex(offset), "file_offset": hex(at),
                        "before": ORIGINAL_COPY.hex(), "after": C_COPY.hex()})
    for item in records:
        item["output_file_offset"] = hex(new_start + int(item["object_offset"], 16))
    report = {"reference_sha256": REFERENCE_SHA256, "bigi_sha256": sha256(binary).hexdigest(),
              "payload": growth, "edits": records,
              "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith(("bigi_", "hiscore_"))}}
    return binary, report


def build(reference):
    with TemporaryDirectory(prefix="wrf-bigi-") as directory:
        binary, _ = build_image(reference, Path(directory))
    start = load_le(reference).data_file_offset
    return binary, [start + offset for offset in COPIES]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help=f"prepared {BIGI}")
    parser.add_argument("output", type=Path, help="new DOS BIGI.EXE")
    parser.add_argument("--report", type=Path, help="new directory for the link listing and patch.json")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="wrf-bigi-") as directory:
        work = args.report or Path(directory)
        if args.report:
            work.mkdir(parents=True)
        binary, report = build_image(args.reference.read_bytes(), work)
        with args.output.open("xb") as output:
            output.write(binary)
        if args.report:
            (work / "patch.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"BIGI sha256={report['bigi_sha256']} bytes={len(binary)}")


if __name__ == "__main__":
    main()
