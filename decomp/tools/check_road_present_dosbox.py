#!/usr/bin/env python3
"""Compare VGA presentation in DOSBox with controlled shifts and angles."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess

from build_rally import build
from build_road_present import LE_PRESENTER, PRESENT_CALL, build as build_present, direct_call
from check_boink_dosbox_handoff import digest
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road
from check_road_render_dosbox import SAMPLER_BYTES, STAGES, build_probe, check_frame
from le_image import load_le

FRAME = 64
CASES = {
    "copy_all": (0, None, 0),
    "copy_partial_row": (0, None, 81),
    "copy_max_shake": (0, None, 2560),
    "mode1_left_limit": (1, -7, None),
    "mode1_right_limit": (1, 7, None),
    "mode2_left": (2, -5, None),
    "mode2_right": (2, 5, None),
    "mode3_left": (3, -7, None),
    "mode3_right": (3, 7, None),
    "mode3_inside_dead_zone": (3, -3, None),
}


def reference_variant(candidate, dest):
    source = candidate.read_bytes()
    layout = load_le(source)
    call, target = direct_call(layout, PRESENT_CALL)
    if target == LE_PRESENTER:
        raise ValueError("The candidate must call the C presenter")
    at = layout.data_file_offset + PRESENT_CALL
    original = branch(b"\xe8", PRESENT_CALL, LE_PRESENTER)
    binary, edits = patch_road(source, layout, [(at, call.hex(), original)])
    dest.write_bytes(binary)
    return edits[0]


def compare(reference, candidate):
    if not reference["passed"] or not candidate["passed"]:
        return {"passed": False}
    exact_pixels = {stage: reference["stages"][stage]["pixel_sha256"] == candidate["stages"][stage]["pixel_sha256"]
                    for stage in STAGES}
    exact_states = {
        stage: all(reference["stages"][stage][key] == candidate["stages"][stage][key]
                   for key in ("countdown", "lap", "speed", "rank", "blank_dwords", "queued_text"))
        for stage in STAGES
    }
    exact_presentation = all(value == candidate["presentation"][key]
                             for key, value in reference["presentation"].items() if key != "restored_buffer")
    exact_palette = reference["palette_sha256"] == candidate["palette_sha256"]
    return {"pixel_indices_equal": exact_pixels, "stage_states_equal": exact_states,
            "presentation_equal": exact_presentation, "palette_equal": exact_palette,
            "passed": all(exact_pixels.values()) and all(exact_states.values()) and exact_presentation and exact_palette}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--road", type=Path, help="use an integrated ROAD.EXE alongside its patch.json")
    parser.add_argument("--case", action="append", choices=CASES)
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected a valid Scotland handoff")
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[0] != 0x0b:
        raise ValueError("Expected the prepared 68-byte SETUP.CFG")
    output.mkdir(parents=True)
    candidate = args.road.resolve() if args.road else build_present(original, output / "build")
    reference = output / "ROAD-LE.EXE"
    restored_call = reference_variant(candidate, reference)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    original_sampler = load_le(original.read_bytes()).image[0x48a10:0x48a10 + SAMPLER_BYTES]

    results = {}
    for name in args.case or CASES:
        mode, angle, blank = CASES[name]
        work = output / name
        work.mkdir()
        runs, patches = {}, {}
        for variant, road in (("le", reference), ("c", candidate)):
            probe_work = work / f"probe-{variant}"
            probe_work.mkdir()
            probe = build_probe(road, probe_work, FRAME, angle=angle, blank=blank)
            runs[variant] = check_frame(game, dosbox, work / variant, probe, launcher, state, config, mode, FRAME,
                                        original_sampler, angle=angle, blank=blank)
            patches[variant] = probe[1]
        result = compare(runs["le"], runs["c"])
        results[name] = {"mode": mode, "fixture_angle": angle, "fixture_blank_dwords": blank,
                         "runs": runs, "instrumentation": patches, **result}
        print(f"{name}: {'pass' if result['passed'] else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "variants": {"c": digest(candidate), "le": digest(reference)},
              "restored_present_call": restored_call, "scene_frame": FRAME, "cases": results,
              "passed": all(row["passed"] for row in results.values())}
    path = output / "present-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD VGA presentation comparison failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
