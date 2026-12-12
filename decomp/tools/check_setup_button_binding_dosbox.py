#!/usr/bin/env python3
"""Compare the joystick sample and CFG writes at all six SETUP bindings."""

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
from check_road_le_checkpoints import patch_road
from le_image import load_le
from setup_button_binding_patch import ANALOG, CALLBACK_COUNT, CALLBACK_STRIDE, GRIP, SAMPLE, WAIT


RECORD = struct.Struct("<III8H")
CASES = (
    ("disabled", 0, 0, 0),
    ("analog-idle", 1, 0xaced1234, 0),
    ("analog-button", 3, 0x10, 0x41d3),
    ("analog-high-bits", 3, 0x8100, 0x41d3),
    ("grip-low-12-idle", 1, 0xaced1234, 0),
    ("grip-full-sample", 2, 0x12340201, 0x421b),
    ("grip-with-analog-off", 2, 0xfffff001, 0x421b),
    ("fallback-grip-off", 3, 0x02, 0x41d3),
    ("fallback-grip-not-one", 3, 0x80, 0x41d3),
)


def prepare(binary, work):
    layout = load_le(binary)
    base = layout.file_backed_bytes
    code, symbols = assemble(
        "setup_button_binding_probe.S", "button-binding", work, base, {"sample_start": SAMPLE},
        defines=(f"callback_stride={CALLBACK_STRIDE}", f"callback_count={CALLBACK_COUNT}"),
    )
    edits = [(layout.data_file_offset + layout.entry_offset, "e9ef870200",
              branch(b"\xe9", layout.entry_offset, base + symbols["probe_main"]))]
    for index in range(CALLBACK_COUNT):
        for start, callee, observer in ((WAIT, 0x104de, "record_wait"),
                                        (GRIP + 5, 0x3320b, "record_grip"),
                                        (ANALOG + 5, 0x3320b, "record_analog")):
            hook = start + index * CALLBACK_STRIDE
            edits.append((layout.data_file_offset + hook, branch(b"\xe8", hook, callee),
                          branch(b"\xe9", hook, base + symbols[observer])))
    revised, _ = patch_road(binary, layout, edits)
    return append_payload(revised, code)[0]


def run(program, dosbox, work):
    (work / "PROBE.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(
        b"@echo off\r\nprobe\r\nif errorlevel 1 goto end\r\necho ok>STATUS.TXT\r\n:end\r\n"
    )
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "sbtype=none",
                        "--set", "memsize=16", "--set", "core=normal", "--set", "cpu_cycles=30000",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       env=env, cwd=work, stdout=log, stderr=subprocess.STDOUT, timeout=30, check=True)
    status = work / "STATUS.TXT"
    if not status.exists() or status.read_text().strip() != "ok":
        raise ValueError(f"Button binding fixture did not return DOS 0: {work}")
    return (work / "BUTTONS.OUT").read_bytes()


def compare(reference, candidate, dosbox, output):
    original = reference.read_bytes()
    if sha256(original).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected prepared SETUP.EXE")
    report = {"runs": {}, "bindings": []}
    results = []
    for name, binary in (("reference", original), ("candidate", candidate.read_bytes())):
        work = output / name
        work.mkdir(parents=True, exist_ok=False)
        program = prepare(binary, work)
        records = run(program, dosbox, work)
        if len(records) != RECORD.size * CALLBACK_COUNT * len(CASES):
            raise ValueError(f"{name}: incomplete button binding records")
        report["runs"][name] = {"exe_sha256": sha256(binary).hexdigest(),
                                "probe_sha256": sha256(program).hexdigest(),
                                "records_sha256": sha256(records).hexdigest()}
        results.append(tuple(RECORD.iter_unpack(records)))
    for index in range(CALLBACK_COUNT):
        seen = []
        for case, (name, action, sample, table) in enumerate(CASES):
            words = [0x22aa, *([0x1234] * CALLBACK_COUNT), 0xaabb]
            if action in (2, 3):
                words[index + 1] = sample & 0xffff
            expected = (action, sample, table, *words)
            row = index * len(CASES) + case
            for role, records in zip(report["runs"], results):
                if records[row] != expected:
                    raise ValueError(f"{role}: binding {index}, {name}: {records[row]} != {expected}")
            seen.append({"case": name, "action": action, "sample": hex(sample), "table": hex(table),
                         "cfg_words": [hex(word) for word in words]})
        report["bindings"].append({"sample_offset": hex(SAMPLE + index * CALLBACK_STRIDE),
                                   "field": hex(0x2d + index * 2), "cases": seen})
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS SETUP joystick binding: {CALLBACK_COUNT * len(CASES)} paired DOSBox cases")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "reference", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(args.reference.resolve(), args.candidate.resolve(), args.dosbox.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
