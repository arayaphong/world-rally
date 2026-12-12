#!/usr/bin/env python3
"""Link the DOS START menu, graphics and runtime into the prepared WAV game."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from build_setup import SOURCE, compile_dos_leaf
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from compile_scene_objects import compile_scene_objects
from le_image import load_le
from patch_scene_copy import C_COPY, ORIGINAL_COPY, patch_copy_sites

REFERENCE_SHA256 = "3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a"
HANDOFF = 0x24fd3
MODULE_HOOKS = ((0x3fc5b, "81bf380400004d2e4b2e", 0xe9, "start_decode_song_abi"),
                (0x3fd7c, "81bf380400004d2e4b2e", 0xe9, "start_decode_bank_abi"))
MIX_HOOKS = (
    (0x40eef, "665332ffff25", 0xe9, "start_mix_full_abi"),
    (0x44175, "665332ffff25", 0xe9, "start_mix_end_abi"),
    (0x4744f, "665332ffff25", 0xe9, "start_mix_loop_abi"),
    (0x4a6ee, "87db660107", 0xe9, "start_mix_pad_abi"),
    (0x4bcb9, "ffe09066ad", 0xe9, "start_mix_byte_abi"),
    (0x4ced9, "ffe59066ad", 0xe9, "start_mix_word_abi"),
)
COPIES = (0x248ff, 0x24925)
ORIGINAL_STORES = bytes.fromhex("89 43 0b c7 43 0f fe ff ff ff")
C_STORES = bytes.fromhex("c7 43 0f fe ff ff ff 89 43 0b")


def build_handoff(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("expected the prepared WorldRal/START/START.EXE")
    layout = load_le(reference)
    at = layout.data_file_offset + HANDOFF
    with TemporaryDirectory(prefix="wrf-start-handoff-") as directory:
        leaf = compile_dos_leaf(Path(directory), SOURCE / "start.c")
    if leaf != C_STORES + b"\xc3":
        raise ValueError("unexpected START handoff register ABI")
    result, _ = patch_road(reference, layout, [(at, ORIGINAL_STORES.hex(), leaf[:-1].hex())])
    return result, at


def build_image(reference, work):
    import start_scene_patch as menu
    import start_runtime_patch as runtime

    binary, handoff = build_handoff(reference)
    if runtime.rebuild_wav(reference) != reference:
        raise ValueError("START WAV rebuild differs from prepared image")
    layout = load_le(reference)
    binary, _ = patch_copy_sites(binary, COPIES)
    sources = (*menu.SOURCES, "start_graphics.c", "start_module.c", "start_module_abi.S", "start_mixer.c", *runtime.SOURCES)
    prune = dict(runtime.PRUNE)
    prune["hiscore.c"] = (*prune["hiscore.c"], "hiscore_draw_text", "hiscore_palette_tick", "hiscore_palette_write")
    objects = compile_scene_objects(work, sources, runtime.CPPFLAGS, prune)
    definitions = {**menu.DEFINITIONS, **runtime.DEFINITIONS, "start_present": 0x24934,
                   "start_upload_song": 0x3fd34, "start_bad_song": 0x3fd6e,
                   "start_upload_bank": 0x3fe34, "start_bad_bank": 0x3fe69,
                   "start_after_full": 0x440c2, "start_after_end": 0x47346,
                   "start_after_loop": 0x4a622, "start_after_pad": 0x4bc44,
                   "start_after_byte": 0x4ce82, "start_after_word": 0x4f5f6}
    offset = layout.file_backed_bytes
    data, symbols = link_payload(work, objects, offset, "start_open_abi", definitions)
    raw = [(handoff + len(C_STORES), "eb01", "c390"),
           (layout.data_file_offset + 0x4a6e8, "ff25", "eb04")]
    for site, before, opcode, name in (*menu.HOOKS, *runtime.HOOKS, *MODULE_HOOKS, *MIX_HOOKS):
        target = symbols[name]
        if not offset <= target < offset + len(data):
            raise ValueError(f"Missing START hook target {name}")
        raw.append((layout.data_file_offset + site, before,
                    branch(bytes([opcode]), site, target) + "90" * (len(bytes.fromhex(before)) - 5)))
    binary, edits = patch_road(binary, layout, raw)
    binary, growth = append_payload(binary, data)
    for site, before, after in [(HANDOFF, ORIGINAL_STORES, C_STORES),
                                *((site, ORIGINAL_COPY, C_COPY) for site in COPIES)]:
        edits.append(dict(object_offset=hex(site), file_offset=hex(layout.data_file_offset + site),
                          before=before.hex(), after=after.hex()))
    new_data = load_le(binary).data_file_offset
    for row in edits:
        row["output_file_offset"] = hex(new_data + int(row["object_offset"], 16))
    return binary, {"reference_sha256": REFERENCE_SHA256, "start_sha256": sha256(binary).hexdigest(),
                    "payload": growth, "edits": edits,
                    "symbols": {k: hex(v) for k, v in symbols.items() if k.startswith(("start_", "hiscore_"))}}


def build(reference):
    with TemporaryDirectory(prefix="wrf-start-") as directory:
        binary, _ = build_image(reference, Path(directory))
    return binary, load_le(binary).data_file_offset + HANDOFF


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--report", type=Path, help="new directory for ELF, disassembly and patch.json")
    args = parser.parse_args()
    with TemporaryDirectory(prefix="wrf-start-") as directory:
        work = args.report or Path(directory)
        if args.report:
            work.mkdir(parents=True)
        binary, report = build_image(args.reference.read_bytes(), work)
        with args.output.open("xb") as stream:
            stream.write(binary)
        if args.report:
            (work / "patch.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"START sha256={report['start_sha256']} bytes={len(binary)}")


if __name__ == "__main__":
    main()
