#!/usr/bin/env python3
"""Compare the installed INTRO2 text ABI with original COD assets in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from le_image import load_le

FONT_ASSETS = {"NARROW": "FONT8X82.COD", "WIDE": "FON16X16.COD"}
RECORD_BYTES = 5122
TOTAL_CASES = 99 + 43 + 2 * 3


def run(game, dosbox, source, work):
    work.mkdir()
    for guest, filename in FONT_ASSETS.items():
        shutil.copyfile(game / "wrf/DATA" / filename, work / guest)

    binary = source.read_bytes()
    layout = load_le(binary)
    abi, code = work / "font-abi.o", work / "font.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_font_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "intro2_font_probe.c", "-o", code], check=True)
    payload, symbols = link_payload(work, [abi, code], layout.file_backed_bytes,
                                    "font_probe_entry", {"original_draw_text": 0x1494d})
    at = layout.entry_offset
    edits = [(layout.data_file_offset + at, branch(b"\xe9", at, 0x22ebd),
              branch(b"\xe9", at, symbols["font_probe_entry"]))]
    binary, _ = patch_road(binary, layout, edits)
    patched, _ = append_payload(binary, payload)
    (work / "CHECK.EXE").write_bytes(patched)
    commands = ["@echo off", "check", "if errorlevel 1 goto failed", "echo PASS>RESULT.TXT",
                "goto done", ":failed", "echo FAIL>RESULT.TXT", ":done"]
    (work / "RUN.BAT").write_bytes(("\r\n".join(commands) + "\r\n").encode("ascii"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, stdout=log, stderr=log,
                       env=env, timeout=30, check=True)
    status = (work / "RESULT.TXT").read_text().strip()
    if status != "PASS":
        raise ValueError(f"Bad glyph bounds, assets, flags or DOS I/O in {work}")
    raw = (work / "GLYPHS").read_bytes()
    if len(raw) != TOTAL_CASES * RECORD_BYTES:
        raise ValueError(f"Unexpected glyph test corpus size at {work}: {len(raw)}")
    return raw, {"exe_sha256": sha256(source.read_bytes()).hexdigest(),
                 "probe_sha256": sha256(patched).hexdigest(), "glyph_dump_sha256": sha256(raw).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = args.game / "WorldRal/GO/INTRO2.EXE"
    if sha256(reference.read_bytes()).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected prepared INTRO2 reference")
    output = args.output.resolve()
    output.mkdir(parents=True)
    old, left = run(args.game, args.dosbox.resolve(), reference, output / "reference")
    new, right = run(args.game, args.dosbox.resolve(), args.candidate, output / "candidate")
    if old != new:
        first = next(i for i, pair in enumerate(zip(old, new)) if pair[0] != pair[1])
        raise ValueError(f"First glyph difference at case {first // RECORD_BYTES}, byte {first % RECORD_BYTES}")
    report = {"reference": left, "candidate": right, "glyph_cases": {"8x8": 99, "16x16": 43},
              "string_boundary_cases_per_font": 3, "record_bytes": RECORD_BYTES, "compared_bytes": len(old),
              "fonts_sha256": {name: sha256((args.game / "wrf/DATA" / name).read_bytes()).hexdigest()
                               for name in FONT_ASSETS.values()},
              "guards_match": True, "terminator_flags_match": True}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS {TOTAL_CASES} COD glyph and string cases, {len(old)} bytes")


if __name__ == "__main__":
    main()
