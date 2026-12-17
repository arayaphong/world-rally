#!/usr/bin/env python3
"""Trace a real Scotland bonus from ROAD's homing dispatch through contacts and expiry."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import CONFIG, OBJECT, OBJECT_KEYS, TESTS, build, make_experiment
from check_live_bonus import parse, read_hits, read_use_pool, run, save_frames, slot, summarize


CONFIG_LAYOUT = struct.Struct(CONFIG.format + "4i")
LAUNCH = struct.Struct("<IIiiiiIIiiiI")
LAUNCH_KEYS = ("frame", "shooter", "distance", "lateral", "selector_before", "selector_after", "search_gap",
               "target", "configured_shield", "shield_before", "shield_after", "spaced_out")
POSE = struct.Struct("<Ii")
HEADER = struct.Struct("<IiiII")
ROW_BYTES = HEADER.size + OBJECT.size * 2
LAUNCH_BYTES = LAUNCH.size + POSE.size * 8 + OBJECT.size
CASES = ("locked", "interceptor", "no-target", "no-target-crossing", "protected",
         "target-swerves", "shield-zero", "shield-one", "seam", "target-recovery", "target-stays",
         "gap-exact", "gap-over")
TRACE_NAMES = ("BONUS.OUT", "HITS.OUT", "LOCK.OUT", "HOMING.OUT")


def read_object(raw, offset, base):
    record = dict(zip(OBJECT_KEYS, OBJECT.unpack_from(raw, offset)))
    if record["id"] == 0xFFFF:
        return None
    record["linked_slot"] = slot(record["link"], base)
    record["launch_height"] = struct.unpack_from("<h", raw, offset + 28)[0]
    return record


def decode_launch(raw, frames):
    if not raw:
        return None
    if len(raw) != LAUNCH_BYTES:
        raise ValueError(f"invalid homing launch size: {len(raw)}")
    result = dict(zip(LAUNCH_KEYS, LAUNCH.unpack_from(raw)))
    base = frames[result["frame"]]["base"]
    result["linked_slot"] = slot(result["target"], base)
    result["origin"] = result["distance"] + 1
    poses = []
    for i, (distance, lateral) in enumerate(POSE.iter_unpack(raw[LAUNCH.size:-OBJECT.size])):
        poses.append({"slot": i, "distance": distance, "lateral": lateral, "unwrapped_gap": distance - result["origin"]})
    result["poses"] = poses
    result["object_before_motion"] = read_object(raw, len(raw) - OBJECT.size, base)
    return result


def decode_motion(raw, frames):
    if len(raw) % ROW_BYTES:
        raise ValueError(f"invalid homing trace size: {len(raw)}")
    lifecycle = {}
    for start in range(0, len(raw), ROW_BYTES):
        frame, staged_frame, staged_slot, pre_effect, post_effect = HEADER.unpack_from(raw, start)
        offset = start + HEADER.size
        base = frames[frame]["base"]
        lifecycle[frame] = {"frame": frame, "staged_frame": staged_frame, "staged_slot": staged_slot,
                            "effect_before_contact": pre_effect, "effect_after_contact": post_effect,
                            "before_contact": read_object(raw, offset, base),
                            "after_contact": read_object(raw, offset + OBJECT.size, base)}
    return lifecycle


def sample_car(car):
    return {key: car[key] for key in ("distance", "lateral", "speed", "flags", "protection", "reverse")}


def observations(raw_frames, raw_hits, raw_launch, raw_motion, use_pool=None, *, include_staged_car=False):
    rows = parse(raw_frames)
    frames = {row["frame"]: row for row in rows}
    old_summary = summarize(rows)
    launch = decode_launch(raw_launch, frames)
    lifecycle = decode_motion(raw_motion, frames)
    contacts = []
    for hit in read_hits(raw_hits, rows):
        if hit["id"] != 23 or hit["type_and_parameter"] & 0xFF != 4 or hit["frame"] not in lifecycle:
            continue
        frame, car = hit["frame"], hit["slot"]
        same = frames[frame]["cars"][car]
        next_frame = frames.get(frame + 1)
        hit["protection"] = same["protection"]
        hit["recipient_this_frame"] = sample_car(same)
        if next_frame is not None:
            hit["recipient_next_frame"] = sample_car(next_frame["cars"][car])
        hit["object_after_contacts"] = lifecycle[frame]["after_contact"]
        hit["gap_threshold"] = hit["motion"] >> 1
        contacts.append(hit)
    stage = next((row for row in lifecycle.values() if row["frame"] == row["staged_frame"]), None)
    effect = next((row for row in lifecycle.values() if row["effect_before_contact"] > 0), None)
    result = {"pickup": old_summary["pickup"], "consumed": old_summary["consumed"], "launch": launch,
              "contacts": contacts, "introduced_rival": stage, "expiry": effect,
              "last_frame": rows[-1]["frame"], "read_frames": len(rows), "lifecycle_frames": len(lifecycle)}
    if use_pool is not None and result["consumed"]:
        result["pool_at_use"] = read_use_pool(use_pool, frames[result["consumed"]["frame"]])
    if include_staged_car and launch and stage and stage["staged_slot"] >= 0:
        before = max(stage["frame"] - 1, launch["frame"])
        result["staged_car_samples"] = {
            frame: sample_car(frames[frame]["cars"][stage["staged_slot"]])
            for frame in range(before, min(stage["frame"] + 5, rows[-1]["frame"] + 1))
        }
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--case", choices=CASES, default="locked")
    parser.add_argument("--start", choices=("grid", "approach"), default="grid")
    parser.add_argument("--delay", type=int, default=5)
    parser.add_argument("--launch-lane", type=int, default=None)
    parser.add_argument("--after-use", type=int, default=350)
    parser.add_argument("--max-frame", type=int, default=850)
    parser.add_argument("--stage-gap", type=int, default=8)
    parser.add_argument("--stage-offset", type=int, default=6,
                        help="distance behind the projectile or, for seam, behind the start line")
    parser.add_argument("--shield", type=int, default=700)
    parser.add_argument("--capture", action="store_true")
    args = parser.parse_args()
    if not (1 <= args.shield <= 32767 and 0 <= args.stage_gap <= 24 and 1 <= args.stage_offset <= 24):
        parser.error("shield must be a positive word, gap 0..24 and offset 1..24")
    if not (300 <= args.max_frame <= 999 and 0 <= args.delay < args.max_frame and 10 <= args.after_use):
        parser.error("use a frame limit of 300..999, a nonnegative delay and at least 10 post-use frames")
    game, dosbox, handoff, output = (getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output"))
    output.mkdir(parents=True)
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xC7:0xCB] != b"\xff" * 4 or state[0xD3:0xD7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured Scotland handoff")
    binary, patch = make_experiment(
        game, output, extension=HERE / "homing_probe.S", defines=("HOMING_EVENTS=1",),
        extra_targets={"original_powerup": 0x52A4C},
        extra_hooks=((0x501D1, "e876280000", "observe_homing_dispatch"),),
    )
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    lane = -0x80000000 if args.launch_lane is None else args.launch_lane
    shield = args.shield if args.case == "protected" else 0
    config = (int(args.start == "approach"), 0, 672, 54, 0, 0x32000, args.delay, 4, args.max_frame, 0, 1,
              args.after_use, int(args.capture), lane, CASES.index(args.case), shield, args.stage_gap, args.stage_offset)
    work = output / "dosbox"
    status = run(game, dosbox, work, binary, launcher, state, config, config_layout=CONFIG_LAYOUT)
    report = {"options": {k: v for k, v in vars(args).items() if not isinstance(v, Path)}, "binary": patch,
              "status": status}
    if all((work / name).is_file() for name in TRACE_NAMES):
        evidence = {name: (work / name).read_bytes() for name in TRACE_NAMES}
        pool = work / "USEPOOL.OUT"
        if pool.is_file():
            evidence["USEPOOL.OUT"] = pool.read_bytes()
        report["raw_sha256"] = {name: sha256(value).hexdigest() for name, value in evidence.items()}
        report["observations"] = observations(*[evidence[name] for name in TRACE_NAMES], evidence.get("USEPOOL.OUT"),
                                              include_staged_car=args.case in CASES[5:])
        if args.capture:
            report["images"] = save_frames(work, output, ("PICKUP", "USE", "HIT", "EFFECT"))
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"status": status, "observations": report.get("observations")}, indent=2))
    if status != {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False} or "observations" not in report:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
