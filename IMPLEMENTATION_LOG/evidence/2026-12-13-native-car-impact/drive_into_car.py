#!/usr/bin/env python3
"""Catch up to a car in native Scotland and verify the impact image and recorded sound."""
import argparse
import json
from pathlib import Path
import shutil
import struct
import sys
from tempfile import TemporaryDirectory
import time

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "scripts"))
from verify_native_routes import REFERENCE, launch, require


def crash_template(path):
    mod = path.read_bytes()
    orders = mod[952:952 + mod[950]]
    start = 1084 + (1 + max(orders)) * 1024
    for index in range(10):
        record = mod[20 + 30 * index:50 + 30 * index]
        size = 2 * struct.unpack_from(">H", record, 22)[0]
        if index == 9:
            require(record[:22].rstrip(b"\0") == b"Crash other car", "unexpected MOD instrument")
            sample = np.frombuffer(mod[start:start + size], dtype=np.int8)
            count = (len(sample) * 22222 + 8447) // 8448
            return sample[np.arange(count) * 8448 // 22222].astype(float)
        start += size


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True)
    state_path = REFERENCE / "scotland/candidate-observed.json"
    state = json.loads(state_path.read_text())["handoff"][-1]["state_hex"]
    with TemporaryDirectory(prefix="rally-car-impact-") as temp:
        work = Path(temp)
        install = work / "game"
        shutil.copytree(args.install, install, symlinks=True)
        setup = install / "WorldRal/SETUP/SETUP.CFG"
        config = bytearray(setup.read_bytes())
        config[1], config[10], config[11] = 1, 0, 1  # Keep the effects audible and turn down CD music.
        setup.write_bytes(config)
        checkpoint = work / "scotland.bin"
        checkpoint.write_bytes(bytes.fromhex(state))
        template = crash_template(install / "wrf/SPL/ENGLAND.MOD")
        with launch(install, work, output, "rear-end", "--scotland", checkpoint) as game:
            game.wait(r"^road_green$")
            game.window.key("Up", True)
            contact = game.wait(r"^road_contact tick=(\d+) object=(0x200[0-7]) "
                                r"distance=[\d.]+ lateral=[-\d.]+ speed=(\d+)->(\d+)$", timeout=18)
            playback = game.wait(r"^native_effect=10 sample=(\d+)$")
            hit = game.wait(r"^road_car_impact tick=(\d+) x=(-?\d+) y=(-?\d+) visible=1$")
            require(hit[1] == contact[1], "sound and picture did not start on the collision tick")
            time.sleep(.025)
            frame = output / "rear-end.png"
            game.frame(frame)
            game.window.key("Up", False)
            time.sleep(.25)
            game.tap("Escape")
            game.wait(r"^road_pause active=1$")
            game.tap("Up")
            game.tap("Return")
            game.wait(r"^road_quit transition=1$")
            game.wait(r"^native_start_selection=0$")
            game.exit_menu()

    pcm = np.fromfile(output / "rear-end.u8", dtype=np.uint8).astype(float)
    offset = int(playback[1])
    score = float(np.corrcoef(pcm[offset:offset + len(template)], template)[0, 1])
    require(score > .35, f"instrument 10 waveform missing from captured audio, correlation={score}")
    with Image.open(frame) as image:
        require(image.size == (320, 200), "unexpected impact framebuffer size")
    tick, opponent, before, after = contact.groups()
    require(int(after) < int(before), "rear-end contact did not reduce the trailing car's speed")
    report = {"tick": int(tick), "opponent": opponent,
              "speed_before": int(before), "speed_after": int(after),
              "impact": {"frame": frame.name, "x": int(hit[2]), "y": int(hit[3])},
              "audio": {"instrument": 10, "offset": offset, "matched_samples": len(template),
                        "correlation": round(score, 4)}, "quit_to_menu_and_exit": True}
    (output / "rear-end.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
