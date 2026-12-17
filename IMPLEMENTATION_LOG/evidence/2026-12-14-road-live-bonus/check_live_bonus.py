#!/usr/bin/env python3
"""Drive a loaded ROAD race with its original input, item, and contact routines."""

import argparse
import csv
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import sys


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
from build_rally import build
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SOUND_CONFIG, TESTS, patch_road, status_batch
from le_image import load_le

CAR_TABLE, CAR_STRIDE = 0x4F698, 0x148
CONFIG = struct.Struct("<IIiIiIIIIIIIIi")
FRAME_KEYS = ("frame", "countdown", "delta", "base", "player", "seeded_frame", "buttons", "bonus_pointer", "bonus_x",
              "bonus_height", "bonus_rate", "bonus_index", "random", "schedule_slot", "schedule_ticks", "event",
              "ai_target", "ai_timer", "ai_item", "arranged_frame")
FRAME = struct.Struct("<IiIIIIIIiiiiIIiIIiiI")
CAR_KEYS = ("distance", "lateral", "speed", "flags", "previous_flags", "selector", "cooldown", "last_bonus", "boost",
            "reverse", "protection", "item_sound", "contact_sound", "height", "ground", "height_offset",
            "height_correction", "lap")
CAR = struct.Struct("<IiIIIiiIiiiIIiiiiI")
OBJECT_KEYS = ("id", "lateral", "height", "distance", "type", "parameter", "motion", "data", "link", "gap", "tail")
OBJECT = struct.Struct("<HhhIBBIIIiI")
HIT_KEYS = ("frame", "slot", "id", "lateral", "height", "distance", "type_and_parameter", "motion", "link", "gap",
            "previous_flags", "flags_before")
HIT = struct.Struct("<IIIiiIIIIiII")
RECORD_SIZE = FRAME.size + 8 * CAR.size + 4 * OBJECT.size
MISSING = 0xFFFFFFFF


def make_experiment(game, output, *, extension=None, defines=(), extra_targets=None, extra_hooks=()):
    original = (game / "WorldRal/ROAD.EXE").read_bytes()
    if sha256(original).hexdigest() != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    layout = load_le(original)
    pad = -layout.file_backed_bytes % 4
    source = HERE / "live_bonus_probe.S"
    if extension is not None:
        combined = output / "combined-probe.S"
        combined.write_text(source.read_text() + "\n" + extension.read_text())
        source = combined
    targets = {"original_cars": 0x500D8, "original_contact": 0x4C26E, "original_sound": 0x23A94,
               "original_end_scene": 0x2373B, **(extra_targets or {})}
    payload, symbols = assemble(source, "live-bonus", output, layout.file_backed_bytes + pad, targets, defines=defines)
    edits = []
    hooks = ((0x64696, "e83dbafeff", "drive_before_cars"), (0x646C3, "e8a67bfeff", "observe_after_contacts"),
             (0x4C4AC, "e8e375fdff", "observe_moving_hit"), (0x6472B, "e80bf0fbff", "observe_presented"),
             *extra_hooks)
    for address, before, label in hooks:
        at = layout.data_file_offset + address
        target = len(original) + pad + symbols[label]
        width = len(bytes.fromhex(before))
        if width < 5:
            raise ValueError(f"Hook at {address:#x} needs room for a near call")
        edits.append((at, before, branch(b"\xe8", at, target) + "90" * (width - 5)))
    patched, hooks = patch_road(original, layout, edits)
    binary, append = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in hooks:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"reference_sha256": ROAD_SHA256, "experiment_sha256": sha256(binary).hexdigest(),
                    "hooks": hooks, "append": append}


def run(game, dosbox, work, binary, setup, state, config, *, timeout=65, memory=16, config_layout=CONFIG,
        fixture_files=(), protected_cycles=None):
    work.mkdir()
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", work], check=True)
    road = work / "WorldRal/ROAD.EXE"
    road.unlink()
    road.write_bytes(binary)
    (work / "PROBE.EXE").write_bytes(setup)
    (work / "STATE.BIN").write_bytes(state)
    (work / "DRIVE.IN").write_bytes(config_layout.pack(*config))
    for name, data in fixture_files:
        (work / name).write_bytes(data)
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        if setting.startswith("memsize="):
            setting = f"memsize={memory}"
        if protected_cycles is not None and setting.startswith("cpu_cycles_protected="):
            setting = f"cpu_cycles_protected={protected_cycles}"
        command.extend(("--set", setting))
    (work / "CHECK.BAT").write_bytes(status_batch())
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call check.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    log = work / "dosbox.log"
    with log.open("w") as out:
        result = subprocess.run(command, cwd=work, env=env, stdout=out, stderr=subprocess.STDOUT, timeout=timeout)
    status = work / "STATUS.TXT"
    return {"dosbox_exit": result.returncode, "dos_child_exit": int(status.read_text()) if status.exists() else None,
            "illegal_access": bool(re.search(r"Illegal (read|write)", log.read_text(errors="replace")))}


def slot(pointer, base):
    number, remainder = divmod(pointer - base - CAR_TABLE, CAR_STRIDE)
    return number if 0 <= number < 8 and not remainder else None


def parse(raw):
    if not raw or len(raw) % RECORD_SIZE:
        raise ValueError(f"invalid race trace size: {len(raw)}, expected a multiple of {RECORD_SIZE}")
    rows = []
    for pos in range(0, len(raw), RECORD_SIZE):
        frame = dict(zip(FRAME_KEYS, FRAME.unpack_from(raw, pos)))
        pos += FRAME.size
        frame["cars"] = [dict(zip(CAR_KEYS, CAR.unpack_from(raw, pos + i * CAR.size))) for i in range(8)]
        pos += 8 * CAR.size
        objects = [dict(zip(OBJECT_KEYS, OBJECT.unpack_from(raw, pos + i * OBJECT.size))) for i in range(4)]
        frame["objects"] = [obj for obj in objects if obj["id"] != 0xFFFF]
        for obj in frame["objects"]:
            obj["linked_slot"] = slot(obj["link"], frame["base"])
        rows.append(frame)
    return rows


def summarize(rows):
    effects, pickup, consumed, spawn, scheduled = [], None, None, None, None
    for previous, current in zip(rows, rows[1:]):
        who = current["player"]
        old, car = previous["cars"][who], current["cars"][who]
        frame = current["frame"]
        if (pickup is None and car["selector"] >= 0 and old["selector"] < 0
                and car["last_bonus"] == current["bonus_pointer"]):
            pickup = {"frame": frame, "slot": who, "item": car["selector"], "distance": car["distance"],
                      "lateral": car["lateral"], "bonus_x": current["bonus_x"], "random": current["random"],
                      "table_index": current["bonus_index"]}
        if (pickup is not None and consumed is None and old["selector"] == pickup["item"] and car["selector"] < 0
                and current["buttons"] & 32):
            consumed = {"frame": frame, "slot": who, "item": old["selector"], "distance": car["distance"],
                        "item_sound": car["item_sound"] & 0xFFFF}
        if consumed is None:
            continue
        if spawn is None and current["objects"] != previous["objects"] and frame <= consumed["frame"] + 2:
            spawn = {"frame": frame, "objects": current["objects"]}
        if scheduled is None and current["schedule_slot"] < 8 and current["schedule_slot"] != previous["schedule_slot"]:
            scheduled = {"frame": frame, "owner_slot": current["schedule_slot"], "ticks": current["schedule_ticks"]}
        for i, (before, after) in enumerate(zip(previous["cars"], current["cars"])):
            changes = {key: [before[key], after[key]] for key in ("boost", "reverse", "protection")
                       if after[key] > max(before[key], 0)}
            new_flags = after["flags"] & ~before["flags"] & 0x08848000
            if new_flags:
                changes["new_flags"] = hex(new_flags)
            if changes:
                effects.append({"frame": frame, "slot": i, "changes": changes,
                                "contact_sound": after["contact_sound"] & 0xFFFF})
    recent = rows[-1]
    return {"frames": len(rows), "first": rows[0]["frame"], "last": recent["frame"],
            "last_countdown": recent["countdown"], "seeded_frame": recent["seeded_frame"],
            "arranged_frame": recent["arranged_frame"], "player": recent["player"],
            "last_distance": recent["cars"][recent["player"]]["distance"],
            "pickup": pickup, "consumed": consumed, "objects_at_use": spawn, "scheduled": scheduled,
            "candidate_effect_changes": effects}


def read_hits(raw, rows):
    by_frame = {row["frame"]: row for row in rows}
    hits = []
    for entry in HIT.iter_unpack(raw):
        hit = dict(zip(HIT_KEYS, entry))
        frame = by_frame[hit["frame"]]
        car = frame["cars"][hit["slot"]]
        hit["linked_slot"] = slot(hit["link"], frame["base"])
        hit["flags_after"] = car["flags"]
        hit["new_flags"] = hex(car["flags"] & ~hit["flags_before"])
        hit["reverse_after"] = car["reverse"]
        hit["car_distance_after"] = car["distance"]
        hit["contact_sound"] = car["contact_sound"] & 0xFFFF
        hits.append(hit)
    return hits


def read_use_pool(raw, frame):
    if len(raw) != 256 * OBJECT.size:
        raise ValueError(f"invalid moving-object pool size: {len(raw)}")
    periods = [[]]
    for entry in OBJECT.iter_unpack(raw):
        obj = dict(zip(OBJECT_KEYS, entry))
        if obj["id"] == 0xFFFF:
            if len(periods) == 2:
                break
            periods.append([])
            continue
        obj["linked_slot"] = slot(obj["link"], frame["base"])
        periods[-1].append(obj)
    return {"frame": frame["frame"], "active_count": sum(map(len, periods)), "objects": periods}


def save_frames(work, output, names=("PICKUP", "USE", "HIT")):
    from PIL import Image

    evidence = {}
    for name in names:
        capture = work / f"{name}.VGA"
        if not capture.is_file():
            continue
        raw = capture.read_bytes()
        if len(raw) != 64768 or any(channel > 63 for channel in raw[64000:]):
            raise ValueError(f"invalid VGA capture: {capture}")
        frame = Image.frombytes("P", (320, 200), raw[:64000])
        frame.putpalette([(channel << 2) | (channel >> 4) for channel in raw[64000:]])
        path = output / f"{name.lower()}.png"
        frame.save(path)
        evidence[name.lower()] = {"file": path.name, "indexed_sha256": sha256(raw[:64000]).hexdigest(),
                                  "rgb_sha256": sha256(frame.convert("RGB").tobytes()).hexdigest()}
    return evidence


def write_player_trace(path, rows):
    with path.open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(("frame", "countdown", "buttons", "bonus_x", "bonus_height", *CAR_KEYS))
        for row in rows:
            car = row["cars"][row["player"]]
            writer.writerow(tuple(row[key] for key in ("frame", "countdown", "buttons", "bonus_x", "bonus_height"))
                            + tuple(car[key] for key in CAR_KEYS))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(key, type=Path)
    parser.add_argument("--mode", choices=("grid", "approach", "after-line"), default="approach")
    parser.add_argument("--delay", type=int, help="frames from green before throttle in grid mode or the staged approach")
    parser.add_argument("--bonus-slot", type=int, choices=(0, 1), default=0)
    parser.add_argument("--approach", type=int, default=54)
    parser.add_argument("--lane-offset", type=int, default=0)
    parser.add_argument("--speed", type=lambda value: int(value, 0), default=0x32000)
    parser.add_argument("--use-delay", type=int, default=4)
    parser.add_argument("--max-frame", type=int, default=680)
    parser.add_argument("--after-use", type=int, default=180)
    parser.add_argument("--arrange-rivals", action="store_true")
    parser.add_argument("--no-use", action="store_true")
    parser.add_argument("--capture", action="store_true")
    parser.add_argument("--launch-lane", type=int, help="steer to this lateral coordinate before pressing use")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xC7:0xCB] != b"\xff" * 4 or state[0xD3:0xD7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured Scotland handoff")
    output.mkdir(parents=True)
    binary, patch = make_experiment(game, output)
    setup, _ = build([TESTS / "road_replay_probe.c"])
    mode = ("grid", "approach", "after-line").index(args.mode)
    delay = int(mode != 0) if args.delay is None else args.delay
    config = (mode, args.bonus_slot, (672, 8992)[args.bonus_slot], args.approach, args.lane_offset, args.speed,
              delay, args.use_delay, args.max_frame, int(args.arrange_rivals), int(not args.no_use), args.after_use,
              int(args.capture), args.launch_lane if args.launch_lane is not None else -0x80000000)
    result = run(game, dosbox, output / "dosbox", binary, setup, state, config)
    roster = [{"grid_position": i + 1, "slot": struct.unpack_from("<I", state, i * 24)[0],
               "ownership_bits": state[i * 24 + 4] & 3} for i in range(8)]
    report = {"configuration": config, "setup": result, "roster": roster, "binary": patch}
    trace = output / "dosbox/BONUS.OUT"
    if trace.is_file():
        raw = trace.read_bytes()
        report["trace_sha256"] = sha256(raw).hexdigest()
        rows = parse(raw)
        observations = summarize(rows)
        hits = output / "dosbox/HITS.OUT"
        if hits.is_file():
            hit_data = hits.read_bytes()
            report["hit_trace_sha256"] = sha256(hit_data).hexdigest()
            observations["moving_contacts"] = read_hits(hit_data, rows)
        use_pool = output / "dosbox/USEPOOL.OUT"
        if use_pool.is_file() and observations["consumed"] is not None:
            consume_frame = observations["consumed"]["frame"]
            pool = use_pool.read_bytes()
            report["pool_at_use_sha256"] = sha256(pool).hexdigest()
            observations["pool_at_use"] = read_use_pool(pool, next(row for row in rows if row["frame"] == consume_frame))
        if args.capture:
            observations["frames_captured"] = save_frames(output / "dosbox", output)
        report["observations"] = observations
        write_player_trace(output / "player.csv", rows)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    console = report.get("observations", result).copy()
    if "moving_contacts" in console:
        hits = console.pop("moving_contacts")
        console["moving_contact_count"] = len(hits)
        console["contacts_with_new_flags"] = [hit for hit in hits if hit["new_flags"] != "0x0"]
    if "pool_at_use" in console:
        console["moving_object_count_at_use"] = console.pop("pool_at_use")["active_count"]
    print(json.dumps(console, indent=2))
    if (result["dosbox_exit"] or result["dos_child_exit"] != 0 or result["illegal_access"] or not trace.is_file()
            or not (output / "dosbox/HITS.OUT").is_file()):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
