#!/usr/bin/env python3
"""Capture selected ROAD MZ+LE instruction ranges and check the proposed speed hook."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess

from le_image import load_le


ROAD_SHA256 = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
RANGES = (
    ("Scene call order", 0x72496, 0x724c8),
    ("Countdown and VGA palette in the neighboring scene call", 0x60ebc, 0x60f8e),
    ("Control-word store and shared physics calls", 0x5dfb1, 0x5dfe7),
    ("Read flags and select track surface", 0x5e37b, 0x5e485),
    ("Set speed limit and rate, and reduce excess speed", 0x5e486, 0x5e54a),
    ("Countdown timers, finish guard and throttle", 0x5eed6, 0x5efda),
    ("Coasting, brake and return to steering", 0x5efe6, 0x5f04f),
    ("Steering command and lateral rate", 0x5f04f, 0x5f2e5),
    ("First lateral collision response", 0x5f36e, 0x5f4a2),
    ("Mirrored lateral collision response", 0x5f4a2, 0x5f5d6),
    ("Pending replacement of forward speed", 0x5f5d6, 0x5f62a),
    ("Brake effects helper", 0x319fe, 0x31a2a),
    ("Track object overlap", 0x5a06e, 0x5a16a),
    ("Track object side-contact flags", 0x5a991, 0x5a9cc),
    ("Car pair detection and contact response data", 0x5ada6, 0x5b066),
    ("Forward displacement, wrap and lap accounting", 0x5f851, 0x5f9c9),
    ("Apply lateral displacement and turn correction", 0x5fa4a, 0x5fb91),
    ("Publish player lap and speed for the HUD", 0x5fbfc, 0x5fc64),
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    program = args.road.read_bytes()
    digest = sha256(program).hexdigest()
    if digest != ROAD_SHA256:
        raise SystemExit("Expected the prepared WAV ROAD.EXE")
    layout = load_le(program)
    start, end = 0x5ef77, 0x5ef7d
    first, after = start - layout.data_file_offset, end - layout.data_file_offset
    prior = program[start:end].hex()
    overlapping = [f"{fixup.source_offset:#x}" for fixup in layout.fixups
                   if fixup.source_offset < after and first < fixup.source_offset + 4]
    if prior != "0fbae51d7369" or overlapping:
        raise SystemExit("Unexpected speed-hook bytes or overlapping LE fixup")

    args.output.mkdir(parents=True, exist_ok=True)
    report = {"road_sha256": digest, "object_1_file_base": hex(layout.data_file_offset),
              "speed_hook_candidate": {"file_offset": hex(start), "object_offset": hex(first),
                                       "original_hex": prior, "overlapping_fixups": overlapping,
                                       "resume_file_offset": "0x5f03d",
                                       "resume_object_offset": hex(0x5f03d - layout.data_file_offset)},
              "ranges": []}
    command = ["objdump", "-D", "-b", "binary", "-m", "i386", "-M", "intel"]
    with (args.output / "motion-sites.asm").open("w") as listing:
        for title, begin, stop in RANGES:
            report["ranges"].append({"title": title, "file_start": hex(begin), "file_end_exclusive": hex(stop),
                                     "object_start": hex(begin - layout.data_file_offset),
                                     "object_end_exclusive": hex(stop - layout.data_file_offset)})
            result = subprocess.check_output([*command, f"--start-address={begin:#x}",
                                              f"--stop-address={stop:#x}", args.road], text=True)
            listing.write(f"\n# {title} · file offsets\n")
            listing.write("\n".join(line.rstrip() for line in result.splitlines()) + "\n")
    (args.output / "motion-sites.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
