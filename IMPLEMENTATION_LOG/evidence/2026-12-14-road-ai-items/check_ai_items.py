#!/usr/bin/env python3
"""Observe the original AI item scheduler, dispatch and contacts in a loaded DOSBox race."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import sys


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import MISSING, OBJECT, OBJECT_KEYS, TESTS, build, make_experiment, parse, read_hits, run
from check_live_bonus import save_frames, slot

QUEUE = struct.Struct("<IiiIiiiIiIiII")
QUEUE_KEYS = ("frame", "delay_before", "delay_after", "pending", "index", "timer_before", "timer_after",
              "shooter_le", "item", "player_place", "gap", "ahead_le", "armed_frame")
BEFORE = struct.Struct("<IIiIiiiIii")
BEFORE_KEYS = ("frame", "shooter_le", "item", "flags", "cooldown", "distance", "lateral",
               "sound", "boost", "protection")
AFTER = struct.Struct("<iIIiiI")
AFTER_KEYS = ("item", "flags", "sound", "boost", "protection", "scheduled_slot")
DISPATCH_BYTES = BEFORE.size + OBJECT.size + AFTER.size + OBJECT.size
TRAP_CASES = ("same-frame", "next-frame", "left-expiry")
QUEUE_CASES = ("rerank", "recover", "repeat")
TRAP = struct.Struct("<IiiiII")


def trap_observations(trap_raw, frame_raw):
    frames = {row["frame"]: row for row in parse(frame_raw)}
    transitions = []
    previous = None
    for frame, first, second, left_until, object_id, type_parameter in TRAP.iter_unpack(trap_raw):
        state = first, second, left_until, object_id, type_parameter
        now = frames[frame]
        left_started = left_until >= 0
        if state != previous or (left_started and frame <= left_until):
            transitions.append({"frame": frame, "first_staged": first, "second_staged": second,
                                "hold_left_until": left_until, "first_object_id_before": object_id,
                                "first_object_type_parameter_before": type_parameter, "buttons": now["buttons"],
                                "cars": [{key: car[key] for key in ("distance", "lateral", "flags", "reverse")}
                                         for car in now["cars"][:3]]})
        previous = state
    return transitions


def read_queue(raw):
    for data in QUEUE.iter_unpack(raw):
        state = dict(zip(QUEUE_KEYS, data))
        state["shooter"] = slot(state["shooter_le"], 0)
        state["ahead"] = slot(state["ahead_le"], 0)
        yield state


def read_object(raw, offset, base):
    obj = dict(zip(OBJECT_KEYS, OBJECT.unpack_from(raw, offset)))
    if obj["id"] == 0xFFFF:
        return None
    obj["linked_slot"] = slot(obj["link"], base)
    return obj


def read_dispatches(raw, frames):
    if len(raw) % DISPATCH_BYTES:
        raise ValueError(f"invalid AI dispatch trace length {len(raw)}")
    for offset in range(0, len(raw), DISPATCH_BYTES):
        before = dict(zip(BEFORE_KEYS, BEFORE.unpack_from(raw, offset)))
        after_offset = offset + BEFORE.size + OBJECT.size
        after = dict(zip(AFTER_KEYS, AFTER.unpack_from(raw, after_offset)))
        base = frames[before["frame"]]["base"]
        before["first_object"] = read_object(raw, offset + BEFORE.size, base)
        after["first_object"] = read_object(raw, after_offset + AFTER.size, base)
        for sample in (before, after):
            sample["sound"] &= 0xFFFF
        yield {"shooter": slot(before["shooter_le"], 0), "before": before, "after": after}


def read_dispatch_checkpoint(raw):
    base, = struct.unpack_from("<I", raw)
    body = raw[4:]
    frames = {struct.unpack_from("<I", body, offset)[0]: {"base": base}
              for offset in range(0, len(body), DISPATCH_BYTES)}
    return list(read_dispatches(body, frames))


def observations(frame_data, queue_data, dispatch_data, hit_data):
    rows = parse(frame_data)
    frames = {row["frame"]: row for row in rows}
    queue = list(read_queue(queue_data))
    drafts = [q for q in queue if q["timer_after"] == 35 and q["timer_before"] != 35]
    issued = [q for q in queue if q["timer_before"] >= 0 > q["timer_after"] and q["shooter"] is not None]
    dispatches = list(read_dispatches(dispatch_data, frames))
    hits = read_hits(hit_data, rows)
    for h in hits:
        car = frames[h["frame"]]["cars"][h["slot"]]
        h["pitch"] = car["contact_sound"] >> 16
        h["protection_at_contact"] = car["protection"]
        following = frames.get(h["frame"] + 1)
        if following is not None:
            car = following["cars"][h["slot"]]
            h["speed_next"] = car["speed"]
            h["flags_next"] = car["flags"]
    last = rows[-1]
    return {"trace_frames": len(rows), "last_frame": last["frame"], "last_queue_state": queue[-1],
            "last_player": last["cars"][last["player"]],
            "first_green": next((r["frame"] for r in rows if r["countdown"] <= 0), None),
            "initial_delay": queue[0]["delay_before"],
            "armed_frame": next((q["armed_frame"] for q in queue if q["armed_frame"] != MISSING), None),
            "scheduled": drafts, "issued": issued, "dispatched": dispatches, "moving_contacts": hits}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--drive", choices=("idle", "center"), default="idle")
    parser.add_argument("--throttle-delay", default=0, type=int)
    parser.add_argument("--lane", default=0, type=int)
    parser.add_argument("--arm-after", type=int, help="expire only the race distance wait this many frames after green")
    parser.add_argument("--index-before", type=int, choices=range(19), metavar="0..18",
                        help="set the prior schedule table index when expiring the distance wait")
    parser.add_argument("--player-protection", type=int, default=0,
                        help="set protection ticks on the player when the first AI item is used")
    parser.add_argument("--ai-cooldown", type=int, default=0,
                        help="set cooldown ticks just before the first AI dispatch")
    parser.add_argument("--max-frame", type=int, default=410)
    parser.add_argument("--capture", action="store_true")
    parser.add_argument("--trap-followup", choices=TRAP_CASES)
    parser.add_argument("--queue-followup", choices=QUEUE_CASES)
    parser.add_argument("--until-second-use", action="store_true",
                        help="preserve dispatches immediately and stop ten frames after the second queued use")
    parser.add_argument("--stock-rank", action="store_true",
                        help="leave the original race standings unmodified in this repeat experiment")
    args = parser.parse_args()
    if args.trap_followup and args.queue_followup:
        parser.error("choose a single follow-up experiment")
    if args.until_second_use and args.queue_followup != "repeat":
        parser.error("--until-second-use needs --queue-followup repeat")
    if args.stock_rank and not args.until_second_use:
        parser.error("--stock-rank needs --until-second-use")
    if args.index_before is not None and args.arm_after is None:
        parser.error("--index-before needs --arm-after")
    max_allowed = 24000 if args.queue_followup == "repeat" else 15000
    if not 300 <= args.max_frame <= max_allowed or args.throttle_delay < 0 or (args.arm_after or 0) < 0:
        parser.error(f"use nonnegative delays and a frame limit of 300 to {max_allowed}")
    if not 0 <= args.player_protection <= 32767 or args.ai_cooldown < 0:
        parser.error("use nonnegative cooldown and protection in the signed 16-bit range")
    game, dosbox, handoff, output = (getattr(args, name).resolve() for name in ("game", "dosbox", "handoff", "output"))
    output.mkdir(parents=True)
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured Scotland handoff")
    defines = ("AI_EVENTS=1", f"CAPACITY={args.max_frame + 1}")
    targets = {"original_opponents": 0x5C59A, "original_powerup": 0x52A4C}
    hooks = ((0x646AF, "e8e67effff", "observe_ai_scheduler"), (0x501D1, "e876280000", "observe_ai_dispatch"))
    if args.trap_followup:
        defines += ("AI_TRAP_FOLLOWUP=1",)
    if args.queue_followup:
        defines += ("AI_QUEUE_FOLLOWUP=1",)
        targets["original_rank"] = 0x5C285
        if not args.stock_rank:
            hooks += ((0x64691, "e8ef7bffff", "observe_ai_queue_rank"),)
    if args.until_second_use:
        defines += ("AI_SECOND_USE=1",)
    binary, patch = make_experiment(
        game, output, extension=HERE / "ai_item_probe.S",
        defines=defines,
        extra_targets=targets, extra_hooks=hooks,
    )
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    arm = -1 if args.arm_after is None else args.arm_after
    before = -1 if args.index_before is None else args.index_before
    trap_mode = TRAP_CASES.index(args.trap_followup) + 1 if args.trap_followup else 0
    queue_mode = QUEUE_CASES.index(args.queue_followup) + 1 if args.queue_followup else 0
    config = (int(args.drive == "center"), 0, 672, args.lane & MISSING, 0, trap_mode or queue_mode, args.throttle_delay,
              arm & MISSING, args.max_frame, args.player_protection, 0, args.ai_cooldown, int(args.capture), before)
    memory = 64 if args.max_frame > 15000 else 32 if args.max_frame > 2500 else 16
    timeout = max(65, int(args.max_frame / 25))
    try:
        status = run(game, dosbox, output / "dosbox", binary, launcher, state, config, timeout=timeout, memory=memory)
    except subprocess.TimeoutExpired:
        status = {"timed_out_after_seconds": timeout}
    report = {"options": {k: v for k, v in vars(args).items() if not isinstance(v, Path)},
              "binary": patch, "status": status, "dosbox_mem_mb": memory, "dosbox_timeout_sec": timeout}
    checkpoint = output / "dosbox/QUEUECHK.OUT"
    if args.queue_followup == "repeat" and checkpoint.is_file():
        raw_checkpoint = checkpoint.read_bytes()
        report["checkpoint_events"] = list(read_queue(raw_checkpoint))
        report["checkpoint_sha256"] = sha256(raw_checkpoint).hexdigest()
    dispatch_checkpoint = output / "dosbox/AIDISP.OUT"
    if args.until_second_use and dispatch_checkpoint.is_file():
        raw_dispatch = dispatch_checkpoint.read_bytes()
        report["dispatch_checkpoints"] = read_dispatch_checkpoint(raw_dispatch)
        report["dispatch_checkpoint_sha256"] = sha256(raw_dispatch).hexdigest()
    names = ("BONUS.OUT", "AIQUEUE.OUT", "AICALLS.OUT", "HITS.OUT")
    paths = [output / "dosbox" / file for file in names]
    if all(p.is_file() for p in paths):
        data = [p.read_bytes() for p in paths]
        report["raw_sha256"] = {name: sha256(raw).hexdigest() for name, raw in zip(names, data)}
        report["observations"] = observations(*data)
        if args.trap_followup:
            raw_trap = (output / "dosbox/TRAP.OUT").read_bytes()
            report["raw_sha256"]["TRAP.OUT"] = sha256(raw_trap).hexdigest()
            report["trap_followup"] = trap_observations(raw_trap, data[0])
        if args.capture:
            captures = ("AIUSE", "HIT", "AIUSE2") if args.until_second_use else ("AIUSE", "HIT")
            report["frames_captured"] = save_frames(output / "dosbox", output, captures)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    summary = report.get("observations", {}).copy()
    if "moving_contacts" in summary:
        contacts = summary.pop("moving_contacts")
        summary["moving_contact_count"] = len(contacts)
        summary["contacts_with_new_flags"] = [h for h in contacts if h["new_flags"] != "0x0"]
    print(json.dumps({"status": status, "observations": summary}, indent=2))
    if status != {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False} or not summary:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
