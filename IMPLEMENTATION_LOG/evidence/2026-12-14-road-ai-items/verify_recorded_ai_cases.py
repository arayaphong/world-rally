#!/usr/bin/env python3
"""Check the archived original DOSBox AI-item races and their matched controls."""

import gzip
from hashlib import sha256
import json

from PIL import Image

from check_ai_items import HERE, observations, parse, read_queue


NAMES = ("BONUS.OUT", "AIQUEUE.OUT", "AICALLS.OUT", "HITS.OUT")
REQUEST = 0x10000
RECOVER = 0x800000
LEFT = 0x80000000
RIGHT = 0x40000000


def load_case(name):
    directory = HERE / name
    report = json.loads((directory / "report.json").read_text())
    raw = [gzip.decompress((directory / (file + ".gz")).read_bytes()) for file in NAMES]
    assert report["status"] == {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}, name
    assert {file: sha256(data).hexdigest() for file, data in zip(NAMES, raw)} == report["raw_sha256"], name
    assert observations(*raw) == report["observations"], name
    frames = parse(raw[0])
    assert all(not row["buttons"] & 32 for row in frames), name
    for frame, image in report.get("frames_captured", {}).items():
        pixels = gzip.decompress((directory / (frame.upper() + ".VGA.gz")).read_bytes())
        assert len(pixels) == 64768 and max(pixels[64000:]) <= 63, name
        assert sha256(pixels[:64000]).hexdigest() == image["indexed_sha256"], name
        indexed = Image.frombytes("P", (320, 200), pixels[:64000])
        indexed.putpalette([(c << 2) | (c >> 4) for c in pixels[64000:]])
        rgb = indexed.convert("RGB").tobytes()
        with Image.open(directory / image["file"]) as png:
            assert png.size == (320, 200) and png.convert("RGB").tobytes() == rgb, name
        assert sha256(rgb).hexdigest() == image["rgb_sha256"], name
    return report["observations"], {r["frame"]: r for r in frames}, list(read_queue(raw[1]))


def verify_ai_dispatch(name, selector, consumed=True):
    obs, frames, _ = load_case(name)
    queued, = obs["scheduled"]
    issued, = obs["issued"]
    dispatch, = obs["dispatched"]
    before, after = dispatch["before"], dispatch["after"]
    assert queued["shooter"] == queued["ahead"] == issued["shooter"] == dispatch["shooter"] == 7, name
    assert queued["item"] == issued["item"] == before["item"] == selector, name
    assert queued["frame"] < issued["frame"] and issued["frame"] + 1 == before["frame"], name
    assert issued["timer_before"] >= 0 > issued["timer_after"] and 128 <= queued["gap"] <= 640, name
    assert before["flags"] & REQUEST and not after["flags"] & REQUEST, name
    assert not before["flags"] & 1 and before["sound"] == after["sound"], name
    assert after["item"] == (-1 if consumed else selector), name
    return obs, frames, queued, before, after


def verify_trap():
    for name, protected in (("ai-trap-hits", False), ("ai-trap-protected", True)):
        obs, frames, _, before, after = verify_ai_dispatch(name, 3)
        obj = after["first_object"]
        assert (obj["id"], obj["type"], obj["distance"]) == (28, 5, before["distance"] - 1), name
        hit, = [hit for hit in obs["moving_contacts"] if (hit["id"], hit["slot"]) == (28, 0)]
        assert before["frame"] < hit["frame"] and hit["speed_next"] > 0, name
        if protected:
            assert hit["protection_at_contact"] > 0 and hit["pitch"] == 0xAA and hit["reverse_after"] <= 0, name
        else:
            assert hit["protection_at_contact"] <= 0 and hit["reverse_after"] == 315, name
            assert any(row["buttons"] & 12 == 8 and row["cars"][0]["reverse"] > 0
                       and row["cars"][0]["flags"] & (LEFT | RIGHT) == LEFT
                       for row in frames.values() if hit["frame"] < row["frame"] <= hit["frame"] + 15), name
            expiry = next(frame for frame in range(hit["frame"] + 1, obs["last_frame"])
                          if frames[frame]["cars"][0]["reverse"] <= 0)
            assert frames[expiry]["buttons"] & 12 == frames[expiry + 1]["buttons"] & 12 == 8, name
            assert frames[expiry]["cars"][0]["flags"] & (LEFT | RIGHT) == LEFT, name
            assert frames[expiry + 1]["cars"][0]["flags"] & (LEFT | RIGHT) == RIGHT, name

    name = "trap-unarmed-control"
    obs, frames, _ = load_case(name)
    assert not obs["scheduled"] and not obs["dispatched"] and not obs["moving_contacts"], name
    assert all(r["cars"][0]["reverse"] <= 0 for r in frames.values()), name

    name = "ai-trap-cooldown"
    obs, frames, _, before, after = verify_ai_dispatch(name, 3, consumed=False)
    assert before["cooldown"] == 48 and after["first_object"] is None and not obs["moving_contacts"], name
    car = frames[obs["last_frame"]]["cars"][7]
    assert car["selector"] == 3 and car["cooldown"] == 48 and not car["flags"] & REQUEST, name


def verify_rear_and_shield():
    for name, protected in (("ai-rear-hits", False), ("ai-rear-protected", True)):
        obs, _, queued, before, after = verify_ai_dispatch(name, 0)
        obj = after["first_object"]
        assert 256 <= queued["gap"] <= 640 and (obj["id"], obj["type"]) == (19, 3), name
        hit = next(h for h in obs["moving_contacts"] if (h["id"], h["slot"]) == (19, 0))
        assert before["frame"] < hit["frame"], name
        if protected:
            assert hit["protection_at_contact"] > 0 and not int(hit["new_flags"], 16) & RECOVER, name
            assert hit["speed_next"] > 0, name
        else:
            assert hit["protection_at_contact"] <= 0 and int(hit["new_flags"], 16) & RECOVER, name
            assert hit["speed_next"] == 0, name
    name = "ai-rear-no-contact"
    obs, _, _, _, after = verify_ai_dispatch(name, 0)
    assert after["first_object"]["id"] == 19 and not obs["moving_contacts"], name

    for name, selector, min_gap, max_gap, obj in (("ai-rear-near-table", 0, 128, 255, 19),
                                                 ("ai-trap-far-table", 3, 256, 640, 28)):
        obs, _, queued, before, after = verify_ai_dispatch(name, selector)
        assert min_gap <= queued["gap"] <= max_gap and after["first_object"]["id"] == obj, name
        hit = next(h for h in obs["moving_contacts"] if (h["id"], h["slot"]) == (obj, 0))
        assert before["frame"] < hit["frame"], name
        assert hit["speed_next"] == 0 if selector == 0 else hit["reverse_after"] == 315, name

    name = "ai-shield"
    obs, frames, queued, before, after = verify_ai_dispatch(name, 5)
    assert queued["gap"] < 256 and before["protection"] == -1 < after["protection"], name
    assert after["first_object"] is None and not obs["moving_contacts"], name
    others = frames[before["frame"]]["cars"]
    assert all(car["protection"] <= 0 for slot, car in enumerate(others) if slot != 7), name

    name = "gap-too-far"
    obs, _, queue = load_case(name)
    armed = [row for row in queue if row["frame"] >= obs["armed_frame"]]
    assert all(row["gap"] > 640 and row["pending"] == 1 for row in armed), name
    assert not obs["scheduled"] and not obs["issued"] and not obs["dispatched"], name


def verify_stock_wait():
    for name in ("stock-wait-ai-trap", "stock-wait-ai-trap-repeat"):
        obs, _, queued, before, after = verify_ai_dispatch(name, 3)
        assert obs["armed_frame"] is None and queued["gap"] == 640 and queued["delay_before"] < 0, name
        assert obs["issued"][0]["timer_before"] == 0 and after["first_object"]["id"] == 28, name
        hit, = [h for h in obs["moving_contacts"] if h["slot"] == 0 and h["id"] == 28]
        assert before["frame"] < hit["frame"] and hit["reverse_after"] == 315, name
        data = gzip.decompress((HERE / name / "AIQUEUE.OUT.gz").read_bytes())
        queue = {q["frame"]: q for q in read_queue(data)}
        prior = queue[queued["frame"] - 1]
        assert prior["pending"] == 1 and prior["gap"] > 640, name

    report = json.loads((HERE / "stock-lane-controls.json").read_text())["stock-right"]
    data = gzip.decompress((HERE / "stock-right-AIQUEUE.OUT.gz").read_bytes())
    assert sha256(data).hexdigest() == report["raw_sha256"]["AIQUEUE.OUT"]
    pending = [row for row in read_queue(data) if row["pending"]]
    assert len(pending) == report["pending_frames"] and min(row["gap"] for row in pending) > 640
    assert not report["scheduled"] and not report["dispatched"]


def main():
    verify_trap()
    verify_rear_and_shield()
    verify_stock_wait()
    data = gzip.decompress((HERE / "stock-powerup-regression.out.gz").read_bytes())
    regression = json.loads((HERE / "stock-powerup-regression.json").read_text())
    assert regression["implementation"] == "le" and regression["passed"] and len(regression["cases"]) == 26
    assert sha256(data).hexdigest() == "b6f1b15c1df859398cca804d97ce43a934247de796c9a0f2a92575145e17d59e"
    print("Verified 13 archived AI race traces, the stock-wait control, and 26 original item dispatch fixtures.")


if __name__ == "__main__":
    main()
