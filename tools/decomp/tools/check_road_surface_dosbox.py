#!/usr/bin/env python3
"""Verify the ROAD surface descriptor and speed inputs at the end of the block."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_surface import ENTRY, RESUME, append_payload, build as build_surface
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


CALL_SITE = 0x501c7
SHUTDOWN = 0x22b1b
INPUT_FIELDS = ("distance", "lateral", "speed", "base_limit", "base_rate", "slope", "height", "ground",
                "height_offset", "height_correction", "flags", "timer", "phase", "pulse", "boost", "mode", "delta")
OUTPUT_FIELDS = ("descriptor", "flags", "car_flags", "speed", "rate", "limit", "effect", "surface_id",
                 "grounded", "timer", "phase", "pulse")
INPUT = struct.Struct("<17I")
OUTPUT = struct.Struct("<12I")
ACCELERATE = 0x20000000
EDGE_FLAG = 0x20000
DARK_EFFECT = 0xff240000
SURFACES = {
    "center": (0x4d296, 0x111, 0x1000, 0x80000, 0),
    "left": (0x4d2b6, 0x222, 0xc00, 0x60000, DARK_EFFECT),
    "right": (0x4d2d6, 0x333, 0x800, 0x40000, 0),
    "air": (0x4d276, 0x444, 0x400, 0x20000, 0),
}


def bits(value):
    return value & 0xffffffff


def case(name, inputs, surface="center", **changes):
    values = dict(zip(INPUT_FIELDS, (63, 0, 0x40000, 0x80000, 0x1000, 0, 0, 0, 0, 0,
                                    ACCELERATE | 3, 0, 4, 0x11111111, 0, 1, 2)))
    values.update(inputs)
    descriptor, surface_id, rate, limit, effect = SURFACES[surface]
    outputs = dict(zip(OUTPUT_FIELDS, (descriptor, values["flags"], values["flags"], values["speed"],
                                      rate, limit, effect, surface_id, int(surface != "air"),
                                      values["timer"], values["phase"], 0)))
    outputs.update(changes)
    return name, values, {key: bits(value) for key, value in outputs.items()}


CASES = (
    case("left_shoulder", {"lateral": -401}, "left"),
    case("left_boundary", {"lateral": -400}),
    case("right_boundary", {"lateral": 400}),
    case("right_shoulder_at_limit", {"lateral": 401}, "right"),
    case("next_row_odd_code", {"distance": 64}, "left"),
    case("over_limit_clears_throttle", {"speed": 0x90000}, speed=0x8f000, flags=3, car_flags=3),
    case("mode_limits_driver", {"mode": 0}, limit=471859),
    case("mode_without_driver_bit", {"mode": 0, "flags": ACCELERATE | 2}),
    case("boost_and_uphill", {"boost": 1, "slope": 0x2001}, limit=0x9f000, rate=0x1fe0),
    case("downhill_released", {"slope": -0x201, "flags": 3, "boost": -1}, limit=0x80101, rate=0xffd),
    case("just_below_flight_threshold", {"height": 0x10000, "height_offset": 0x20000, "ground": 0x10001}),
    case("flight_threshold", {"lateral": -401, "height": 0x20000, "height_offset": 0x20000,
                              "height_correction": 0x10000, "ground": 0x10000, "speed": 0x18000, "slope": 0x4000},
         "air", effect=DARK_EFFECT),
    case("below_vertical_threshold", {"height": -0x3e0001}, effect=DARK_EFFECT),
    case("edge_timer_requires_flag", {"lateral": 401, "timer": 4}, "right",
         timer=2, phase=0, pulse=0xeeeeeeee),
    case("edge_timer_armed_and_pulses", {"lateral": 401, "flags": ACCELERATE | EDGE_FLAG | 3},
         "right", timer=5, phase=0, pulse=0xeeeeeeee),
    case("active_timer_at_edge", {"lateral": -381, "timer": 9, "phase": 0},
         timer=7, phase=2, pulse=0x11111111),
    case("active_timer_reset_at_inner_edge", {"lateral": 380, "timer": 9, "phase": 0},
         timer=-2, phase=2, pulse=0x11111111),
    case("expired_timer_clears_pulse", {"timer": -1}),
    case("negative_product_and_limit_rounding", {"lateral": -401, "base_limit": -0x10004, "base_rate": -0x1001,
                                               "speed": 0, "mode": 0},
         "left", limit=-44239, rate=-3073, speed=3073, flags=3, car_flags=3),
)


def build_fixture(road, output):
    reference = road.read_bytes()
    layout = load_le(reference)
    payload, symbols = assemble("road_surface_contract_probe.S", "surface-probe", output, layout.file_backed_bytes,
                                {"road_surface_entry": ENTRY, "road_surface_after_capture": RESUME + 6,
                                 "road_surface_shutdown": SHUTDOWN})
    base = layout.data_file_offset
    call = base + CALL_SITE
    capture = base + RESUME
    hooks = (
        (call, "e8af030000", branch(b"\xe8", call, len(reference) + symbols["surface_seed"])),
        (capture, "8b462cc1c810", branch(b"\xe9", capture, len(reference) + symbols["surface_capture"]) + "90"),
    )
    patched, edits = patch_road(reference, layout, hooks)
    binary, append_report = append_payload(patched, payload)
    shift = load_le(binary).data_file_offset - base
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
        road = build_surface(road, output / "surface-c", integrated=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_fixture(road, output)
    fixture = b"".join(INPUT.pack(*(bits(inputs[field]) for field in INPUT_FIELDS)) for _, inputs, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("SURFACE.IN", fixture),))

    trace = work / "SURFACE.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    observed = list(OUTPUT.iter_unpack(data)) if len(data) % OUTPUT.size == 0 else []
    results = {}
    for index, (name, inputs, expected) in enumerate(CASES):
        actual = dict(zip(OUTPUT_FIELDS, observed[index])) if index < len(observed) else None
        results[name] = {"inputs": inputs, "expected": expected, "actual": actual, "passed": actual == expected}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and run["road_sha256"] == sha256(binary).hexdigest()
              and len(observed) == len(CASES) and all(case["passed"] for case in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "surface_build": build_report, "reference_sha256": ROAD_SHA256,
              "patch": patch, "run": run, "trace_bytes": len(data), "cases": results, "passed": passed}
    destination = output / "surface-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD surface DOSBox check failed; see {destination}")
    print(f"{len(results)} surface cases passed ({args.implementation}); {destination}")


if __name__ == "__main__":
    main()
