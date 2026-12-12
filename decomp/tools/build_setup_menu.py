#!/usr/bin/env python3
"""Link the C menu and DOS platform adapters into the prepared SETUP LE."""

import argparse
import json
from pathlib import Path
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_setup import SETUP_REFERENCE_SHA256, SETUP_ORIGINAL_WRITE, build_setup_patch
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from compile_scene_objects import compile_scene_objects
from le_image import load_le
import setup_button_binding_patch
import setup_config_io_patch
import setup_controls_platform_patch
import setup_locale_finish_patch
import setup_sound_platform_patch


# Object 1 offsets. A CALL at the menu loop keeps the IRQ-driven event and
# option callbacks on the original stack. Other hooks replace routine entries.
HOOKS = (
    (0x10401, "60e460803d", 0xe9, "setup_irq_abi"),
    (0x242a7, "6057500fb600", 0xe9, "setup_screen_text_abi"),
    (0x32a9a, "60e811000000", 0xe9, "setup_save_menu_abi"),
    (0x32c59, "602bed0fba2601", 0xe9, "setup_draw_abi"),
    (0x32f7f, "e8cbfdffff", 0xe8, "setup_keys_abi"),
    (0x3309c, "e99b000000", 0xe9, "setup_bg_abi"),
    (0x331e5, "60e80fe8ffff", 0xe9, "setup_present_abi"),
    (0x367b7, "e8dafbffff", 0xe8, "setup_refresh_graphics_abi"),
    (0x38660, "c1e81003f0", 0xe9, "setup_cursor_resume_abi"),
    (0x38711, "6057500fb600", 0xe9, "setup_cursor_text_abi"),
)

SUBMENU_SELECTORS = (
    0x33c09, 0x33cf6, 0x33d47, 0x33d97, 0x33de7, 0x33e38, 0x33e88, 0x33ed8,
    0x36541, 0x36591, 0x365e1, 0x36772, 0x367c7, 0x37d29,
)

MODULES = (
    setup_config_io_patch, setup_controls_platform_patch, setup_sound_platform_patch, setup_button_binding_patch,
    setup_locale_finish_patch,
)


def build(reference, output):
    original = reference.read_bytes()
    binary, write_at = build_setup_patch(original)
    layout = load_le(binary)
    output.mkdir(parents=True, exist_ok=False)
    sources = ("setup_menu_abi.S", "setup_menu.c", "setup_options.c",
               *(source for module in MODULES for source in module.SOURCES))
    definitions = {"setup_legacy_submenu": 0x32f4e, "setup_wait_frame": 0x104de,
                   "setup_encode_controls": 0x32ab1, "setup_refresh_audio": 0x33315}
    for module in MODULES:
        definitions.update(module.DEFINITIONS)
    objects = compile_scene_objects(output, sources, {}, {})
    payload, symbols = link_payload(output, objects, layout.file_backed_bytes, "setup_irq_abi", definitions)
    edits = [(layout.data_file_offset + offset, before, after) for module in MODULES
             for offset, before, after in getattr(module, "RAW_EDITS", ())]
    selectors = tuple((offset, "5053528b4608", 0xe9, "setup_choose_option_abi") for offset in SUBMENU_SELECTORS)
    for offset, before, opcode, symbol in (*HOOKS, *selectors, *(hook for module in MODULES for hook in module.HOOKS)):
        address = symbols[symbol]
        if not layout.file_backed_bytes <= address < layout.file_backed_bytes + len(payload):
            raise ValueError(f"Hook {symbol} does not target the linked payload")
        at = layout.data_file_offset + offset
        target = layout.data_file_offset + address
        edits.append((at, before, branch(bytes([opcode]), at, target) + "90" * (len(before) // 2 - 5)))
    binary, records = patch_road(binary, layout, edits)
    binary, appended = append_payload(binary, payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    records.append({"object_offset": hex(write_at - layout.data_file_offset), "file_offset": hex(write_at),
                    "before": SETUP_ORIGINAL_WRITE.hex(),
                    "after": binary[write_at + shift:write_at + shift + len(SETUP_ORIGINAL_WRITE)].hex()})
    for edit in records:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    target = output / "SETUP.EXE"
    target.write_bytes(binary)
    (output / "patch.json").write_text(json.dumps({
        "reference_sha256": SETUP_REFERENCE_SHA256, "setup_sha256": digest(target),
        "symbols": {name: hex(address) for name, address in symbols.items() if name.startswith("setup_")},
        "payload": appended, "edits": records,
    }, indent=2) + "\n")
    return target


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(build(args.reference, args.output))


if __name__ == "__main__":
    main()
