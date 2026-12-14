#!/usr/bin/env python3
"""Supply ROAD selectors 4 and 7 in Scotland and trace the normal race loop."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import CONFIG, TESTS, build, make_experiment, parse, read_hits, run, save_frames


CONFIG_LAYOUT = struct.Struct(CONFIG.format + "3i")
HEADER = struct.Struct("<III")
STATE = struct.Struct("<iIiIIIIi")
ROW_BYTES = HEADER.size + STATE.size * 2
STATE_KEYS = ("selector", "flags", "cooldown", "cue", "owner_and_time", "first_object", "boost_and_steering",
              "protection")
CASES = ("empty", "player-four", "player-seven", "ai-four", "ai-seven", "occupied", "airborne")
IMAGE_NAMES = ("BEFORE", "USE", "ACTIVE", "TAIL", "AFTER")
TRACE_NAMES = ("BONUS.OUT", "HITS.OUT", "RARECALL.OUT", "RAREIMG.OUT", "RAREVID.OUT")
VIDEO = struct.Struct("<IIii")
RAMP = 0x08000000
ASCENDING = 0x04000000


def signed_word(value):
    return (value & 0x7FFF) - (value & 0x8000)


def read_state(raw, offset):
    item = dict(zip(STATE_KEYS, STATE.unpack_from(raw, offset)))
    owner_and_time = item.pop("owner_and_time")
    owner = owner_and_time & 0xFFFF
    item["owner"] = owner if owner < 8 else None
    item["time_left"] = signed_word(owner_and_time >> 16)
    item["item_sound"] = item["cue"] & 0xFFFF
    item["item_pitch"] = item.pop("cue") >> 16
    timers = item.pop("boost_and_steering")
    item["boost"] = signed_word(timers)
    item["steering_timer"] = signed_word(timers >> 16)
    return item


def calls(raw):
    if len(raw) % ROW_BYTES:
        raise ValueError(f"invalid rare-selector dispatch trace length {len(raw)}")
    result = []
    for offset in range(0, len(raw), ROW_BYTES):
        frame, slot, live_flags = HEADER.unpack_from(raw, offset)
        offset += HEADER.size
        result.append({"frame": frame, "slot": slot, "live_flags": live_flags, "before": read_state(raw, offset),
                       "after": read_state(raw, offset + STATE.size)})
    return result


def observations(raw_frames, raw_hits, raw_calls, raw_images, raw_video):
    rows = parse(raw_frames)
    frame_by_number = {r["frame"]: r for r in rows}
    hits = read_hits(raw_hits, rows)
    events = calls(raw_calls)
    video = {}
    for frame, combined, mode, camera in VIDEO.iter_unpack(raw_video):
        owner = combined & 0xFFFF
        video[frame] = {"owner": owner if owner < 8 else None, "time_left": signed_word(combined >> 16),
                        "color_mode": mode, "camera_offset": camera}
    episodes = []
    previous_owner = None
    for row in rows:
        owner = row["schedule_slot"] if row["schedule_slot"] < 8 else None
        if owner == previous_owner:
            continue
        if previous_owner is not None and owner != previous_owner:
            episodes[-1].update(released_frame=row["frame"], released_ticks=row["schedule_ticks"])
        if owner is not None:
            episodes.append({"owner": owner, "first_frame": row["frame"], "first_ticks": row["schedule_ticks"]})
        previous_owner = owner
    for episode in episodes:
        start = episode["first_frame"]
        end = episode.get("released_frame", rows[-1]["frame"] + 1)
        active = [frame_by_number[f] for f in range(start, end)]
        episode["first_ramp_slots"] = [i for i, car in enumerate(active[0]["cars"]) if car["flags"] & RAMP]
        episode["ever_ramp_slots"] = [i for i in range(8) if any(r["cars"][i]["flags"] & RAMP for r in active)]
        episode["first_ascending"] = [
            next((r["frame"] for r in active if r["cars"][i]["flags"] & ASCENDING), None) for i in range(8)
        ]
        offsets = [video[r["frame"]]["camera_offset"] for r in active]
        episode["camera_offset_range"] = [min(offsets), max(offsets)]
    picture_frames = struct.unpack("<5i", raw_images)
    images = {name.lower(): f for name, f in zip(IMAGE_NAMES, picture_frames) if f >= 0}
    return {"frames": len(rows), "last_frame": rows[-1]["frame"], "dispatches": events, "episodes": episodes,
            "moving_contacts": len(hits), "image_frames": images,
            "image_video_state": {name: video[f] for name, f in images.items()}}


def palette_status(path):
    palette = path.read_bytes()[64000 + 192 * 3:64000 + 224 * 3]
    return {"entries": len(palette) // 3, "red_only": not any(palette[1::3] + palette[2::3]),
            "green_or_blue_entries": sum(bool(g or b) for g, b in zip(palette[1::3], palette[2::3])),
            "red_checksum": sum(palette[::3])}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--case", choices=CASES, required=True)
    parser.add_argument("--at", type=int, default=115, help="frame offset from green")
    parser.add_argument("--other-slot", type=int, choices=range(1, 8), default=3, metavar="1..7")
    parser.add_argument("--max-frame", type=int, default=640)
    parser.add_argument("--capture", action="store_true")
    args = parser.parse_args()
    if args.at < 4 or not args.at + 240 <= args.max_frame <= 999:
        parser.error("allow at least 240 frames after the activation offset and use a limit no greater than 999")
    game, dosbox, handoff, output = (getattr(args, name).resolve() for name in ("game", "dosbox", "handoff", "output"))
    output.mkdir(parents=True)
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xC7:0xCB] != b"\xff" * 4 or state[0xD3:0xD7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured Scotland handoff")
    binary, patch = make_experiment(
        game, output, extension=HERE / "rare_probe.S", defines=("RARE_EVENTS=1",),
        extra_targets={"original_powerup": 0x52A4C},
        extra_hooks=((0x501D1, "e876280000", "observe_rare_dispatch"),),
    )
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    config = (0, 0, 672, 54, 0, 0, 0, 0, args.max_frame, 0, 0, 0, int(args.capture),
              -0x80000000, CASES.index(args.case), args.at, args.other_slot)
    work = output / "dosbox"
    status = run(game, dosbox, work, binary, launcher, state, config, config_layout=CONFIG_LAYOUT)
    report = {"options": {key: value for key, value in vars(args).items() if not isinstance(value, Path)},
              "binary": patch, "status": status}
    if all((work / name).is_file() for name in TRACE_NAMES):
        raw = [(work / name).read_bytes() for name in TRACE_NAMES]
        report["observations"] = observations(*raw)
        report["raw_sha256"] = {name: sha256(value).hexdigest() for name, value in zip(TRACE_NAMES, raw)}
        if args.capture:
            report["images"] = save_frames(work, output, IMAGE_NAMES)
            for name, capture in report["images"].items():
                capture.update(palette_status(work / (name.upper() + ".VGA")))
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps({"status": status, "observations": report.get("observations")}, indent=2))
    if status != {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False} or "observations" not in report:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
