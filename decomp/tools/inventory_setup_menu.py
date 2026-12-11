#!/usr/bin/env python3
"""Walk SETUP's original menu tables and account for the option callbacks."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
from struct import Struct

from build_setup import SETUP_REFERENCE_SHA256
from build_setup_menu import SUBMENU_SELECTORS
from le_image import load_le


ROOT_MENU = 0x88
ROW = Struct("<5IiiI")
SENTINEL = 0x4d456e64
C_ACTIONS = {
    0x33012: "accept/quit",
    0x332bf: "sound snapshot", 0x33b9e: "sound cancel",
    0x33c3f: "sound card and defaults", 0x33d2c: "sound port",
    0x33d7d: "sound IRQ", 0x33dcd: "sound DMA", 0x33e1d: "sound rate",
    0x33e6e: "CD volume", 0x33ebe: "sound FX voices", 0x33f0e: "sound FX volume",
    0x35304: "keyboard snapshot", 0x35973: "keyboard cancel",
    0x353b3: "keyboard binding 1", 0x354a7: "keyboard binding 2", 0x3559b: "keyboard binding 3",
    0x3568f: "keyboard binding 4", 0x35783: "keyboard binding 5", 0x35877: "keyboard binding 6",
    0x36358: "graphics snapshot", 0x364ee: "graphics cancel",
    0x36577: "rotation", 0x365c7: "camera pan", 0x36617: "road depth",
    0x36631: "3D objects mapping", 0x3669c: "road mapping", 0x36707: "dust",
    0x32a9a: "save and return through DOS config writer",
}
DOS_ACTIONS = {
    0x3381c: "sound device verification and error prompts",
    0x33f28: "controls snapshot and device-dependent menu",
    0x3411a: "joystick enable", 0x3432f: "joystick calibration", 0x3520d: "controls cancel",
    0x359c6: "joystick bindings snapshot", 0x362f9: "joystick bindings cancel",
    0x35a8f: "joystick binding 1", 0x35bf6: "joystick binding 2", 0x35d5d: "joystick binding 3",
    0x35ec4: "joystick binding 4", 0x3602b: "joystick binding 5", 0x36192: "joystick binding 6",
    0x367fd: "menu language and resource reload", 0x37d5f: "keyboard language and key names",
}


def inventory(reference):
    binary = reference.read_bytes()
    if sha256(binary).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference SETUP.EXE")
    layout = load_le(binary)
    fixes = {fixup.source_offset: fixup.target_offset for fixup in layout.fixups}
    menus, uses = {}, Counter()

    def walk(menu):
        if menu in menus:
            return
        rows = []
        menus[menu] = rows
        position = menu
        while position + ROW.size <= layout.file_backed_bytes:
            flags, label, argument, callback, submenu, x, y, cursor = ROW.unpack_from(layout.image, position)
            if flags == SENTINEL:
                break
            for value, field in ((label, 4), (callback, 12), (submenu, 16), (cursor, 28)):
                if value and fixes.get(position + field) != value - layout.image_base:
                    raise ValueError(f"Unverified pointer at {position + field:#x}")
            action = callback - layout.image_base if callback else None
            child = submenu - layout.image_base if submenu else None
            rows.append({"row_offset": hex(position), "flags": hex(flags), "value": argument,
                         "label_offset": hex(label - layout.image_base) if label else None,
                         "callback": hex(action) if callback else None,
                         "submenu": hex(child) if submenu else None, "x": x, "y": y})
            if action is not None:
                uses[action] += 1
            if child is not None:
                walk(child)
            position += ROW.size
        else:
            raise ValueError(f"Menu at {menu:#x} has no terminating row")

    walk(ROOT_MENU)
    callbacks = {}
    for action, count in sorted(uses.items()):
        if action in C_ACTIONS:
            implementation, name = "C", C_ACTIONS[action]
        elif action in SUBMENU_SELECTORS:
            implementation, name = "C", "select current submenu value"
        elif action in DOS_ACTIONS:
            implementation, name = "assembly", DOS_ACTIONS[action]
        else:
            raise ValueError(f"Unclassified menu callback at {action:#x}")
        callbacks[hex(action)] = {"name": name, "implementation": implementation, "menu_entries": count}

    original_selector = layout.image[SUBMENU_SELECTORS[0]:SUBMENU_SELECTORS[0] + 0x36]
    for selector in SUBMENU_SELECTORS:
        if layout.image[selector:selector + len(original_selector)] != original_selector:
            raise ValueError(f"Submenu selector differs at {selector:#x}")
    return {
        "reference_sha256": SETUP_REFERENCE_SHA256, "image_base": hex(layout.image_base),
        "root_menu": hex(ROOT_MENU), "menu_count": len(menus),
        "row_count": sum(len(rows) for rows in menus.values()), "callback_count": len(callbacks),
        "callback_implementations": dict(Counter(row["implementation"] for row in callbacks.values())),
        "common_selectors_outside_root_tables": [hex(offset) for offset in SUBMENU_SELECTORS if offset not in uses],
        "menus": {hex(menu): rows for menu, rows in sorted(menus.items())}, "callbacks": callbacks,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.write_text(json.dumps(inventory(args.reference), indent=2) + "\n")


if __name__ == "__main__":
    main()
