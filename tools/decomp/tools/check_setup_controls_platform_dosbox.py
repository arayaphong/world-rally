#!/usr/bin/env python3
"""Compare SETUP Controls state, calibration thresholds, and CFG maps in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_setup import SETUP_REFERENCE_SHA256
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road, status_batch
from le_image import load_le


RECORD = struct.Struct("<4B44s44s10H15I")
SCENARIOS = ("analog-absent", "analog-enable", "analog-disable",
             "grip-enable", "grip-disable", "other-device-status")
STEPS = ("controls-open", "toggle-device", "define-open", "define-cancel", "controls-cancel",
         "encode-cfg", "thresholds", "skip-calibrate-down", "skip-calibrate-up", "ignore-hidden-calibrate",
         "calibrate-marker-positive-control")


def install_probe(binary, dispatcher, work):
    work.mkdir()
    layout = load_le(binary)
    abi, test = work / "abi.o", work / "test.o"
    subprocess.run(["as", "--32", "--defsym", f"PROBE_CANDIDATE={int(bool(dispatcher))}",
                    "-o", abi, TESTS / "setup_controls_platform_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-I", SOURCE, "-c",
                    TESTS / "setup_controls_platform_probe.c", "-o", test], check=True)
    threshold_site = 0x34df4
    if layout.image[threshold_site] != 0xe8:
        raise ValueError("The calibration callback must still call the threshold implementation")
    threshold_target = threshold_site + 5 + struct.unpack_from("<i", layout.image, threshold_site + 1)[0]
    if (threshold_target != 0x31265) != bool(dispatcher):
        raise ValueError("Unexpected calibration implementation for this executable")
    if layout.image[0x32aba] != (0xe9 if dispatcher else 0x0f):
        raise ValueError("Unexpected CFG encoder jump")
    keys_site = 0x32f7f
    if layout.image[keys_site] != 0xe8:
        raise ValueError("The main menu must still call its input handler")
    keys_target = keys_site + 5 + struct.unpack_from("<i", layout.image, keys_site + 1)[0]
    if (keys_target != 0x32d4f) != bool(dispatcher):
        raise ValueError("Unexpected main menu input implementation")
    payload, symbols = link_payload(work, [abi, test], layout.file_backed_bytes, "probe_controls", {
        "probe_dispatcher": dispatcher,
        "probe_real_thresholds": threshold_target,
        "probe_real_encode": 0x32ab1,
        "probe_real_menu_keys": keys_target,
    })
    at = layout.data_file_offset
    edits = [
        (at + layout.entry_offset, "e9ef870200", branch(b"\xe9", layout.entry_offset, symbols["probe_controls"])),
        (at + 0x311d7, "5556578bc8", branch(b"\xe9", 0x311d7, symbols["probe_gameport"])),
        (at + 0x104de, "50", "c3"),
        (at + 0x34309, "e846430000", "61c3909090"),
        (at + 0x3432f, "60e867edff", branch(b"\xe9", 0x3432f, symbols["probe_hit_calibrate"])),
    ]
    if dispatcher:
        # A fallback to the original callback would mask a missing C dispatch case.
        edits.extend((at + site, first, "c3") for site, first in
                     ((0x33f28, "60"), (0x3411a, "60"), (0x3520d, "50"),
                      (0x359c6, "50"), (0x362f9, "50")))
    revised, _ = patch_road(binary, layout, edits)
    probe, _ = append_payload(revised, payload)
    return probe


def examine(dosbox, binary, dispatcher, work):
    program = install_probe(binary, dispatcher, work)
    (work / "PROBE.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(status_batch())
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env, stdout=log,
                       stderr=log, timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    if status:
        raise ValueError(f"DOS guest exited {status}: {work}")
    return {
        "exe_sha256": sha256(binary).hexdigest(),
        "probe_sha256": sha256(program).hexdigest(),
        "dispatch": hex(dispatcher) if dispatcher else None,
        "dos_exit": status,
    }, (work / "CONTROL.OUT").read_bytes()


def validate(case, step, grip, phase, config, snapshot, *state):
    axes, thresholds, targets = state[:6], state[6:10], state[10:14]
    selection, done, flags, label, calibrate_flags, *names = state[14:]
    analog_active, grip_active = config[7], config[6]
    if step in (0, 1):
        expected = ((0, 0, 1, 0, 1, 0), (0, 1, 0, 1, 0, 1))[step][case]
        if (flags, label, calibrate_flags, selection) != (3 if expected else 0, 0x30f9 if expected else 0x30d0, 0, 1):
            raise ValueError(f"Unexpected Controls row state: {case}/{step}")
        if step == 1 and (analog_active, grip_active) != (int(expected and grip != 1), int(expected and grip == 1)):
            raise ValueError(f"Unexpected enable state after toggle: {case}")
    if step == 2 and (selection != 7 or not all(names)):
        raise ValueError(f"Define Joystick did not select and label its first binding: {case}")
    if step in (3, 4) and (selection, done, config[-12:]) != (1, 1, snapshot[-12:]):
        raise ValueError(f"Binding transaction did not roll back: {case}/{step}")
    if step == 4 and (config[:8] != snapshot[:8] or config[20:32] != snapshot[20:32]):
        raise ValueError(f"Controls transaction did not roll back: {case}")
    if step == 5:
        key_map = config[8:20]
        analog = bytes((0x3d, 0, 0x41, 0, 0x42 if case == 0 else 0, 0, 0, 0, 0x4d, 0x4e, 0x4f, 0x50))
        grip_map = bytes((0, 0x40 if case == 1 else 0, 0x3e, 0, 0x41, 0, 0x3d, 0,
                          0x42 if case == 1 else 0, 0, 0, 0))
        if key_map != (grip_map if grip else analog):
            raise ValueError(f"Unexpected CFG map: {case} {key_map.hex()}")
    if step in (7, 8, 9):
        expected_selection = (5, 3, 4)[step - 7]
        if (selection, calibrate_flags, done) != (expected_selection, 0, 0):
            raise ValueError(f"Calibrate became selectable or callable: {case}/{step}")
    if step == 10 and (selection, calibrate_flags, done) != (4, 1, 0x43414c):
        raise ValueError("The positive control did not reach the calibration callback marker")
    row = {"step": STEPS[step], "case": case if step in (5, 6, 10) else SCENARIOS[case],
           "grip_driver": grip, "phase": phase, "selection": selection, "exit": done,
           "analog_enabled": analog_active, "grip_enabled": grip_active}
    if step in (0, 1, 7, 8, 9, 10):
        row["calibrate_flags"] = calibrate_flags
    if step == 5:
        row["cfg_map"] = config[8:20].hex()
    if step == 6:
        expected = (
            (0, (65486, 65487, 195, 200), (256, 257, 259, 258)),
            (0x7b, (38478, 38479, 195, 200), (256, 257, 259, 258)),
            (0, (255, 256, 0, 65535), (256, 257, 259, 258)),
        )
        if (phase, thresholds, targets) != expected[case]:
            raise ValueError(f"Unexpected threshold ordering or phase: {case}")
        row.update(axis_ticks=axes, thresholds=thresholds, targets=targets)
    return row


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    candidate = args.candidate.resolve()
    patch = json.loads(candidate.with_name("patch.json").read_text())
    dispatcher = int(patch["symbols"]["setup_activate_row"], 16)
    if sha256(candidate.read_bytes()).hexdigest() != patch["setup_sha256"]:
        raise ValueError("Expected the candidate's build_setup_menu.py patch.json")
    reference = args.reference.read_bytes()
    if sha256(reference).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference SETUP.EXE")
    output = args.output.resolve()
    output.mkdir(parents=True)
    dosbox = args.dosbox.resolve()
    versions = {
        "reference": examine(dosbox, reference, 0, output / "reference"),
        "candidate": examine(dosbox, candidate.read_bytes(), dispatcher, output / "candidate"),
    }
    left, right = (versions[name][1] for name in versions)
    if left != right or len(left) != RECORD.size * 56:
        offset = next((i for i, (a, b) in enumerate(zip(left, right)) if a != b), None)
        raise ValueError(f"Different or incomplete observations ({len(left)} vs {len(right)} bytes), first change {offset}")
    rows = [validate(*fields) for fields in RECORD.iter_unpack(left)]
    report = {name: run for name, (run, _) in versions.items()}
    report.update(records=rows, observation_sha256=sha256(left).hexdigest())
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS SETUP Controls: {len(rows)} identical observation records")


if __name__ == "__main__":
    main()
