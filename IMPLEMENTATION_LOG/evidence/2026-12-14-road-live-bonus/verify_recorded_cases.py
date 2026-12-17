#!/usr/bin/env python3
"""Verify archived Scotland race observations against the original trace bytes."""

import argparse
from collections import Counter
import gzip
from hashlib import sha256
import json
from pathlib import Path

from PIL import Image

from check_live_bonus import MISSING, ROAD_SHA256, load_le, parse, read_hits, read_use_pool, summarize


HERE = Path(__file__).resolve().parent
RECOVER = 0x800000
CAR_CONTACT = 0x4000


def checked_raw(directory, file, expected):
    raw = gzip.decompress((directory / (file + ".gz")).read_bytes())
    assert sha256(raw).hexdigest() == expected, directory / file
    return raw


def check_image(directory, name, metadata):
    raw = gzip.decompress((directory / (name.upper() + ".VGA.gz")).read_bytes())
    assert len(raw) == 64768 and max(raw[64000:]) <= 63, name
    assert sha256(raw[:64000]).hexdigest() == metadata["indexed_sha256"], name
    original = Image.frombytes("P", (320, 200), raw[:64000])
    original.putpalette([(value << 2) | (value >> 4) for value in raw[64000:]])
    rgb = original.convert("RGB").tobytes()
    with Image.open(directory / metadata["file"]) as png:
        assert png.size == (320, 200) and png.convert("RGB").tobytes() == rgb, png.filename
    assert sha256(rgb).hexdigest() == metadata["rgb_sha256"], name


def load_case(name, selector, uses=True):
    directory = HERE / name
    report = json.loads((directory / "report.json").read_text())
    assert report["binary"]["reference_sha256"] == ROAD_SHA256, name
    assert report["setup"] == {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}, name
    observations = report["observations"]
    rows = parse(checked_raw(directory, "BONUS.OUT", report["trace_sha256"]))
    derived = summarize(rows)
    assert all(observations[key] == value for key, value in derived.items()), name
    assert observations["pickup"]["item"] == selector and observations["pickup"]["slot"] == 0, name
    assert bool(observations["consumed"]) == uses, name
    hits = read_hits(checked_raw(directory, "HITS.OUT", report["hit_trace_sha256"]), rows)
    assert hits == observations["moving_contacts"], name
    frames = {row["frame"]: row for row in rows}
    if "pool_at_use_sha256" in report:
        raw = checked_raw(directory, "USEPOOL.OUT", report["pool_at_use_sha256"])
        assert read_use_pool(raw, frames[observations["consumed"]["frame"]]) == observations["pool_at_use"], name
    for capture, image in observations.get("frames_captured", {}).items():
        check_image(directory, capture, image)
    return observations, frames


def car(frames, frame, slot):
    return frames[frame]["cars"][slot]


def check_stop(name, obs, frames, slot, obj_id, linked_slot):
    hits = [hit for hit in obs["moving_contacts"] if int(hit["new_flags"], 16) & RECOVER]
    assert len(hits) == 1, name
    hit = hits[0]
    assert (hit["slot"], hit["id"], hit["linked_slot"]) == (slot, obj_id, linked_slot), name
    frame = hit["frame"]
    assert obs["consumed"]["frame"] < frame, name
    before, after = car(frames, frame, slot), car(frames, frame + 1, slot)
    assert before["speed"] > 0 and after["speed"] == 0 and before["distance"] == after["distance"], name
    return frame


def check_homing():
    for name in ("grid-homing-hit", "grid-homing-repeat", "grid-homing-recovery"):
        obs, frames = load_case(name, 1)
        assert obs["seeded_frame"] == obs["arranged_frame"] == MISSING, name
        objects = obs["pool_at_use"]["objects"][0]
        assert len(objects) == 1 and objects[0]["linked_slot"] == 7, name
        hit = check_stop(name, obs, frames, 7, 23, 7)
        assert any(row["cars"][0]["speed"] > 0 for row in (frames[hit], frames[hit + 1])), name
        if name == "grid-homing-recovery":
            released = next(f for f in range(hit + 1, obs["last"] + 1) if not car(frames, f, 7)["flags"] & RECOVER)
            assert (hit, released) == (566, 763) and car(frames, released + 1, 7)["speed"] > 0, name

    name = "grid-homing-no-use"
    obs, frames = load_case(name, 1, uses=False)
    assert obs["seeded_frame"] == obs["arranged_frame"] == MISSING and not obs["moving_contacts"], name
    assert all(car(frames, f, 7)["speed"] > 0 and not car(frames, f, 7)["flags"] & RECOVER
               for f in range(560, 601)), name


def check_rear_and_spread():
    name = "grid-rear-miss"
    obs, _ = load_case(name, 0)
    assert obs["seeded_frame"] == obs["arranged_frame"] == MISSING and not obs["moving_contacts"], name
    name = "rear-hit"
    obs, frames = load_case(name, 0)
    assert obs["pickup"]["frame"] < obs["arranged_frame"] == obs["consumed"]["frame"], name
    hit = check_stop(name, obs, frames, 1, 19, None)
    ctrl_name = "rear-no-use"
    control, frames = load_case(ctrl_name, 0, uses=False)
    corresponding = control["arranged_frame"] + hit + 1 - obs["arranged_frame"]
    staged_car = car(frames, corresponding, 1)
    assert not control["moving_contacts"] and not staged_car["flags"] & RECOVER and staged_car["speed"] > 0, ctrl_name

    name = "spread-hit"
    obs, frames = load_case(name, 6)
    objects = obs["pool_at_use"]["objects"][0]
    assert obs["pool_at_use"]["active_count"] == len(objects) == 7, name
    assert {obj["id"] for obj in objects} == {19} and len({obj["lateral"] for obj in objects}) == 7, name
    check_stop(name, obs, frames, 1, 19, None)


def check_player_effects():
    for name, selector, key in (("grid-boost", 2, "boost"), ("shield-timer", 5, "protection"),
                                ("shield-contact", 5, "protection")):
        obs, frames = load_case(name, selector)
        frame = obs["consumed"]["frame"]
        assert [slot for slot in range(8) if car(frames, frame, slot)[key] > 0] == [0], name
        assert car(frames, frame - 1, 0)[key] == -1 and not obs["objects_at_use"], name

    boosted, boosted_frames = load_case("boost-control-use", 2)
    unboosted, unboosted_frames = load_case("boost-no-use", 2, uses=False)
    use = boosted["consumed"]["frame"]
    reference = unboosted["pickup"]["frame"] + use - boosted["pickup"]["frame"]
    faster = car(boosted_frames, use + 15, 0)
    ordinary = car(unboosted_frames, reference + 15, 0)
    assert faster["boost"] > 0 and ordinary["boost"] == -1 and faster["speed"] > ordinary["speed"]

    for name, uses in (("shield-contact", True), ("shield-no-use", False)):
        obs, frames = load_case(name, 5, uses=uses)
        hit = next(f for f in range(obs["arranged_frame"], obs["last"])
                   if all(car(frames, f, slot)["flags"] & CAR_CONTACT for slot in (0, 1)))
        driver, rival = (car(frames, hit, slot) for slot in (0, 1))
        driver_after, rival_after = (car(frames, hit + 1, slot) for slot in (0, 1))
        assert 0 < driver["distance"] - rival["distance"] < 20 and rival["speed"] > 0, name
        if uses:
            assert driver["protection"] > 0 and rival_after["speed"] == 0, name
            assert 0 < driver_after["speed"] - driver["speed"] < 5000, name
        else:
            assert driver["protection"] <= 0 and rival_after["speed"] > 0, name
            assert driver_after["speed"] - driver["speed"] > 90000, name


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reference", type=Path, help="also verify the selector table in this prepared ROAD.EXE")
    args = parser.parse_args()
    check_homing()
    check_rear_and_spread()
    check_player_effects()
    if args.reference:
        original = args.reference.read_bytes()
        assert sha256(original).hexdigest() == ROAD_SHA256
        table = load_le(original).data_file_offset + 0x4CEA6
        assert Counter(original[table:table + 256]) == {0: 66, 1: 75, 2: 53, 5: 53, 6: 9}
    print("Verified 14 race traces, item recipients, and archived VGA captures.")


if __name__ == "__main__":
    main()
