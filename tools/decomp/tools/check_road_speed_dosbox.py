#!/usr/bin/env python3
"""Check exact ROAD speed-block outcomes using a deterministic Scotland DOSBox fixture."""

import argparse
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_speed import ENTRY, build as build_speed
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import append_to_last_page, branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le


ACCELERATE = 0x20000000
BRAKE = 0x10000000
EFFECT_SENTINEL = 0x12345678
INPUT_FIELDS = ("flags", "speed", "rate", "limit", "delta", "countdown", "preview", "boost", "slow")
OUTPUT_FIELDS = ("speed", "preview", "effect_accumulator", "effect_id", "effect_pitch", "effect_pan", "effect_level")
INPUT = struct.Struct("<I8i")
OUTPUT = struct.Struct("<iiI4H")


def case(name, expected_speed, *, expected_preview=40, braking=False, effect=False, **changes):
    inputs = dict(zip(INPUT_FIELDS, (3, 80, 2, 100, 3, 0, 40, 0, 0)))
    inputs.update(changes)
    words = (0x29, 0x118, 0, 0x30) if effect else (0xbeef,) * 4
    outputs = (expected_speed, expected_preview, 0 if braking else EFFECT_SENTINEL, *words)
    return name, inputs, dict(zip(OUTPUT_FIELDS, outputs))


CASES = (
    case("accelerate_from_rest", 36, flags=ACCELERATE | 3, speed=0, rate=12),
    case("accelerate_at_limit", 100, flags=ACCELERATE | 3, speed=95, rate=4, delta=2),
    case("coast", 74),
    case("brake_while_moving", 56, flags=BRAKE | 3, braking=True, effect=True),
    case("brake_clamps_to_zero", 0, flags=BRAKE | 3, speed=12, braking=True, effect=True),
    case("brake_when_stopped", 0, flags=BRAKE | 3, speed=0, braking=True),
    case("accelerate_and_brake", 86, flags=ACCELERATE | BRAKE | 3),
    case("countdown_player_accelerate", 80, flags=ACCELERATE | 3, countdown=1, expected_preview=46),
    case("countdown_player_brake", 80, flags=BRAKE | 3, countdown=1, expected_preview=16,
         braking=True, effect=True),
    case("countdown_other_car", 80, flags=ACCELERATE | 1, countdown=1, boost=4),
    case("active_boost", 104, flags=ACCELERATE | 3, limit=200, boost=4),
    case("active_slow", 81, flags=ACCELERATE | 3, slow=4),
    case("both_timers", 86, flags=ACCELERATE | 3, boost=4, slow=4),
    case("expired_timers", 86, flags=ACCELERATE | 3, boost=-1, slow=-1, countdown=-1),
    case("logical_shift_after_product_wrap", 0x20000000, flags=ACCELERATE | 3, speed=0,
         rate=0x40000001, delta=2, limit=0x7fffffff, slow=1),
)


def build_probe_image(road, output):
    reference = road.read_bytes()
    layout = load_le(reference)
    payload, symbols = assemble("road_speed_contract_probe.S", "speed-probe", output,
                                layout.file_backed_bytes,
                                {"road_speed_entry": ENTRY - layout.data_file_offset})
    appended, layout_report = append_to_last_page(reference, payload)
    hooks = (
        (0x5ef58, "0fbae5007319", branch(b"\xe9", 0x5ef58, len(reference) + symbols["speed_seed"]) + "90"),
        (0x5f03d, "837e2c00750c", branch(b"\xe9", 0x5f03d, len(reference) + symbols["speed_capture"]) + "90"),
    )
    binary, edits = patch_road(appended, load_le(appended), hooks)
    return binary, {"append": layout_report, "hooks": edits}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="le")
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
        road = build_speed(road, output / "speed-c", keyboard=False)
        build_report = json.loads((road.parent / "patch.json").read_text())
    binary, patch = build_probe_image(road, output)
    fixture = b"".join(INPUT.pack(*(inputs[field] for field in INPUT_FIELDS)) for _, inputs, _ in CASES)
    work = output / "dosbox"
    run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=(("SPEED.IN", fixture),))

    trace = work / "SPEED.OUT"
    data = trace.read_bytes() if trace.is_file() else b""
    observed = list(OUTPUT.iter_unpack(data)) if len(data) % OUTPUT.size == 0 else []
    results = {}
    for index, (name, inputs, expected) in enumerate(CASES):
        actual = dict(zip(OUTPUT_FIELDS, observed[index])) if index < len(observed) else None
        results[name] = {"inputs": inputs, "expected": expected, "actual": actual, "passed": actual == expected}
    passed = (run["dosbox_exit"] == run["dos_child_exit"] == 0 and not run["illegal_access"]
              and len(observed) == len(CASES) and all(row["passed"] for row in results.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "speed_build": build_report,
              "source_road_sha256": ROAD_SHA256, "patch": patch, "run": run,
              "trace_bytes": len(data), "cases": results, "passed": passed}
    destination = output / "speed-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD speed DOSBox check failed; see {destination}")
    print(f"{len(results)} speed cases passed; {destination}")


if __name__ == "__main__":
    main()
