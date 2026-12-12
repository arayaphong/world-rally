#!/usr/bin/env python3
"""Compare the INTRO2 selector and commit entries under identical DOSBox inputs."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from le_image import load_le


# A leading bit in a stimulus address tells the guest to write a byte.
BYTE = 0x80000000
STATE = 0x2ec60
SHORTCUT_BUFFER = 0x2e1e3
SHORTCUT_CAPACITY = 20
OFFSETS = {
    "key_left": BYTE | 0x0c4e, "key_right": BYTE | 0x0c50,
    "key_enter": BYTE | 0x0c1f, "key_space": BYTE | 0x0c3c,
    "joystick": 0x21681, "grip_connected": 0x22010, "grip_buttons": 0x22018,
    "ticks": 0x14820, "songs": 0x4399d, "unlocks": 0x235ae,
    "cup": 0x2dd14, "track": BYTE | 0x2dd12, "cup_target": 0x2dd18,
    "cup_left": 0x2d716, "cup_right": 0x2d71a, "cup_transition": 0x2d71e,
    "cup_latch": 0x2d81b, "cup_confirm": 0x2d81f, "cup_frames": 0x2d823,
    "cup_panel": 0x2d8c8, "cup_motion": 0x2db45,
    "cup_previous_tile": 0x2db4d, "cup_next_tile": 0x2db51,
    "angle": 0x2b414, "target_angle": 0x2b420, "auto_left": 0x25eba,
    "driver_left": 0x2c3f9, "driver_right": 0x2c3fd, "driver_last": 0x25eb6,
    "driver_latch": 0x2c4e6, "driver_confirm": 0x2c4ea, "driver_ticks": 0x2c4ee,
    "race_cup": STATE + 0xc3, "race_track": STATE + 0xc7,
    "scan": BYTE | 0x1481c, "shortcut_tail": 0x2e1fb, "shortcut_latch": 0x2e205,
    **{f"shortcut_buffer{index}": SHORTCUT_BUFFER + 4 * index for index in range(5)},
    **{f"shortcut_flag{index}": 0x2e209 + 4 * index for index in range(5)},
}
OUTPUT_RANGES = (
    (0x2d716, 12), (0x2d81b, 12), (0x2d8c8, 4), (0x2db45, 16), (0x2dd12, 10),
    (0x2c3f9, 8), (0x2c4e6, 12), (0x25eba, 4), (0x2b414, 4), (0x2b420, 4),
    (STATE, 219), (SHORTCUT_BUFFER, 58), (0x235ae, 4),
)
HEAD = struct.Struct("<6I")
RECORD_BYTES = HEAD.size + sum(count for _, count in OUTPUT_RANGES)
ENTRY_POINTS = {
    "cup_move": 0x2d5a7, "cup_accept": 0x2d722, "driver_move": 0x2c198,
    "driver_accept": 0x2c401, "cup_write": 0x2df35, "driver_write": 0x2c861,
    "shortcut_input": 0x2df66,
}


def case(name, entry, checks, **inputs):
    return name, entry, inputs, checks


CASES = (
    case("cup_idle", "cup_move", {"sound_calls": 0}),
    case("cup_left_wrap", "cup_move", {"cup_target": 3, "cup_left": 1, "sound_sample": 0x25}, key_left=0x80),
    case("cup_right_wrap", "cup_move", {"cup_target": 0, "cup_right": 1}, cup=3, key_right=0x80),
    case("cup_left_priority", "cup_move", {"cup_target": 0, "cup_left": 1, "cup_right": 0},
         cup=1, key_left=0x80, key_right=0x80),
    case("cup_grip_right", "cup_move", {"cup_target": 2, "cup_right": 1},
         cup=1, grip_connected=1, grip_buttons=0x200),
    case("cup_joystick_fallback", "cup_move", {"cup_target": 1, "cup_right": 1},
         grip_connected=1, joystick=2),
    case("cup_moving", "cup_move", {"cup_target": 17, "sound_calls": 0},
         cup_left=1, cup_target=17, key_right=0x80),
    case("cup_confirmed_stop", "cup_move", {"cup_target": 17, "sound_calls": 0},
         cup_target=17, cup_confirm=2, key_right=0x80),
    case("cup_locked", "cup_accept", {"result": 3, "cup_confirm": 0}, cup=3, unlocks=3, key_enter=0x80),
    case("cup_three_unlocks", "cup_accept", {"result": 3, "cup_confirm": 1, "cup_frames": 24},
         cup=3, unlocks=7, key_enter=0x80),
    case("cup_pro_unlock", "cup_accept", {"cup_confirm": 1, "cup_frames": 9, "sound_sample": 0x26},
         cup=3, unlocks=8, key_space=0x80, ticks=5),
    case("cup_accept_while_moving", "cup_accept", {"cup_confirm": 0, "sound_calls": 0},
         cup_right=1, key_enter=0x80),
    case("cup_one_frame_left", "cup_accept", {"cup_confirm": 2, "cup_frames": 0, "cup_panel": 2},
         cup_confirm=1, cup_frames=1),
    case("cup_repeat_ignored", "cup_accept", {"cup_frames": 3, "sound_calls": 0},
         cup_latch=1, cup_confirm=1, cup_frames=4, key_enter=0x80),
    case("cup_grip_accept", "cup_accept", {"cup_confirm": 1, "sound_sample": 0x26},
         grip_connected=1, grip_buttons=1),
    case("driver_idle", "driver_move", {"angle": 0, "sound_calls": 0}),
    case("driver_left_wrap", "driver_move", {"target_angle": 315, "angle": 356, "driver_left": 1},
         key_left=0x80),
    case("driver_right_wrap", "driver_move", {"target_angle": 0, "angle": 319, "driver_right": 1},
         angle=315, key_right=0x80),
    case("driver_auto_turn", "driver_move", {"target_angle": 315, "angle": 352, "sound_calls": 0},
         auto_left=3),
    case("driver_auto_final_step", "driver_move", {"angle": 315, "auto_left": 0, "driver_left": 0},
         angle=319, target_angle=315, driver_left=1, auto_left=1),
    case("driver_auto_zero_target", "driver_move", {"angle": 0, "auto_left": 0, "driver_left": 0},
         angle=2, driver_left=1, auto_left=1),
    case("driver_right_zero_target", "driver_move", {"angle": 0, "driver_right": 0},
         angle=359, driver_right=1),
    case("driver_right_final_step", "driver_move", {"angle": 45, "driver_right": 0},
         angle=43, target_angle=45, driver_right=1),
    case("driver_grip_left", "driver_move", {"angle": 176, "target_angle": 135, "sound_sample": 0x25},
         angle=180, grip_connected=1, grip_buttons=0x100),
    case("driver_joystick_right", "driver_move", {"angle": 184, "target_angle": 225}, angle=180, joystick=2),
    case("driver_blocked_after_accept", "driver_move", {"angle": 40, "sound_calls": 0},
         angle=40, driver_confirm=1, key_left=0x80),
    case("driver_confirm_enter", "driver_accept", {"result": 6, "driver_confirm": 1,
                                                  "driver_ticks": 48, "sound_sample": 0x26},
         driver_last=6, key_enter=0x80),
    case("driver_confirm_joystick", "driver_accept", {"driver_confirm": 1, "driver_ticks": 48},
         grip_connected=1, joystick=0x80),
    case("driver_accept_during_auto", "driver_accept", {"driver_confirm": 0, "sound_calls": 0},
         auto_left=2, key_enter=0x80),
    case("driver_confirm_last_tick", "driver_accept", {"driver_confirm": 2, "driver_ticks": 0},
         driver_confirm=1, driver_ticks=1),
    case("driver_accept_after_latch", "driver_accept", {"driver_ticks": 17, "sound_calls": 0},
         driver_confirm=1, driver_ticks=19, driver_latch=1, key_enter=0x80),
    case("rookie_handoff", "cup_write", {"result": 1, "race_cup": 0xfffffffe, "race_track": 0xffffffff}),
    case("other_track_handoff", "cup_write", {"result": 1, "race_cup": 0xfffffffd, "race_track": 0xfffffefc},
         cup=1, track=3),
    case("pro_handoff", "cup_write", {"result": 1, "race_cup": 0xfffffffc, "race_track": 0xfffffcfb},
         cup=3, track=4),
    case("driver_commit", "driver_write", {"result": 0x80000006, "chosen_flags": 0x97}, driver_last=6),
)


def shortcut_cases(reference):
    layout = load_le(reference)
    assert struct.unpack_from("<I", layout.image, 0x2e1f7)[0] == SHORTCUT_CAPACITY
    entries = [case("shortcut_release", "shortcut_input", {"shortcut_latch": 0}, scan=0x80, shortcut_latch=1),
               case("shortcut_make", "shortcut_input", {"shortcut_tail": 1, "shortcut_latch": 1}, scan=3),
               case("shortcut_repeat", "shortcut_input", {"shortcut_tail": 0, "shortcut_latch": 1},
                    scan=3, shortcut_latch=1)]
    for index in range(5):
        pointer, = struct.unpack_from("<I", layout.image, 0x2e21d + 4 * index)
        start = pointer - layout.image_base
        end = layout.image.index(0, start, start + SHORTCUT_CAPACITY)
        token = layout.image[start:end]
        expected = {f"shortcut_flag{index}": 1, "shortcut_tail": 0}
        if index == 4:
            expected["unlocks"] = 7
        else:
            expected["track"] = index
        # Start near the tail of the ring so the token must cross index zero.
        ring = bytearray(SHORTCUT_CAPACITY)
        offset = SHORTCUT_CAPACITY - 2
        for i, scan in enumerate(token[:-1]):
            ring[(offset + i) % SHORTCUT_CAPACITY] = scan
        seed = {f"shortcut_buffer{i}": value for i, value in enumerate(struct.unpack("<5I", ring))}
        latest = (offset + len(token) - 1) % SHORTCUT_CAPACITY
        entries.append(case(f"shortcut_match_{index}", "shortcut_input", expected,
                            scan=token[-1], shortcut_tail=latest, **seed))
        if index == 0:
            entries.append(case("shortcut_wrong_last_key", "shortcut_input",
                                {"shortcut_tail": (latest + 1) % SHORTCUT_CAPACITY, "shortcut_flag0": 0},
                                scan=1, shortcut_tail=latest, **seed))
    assert struct.unpack_from("<I", layout.image, 0x2e21d + 5 * 4)[0] == 0xffffffff
    return entries


def stimuli(cases):
    defaults = dict.fromkeys(OFFSETS, 0)
    defaults.update(ticks=2, songs=4, driver_last=7, race_cup=0xaaaaaaaa, race_track=0x55555555)
    data = bytearray()
    for _, operation, overrides, _ in cases:
        data += struct.pack("<I", tuple(ENTRY_POINTS).index(operation))
        for name, value in (defaults | overrides).items():
            data += struct.pack("<II", OFFSETS[name], value)
        for index in range(8):
            row = STATE + 24 * index
            data += struct.pack("<IIII", row, index, row + 4, 0x91 + index)
        data += struct.pack("<I", 0xffffffff)
    data += struct.pack("<I", 0xffffffff)
    return data


def run(binary, dosbox, work, cases, *, candidate=False):
    work.mkdir()
    layout = load_le(binary)
    (work / "selection-input.bin").write_bytes(stimuli(cases))
    abi = work / "probe.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_selection_probe.S"], cwd=work, check=True)
    code, symbols = link_payload(work, [abi], layout.file_backed_bytes, "probe_selection", ENTRY_POINTS)
    at = layout.entry_offset
    sound = 0x4a481
    shortcut = ENTRY_POINTS["shortcut_input"]
    if candidate:
        if layout.image[shortcut] != 0xe9:
            raise ValueError("INTRO2 candidate does not hook the shortcut handler")
        shortcut += 5 + struct.unpack_from("<i", layout.image, shortcut + 1)[0]
    shortcut_port = shortcut + 1
    patched, _ = patch_road(binary, layout, [
        (layout.data_file_offset + at, branch(b"\xe9", at, 0x22ebd),
         branch(b"\xe9", at, symbols["probe_selection"])),
        (layout.data_file_offset + sound, "600fb6d28bea",
         branch(b"\xe9", sound, symbols["observe_selection_effect"]) + "90"),
        (layout.data_file_offset + shortcut_port, "e460", "9090"),
        (layout.data_file_offset + 0x2e0be, "833d", "61c3"),
    ])
    image, _ = append_payload(patched, code)
    (work / "CHECK.EXE").write_bytes(image)
    (work / "RUN.BAT").write_bytes(
        b"@echo off\r\ncheck\r\nif errorlevel 1 goto end\r\necho OK>STATUS.TXT\r\n:end\r\n")
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=30000",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       cwd=work, stdout=log, stderr=log, env=env, timeout=30, check=True)
    status = work / "STATUS.TXT"
    if not status.exists() or status.read_text().strip() != "OK":
        raise ValueError(f"DOS selector probe failed in {work}")
    return (work / "SELECT.OUT").read_bytes(), sha256(image).hexdigest()


def decode_observation(data, inputs):
    result = dict(zip(("result", "sound_calls", "sound_sample", "sound_period",
                       "sound_parameter", "sound_channel"), HEAD.unpack_from(data)))
    size = HEAD.size
    for start, count in OUTPUT_RANGES:
        for name, offset in OFFSETS.items():
            address = offset & ~BYTE
            width = 1 if offset & BYTE else 4
            if start <= address and address + width <= start + count:
                pos = size + address - start
                result[name] = int.from_bytes(data[pos:pos + width], "little")
        if start == STATE:
            chosen = inputs.get("driver_last", 7)
            result["chosen_flags"] = struct.unpack_from("<I", data, size + chosen * 24 + 4)[0]
        size += count
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = args.reference.read_bytes()
    candidate = args.candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared INTRO2 reference")
    output = args.output.resolve()
    output.mkdir(parents=True)
    dosbox = args.dosbox.resolve()
    cases = (*CASES, *shortcut_cases(reference))
    left, reference_probe = run(reference, dosbox, output / "reference", cases)
    right, candidate_probe = run(candidate, dosbox, output / "candidate", cases, candidate=True)
    if len(left) != len(right) or len(left) != len(cases) * RECORD_BYTES:
        raise ValueError(f"Incomplete selector observations: {len(left)} / {len(right)}")
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": sha256(candidate).hexdigest(),
              "reference_probe_sha256": reference_probe, "candidate_probe_sha256": candidate_probe,
              "dosbox_sha256": sha256(dosbox.read_bytes()).hexdigest(), "compared_bytes": len(left),
              "cases": {}}
    for index, (name, operation, inputs, expected) in enumerate(cases):
        start = index * RECORD_BYTES
        a, b = (dump[start:start + RECORD_BYTES] for dump in (left, right))
        if a != b:
            first = next(pos for pos, (x, y) in enumerate(zip(a, b)) if x != y)
            raise ValueError(f"{name} differs at byte {first}: {a[first]} vs {b[first]}")
        actual = decode_observation(b, inputs)
        if any(actual[key] != value for key, value in expected.items()):
            raise ValueError(f"{name}: expected {expected}, observed {actual}")
        reported_inputs = {k: v for k, v in inputs.items() if k != "scan" and not k.startswith("shortcut_buffer")}
        report["cases"][name] = {"entry": operation, "input_overrides": reported_inputs,
                                 "checked": {key: actual[key] for key in expected},
                                 "sha256": sha256(b).hexdigest()}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS INTRO2 cup, driver and shortcut selection: {len(cases)} pairs and {len(left)} matching bytes")


if __name__ == "__main__":
    main()
