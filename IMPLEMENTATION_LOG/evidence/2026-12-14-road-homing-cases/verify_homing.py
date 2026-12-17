#!/usr/bin/env python3
"""Check the archived Scotland homing cases against the original trace bytes."""

import gzip
from hashlib import sha256
import json

from PIL import Image

from check_homing import HERE, TRACE_NAMES, decode_motion, observations, parse
from check_live_bonus import ROAD_SHA256


RECOVERY = 0x800000
NO_LINK = 0xFFFFFFFF


def read_gzip(directory, name):
    return gzip.decompress((directory / (name + ".gz")).read_bytes())


def check_image(directory, capture, expected):
    raw = read_gzip(directory, capture.upper() + ".VGA")
    assert len(raw) == 64768 and max(raw[64000:]) <= 63, (directory.name, capture)
    assert sha256(raw[:64000]).hexdigest() == expected["indexed_sha256"], (directory.name, capture)
    indexed = Image.frombytes("P", (320, 200), raw[:64000])
    indexed.putpalette([(value << 2) | (value >> 4) for value in raw[64000:]])
    rgb = indexed.convert("RGB").tobytes()
    assert sha256(rgb).hexdigest() == expected["rgb_sha256"], (directory.name, capture)
    with Image.open(directory / expected["file"]) as png:
        assert png.size == (320, 200) and png.convert("RGB").tobytes() == rgb, (directory.name, capture)


def load_run(name):
    directory = HERE / name
    report = json.loads((directory / "report.json").read_text())
    assert report["status"] == {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}, name
    assert report["binary"]["reference_sha256"] == ROAD_SHA256, name
    data = {file: read_gzip(directory, file) for file in report["raw_sha256"]}
    assert {file: sha256(raw).hexdigest() for file, raw in data.items()} == report["raw_sha256"], name
    result = observations(*[data[file] for file in TRACE_NAMES], data.get("USEPOOL.OUT"))
    assert result == report["observations"], name
    assert result["pickup"]["item"] == result["consumed"]["item"] == 1, name
    launch = result["launch"]
    assert result["pickup"]["frame"] < launch["frame"] == result["consumed"]["frame"], name
    assert launch["selector_before"] == 1 and launch["selector_after"] == -1, name
    assert launch["shooter"] == 0 and launch["object_before_motion"]["type"] == 4, name
    frames = {r["frame"]: r for r in parse(data["BONUS.OUT"])}
    motion = decode_motion(data["HOMING.OUT"], frames)
    for capture, expected in report.get("images", {}).items():
        check_image(directory, capture, expected)
    return result, frames, motion


def assert_hit_speed(name, hit):
    assert int(hit["new_flags"], 16) & RECOVERY, name
    assert hit["recipient_this_frame"]["speed"] > 0 and hit["recipient_next_frame"]["speed"] == 0, name
    assert hit["recipient_this_frame"]["distance"] == hit["recipient_next_frame"]["distance"], name


def assert_lifecycle(name, result, frames, motion):
    launch = result["launch"]
    seed = launch["object_before_motion"]
    expiry = result["expiry"]
    assert expiry["effect_before_contact"] == expiry["effect_after_contact"] == 6, name
    assert expiry["before_contact"] is None and expiry["after_contact"] is None, name
    last_active = motion[expiry["frame"] - 1]["after_contact"]
    assert last_active["gap"] <= 0, name
    visible = frames[expiry["frame"]]["objects"]
    assert visible and all(o["type"] == 6 and o["distance"] == last_active["distance"] for o in visible), name
    previous = seed
    for frame in range(launch["frame"], expiry["frame"]):
        row = motion[frame]
        obj = row["before_contact"]
        assert obj == row["after_contact"] and obj["link"] == seed["link"], (name, frame)
        assert not row["effect_before_contact"] and obj["lateral"] == seed["lateral"], (name, frame)
        change = previous["gap"] - obj["gap"]
        assert change == 4 * frames[frame]["delta"], (name, frame, change)
        if launch["linked_slot"] is None:
            assert obj["distance"] - previous["distance"] == change, (name, frame)
        else:
            target = frames[frame]["cars"][launch["linked_slot"]]
            assert obj["distance"] == target["distance"] - obj["gap"], (name, frame)
        previous = obj


def effective_contacts(result):
    return [hit for hit in result["contacts"] if hit["gap"] <= hit["gap_threshold"]]


def check_locked_and_crossing():
    for name in ("locked", "interceptor", "interceptor-repeat"):
        result, frames, motion = load_run(name)
        assert_lifecycle(name, result, frames, motion)
        assert result["launch"]["linked_slot"] == 7, name
        hits = effective_contacts(result)
        recipients = [hit["slot"] for hit in hits]
        if name == "locked":
            assert recipients == [7] and result["introduced_rival"] is None, name
        else:
            first, second = hits
            introduced = result["introduced_rival"]
            assert recipients == [1, 7] and first["frame"] == introduced["frame"] < second["frame"], name
            assert introduced["staged_slot"] == first["slot"], name
        for hit in hits:
            assert hit["linked_slot"] == 7, name
            assert_hit_speed(name, hit)


def check_no_target():
    for name in ("no-target", "no-target-crossing", "no-target-crossing-repeat"):
        result, frames, motion = load_run(name)
        assert_lifecycle(name, result, frames, motion)
        launch = result["launch"]
        assert launch["linked_slot"] is None and launch["target"] == NO_LINK and launch["search_gap"] == 800, name
        assert launch["object_before_motion"]["gap"] == 800 and launch["spaced_out"] == 1, name
        assert all(pose["unwrapped_gap"] > 800 for pose in launch["poses"] if pose["slot"] != 0), name
        if name == "no-target":
            assert not effective_contacts(result) and result["introduced_rival"] is None, name
            assert all(hit["slot"] == launch["shooter"] and hit["new_flags"] == "0x0"
                       for hit in result["contacts"]), name
        else:
            hit, = effective_contacts(result)
            introduced = result["introduced_rival"]
            assert hit["slot"] == introduced["staged_slot"] == 1 and hit["frame"] == introduced["frame"], name
            assert hit["linked_slot"] is None and hit["link"] == NO_LINK, name
            assert_hit_speed(name, hit)


def check_shield():
    for name in ("protected", "protected-repeat", "shield-expires", "shield-expires-repeat"):
        result, frames, motion = load_run(name)
        assert_lifecycle(name, result, frames, motion)
        launch = result["launch"]
        hit, = effective_contacts(result)
        assert launch["linked_slot"] == hit["linked_slot"] == hit["slot"] == 7, name
        assert launch["shield_before"] <= 0 < launch["shield_after"], name
        if name.startswith("protected"):
            assert hit["protection"] > 0 and not int(hit["new_flags"], 16) & RECOVERY, name
            assert hit["recipient_next_frame"]["speed"] > 0, name
        else:
            assert hit["protection"] <= 0, name
            assert_hit_speed(name, hit)


if __name__ == "__main__":
    check_locked_and_crossing()
    check_no_target()
    check_shield()
    print("Verified 10 Scotland homing cases, motion and contact traces, and VGA captures.")
