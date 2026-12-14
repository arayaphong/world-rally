#!/usr/bin/env python3
"""Check two AI queue-to-use cycles against original DOSBox traces."""

import argparse
import gzip
from hashlib import sha256
import json
from pathlib import Path
import sys

from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-ai-items"))
from check_ai_items import observations, parse, read_dispatch_checkpoint, read_queue

NAMES = ("BONUS.OUT", "AIQUEUE.OUT", "AICALLS.OUT", "HITS.OUT")
CLEAN = {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}
REQUEST = 0x10000
EXPECTED_OBJECT = {0: (19, 3), 3: (28, 5)}


def verify_capture(directory, load, name, metadata):
    pixels = load(f"{name.upper()}.VGA")
    assert len(pixels) == 64768 and max(pixels[64000:]) <= 63
    assert sha256(pixels[:64000]).hexdigest() == metadata["indexed_sha256"]
    image = Image.frombytes("P", (320, 200), pixels[:64000])
    image.putpalette([(channel << 2) | (channel >> 4) for channel in pixels[64000:]])
    rgb = image.convert("RGB").tobytes()
    assert sha256(rgb).hexdigest() == metadata["rgb_sha256"]
    with Image.open(directory / metadata["file"]) as png:
        assert png.size == (320, 200) and png.convert("RGB").tobytes() == rgb


def item_effect(before, after, frame, previous):
    selector = before["item"]
    if selector == 5:
        assert after["protection"] > before["protection"]
        return {"protection_before": before["protection"], "protection_after": after["protection"]}

    wanted = EXPECTED_OBJECT[selector]
    expected_distance = (before["distance"] - 1) % 18944
    obj = after["first_object"]
    if obj is None or (obj["id"], obj["type"], obj["distance"]) != (*wanted, expected_distance):
        obj = next((obj for obj in frame["objects"] if (obj["id"], obj["type"], obj["distance"])
                    == (*wanted, expected_distance) and obj not in previous["objects"]), None)
        assert obj is not None, f"Expected a new {wanted} at {expected_distance}"
    else:
        assert obj != before["first_object"]
    return {"object_id": obj["id"], "object_type": obj["type"], "object_distance": obj["distance"]}


def read_evidence(directory, *, diagnostic=False):
    def load(name):
        archived = directory / "trace" / f"{name}.gz"
        return gzip.decompress(archived.read_bytes()) if archived.exists() else (directory / "dosbox" / name).read_bytes()

    report = json.loads((directory / "report.json").read_text())
    assert report["status"] == {**CLEAN, "illegal_access": diagnostic}, report["status"]
    has_rank_hook = any(int(hook["object_offset"], 16) == 0x64691 for hook in report["binary"]["hooks"])
    assert has_rank_hook != report["options"].get("stock_rank", False)
    raw = {name: load(name) for name in NAMES}
    assert {name: sha256(data).hexdigest() for name, data in raw.items()} == report["raw_sha256"]
    assert observations(*(raw[name] for name in NAMES)) == report["observations"]
    frames = {row["frame"]: row for row in parse(raw["BONUS.OUT"])}
    queue = {row["frame"]: row for row in read_queue(raw["AIQUEUE.OUT"])}
    assert list(frames) == list(queue)
    qcheckpoint, dcheckpoint = load("QUEUECHK.OUT"), load("AIDISP.OUT")
    assert sha256(qcheckpoint).hexdigest() == report["checkpoint_sha256"]
    assert sha256(dcheckpoint).hexdigest() == report["dispatch_checkpoint_sha256"]
    checkpoints = list(read_queue(qcheckpoint))
    commands = read_dispatch_checkpoint(dcheckpoint)
    assert checkpoints == report["checkpoint_events"]
    assert commands == report["dispatch_checkpoints"] == report["observations"]["dispatched"]
    assert all(not row["buttons"] & 32 for row in frames.values())
    for name, metadata in report["frames_captured"].items():
        verify_capture(directory, load, name, metadata)
    return report, frames, queue, checkpoints, commands


def verify(directory, *, diagnostic=False):
    report, frames, queue, checkpoints, commands = read_evidence(directory, diagnostic=diagnostic)
    scheduled = report["observations"]["scheduled"]
    issued = report["observations"]["issued"]
    assert len(scheduled) == len(issued) == len(commands) == 2, (len(scheduled), len(issued), len(commands))
    assert scheduled[1]["index"] == (scheduled[0]["index"] + 1) % 19
    assert set(row["armed_frame"] for row in queue.values()) == {0xffffffff, scheduled[0]["armed_frame"]}

    verified = []
    for draft, order, result in zip(scheduled, issued, commands):
        before, after = result["before"], result["after"]
        assert draft["frame"] < order["frame"] and before["frame"] == order["frame"] + 1
        assert draft["shooter"] == draft["ahead"] == order["shooter"] == result["shooter"]
        assert draft["item"] == order["item"] == before["item"]
        assert draft["timer_after"] == 35 and order["timer_before"] >= 0 > order["timer_after"]
        assert 128 <= draft["gap"] <= 640 and draft["delay_before"] <= 0 and draft["delay_after"] == 800
        elapsed = sum(frames[i]["delta"] for i in range(draft["frame"] + 1, order["frame"] + 1))
        assert elapsed == 35 - order["timer_after"]
        assert before["flags"] & REQUEST and before["cooldown"] <= 0
        assert after["item"] == -1 and not after["flags"] & REQUEST
        frame = frames[before["frame"]]
        assert frame["cars"][draft["shooter"]]["selector"] == -1
        effect = item_effect(before, after, frame, frames[before["frame"] - 1])
        verified.append({"scheduled_frame": draft["frame"], "issued_frame": order["frame"],
                         "used_frame": before["frame"], "shooter": draft["shooter"], "item": draft["item"],
                         "table_index": draft["index"], "gap": draft["gap"], "delay_before": draft["delay_before"],
                         "delay_reset": draft["delay_after"], "ticks_queued": elapsed, "effect": effect})

    first, second = (entry["frame"] for entry in scheduled)
    values = [queue[frame]["delay_after"] for frame in range(first, second)]
    assert values[0] == 800 and all(older >= newer for older, newer in zip(values, values[1:]))
    assert queue[second]["delay_before"] <= 0
    ready = next(queue[frame] for frame in range(first + 1, second + 1) if queue[frame]["delay_before"] <= 0)
    wait = [queue[frame] for frame in range(ready["frame"], second)]
    assert all(row["pending"] == 1 for row in wait)
    assert all(not 128 <= row["gap"] <= 640 for row in wait)
    marks = [q["delay_after"] for q in checkpoints if first < q["frame"] < second and q not in issued]
    assert marks == [700, 600, 500, 400, 300, 200, 100], marks

    assert "aiuse2" in report["frames_captured"]
    assert max(frames) == verified[1]["used_frame"] + 10
    result = {"run": directory.name, "stock_rank": report["options"].get("stock_rank", False),
              "cycles": verified, "frames_between_schedules": second - first, "logged_delay_milestones": marks,
              "delay_ready_frame": ready["frame"], "gap_at_delay_ready": ready["gap"],
              "frames_pending_after_delay": len(wait), "gap_before_second_schedule": queue[second - 1]["gap"],
              "player_throttle_frames": sum(bool(row["buttons"] & 1) for row in frames.values()),
              "last_frame": max(frames)}
    if diagnostic:
        log = directory / "dosbox.log"
        if not log.is_file():
            log = directory / "dosbox/dosbox.log"
        faults = [line for line in log.read_text().splitlines() if "Illegal " in line]
        result["illegal_access_count"] = len(faults)
        pc = int(faults[0].rsplit(":", 1)[1], 16)
        result["first_illegal_access_le"] = hex(pc - next(iter(frames.values()))["base"])
    return result


def verify_pending(directory):
    report, frames, queue, _, commands = read_evidence(directory)
    assert report["options"]["stock_rank"]
    assert len(report["observations"]["scheduled"]) == len(report["observations"]["issued"]) == len(commands) == 1
    first, = commands
    assert first["after"]["item"] == -1
    ready = [row for row in queue.values() if row["frame"] > first["before"]["frame"] and row["delay_before"] <= 0]
    assert ready and all(row["pending"] == 1 for row in ready)
    ahead = [row for row in ready if row["player_place"] > 0]
    assert len(ahead) == len(ready), "Expected a rival ahead throughout the waiting period"
    assert all(not 128 <= row["gap"] <= 640 for row in ahead)
    assert "aiuse2" not in report["frames_captured"]
    nearest = min(ahead, key=lambda row: row["gap"])
    return {"run": directory.name, "stock_rank": True, "first_item": first["before"]["item"],
            "first_use": first["before"]["frame"], "pending_from": ready[0]["frame"], "pending_to": max(frames),
            "gap_when_ready": ready[0]["gap"], "nearest_gap": nearest["gap"], "nearest_frame": nearest["frame"],
            "pending_frames": len(ready)}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    kind = parser.add_mutually_exclusive_group()
    kind.add_argument("--pending", action="store_true", help="verify a run that ends while waiting for an eligible gap")
    kind.add_argument("--diagnostic", action="store_true", help="check the trace separately from its illegal reads")
    parser.add_argument("run", nargs="+", type=Path)
    args = parser.parse_args()
    if args.pending:
        results = [verify_pending(directory) for directory in args.run]
    else:
        results = [verify(directory, diagnostic=args.diagnostic) for directory in args.run]
    print(json.dumps(results, indent=2))
