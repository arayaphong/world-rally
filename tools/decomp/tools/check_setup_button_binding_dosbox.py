#!/usr/bin/env python3
"""Compare all six SETUP joystick binding callbacks in DOSBox."""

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
from check_setup_keyboard_binding_dosbox import DRAW_ROUTINES, STOCK_DRAW
from le_image import load_le
from setup_button_binding_patch import CALLBACKS, CALLBACK_COUNT


RECORD = struct.Struct("<4B5I12H30I")
INITIAL_LABEL = 0x3619
BLANK_LABEL = 0x2613
CASES = (
    ("disabled", 3, 0x1234, BLANK_LABEL, 10),
    ("analog-wait-and-release", 9, 0x10, 0x2aba, 10),
    ("analog-button", 4, 0x10, 0x2aba, 10),
    ("analog-high-bits", 4, 0x8100, BLANK_LABEL, 10),
    ("grip-low-12-idle", 5, 2, 0x2b5e, 6),
    ("grip-full-sample", 6, 0x200, 0x3642, 6),
    ("grip-with-analog-off", 5, 1, 0x2b87, 6),
    ("fallback-grip-off", 4, 2, 0x3642, 10),
    ("fallback-grip-not-one", 4, 0x80, 0x2b35, 10),
)


def prepare(binary, patch_symbols, work):
    layout = load_le(binary)
    base = layout.file_backed_bytes
    candidate = bool(patch_symbols)
    code, labels = assemble(
        "setup_button_binding_probe.S", "button-binding", work, base,
        {"probe_dispatcher": patch_symbols.get("setup_activate_row", 0)},
        defines=(f"PROBE_CANDIDATE={int(candidate)}",),
    )
    if candidate:
        target = patch_symbols["setup_button_binding_abi"]
        for entry in CALLBACKS:
            if layout.image[entry:entry + 5].hex() != branch(b"\xe9", entry, target):
                raise ValueError(f"Expected C entry jump for button callback {entry:#x}")
    edits = [
        (layout.entry_offset, "e9ef870200", branch(b"\xe9", layout.entry_offset, base + labels["probe_main"])),
        # The wait routine has a relocated absolute operand after these two bytes.
        (0x104de, "500f", "eb3c"),
        (0x1051c, "50515257b0", branch(b"\xe9", 0x1051c, base + labels["probe_wait"])),
    ]
    draw_addresses = tuple((patch_symbols[name], "55") for name in DRAW_ROUTINES) if candidate else STOCK_DRAW
    edits.extend((offset, before, "c3") for offset, before in draw_addresses)
    revised, _ = patch_road(binary, layout, [(layout.data_file_offset + offset, before, after)
                                            for offset, before, after in edits])
    return append_payload(revised, code)[0]


def run(program, dosbox, work):
    (work / "PROBE.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(status_batch())
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "sbtype=none",
                        "--set", "memsize=16", "--set", "core=normal", "--set", "cpu_cycles=30000",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       env=env, cwd=work, stdout=log, stderr=log, timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    if status:
        raise ValueError(f"Button binding fixture returned DOS {status}: {work}")
    return (work / "BUTTONS.OUT").read_bytes()


def observe(record, slot, case):
    actual_slot, actual_case, waits, scan, label, blink, period, selection, leave, *data = record
    config, cancelled, trace = data[:6], data[6:12], data[12:]
    name, expected_waits, binding, expected_label, countdown = CASES[case]
    expected_config = [0x1234] * 6
    expected_config[slot] = binding
    if (actual_slot, actual_case, waits, scan, label, blink, period) != (
            slot, case, expected_waits, 0x9c, expected_label, countdown, 10):
        raise ValueError(f"{name}: unexpected binding result for button {slot + 1}: {record[:9]}")
    if (config, cancelled, selection, leave) != (expected_config, [0x4242] * 6, 1, 1):
        raise ValueError(f"{name}: unexpected CFG words or Cancel state for button {slot + 1}")
    frames = list(zip(trace[::3], trace[1::3], trace[2::3], strict=True))[:waits]
    if frames[0] != (INITIAL_LABEL, 0x1234, 0):
        raise ValueError(f"{name}: unexpected initial label/CFG")
    if case == 1 and frames[5:] != [(BLANK_LABEL, 0x1234, 10), (BLANK_LABEL, 0x1234, 1),
                                    (0x2aba, 0x10, 10), (0x2aba, 0x10, 10)]:
        raise ValueError("Expected blink, capture and held button before release")
    if case in (5, 6) and frames[3] != (BLANK_LABEL, 0x0201 if case == 5 else 0xf001, 10):
        raise ValueError(f"{name}: missing CFG write for an unmatched full GrIP sample")
    return {
        "case": name,
        "frame_waits": waits,
        "label": hex(label),
        "cfg_words": [hex(word) for word in config],
        "cancelled_words": [hex(word) for word in cancelled],
        "trace": [{"label": hex(name_at), "binding": hex(value), "blink": count}
                  for name_at, value, count in frames],
    }


def compare(reference, candidate, dosbox, output):
    original = reference.read_bytes()
    built = candidate.read_bytes()
    patch = json.loads(candidate.with_name("patch.json").read_text())
    if sha256(original).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected prepared SETUP.EXE")
    if sha256(built).hexdigest() != patch["setup_sha256"]:
        raise ValueError("Expected the candidate's build_setup_menu.py patch.json")
    symbols = {name: int(value, 16) for name, value in patch["symbols"].items()}
    report = {"runs": {}, "bindings": []}
    results = []
    for name, binary, entries in (("reference", original, {}), ("candidate", built, symbols)):
        work = output / name
        work.mkdir(parents=True, exist_ok=False)
        program = prepare(binary, entries, work)
        records = run(program, dosbox, work)
        if len(records) != RECORD.size * CALLBACK_COUNT * len(CASES):
            raise ValueError(f"{name}: incomplete button binding records")
        report["runs"][name] = {"exe_sha256": sha256(binary).hexdigest(),
                                "probe_sha256": sha256(program).hexdigest(),
                                "records_sha256": sha256(records).hexdigest()}
        results.append(tuple(RECORD.iter_unpack(records)))
    for index, entry in enumerate(CALLBACKS):
        seen = []
        for case, (name, *_) in enumerate(CASES):
            row = index * len(CASES) + case
            expected, actual = (records[row] for records in results)
            if expected != actual:
                raise ValueError(f"Button {index + 1}, {name}: reference={expected}, rebuilt={actual}")
            seen.append(observe(actual, index, case))
        report["bindings"].append({"callback_offset": hex(entry), "field": hex(0x2d + index * 2), "cases": seen})
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS SETUP joystick binding: {CALLBACK_COUNT * len(CASES)} paired DOSBox cases through Cancel")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(args.reference.resolve(), args.candidate.resolve(), args.dosbox.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
