#!/usr/bin/env python3
"""Compare the rebuilt MZ controller with its reference in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_rally import RALLY_SOURCES, build


REFERENCE_HASH = "e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b"
STAGES = (
    ("SETUP/SETUP.EXE", "SETUP", 0, 0x56, 1, 1),
    ("LOGO/FADE.EXE", "FADE", None, None, None, None),
    ("LOGO/SPLIT.EXE", "SPLIT", 0x56, 0x78, 0, 0),
    ("BIGI/BIGI.EXE", "BIGI", 0x78, 0x9a, 0, 0),
    ("START/START.EXE", "START", 0x9a, 0xbc, 0, 255),
)
CASES = (
    ("opening", 0, tuple(stage[1] for stage in STAGES)),
    ("missing_child", 7, ()),
    ("child_status_3", 14, ("SETUP",)),
    ("missing_roots", 9, ()),
    ("read_only_roots", 0, tuple(stage[1] for stage in STAGES)),
)


def build_child(work, stage, status=0):
    _, name, input_byte, output_byte, input_result, output_result = stage
    # Stage tests use synthetic children and one tag in the shared RAM block.
    body = ""
    if input_byte is not None:
        body = f"""
    rally_far_read(0xa000, 0xfa00, scratch, sizeof(scratch));
    if (scratch[0x40] != {input_byte} || scratch[0xcb] != {input_result})
        return 99;
    scratch[0x40] = {output_byte};
    scratch[0xcb] = {output_result};
    rally_far_write(0xa000, 0xfa00, scratch, sizeof(scratch));"""
    source = work / "fixture.c"
    source.write_text(f"""
#include "rally_runtime.h"

static volatile uint8_t zero_initialized[RALLY_SHARED_SIZE];
{"static uint8_t scratch[RALLY_SHARED_SIZE];" if body else ""}

int rally_main(void)
{{
    for (unsigned index = 0; index < sizeof(zero_initialized); ++index) {{
        if (zero_initialized[index] != 0)
            return 98;
        zero_initialized[index] = 0xa5;
    }}
{body}
    rally_dos_print("fixture {name}\\r\\n$");
    return {status};
}}
""")
    return build([source])[0]


def batch_file():
    lines = ["@echo off", "cd \\WorldRal", "RALLY.EXE > C:\\OUTPUT.TXT"]
    # DOS IF ERRORLEVEL is a greater-than-or-equal test. Descending checks
    # record the precise byte even when an unexpected exit code occurs.
    lines.extend(f"if errorlevel {code} goto code{code}" for code in range(255, -1, -1))
    for code in range(256):
        lines.extend((f":code{code}", f"echo {code} > C:\\STATUS.TXT", "goto done"))
    lines.append(":done")
    return ("\r\n".join(lines) + "\r\n").encode("ascii")


def run_case(work, dosbox, name, executable, children):
    work.mkdir()
    game = work / "WorldRal"
    game.mkdir()
    (game / "RALLY.EXE").write_bytes(executable)
    if name != "missing_roots":
        roots = game / "ROOTS.DIR"
        roots.write_bytes(b"C:\\WorldRal\r\nC:\\wrf\\\r\n")
        if name == "read_only_roots":
            roots.chmod(0o444)
    if name in {"opening", "read_only_roots"}:
        members = children["opening"]
    elif name == "child_status_3":
        members = children["child_status_3"]
    else:
        members = {}
    for path, payload in members.items():
        child = game / path
        child.parent.mkdir(exist_ok=True)
        child.write_bytes(payload)

    (work / "RUN.BAT").write_bytes(batch_file())
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
               "-c", "call run.bat", "-c", "exit"]
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, timeout=30, check=True, stdout=log, stderr=subprocess.STDOUT,
                       env={**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"})
    return int((work / "STATUS.TXT").read_text()), (work / "OUTPUT.TXT").read_bytes()


def verify(reference, rebuilt, dosbox):
    results = {}
    with TemporaryDirectory(prefix="wrf-rally-dosbox-") as directory:
        work = Path(directory)
        children = {
            "opening": {stage[0]: build_child(work, stage) for stage in STAGES},
            "child_status_3": {STAGES[0][0]: build_child(work, STAGES[0], 3)},
        }
        for name, expected_status, expected_stages in CASES:
            original = run_case(work / f"{name}-reference", dosbox, name, reference, children)
            rebuilt_result = run_case(work / f"{name}-rebuilt", dosbox, name, rebuilt, children)
            if original != rebuilt_result:
                raise ValueError(f"{name}: DOS reference {original!r} differs from rebuilt {rebuilt_result!r}")
            status, raw_output = original
            console = raw_output.decode("cp437").splitlines()
            stages = tuple(line.split()[1] for line in console if line.startswith("fixture "))
            if name == "read_only_roots" and status == 9:
                # A host filesystem or DOS mount can deny the read/write open.
                expected_status, expected_stages = 9, ()
            if status != expected_status or stages != expected_stages:
                raise ValueError(f"{name}: unexpected DOS status {status} or console {console!r}")
            results[name] = {"dos_exit_code": status, "console": console}
            print(f"PASS {name}: DOS exit {status}, identical console")
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help="RALLY.EXE from the prepared game")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging binary")
    parser.add_argument("output", type=Path, help="new report JSON path")
    args = parser.parse_args()
    original = args.reference.read_bytes()
    if sha256(original).hexdigest() != REFERENCE_HASH:
        parser.error("expected the reference RALLY.EXE from the prepared game")
    if args.output.exists():
        parser.error("output already exists")
    rebuilt, _ = build(RALLY_SOURCES)
    cases = verify(original, rebuilt, args.dosbox.resolve())
    report = {"reference_sha256": REFERENCE_HASH, "rebuilt_sha256": sha256(rebuilt).hexdigest(), "cases": cases}
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")


if __name__ == "__main__":
    main()
