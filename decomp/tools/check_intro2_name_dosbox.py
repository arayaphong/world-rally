#!/usr/bin/env python3
"""Compare the actual INTRO2 name controller in DOSBox with a fixed input replay."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road, status_batch
from le_image import load_le


FRAME_CALL = 0x2c834
REFERENCE_FRAME = 0x2cc0b
SNAPSHOT = struct.Struct("<4B6I2B3H3s3s2B")
INPUT = struct.Struct("<3H")
RIGHT, LEFT, ENTER, SPACE = (1, 2, 4, 8)
ANALOG_RIGHT, ANALOG_LEFT, ANALOG_BUTTON = (2, 1, 0x10)
GRIP_RIGHT, GRIP_LEFT, GRIP_BUTTON = (1 << 9, 1 << 8, 1 << 7)
ROUTES = {
    0: ("keyboard", 19, b"bcd"),
    1: ("wrap-and-priority", 15, b"aaa"),
    2: ("analog-joystick", 9, b"b?a"),
    3: ("grip-and-analog", 13, b"b?b"),
}


def input_replay():
    directions_and_enter = RIGHT | LEFT | ENTER
    keyboard = (RIGHT, RIGHT, 0, ENTER, ENTER, 0, RIGHT, 0, RIGHT, 0, SPACE, 0,
                RIGHT, 0, RIGHT, 0, RIGHT, 0, ENTER)
    wrap = (LEFT, LEFT, 0, RIGHT, 0, RIGHT, 0, LEFT, 0, directions_and_enter,
            directions_and_enter, 0, ENTER, 0, ENTER)
    analog = (ANALOG_RIGHT, ANALOG_BUTTON, ANALOG_BUTTON, 0, ANALOG_LEFT, 0,
              ANALOG_BUTTON, 0, ANALOG_BUTTON)
    grip = [(0, 0, keys) for keys in (GRIP_LEFT | GRIP_BUTTON, GRIP_RIGHT, GRIP_RIGHT, 0,
                                     GRIP_BUTTON, 0, GRIP_LEFT, 0, GRIP_BUTTON, 0)]
    grip.extend(((0, ANALOG_RIGHT, 0), (0, 0, 0), (0, 0, GRIP_BUTTON)))
    routes = ([(key, 0, 0) for key in keyboard], [(key, 0, 0) for key in wrap],
              [(0, value, 0) for value in analog], grip)
    replay = bytearray()
    for id_, frames in enumerate(routes):
        replay.extend((id_, len(frames)))
        replay.extend(b"".join(INPUT.pack(*frame) for frame in frames))
    return replay


def run(binary, dosbox, directory, minimum_payload):
    directory.mkdir()
    layout = load_le(binary)
    if layout.image[FRAME_CALL] != 0xe8:
        raise ValueError("Expected the normal CALL to the INTRO2 name controller")
    frame = FRAME_CALL + 5 + struct.unpack_from("<i", layout.image, FRAME_CALL + 1)[0]
    if minimum_payload is None:
        if frame != REFERENCE_FRAME:
            raise ValueError("Unexpected reference name-controller destination")
    elif not minimum_payload <= frame < layout.file_backed_bytes:
        raise ValueError("Candidate does not invoke the appended name controller")

    wrapper, probe = directory / "wrapper.o", directory / "probe.o"
    subprocess.run(["as", "--32", "-o", wrapper, TESTS / "intro2_name_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "intro2_name_probe.c", "-o", probe],
                   check=True)
    payload, symbols = link_payload(directory, [wrapper, probe], layout.file_backed_bytes, "test_name",
                                    {"name_initialization": 0x2cb90, "name_frame": frame})
    at = layout.data_file_offset
    entry = layout.entry_offset
    patched, _ = patch_road(binary, layout, [
        (at + entry, branch(b"\xe9", entry, 0x22ebd), branch(b"\xe9", entry, symbols["test_name"])),
        # Isolate state and input. Menu captures validate actual rendering in another replay.
        (at + 0x2c890, "60", "c3"),
        (at + 0x4a481, "600fb6d28bea", branch(b"\xe9", 0x4a481, symbols["probe_name_sound"]) + "90"),
    ])
    probe_image, _ = append_payload(patched, payload)
    (directory / "CHECK.EXE").write_bytes(probe_image)
    (directory / "NAME.IN").write_bytes(input_replay())
    (directory / "RUN.BAT").write_bytes(status_batch("CHECK.EXE"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (directory / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=directory, stdout=log, stderr=log,
                       env=env, timeout=30, check=True)
    if int((directory / "STATUS.TXT").read_text()):
        raise ValueError(f"INTRO2 name probe failed in {directory}")
    return (directory / "NAME.OUT").read_bytes(), {
        "exe_sha256": sha256(binary).hexdigest(), "probe_sha256": sha256(probe_image).hexdigest(),
        "name_controller": hex(frame),
    }


def verify(trace):
    expected_frames = sum(count for _, count, _ in ROUTES.values())
    if len(trace) != expected_frames * SNAPSHOT.size:
        raise ValueError("Incomplete INTRO2 name probe output")
    reports = {}
    for row in SNAPSHOT.iter_unpack(trace):
        (route, index, complete, active, position, cursor, right, left, confirm,
         sounds, channel, effect, period, parameter, reserved, draft, shared, before, after) = row
        name, count, expected = ROUTES[route]
        frames = reports.setdefault(name, [])
        if index != len(frames) or not 0 <= index < count or not active:
            raise ValueError(f"Unexpected name-stage observation: {name}/{index}")
        if not 0 <= cursor < 41 or not set((right, left, confirm)) <= {0, 1}:
            raise ValueError(f"Invalid cursor or latches: {name}/{index}")
        if (before, after) != (0x6d, 0x9b):
            raise ValueError("Initials commit overwrote an adjacent shared-state byte")
        if sounds and (channel, period, parameter, reserved) != (3, 0x154, 0, 0):
            raise ValueError(f"Sound feedback ABI differs: {name}/{index}")
        if sounds and effect not in (0x25, 0x26):
            raise ValueError(f"Unexpected name effect: {name}/{index}")
        if index == count - 1:
            if (complete, position, shared, draft) != (1, 3, expected, expected):
                raise ValueError(f"Name did not commit as expected: {row}")
        elif complete or position >= 3 or shared != b"___":
            raise ValueError(f"Name committed before three characters: {name}/{index}")
        frames.append({"position": position, "cursor": cursor, "latches": [right, left, confirm],
                       "draft": draft.decode("ascii"), "shared": shared.decode("ascii"),
                       "complete": bool(complete), "effects": sounds, "latest_effect": effect})
    wrap = reports["wrap-and-priority"]
    keyboard = reports["keyboard"]
    if (wrap[0]["draft"], wrap[7]["draft"], wrap[9]["position"], wrap[10]["position"]) != (
            "?--", "?--", 0, 1):
        raise ValueError("Name wrap or simultaneous-input arbitration differs")
    if keyboard[1]["effects"] != 1 or keyboard[4]["position"] != 1:
        raise ValueError("Held keys did not debounce")
    if reports["grip-and-analog"][0]["effects"]:
        raise ValueError("A GrIP status different from 1 enabled GrIP input")
    return reports


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference, candidate = args.reference.read_bytes(), args.candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared INTRO2 reference")
    output = args.output.resolve()
    output.mkdir(parents=True)
    original, left = run(reference, args.dosbox.resolve(), output / "reference", None)
    observed, right = run(candidate, args.dosbox.resolve(), output / "candidate",
                          load_le(reference).file_backed_bytes)
    if original != observed:
        index = next((i for i, (a, b) in enumerate(zip(original, observed)) if a != b),
                     min(len(original), len(observed)))
        raise ValueError(f"INTRO2 name controller first mismatch at trace byte {index}")
    routes = verify(original)
    report = {
        "dosbox_sha256": sha256(args.dosbox.read_bytes()).hexdigest(),
        "reference": left, "candidate": right, "snapshot_bytes": SNAPSHOT.size,
        "trace_bytes": len(original), "trace_sha256": sha256(original).hexdigest(), "routes": routes,
    }
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS INTRO2 name controller: {len(original) // SNAPSHOT.size} frames and four input routes")


if __name__ == "__main__":
    main()
