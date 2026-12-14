#!/usr/bin/env python3
"""Verify the selector 4/7 dispatch, race traces, and source audit archived here."""

import gzip
from hashlib import sha256
import json

from PIL import Image

from check_rare import HERE, TRACE_NAMES, VIDEO, observations, parse, signed_word


REQUEST = 0x10000
AIR = 0x06000000
ALL_SLOTS = set(range(8))


def read_raw(directory, name):
    return gzip.decompress((directory / (name + ".gz")).read_bytes())


def verify_image(directory, name, metadata):
    raw = read_raw(directory, name.upper() + ".VGA")
    assert len(raw) == 64768 and max(raw[64000:]) <= 63, (directory.name, name)
    assert sha256(raw[:64000]).hexdigest() == metadata["indexed_sha256"], name
    image = Image.frombytes("P", (320, 200), raw[:64000])
    image.putpalette([(value << 2) | (value >> 4) for value in raw[64000:]])
    rgb = image.convert("RGB").tobytes()
    assert sha256(rgb).hexdigest() == metadata["rgb_sha256"], name
    with Image.open(directory / metadata["file"]) as png:
        assert png.size == (320, 200) and png.convert("RGB").tobytes() == rgb, png.filename
    palette = raw[64000 + 192 * 3:64000 + 224 * 3]
    assert metadata["red_only"] == (not any(palette[1::3] + palette[2::3])), name


def load_case(name):
    directory = HERE / name
    report = json.loads((directory / "report.json").read_text())
    assert report["status"] == {"dosbox_exit": 0, "dos_child_exit": 0, "illegal_access": False}, name
    data = {file: read_raw(directory, file) for file in TRACE_NAMES}
    assert {file: sha256(raw).hexdigest() for file, raw in data.items()} == report["raw_sha256"], name
    result = observations(*data.values())
    assert result == report["observations"], name
    for image, metadata in report["images"].items():
        verify_image(directory, image, metadata)
    return result, report["images"], data


def verify_start(dispatch, owner):
    before, after = (dispatch[key] for key in ("before", "after"))
    assert before["selector"] == 4 and after["selector"] == -1
    assert before["flags"] & REQUEST and not after["flags"] & REQUEST
    assert before["owner"] is None and after["owner"] == dispatch["slot"] == owner
    assert after["time_left"] == 120 and before["first_object"] == after["first_object"] == 0xFFFF


def verify_episode(episode, owner):
    assert episode["owner"] == owner and 0 < episode["first_ticks"] < 120
    assert set(episode["ever_ramp_slots"]) == ALL_SLOTS - {owner}
    assert episode["first_ramp_slots"] == list(range(owner + 1, 8))
    assert {slot for slot, frame in enumerate(episode["first_ascending"]) if frame is not None} == ALL_SLOTS - {owner}
    assert episode["released_frame"] > episode["first_frame"] and episode["released_ticks"] <= 0
    assert max(episode["camera_offset_range"]) > 0


def verify_empty_and_seven():
    for name, actor, selector in (("empty", 0, -1), ("player-seven", 0, 7), ("ai-seven", 3, 7)):
        result, images, data = load_case(name)
        assert not result["episodes"], name
        dispatch, = result["dispatches"]
        before, after = dispatch["before"], dispatch["after"]
        assert dispatch["slot"] == actor and before["selector"] == selector and after["selector"] == -1, name
        assert before["flags"] & REQUEST and not after["flags"] & REQUEST, name
        assert before["first_object"] == after["first_object"] == 0xFFFF, name
        assert before["owner"] is after["owner"] is None and before["time_left"] == after["time_left"] == -1, name
        assert before["boost"] == after["boost"] and before["protection"] == after["protection"], name
        if actor == 0 and selector == 7:
            assert (after["item_sound"], after["item_pitch"]) == (0x33, 0x116), name
        else:
            assert after["item_sound"] == before["item_sound"] and after["item_pitch"] == before["item_pitch"], name
        assert not images["use"]["red_only"], name
        assert all(camera == 0 for _, _, _, camera in VIDEO.iter_unpack(data["RAREVID.OUT"])), name


def verify_four():
    for name, owner in (("player-four", 0), ("ai-four", 3)):
        result, images, data = load_case(name)
        dispatch, = result["dispatches"]
        episode, = result["episodes"]
        verify_start(dispatch, owner)
        verify_episode(episode, owner)
        assert images["active"]["red_only"] and not images["before"]["red_only"], name
        assert not images["tail"]["red_only"] and not images["after"]["red_only"], name
        video = list(VIDEO.iter_unpack(data["RAREVID.OUT"]))
        frames = {row["frame"]: row for row in parse(data["BONUS.OUT"])}
        for frame, packed, _, camera in video:
            row = frames[frame]
            assert packed & 0xFFFF == row["schedule_slot"] and signed_word(packed >> 16) == row["schedule_ticks"], name
            if frame >= episode["released_frame"]:
                assert camera == 0, name

    name = "airborne"
    result, _, _ = load_case(name)
    early, ready = result["dispatches"]
    assert early["before"]["flags"] & AIR and early["after"]["selector"] == 4, name
    assert early["after"]["owner"] is None and not early["after"]["flags"] & REQUEST, name
    assert early["after"]["item_sound"] == 0x33 and not ready["before"]["flags"] & AIR, name
    verify_start(ready, 0)
    verify_episode(result["episodes"][0], 0)

    name = "occupied"
    result, images, data = load_case(name)
    first, blocked, retry = result["dispatches"]
    one, two = result["episodes"]
    verify_start(first, 0)
    verify_start(retry, 3)
    verify_episode(one, 0)
    verify_episode(two, 3)
    assert first["frame"] == blocked["frame"] < one["released_frame"] < retry["frame"], name
    assert blocked["slot"] == 3 and not blocked["before"]["flags"] & AIR, name
    assert blocked["before"]["owner"] == blocked["after"]["owner"] == 0 and blocked["after"]["selector"] == 4, name
    assert not any(d["slot"] == 3 and blocked["frame"] < d["frame"] < retry["frame"] for d in result["dispatches"]), name
    assert not images["active"]["red_only"] and result["image_video_state"]["active"]["color_mode"] < 0, name
    assert not images["tail"]["red_only"] and result["image_video_state"]["tail"]["color_mode"] >= 0, name
    assert 0 < result["image_video_state"]["tail"]["time_left"] < 16, name


def verify_origins():
    audit = json.loads((HERE / "stock-origins.json").read_text())
    assert set(audit) == {"ROAD.EXE", "ROLLING.EXE"}
    for name, result in audit.items():
        assert all(result["original_and_wav_regions_equal"].values()), name
        assert all(t["selector"] == -1 for t in result["templates"]), name
        assert {value for table in result["tables"].values() for value in table["entries"]} == {0, 1, 2, 3, 5, 6}, name
        assert all(len(fixups) == 1 for fixups in result["rare_handler_fixup_sources"].values()), name
        assert not result["rare_handler_rel32_candidates"] and not result["absolute_selector_fixup_sources"], name
        assert len(result["explicit_mov_candidates"]) == 5, name


if __name__ == "__main__":
    verify_empty_and_seven()
    verify_four()
    verify_origins()
    print("Verified 7 DOSBox cases, selector 4/7 vehicle and video effects, and the ROAD/ROLLING source audit.")
