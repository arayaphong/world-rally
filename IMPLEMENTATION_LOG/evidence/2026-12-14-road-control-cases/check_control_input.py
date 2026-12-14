#!/usr/bin/env python3
"""Exercise simultaneous driving keys through the original Scotland car loop."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import TESTS, build, make_experiment, parse, run, save_frames

CONTROL = struct.Struct("<IiIiIIIiIIIII")
CONTROL_FIELDS = ("frame", "phase", "delta", "countdown", "keys", "decoded_flags", "speed", "lateral",
                  "distance", "preview", "fast_timer", "slow_timer", "action_lock")
NAMES = ("throttle", "both-pedals", "release-pedals", "brake", "both-steering", "left", "release-left", "right",
         "right-held", "brake-again", "action-five", "action-six", "release-actions")
CLEAN = {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}


def read_observations(raw, scene):
    frames = {frame["frame"]: frame for frame in parse(scene)}
    inputs = [dict(zip(CONTROL_FIELDS, values)) for values in CONTROL.iter_unpack(raw)]
    assert [sample["frame"] for sample in inputs] == list(frames)
    result = {}
    last_input_phase = None
    for sample in inputs:
        phase = sample["phase"]
        name = "before-green" if phase < 0 else NAMES[phase]
        previous = last_input_phase
        last_input_phase = name
        frame = frames[sample["frame"]]
        car = frame["cars"][frame["player"]]
        assert frame["buttons"] == sample["keys"]
        pressed = sample["keys"]
        expected = sum(mask for bit, mask in enumerate((0x20000000, 0x10000000, 0x80000000, 0x40000000))
                       if pressed & (1 << bit))
        assert sample["decoded_flags"] & 0xf0000000 == expected, (name, sample)
        speed_change = car["speed"] - sample["speed"]
        if name != previous:
            result[name] = {"first": sample, "last": sample, "frames": 0, "preview_peak": 0, "speed_peak": 0,
                            "speed_changes": {"increase": 0, "decrease": 0, "flat": 0}, "post_flags_steering": [],
                            "input_keys": [], "decoded_input_flags": []}
        row = result[name]
        row["frames"] += 1
        row["last"] = sample
        row["preview_peak"] = max(row["preview_peak"], sample["preview"])
        row["speed_peak"] = max(row["speed_peak"], car["speed"])
        row["final_speed"] = car["speed"]
        row["final_lateral"] = car["lateral"]
        row["final_distance"] = car["distance"]
        row["speed_changes"]["increase" if speed_change > 0 else "decrease" if speed_change < 0 else "flat"] += 1
        for field, value in (("post_flags_steering", hex(car["flags"] & 0xc0000000)),
                             ("input_keys", pressed), ("decoded_input_flags", hex(sample["decoded_flags"] & 0xf8010000))):
            if value not in row[field]:
                row[field].append(value)
    assert tuple(result) == ("before-green", *NAMES)
    assert result["both-pedals"]["speed_changes"]["increase"] > 0
    assert result["brake"]["speed_changes"]["decrease"] > 0
    assert result["both-steering"]["post_flags_steering"] == ["0x0"]
    assert result["left"]["final_lateral"] < result["left"]["first"]["lateral"]
    assert result["right-held"]["final_lateral"] > result["right-held"]["first"]["lateral"]
    assert result["action-five"]["decoded_input_flags"] == ["0x8000000"]
    assert result["action-six"]["decoded_input_flags"] == ["0x10000"]
    assert result["release-actions"]["decoded_input_flags"] == ["0x0"]
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--early-throttle", action="store_true")
    args = parser.parse_args()
    game, dosbox, handoff, output = (getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output"))
    output.mkdir(parents=True)
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a":
        raise ValueError("Expected the captured Scotland handoff")
    binary, patch = make_experiment(
        game, output, extension=HERE / "control_input_probe.S", defines=("CONTROL_INPUT=1",),
        extra_targets={"original_clear_car_sound": 0x23A81},
        extra_hooks=((0x501C2, "e8ba38fdff", "observe_control_input"),),
    )
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    config = (int(args.early_throttle), 0, 672, 54, 0, 0, 0, 0, 500, 0, 0, 0, 1, -0x80000000)
    work = output / "dosbox"
    status = run(game, dosbox, work, binary, launcher, state, config)
    report = {"early_throttle": args.early_throttle, "config": config, "status": status, "binary": patch,
              "handoff_sha256": sha256(state).hexdigest(), "dosbox_sha256": sha256(dosbox.read_bytes()).hexdigest()}
    paths = [work / name for name in ("CTRL.OUT", "BONUS.OUT", "HITS.OUT")]
    if all(p.is_file() for p in paths):
        raw = {p.name: p.read_bytes() for p in paths}
        report["trace_sha256"] = {name: sha256(data).hexdigest() for name, data in raw.items()}
        report["images"] = save_frames(work, output, ("PEDALS", "STEER", "RIGHT"))
        try:
            report["observations"] = read_observations(raw["CTRL.OUT"], raw["BONUS.OUT"])
            before_green = report["observations"]["before-green"]
            assert (before_green["preview_peak"] > 0) == args.early_throttle
            assert before_green["speed_peak"] == 0
        except AssertionError as error:
            report["validation_error"] = str(error)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    if status != CLEAN or "observations" not in report or "validation_error" in report:
        raise SystemExit(f"DOSBox control input check failed, see {output / 'report.json'}")
    print(f"original input, motion, and combined keys passed at {output}")


if __name__ == "__main__":
    main()
