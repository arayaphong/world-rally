#!/usr/bin/env python3
"""Compare numeric Sound choices in all shipped SETUP menu rows in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch
from inventory_setup_menu import inventory
from le_image import load_le


FIELDS = {
    0x33c3f: ("card", 1, 1, 5), 0x33d2c: ("port", 2, 2, 8),
    0x33d7d: ("irq", 4, 1, 9), 0x33dcd: ("dma", 5, 1, 6),
    0x33e1d: ("rate", 6, 2, 3), 0x33e6e: ("cd-volume", 10, 1, 6),
    0x33ebe: ("fx-voices", 11, 1, 4), 0x33f0e: ("fx-volume", 12, 1, 6),
}
SEED = bytes.fromhex("0b2260020903112b5aa566023c332211")
RECORD = struct.Struct("<16sII")


def prepare(binary, dispatcher, rows, work):
    layout = load_le(binary)
    base = layout.file_backed_bytes
    code, symbols = assemble("setup_sound_choice_probe.S", "sound-choice", work, base,
                             {"probe_dispatcher": dispatcher},
                             defines=(f"PROBE_CANDIDATE={int(bool(dispatcher))}", f"ROW_COUNT={len(rows)}"))
    offsets = [row[0] for row in rows] + [0]
    table = struct.pack(f"<{len(offsets)}H", *offsets)
    start = symbols["probe_rows"]
    end = start + len(table)
    if code[start:end] != bytes(len(table)):
        raise ValueError("Unexpected contents in the sound choice table")
    code = code[:start] + table + code[end:]
    at = layout.data_file_offset
    edits = [
        (at + layout.entry_offset, "e9ef870200", branch(b"\xe9", layout.entry_offset, base + symbols["probe_main"])),
        (at + 0x33315, "60c7", "eb1a"),
        (at + 0x33331, "c70300000000", branch(b"\xe9", 0x33331, base + symbols["observe_refresh"]) + "90"),
    ]
    if dispatcher:
        # Block the legacy fallback so a missing dispatch case fails the comparison.
        edits.extend((at + offset, "50", "c3") for offset in FIELDS)
    revised, _ = patch_road(binary, layout, edits)
    return append_payload(revised, code)[0]


def run(program, dosbox, work):
    (work / "PROBE.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(status_batch())
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "sbtype=none",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       env=env, cwd=work, stdout=log, stderr=subprocess.STDOUT, timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    if status:
        raise ValueError(f"Sound choice fixture did not return DOS 0 ({status}): {work}")
    return (work / "CHOICE.OUT").read_bytes()


def compare(reference, candidate, dosbox, output):
    menus = inventory(reference)["menus"]
    by_callback = {hex(action): action for action in FIELDS}
    rows = [(int(row["row_offset"], 16), by_callback[row["callback"]], row["value"])
            for menu in menus.values() for row in menu if row["callback"] in by_callback]
    for action, (_, _, _, count) in FIELDS.items():
        if sum(callback == action for _, callback, _ in rows) != count:
            raise ValueError(f"Missing numeric choices for action {action:#x}")
    meta = json.loads(candidate.with_name("patch.json").read_text())
    dispatcher = int(meta["symbols"]["setup_activate_row"], 16)
    report = {"runs": {}, "choices": []}
    results = []
    for name, path, entry in (("reference", reference, 0), ("candidate", candidate, dispatcher)):
        binary = path.read_bytes()
        digest = sha256(binary).hexdigest()
        if entry and digest != meta["setup_sha256"]:
            raise ValueError("Candidate SHA-256 differs from build metadata")
        work = output / name
        work.mkdir(parents=True, exist_ok=False)
        program = prepare(binary, entry, rows, work)
        records = run(program, dosbox, work)
        if len(records) != RECORD.size * len(rows):
            raise ValueError(f"{name}: incomplete sound choice records")
        report["runs"][name] = {"exe_sha256": digest, "probe_sha256": sha256(program).hexdigest(),
                                "records_sha256": sha256(records).hexdigest()}
        results.append(tuple(RECORD.iter_unpack(records)))
    for index, (row, action, value) in enumerate(rows):
        name, offset, width, _ = FIELDS[action]
        config = bytearray(SEED)
        config[offset:offset + width] = value.to_bytes(width, "little")
        if name == "card" and value:
            config[2:8] = struct.pack("<HBBH", 0x220, 7 if value == 0x10 else 5,
                                      1, 44100 if value == 0x10 else 22050)
        expected = (bytes(config), 1, 1)
        for role, records in zip(report["runs"], results):
            if records[index] != expected:
                raise ValueError(f"{role}: Sound {name} {value} at {row:#x}: {records[index]} != {expected}")
        report["choices"].append({"row": hex(row), "action": hex(action), "field": name,
                                  "value": value, "cfg_hex": config.hex(), "selection": 1, "exit": 1})
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS SETUP Sound choices: {len(rows)} paired DOSBox cases")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(args.reference.resolve(), args.candidate.resolve(), args.dosbox.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
