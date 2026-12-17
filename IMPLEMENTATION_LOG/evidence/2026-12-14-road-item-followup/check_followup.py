#!/usr/bin/env python3
"""Check placement-dependent pickup, boost, cooldown, and burst in DOSBox."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import CONFIG, TESTS, build, make_experiment, parse, read_hits, read_use_pool, run, save_frames
from check_live_bonus import summarize

CASES = ("rank-first", "rank-second", "boost-stack", "boost-recovery", "cooldown", "burst",
         "boost-wall", "shield-solo", "shield-both", "boost-double", "rear-seam", "dual-use",
         "rear-seam-same", "cooldown-tap", "cooldown-cross")
LAYOUT = struct.Struct(CONFIG.format + "3i")
FRAME = struct.Struct("<IIIiIIIIIi")
FRAME_FIELDS = ("frame", "rank", "table_index", "recovery_frame", "attempts", "burst_count", "id19", "active",
                "distance", "lateral")
CALL = struct.Struct("<II" + "iiIIiiiIII" * 2)
CALL_FIELDS = ("selector", "cooldown", "flags", "speed", "boost", "reverse", "protection", "burst_count",
               "id19", "active")
PAIR = struct.Struct("<II" + "IiIiiIiII" * 4)
PAIR_FIELDS = ("flags", "protection", "speed", "pending_speed", "pending_contact", "distance", "lateral",
               "drag", "sound")
TRACE_NAMES = ("BONUS.OUT", "ITEMFRM.OUT", "ITEMCMD.OUT", "ITEMPAIR.OUT", "HITS.OUT")
CLEAN = {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}


def read_campaign(raw):
    frames = {row["frame"]: row for row in parse(raw["BONUS.OUT"])}
    snapshots = [dict(zip(FRAME_FIELDS, row)) for row in FRAME.iter_unpack(raw["ITEMFRM.OUT"])]
    if list(frames) != [row["frame"] for row in snapshots]:
        raise ValueError("Item and scene trace frame numbers differ")
    calls = [{"frame": row[0], "delta": row[1],
              "before": dict(zip(CALL_FIELDS, row[2:12])),
              "after": dict(zip(CALL_FIELDS, row[12:22]))}
             for row in CALL.iter_unpack(raw["ITEMCMD.OUT"])]
    summary = summarize(list(frames.values()))
    pickup = summary["pickup"]
    if pickup:
        pickup["rank_displayed"] = snapshots[list(frames).index(pickup["frame"])]["rank"] + 1
    bonus_events = []
    previous_box = None
    for row in frames.values():
        car = row["cars"][row["player"]]
        if car["selector"] >= 0 and car["last_bonus"] != previous_box and car["last_bonus"] not in (0, 0xffffffff):
            bonus_events.append({"frame": row["frame"], "selector": car["selector"], "distance": car["distance"],
                                 "bonus_le": car["last_bonus"] - row["base"], "boost": car["boost"]})
            previous_box = car["last_bonus"]
    changes = []
    for row in snapshots:
        if not changes or any(row[key] != changes[-1][key] for key in ("attempts", "burst_count", "id19", "active")):
            changes.append({key: row[key] for key in ("frame", "attempts", "burst_count", "id19", "active")})
    consumed = summary["consumed"]
    transition = [row for row in snapshots if row["frame"] == row["recovery_frame"]]
    samples = {}
    if consumed:
        start = consumed["frame"]
        for index in (start - 1, start, start + 1, start + 7, start + 8, start + 9, start + 10):
            if index in frames:
                car = frames[index]["cars"][consumed["slot"]]
                samples[index] = {key: car[key] for key in ("distance", "lateral", "speed", "boost", "previous_flags",
                                                            "flags", "reverse", "protection", "contact_sound")}
    pair = None
    if raw["ITEMPAIR.OUT"]:
        frame, delta, *cars = PAIR.unpack(raw["ITEMPAIR.OUT"])
        pre = [dict(zip(PAIR_FIELDS, cars[i:i + 9])) for i in (0, 9)]
        post = [dict(zip(PAIR_FIELDS, cars[i:i + 9])) for i in (18, 27)]
        pair = {"frame": frame, "delta": delta, "slots": [0, 1], "before": pre, "after": post,
                "next_speeds": [car["speed"] for car in frames[frame + 1]["cars"][:2]]}
    pool = read_use_pool(raw["USEPOOL.OUT"], frames[consumed["frame"]]) if consumed and "USEPOOL.OUT" in raw else None
    return {"pickup": pickup, "bonus_events": bonus_events, "consumed": consumed, "calls": calls, "pool_at_use": pool,
            "pair": pair, "boost_recovery_samples": samples,
            "recovery_transition": transition, "pool_changes": changes, "hits": read_hits(raw["HITS.OUT"], list(frames.values())),
            "frame_count": len(frames), "last_frame": snapshots[-1]}


def check_case(game, dosbox, work, binary, patch, launcher, state, case, spacing):
    folder = work / case
    folder.mkdir()
    predecessors = {"burst": 1, "shield-solo": 19, "shield-both": 19, "rear-seam": 45, "dual-use": 1,
                    "rear-seam-same": 45}
    predecessor = predecessors.get(case, 15)
    delay = 1 if case.startswith("cooldown") else 4
    limit = 999 if case == "burst" else 700
    after = 900 if case == "burst" else 40
    config = (1, 0, 672, 54, 0, 0x32000, 6, delay, limit, 0, 1, after, 1, -0x80000000,
              CASES.index(case), predecessor, spacing)
    stage = folder / "dosbox"
    status = run(game, dosbox, stage, binary, launcher, state, config, timeout=120, config_layout=LAYOUT)
    report = {"case": case, "config": config, "status": status, "binary": patch,
              "handoff_sha256": sha256(state).hexdigest(), "dosbox_sha256": sha256(dosbox.read_bytes()).hexdigest()}
    if all((stage / name).exists() for name in TRACE_NAMES):
        raw = {name: (stage / name).read_bytes() for name in TRACE_NAMES}
        if (stage / "USEPOOL.OUT").exists():
            raw["USEPOOL.OUT"] = (stage / "USEPOOL.OUT").read_bytes()
        report["observation"] = read_campaign(raw)
        report["images"] = save_frames(stage, folder, ("PICKUP", "USE", "HIT", "RECOVER"))
        for name in (f"{name.upper()}.VGA" for name in report["images"]):
            if (stage / name).exists():
                raw[name] = (stage / name).read_bytes()
        report["trace_sha256"] = {name: sha256(value).hexdigest() for name, value in raw.items()}
        trace_dir = folder / "trace"
        trace_dir.mkdir()
        for name, value in raw.items():
            (trace_dir / f"{name}.gz").write_bytes(gzip.compress(value, mtime=0))
    (folder / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    observation = report.get("observation", {})
    print(case, status, observation.get("pickup"), observation.get("consumed"), flush=True)
    if status != CLEAN or not observation:
        raise SystemExit(1)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--case", choices=CASES, action="append")
    parser.add_argument("--burst-spacing", default=120, type=int)
    parser.add_argument("--jobs", default=3, type=int)
    args = parser.parse_args()
    if not 1 <= args.jobs <= 3 or not 1 <= args.burst_spacing <= 150:
        parser.error("jobs must be 1..3 and spacing 1..150 frames")
    game, dosbox, handoff, output = (getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output"))
    output.mkdir(parents=True)
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(state).hexdigest() != "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a":
        raise ValueError("Expected the captured Scotland handoff")
    binary, patch = make_experiment(
        game, output, extension=HERE / "follow_probe.S", defines=("ITEM_FOLLOWUP=1",),
        extra_targets={"original_powerup": 0x52A4C, "original_rank": 0x5C285, "original_pair": 0x4CFA6},
        extra_hooks=((0x501D1, "e876280000", "follow_dispatch"), (0x64691, "e8ef7bffff", "follow_rank"),
                     (0x646BE, "e8e388feff", "follow_pair")),
    )
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    with ThreadPoolExecutor(max_workers=args.jobs) as executor:
        futures = [executor.submit(check_case, game, dosbox, output, binary, patch, launcher, state, case, args.burst_spacing)
                   for case in args.case or CASES]
        for future in futures:
            future.result()


if __name__ == "__main__":
    main()
