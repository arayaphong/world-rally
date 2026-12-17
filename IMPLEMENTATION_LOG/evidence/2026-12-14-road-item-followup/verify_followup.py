#!/usr/bin/env python3
"""Verify archived DOSBox traces, outcomes, and VGA captures."""

import gzip
from hashlib import sha256
import json
from pathlib import Path
import sys

from PIL import Image

from check_cooldown_origin import inspect as inspect_cooldown
from check_followup import CASES, CLEAN, HERE, read_campaign
from check_pool_edges import decode as decode_pool, decode_order

for directory in ("2026-12-14-road-ai-items", "2026-12-14-road-homing-cases"):
    sys.path.insert(0, str(HERE.parent / directory))
from check_ai_items import observations as ai_observations, trap_observations
from check_homing import TRACE_NAMES, decode_motion, observations as homing_observations, parse

RECOVER = 0x800000


def json_form(value):
    return json.loads(json.dumps(value))


def load(group, name):
    folder = HERE / group / name
    report = json.loads((folder / "report.json").read_text())
    raw = {p.stem: gzip.decompress(p.read_bytes()) for p in (folder / "trace").glob("*.gz")}
    expected = report.get("trace_sha256", report.get("raw_sha256"))
    assert report["status"] == CLEAN, name
    assert {key: sha256(raw[key]).hexdigest() for key in expected} == expected, name
    for label, capture in report.get("images", report.get("frames_captured", {})).items():
        vga = raw[f"{label.upper()}.VGA"]
        assert len(vga) == 64768 and max(vga[64000:]) <= 63, name
        assert sha256(vga[:64000]).hexdigest() == capture["indexed_sha256"], name
        indexed = Image.frombytes("P", (320, 200), vga[:64000])
        indexed.putpalette([(c << 2) | (c >> 4) for c in vga[64000:]])
        pixels = indexed.convert("RGB").tobytes()
        with Image.open(folder / capture["file"]) as png:
            assert png.size == (320, 200) and png.convert("RGB").tobytes() == pixels, name
        assert sha256(pixels).hexdigest() == capture["rgb_sha256"], name
    return report, raw


def verify_races():
    for name in CASES:
        report, raw = load("races", name)
        obs = read_campaign(raw)
        assert json_form(obs) == report["observation"], name
        frames = {row["frame"]: row for row in parse(raw["BONUS.OUT"])}
        used = [c for c in obs["calls"] if c["after"]["selector"] == -1]
        assert obs["pickup"] and used, name
        assert all(frames[c["frame"]]["buttons"] & 32 for c in used), name
        if name in ("rank-first", "rank-second"):
            pick = obs["pickup"]
            assert (pick["rank_displayed"], pick["table_index"], pick["item"]) == (
                (1, 16, 2) if name == "rank-first" else (2, 18, 1))
        if name in ("boost-stack", "boost-double"):
            for call in used:
                assert call["after"]["boost"] == call["before"]["boost"] + 450 - call["delta"], name
            if name == "boost-stack":
                assert used[-1]["before"]["boost"] == 120
            else:
                first, second = obs["bonus_events"]
                assert first["selector"] == second["selector"] == 2 and first["bonus_le"] != second["bonus_le"]
                assert second["boost"] > 0 and len(used) == 2 and used[1]["before"]["boost"] > 0
        if name in ("boost-wall", "boost-recovery"):
            start, = obs["recovery_transition"]
            frame = start["frame"]
            prior = obs["boost_recovery_samples"][frame - 1]
            after = obs["boost_recovery_samples"][frame]
            assert prior["boost"] > 0 and prior["speed"] > 0 and after["boost"] == after["speed"] == 0
            if name == "boost-wall":
                assert prior["lateral"] == 500 and prior["flags"] & RECOVER and prior["contact_sound"] & 0xffff == 0x2f
        if name.startswith("cooldown"):
            last, = used
            assert last["before"]["cooldown"] == (-1 if name == "cooldown-cross" else 0)
            if name != "cooldown-cross":
                assert obs["calls"][0]["before"]["cooldown"] > 0
                assert obs["calls"][0]["after"]["selector"] == 2
            if name == "cooldown-tap":
                prior = [r for r in frames.values() if last["frame"] - 5 <= r["frame"] < last["frame"]]
                assert all(not r["buttons"] & 32 and r["cars"][0]["selector"] == 2
                           and r["cars"][0]["cooldown"] <= 0 for r in prior)
                assert last["frame"] - obs["pickup"]["frame"] == 24
        if name == "burst":
            assert [c["after"]["burst_count"] for c in used] == [1, 2, 3, 4, 4]
            assert [c["after"]["id19"] - c["before"]["id19"] for c in used] == [7, 7, 7, 7, 0]
            assert any(a["active"] > b["active"] and a["burst_count"] == b["burst_count"]
                       for a, b in zip(obs["pool_changes"], obs["pool_changes"][1:]))
            first = {x["distance"] for x in obs["pool_at_use"]["objects"][0]}
            hits = [h for h in obs["hits"] if h["id"] == 19 and h["distance"] in first
                    and int(h["new_flags"], 16) & RECOVER]
            assert len({h["slot"] for h in hits}) >= 2 and len({h["lateral"] for h in hits}) >= 2
        if name.startswith("shield"):
            pair = obs["pair"]
            assert obs["pickup"]["item"] == 5 and pair["after"][0]["protection"] > 0
            if name == "shield-both":
                assert pair["after"][1]["protection"] > 0 and all(s > 0 for s in pair["next_speeds"])
                assert [(c["pending_contact"], c["pending_speed"]) for c in pair["after"]] == [(0x80000, -1)] * 2
            else:
                assert pair["next_speeds"][0] > 0 == pair["next_speeds"][1]
                assert pair["after"][1]["pending_speed"] == 0
        if name.startswith("rear-seam"):
            hits = [h for h in obs["hits"] if int(h["new_flags"], 16) & RECOVER]
            expected = [(1, 18943), (2, 18943)] if name == "rear-seam-same" else [(2, 0)]
            assert [(h["slot"], h["distance"]) for h in hits] == expected
            assert len({h["frame"] for h in hits}) == 1
        if name == "dual-use":
            objects = obs["pool_at_use"]["objects"][0]
            assert len(objects) == 8 and {o["id"] for o in objects} == {19}
            assert len({o["distance"] for o in objects}) == 1
            rear_motion = 0x92000 + (frames[obs["consumed"]["frame"]]["delta"] << 14)
            assert objects[0]["lateral"] == objects[1]["lateral"] and objects[0]["motion"] == rear_motion
            assert len({o["motion"] for o in objects[1:]}) == 1 and objects[1]["motion"] != rear_motion
    return len(CASES)


def verify_homing():
    names = ("target-stays", "target-swerves", "target-recovery", "shield-zero", "shield-one",
             "gap-exact", "gap-over", "seam")
    for name in names:
        report, raw = load("homing", name)
        obs = homing_observations(*(raw[n] for n in TRACE_NAMES), raw["USEPOOL.OUT"], include_staged_car=True)
        assert json_form(obs) == report["observations"], name
        assert obs["launch"]["linked_slot"] == 7 and obs["consumed"]["item"] == 1
        frames = {row["frame"]: row for row in parse(raw["BONUS.OUT"])}
        lifecycle = decode_motion(raw["HOMING.OUT"], frames)
        moving = [(frame, row["before_contact"]) for frame, row in lifecycle.items() if row["before_contact"]]
        assert {o["lateral"] for _, o in moving} == {obs["launch"]["object_before_motion"]["lateral"]}
        contacts = [h for h in obs["contacts"] if h["slot"] == 7]
        if name in ("target-swerves", "target-recovery"):
            assert not contacts and obs["expiry"]
            stage = obs["introduced_rival"]["frame"]
            assert obs["introduced_rival"]["staged_slot"] == 7
            target = frames[stage]["cars"][7]
            if name == "target-swerves":
                assert target["lateral"] - (moving[0][1]["lateral"] - 400) == 220
            else:
                assert target["flags"] & RECOVER and frames[stage + 1]["cars"][7]["speed"] == 0
        elif name.startswith("gap"):
            contact = next(x for x in obs["contacts"] if x["slot"] == 1)
            assert contact["gap"] - contact["gap_threshold"] == (1 if name == "gap-over" else 0)
            assert bool(int(contact["new_flags"], 16) & RECOVER) == (name == "gap-exact")
        elif name == "seam":
            contact, = contacts
            assert contact["recipient_next_frame"]["speed"] == 0
            assert obs["launch"]["distance"] == 18944 - 24
            raw_distance = frames[moving[0][0]]["cars"][7]["distance"] - moving[0][1]["gap"]
            assert raw_distance < 0 and moving[0][1]["distance"] == raw_distance + 4 + 18944
            assert any(obj["distance"] < 60 for _, obj in moving)
        else:
            contact, = contacts
            if name.startswith("shield"):
                assert contact["protection"] == int(name == "shield-one")
            assert (contact["recipient_next_frame"]["speed"] > 0) == (name == "shield-one")
    return len(names)


def verify_ai():
    names = ("same-frame", "next-frame", "left-expiry", "rerank", "recover")
    if (HERE / "ai/repeat/report.json").exists():
        names += ("repeat",)
    for name in names:
        report, raw = load("ai", name)
        obs = ai_observations(*(raw[n] for n in ("BONUS.OUT", "AIQUEUE.OUT", "AICALLS.OUT", "HITS.OUT")))
        assert json_form(obs) == report["observations"], name
        if name in ("same-frame", "next-frame", "left-expiry"):
            assert json_form(trap_observations(raw["TRAP.OUT"], raw["BONUS.OUT"])) == report["trap_followup"]
            hits = [h for h in obs["moving_contacts"] if h["id"] == 28]
            assert [h["slot"] for h in hits] == {"same-frame": [1, 2], "next-frame": [1], "left-expiry": [0]}[name]
            assert all(h["reverse_after"] == 315 for h in hits)
        if name == "same-frame":
            assert hits[0]["frame"] == hits[1]["frame"] and hits[1]["type_and_parameter"] == 0x105
        if name == "next-frame":
            transition = next(x for x in report["trap_followup"] if x["second_staged"] >= 0)
            assert transition["frame"] == hits[0]["frame"] + 1 and transition["first_object_id_before"] == 0xffff
        if name == "left-expiry":
            frames = {x["frame"]: x for x in parse(raw["BONUS.OUT"])}
            start = hits[0]["frame"]
            expire = next(x for x in range(start + 1, obs["last_frame"]) if frames[x]["cars"][0]["reverse"] <= 0)
            before, after = frames[expire], frames[expire + 1]
            assert before["buttons"] & 12 == after["buttons"] & 12 == 4
            assert before["cars"][0]["flags"] & 0xc0000000 == 0x40000000
            assert after["cars"][0]["flags"] & 0xc0000000 == 0x80000000
        if name in ("rerank", "recover"):
            issued, = obs["issued"]
            call, = obs["dispatched"]
            assert issued["shooter"] == call["shooter"] == 7 and call["after"]["item"] == -1
            if name == "rerank":
                assert issued["ahead"] == 6
            if name == "recover":
                assert call["before"]["flags"] & RECOVER
        if name == "repeat":
            assert len(obs["scheduled"]) >= 2
            assert all(x["delay_after"] == 800 for x in obs["scheduled"])
            assert all(x["delay_before"] <= 0 for x in obs["scheduled"][1:])
    return len(names)


def main():
    count = verify_races() + verify_homing() + verify_ai()
    pool = HERE / "pool"
    recorded = json.loads((pool / "report.json").read_text())
    raw_in = gzip.decompress((pool / "POWERUP.IN.gz").read_bytes())
    raw_out = gzip.decompress((pool / "POWERUP.OUT.gz").read_bytes())
    assert sha256(raw_in).hexdigest() == recorded["in_sha256"]
    assert sha256(raw_out).hexdigest() == recorded["out_sha256"]
    assert decode_pool(raw_out) == recorded["cases"]
    assert decode_order(raw_out) == recorded["same_position"]
    assert json_form(inspect_cooldown()) == json.loads((HERE / "cooldown-origin.json").read_text())
    print(f"{count} archived DOSBox races and {len(recorded['cases']) + 1} original pool cases passed")


if __name__ == "__main__":
    main()
