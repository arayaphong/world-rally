#!/usr/bin/env python3
"""Compare all six SETUP Define Keyboard binding callbacks in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_road_surface import append_payload
from build_setup import SETUP_REFERENCE_SHA256
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch
from le_image import load_le


RECORD = struct.Struct("<4B6s6s11I")
INITIAL_KEYS = bytes.fromhex("101112131415")
NEW_KEYS = bytes.fromhex("1e302e201221")
UNKNOWN_SCAN = 0x7f
KEY_LABELS = 0x3ecb
DRAW_ROUTINES = ("setup_draw_cursor", "setup_draw_menu", "setup_draw_background", "setup_present_frame")
STOCK_DRAW = ((0x38654, "60"), (0x32c59, "60"), (0x3309c, "e9"), (0x331e5, "60"))
STOCK_ACTIONS = ((0x35304, "50"), (0x35973, "50"),
                 *((0x353b3 + i * 0xf4, "60") for i in range(6)))


def install_probe(binary, patch_symbols, work):
    work.mkdir()
    layout = load_le(binary)
    candidate = bool(patch_symbols)
    patch_start = layout.file_backed_bytes
    probe, labels = assemble(
        "setup_keyboard_binding_probe.S", "keyboard", work, patch_start,
        {"probe_dispatcher": patch_symbols.get("setup_activate_row", 0)},
        defines=(f"PROBE_CANDIDATE={int(candidate)}",),
    )
    updates = [
        (layout.entry_offset, "e9ef870200",
         branch(b"\xe9", layout.entry_offset, patch_start + labels["probe_keyboard"])),
        # The wait entry's absolute operand has a fixup. Reach the test
        # trampoline via a short branch before that operand.
        (0x104de, "500f", "eb3c"),
        (0x1051c, "50515257b0", branch(b"\xe9", 0x1051c, patch_start + labels["probe_keyboard_wait"])),
    ]
    if candidate:
        updates.extend((patch_symbols[name], "55", "c3") for name in DRAW_ROUTINES)
        updates.extend((offset, first, "c3") for offset, first in STOCK_ACTIONS)
    else:
        updates.extend((offset, first, "c3") for offset, first in STOCK_DRAW)
    edits = [(layout.data_file_offset + offset, before, after) for offset, before, after in updates]
    revised, _ = patch_road(binary, layout, edits)
    return append_payload(revised, probe)[0]


def run(dosbox, binary, patch_symbols, work):
    probe = install_probe(binary, patch_symbols, work)
    (work / "PROBE.EXE").write_bytes(probe)
    (work / "RUN.BAT").write_bytes(status_batch())
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env, stdout=log,
                       stderr=log, timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    if status:
        raise ValueError(f"Unexpected DOS exit {status}: {work}")
    return {
        "exe_sha256": sha256(binary).hexdigest(),
        "probe_sha256": sha256(probe).hexdigest(),
        "dos_exit": status,
    }, (work / "KEYBOARD.OUT").read_bytes()


def label_offsets(binary):
    layout = load_le(binary)
    labels = {}
    for at in range(KEY_LABELS, 0x41d3, 8):
        scan, address = struct.unpack_from("<II", layout.image, at)
        offset = address - layout.image_base
        labels[scan] = offset
        if scan == 0xffffffff:
            if UNKNOWN_SCAN in labels or layout.image[offset] != 0x9c:
                raise ValueError("Expected the unbound-key fallback encoded by SETUP")
            return labels
    raise ValueError("Missing sentinel in the keyboard label list")


def verify(records, labels):
    result = []
    for i, record in enumerate(RECORD.iter_unpack(records)):
        step, waits, rejected, last_scan, keys, snapshot, *state = record
        live_labels = state[:6]
        selection, leave, blink, period, rejected_label = state[6:]
        event = {0: "open", 7: "cancel", 8: "reopen"}.get(i, "bind")
        slot = i if event == "bind" else None
        rebound = min(i, len(NEW_KEYS))
        display_keys = NEW_KEYS[:rebound] + INITIAL_KEYS[rebound:] if event != "reopen" else INITIAL_KEYS
        stored_keys = display_keys if i < 7 else INITIAL_KEYS
        if (step, keys, snapshot) != (i, stored_keys, INITIAL_KEYS):
            raise ValueError(f"Unexpected key codes or undo state at step {i}")
        if live_labels != [labels[key] for key in display_keys]:
            raise ValueError(f"Unexpected label pointers at step {i}")
        selected = slot + 6 if slot else 7
        expected_menu = (1, 1) if event == "cancel" else (selected, 0)
        if (selection, leave) != expected_menu:
            raise ValueError(f"Unexpected selected row or exit flag at step {i}")
        if slot:
            if (waits, rejected, last_scan, blink, period, rejected_label) != (
                    7, UNKNOWN_SCAN, NEW_KEYS[slot - 1] | 0x80, 2, 10, labels[0xffffffff]):
                raise ValueError(f"Unexpected keyboard loop state in slot {slot}")
        result.append({
            "event": event,
            "slot": slot,
            "cfg_scans": keys.hex(),
            "snapshot_scans": snapshot.hex(),
            "label_offsets": [hex(offset) for offset in live_labels],
            "frame_waits": waits,
            "rejected_scan": hex(rejected) if slot else None,
            "rejected_label_offset": hex(rejected_label) if slot else None,
            "selection": selection,
            "exit": leave,
        })
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = args.reference.read_bytes()
    candidate = args.candidate.read_bytes()
    patch = json.loads(args.candidate.with_name("patch.json").read_text())
    if sha256(reference).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference SETUP.EXE")
    if sha256(candidate).hexdigest() != patch["setup_sha256"]:
        raise ValueError("Expected the candidate's build_setup_menu.py patch.json")
    patch_symbols = {name: int(value, 16) for name, value in patch["symbols"].items()}
    output = args.output.resolve()
    output.mkdir(parents=True)
    dosbox = args.dosbox.resolve()
    control, expected = run(dosbox, reference, {}, output / "reference")
    test, actual = run(dosbox, candidate, patch_symbols, output / "candidate")
    if actual != expected or len(actual) != RECORD.size * 9:
        diff = next((i for i, pair in enumerate(zip(actual, expected)) if pair[0] != pair[1]), None)
        raise ValueError(f"Different or incomplete snapshots ({len(actual)} vs {len(expected)} bytes), offset {diff}")
    report = {"reference": control, "candidate": test, "observation_sha256": sha256(actual).hexdigest(),
              "records": verify(actual, label_offsets(reference))}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print("PASS SETUP Define Keyboard: all six slots, cancel and reopen")


if __name__ == "__main__":
    main()
