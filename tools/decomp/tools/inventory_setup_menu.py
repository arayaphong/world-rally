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
from setup_button_binding_patch import CALLBACKS as BUTTON_CALLBACKS


ROOT_MENU = 0x88
ROW = Struct("<5IiiI")
SENTINEL = 0x4d456e64
CALIBRATE = 0x3432f
CALIBRATE_ROW = 0xa70
NEAR_JUMP = Struct("<Bi")
C_ACTIONS = {
    0x33012: "accept/quit",
    0x332bf: "sound snapshot", 0x33b9e: "sound cancel",
    0x3381c: "sound device verification and warning acknowledgment",
    0x33c3f: "sound card and defaults", 0x33d2c: "sound port",
    0x33d7d: "sound IRQ", 0x33dcd: "sound DMA", 0x33e1d: "sound rate",
    0x33e6e: "CD volume", 0x33ebe: "sound FX voices", 0x33f0e: "sound FX volume",
    0x33f28: "controls snapshot and device-dependent menu", 0x3411a: "joystick enable",
    0x3520d: "controls cancel", 0x359c6: "joystick bindings snapshot", 0x362f9: "joystick bindings cancel",
    0x35304: "keyboard snapshot", 0x35973: "keyboard cancel",
    0x353b3: "keyboard binding 1", 0x354a7: "keyboard binding 2", 0x3559b: "keyboard binding 3",
    0x3568f: "keyboard binding 4", 0x35783: "keyboard binding 5", 0x35877: "keyboard binding 6",
    0x36358: "graphics snapshot", 0x364ee: "graphics cancel",
    0x36577: "rotation", 0x365c7: "camera pan", 0x36617: "road depth",
    0x36631: "3D objects mapping", 0x3669c: "road mapping", 0x36707: "dust",
    0x367fd: "apply menu language",
    0x37d5f: "apply keyboard layout",
    0x32a9a: "save config and return",
    **{offset: f"joystick binding {index}" for index, offset in enumerate(BUTTON_CALLBACKS, start=1)},
}
CHECKED_ENTRIES = {
    0x3381c: (0x33862, "setup_accept_sound_abi"),
    0x367fd: (0x367fd, "setup_accept_language_abi"),
    0x37d5f: (0x37d5f, "setup_accept_keyboard_abi"),
    **{offset: (offset, "setup_button_binding_abi") for offset in BUTTON_CALLBACKS},
}


def linked_entries(candidate):
    binary = candidate.read_bytes()
    digest = sha256(binary).hexdigest()
    patch = json.loads(candidate.with_name("patch.json").read_text())
    if patch["setup_sha256"] != digest or patch["reference_sha256"] != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the candidate and matching SETUP patch report")
    layout = load_le(binary)
    if layout.image[0x3381c:0x3381e] != b"\xeb\x44":
        raise ValueError("Sound Accept must reach the C bridge")
    if layout.image[CALIBRATE_ROW:CALIBRATE_ROW + 4] != bytes(4):
        raise ValueError("The shipped SETUP menu should still hide Calibrate")
    verified = {}
    for callback, (site, symbol) in CHECKED_ENTRIES.items():
        opcode, relative = NEAR_JUMP.unpack_from(layout.image, site)
        target = int(patch["symbols"][symbol], 16)
        if opcode != 0xe9 or site + NEAR_JUMP.size + relative != target:
            raise ValueError(f"The linked callback at {callback:#x} does not reach {symbol}")
        verified[hex(callback)] = {"hook": hex(site), "target": hex(target), "symbol": symbol}
    return digest, verified


def inventory(reference, candidate=None):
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
    calibrate_fixups = [offset for offset, target in fixes.items() if target == CALIBRATE]
    if (calibrate_fixups != [CALIBRATE_ROW + 12] or uses[CALIBRATE] != 1
            or layout.image[CALIBRATE_ROW:CALIBRATE_ROW + 4] != bytes(4)):
        raise ValueError("Expected only the hidden Controls row to reference the guided calibration callback")
    callbacks = {}
    for action, count in sorted(uses.items()):
        if action in C_ACTIONS:
            implementation, name = "C", C_ACTIONS[action]
        elif action in SUBMENU_SELECTORS:
            implementation, name = "C", "select current submenu value"
        elif action == CALIBRATE:
            implementation, name = "unreachable in supported menu", "guided joystick calibration"
        else:
            raise ValueError(f"Unclassified menu callback at {action:#x}")
        callbacks[hex(action)] = {"name": name, "implementation": implementation, "menu_entries": count}

    original_selector = layout.image[SUBMENU_SELECTORS[0]:SUBMENU_SELECTORS[0] + 0x36]
    for selector in SUBMENU_SELECTORS:
        if layout.image[selector:selector + len(original_selector)] != original_selector:
            raise ValueError(f"Submenu selector differs at {selector:#x}")
    report = {
        "reference_sha256": SETUP_REFERENCE_SHA256, "image_base": hex(layout.image_base),
        "root_menu": hex(ROOT_MENU), "menu_count": len(menus),
        "row_count": sum(len(rows) for rows in menus.values()), "callback_count": len(callbacks),
        "callback_implementations": dict(Counter(row["implementation"] for row in callbacks.values())),
        "guided_calibration": {"row": hex(CALIBRATE_ROW), "initial_flags": 0,
                               "callback_relocations": [hex(offset) for offset in calibrate_fixups]},
        "common_selectors_outside_root_tables": [hex(offset) for offset in SUBMENU_SELECTORS if offset not in uses],
        "menus": {hex(menu): rows for menu, rows in sorted(menus.items())}, "callbacks": callbacks,
    }
    if candidate is not None:
        report["candidate_sha256"], report["verified_entries"] = linked_entries(candidate)
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--candidate", type=Path)
    args = parser.parse_args()
    args.output.write_text(json.dumps(inventory(args.reference, args.candidate), indent=2) + "\n")


if __name__ == "__main__":
    main()
