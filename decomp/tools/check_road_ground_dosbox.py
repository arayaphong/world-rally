#!/usr/bin/env python3
"""Verify ROAD's slope, sampled height, and LE ground-contact handoff in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_ground import ENTRY, build as build_ground
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


CALL_SITE = 0x501cc
SHUTDOWN = 0x22b1b
INPUT = struct.Struct("<i3h")
OUTPUT = struct.Struct("<3i")
FIELDS = ("slope", "ground_height", "contact_height")
CASES = (
    ("flat", 0, (7, 7, 7), 0, 7 << 16),
    ("ascending_midpoint", 96, (-8, 0, 8), 0x2000, 0x40000),
    ("ascending_at_row_start", 64, (-8, 0, 8), 0x2000, 0),
    ("ascending_just_before_next_row", 127, (-8, 0, 8), 0x2000, 0x7e000),
    ("descending_midpoint", 96, (8, 0, -8), -0x2000, -0x40000),
    ("slope_changes_sign", 96, (-8, 0, -8), 0, -0x40000),
    ("first_row_uses_last_as_previous", 0, (-4, 0, 8), -0x3000, -0x40000),
    ("last_row_uses_first_as_next", 160, (0, 8, 4), -0x1000, 0x20000),
    ("signed_negative_position_remainder", -1, (4, 0, 8), -0x1000, 0x41000),
    ("slope_interpolation_product_wrap", 127, (-128, 0, 127), -136176, 0x7d0400),
    ("height_difference_wrap_down", 96, (0, -32768, 32767), -512, 0x7fff8000),
    ("height_difference_wrap_up", 96, (0, 32767, -32768), 0, 0x7fff8000),
)


def build_fixture(road, output):
    reference = road.read_bytes()
    layout = load_le(reference)
    payload, symbols = assemble("road_ground_contract_probe.S", "ground-probe", output, layout.file_backed_bytes,
                                {"road_ground_entry": ENTRY, "road_ground_shutdown": SHUTDOWN})
    call = layout.data_file_offset + CALL_SITE
    hook = (call, "e816000000", branch(b"\xe8", call, len(reference) + symbols["ground_seed"]))
    patched, edits = patch_road(reference, layout, [hook])
    binary, append_report = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for item in edits:
        item["output_file_offset"] = hex(int(item["file_offset"], 16) + shift)
    return binary, {"append": append_report, "hooks": edits}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    road = game / "WorldRal/ROAD.EXE"
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    build_report = None
    if args.implementation == "c":
        road = build_ground(road, output / "ground-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    fixture = b"".join(INPUT.pack(distance, *heights) for _, distance, heights, _, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("GROUND.IN", fixture),))

    trace = work / "GROUND.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    observed = list(OUTPUT.iter_unpack(data)) if len(data) % OUTPUT.size == 0 else []
    results = {}
    for index, (name, distance, heights, slope, height) in enumerate(CASES):
        expected = dict(zip(FIELDS, (slope, height, height)))
        actual = dict(zip(FIELDS, observed[index])) if index < len(observed) else None
        results[name] = {"distance": distance, "row_heights": heights, "expected": expected,
                         "actual": actual, "passed": actual == expected}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(observed) == len(CASES) and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "ground_build": build_report, "reference_sha256": ROAD_SHA256,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    destination = output / "ground-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD ground DOSBox check failed; see {destination}")
    print(f"{len(results)} ground cases passed ({args.implementation}); {destination}")


if __name__ == "__main__":
    main()
