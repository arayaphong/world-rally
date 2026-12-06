#!/usr/bin/env python3
"""Record Scotland loading and keyboard input with the prepared ROAD.EXE."""

import argparse
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from math import sqrt
from pathlib import Path
import re
import subprocess
import sys
from time import sleep

from PIL import Image

from check_boink_dosbox_handoff import ROAD_MUSIC, run


sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from runner_x11 import RunnerWindow

COURSE_ASSETS = tuple(f"wrf/MAP/LEVEL00.{extension}" for extension in ("COD", "POS", "OBJ"))
CAPTURE_SECONDS = 24
COUNTDOWN_WAIT = 8
THROTTLE_HOLD = 7


def hold_throttle(dosbox_pid):
    # Direct the event to this fixture's window without changing keyboard focus.
    clients = subprocess.check_output(["xprop", "-root", "_NET_CLIENT_LIST"], text=True)
    for xid in re.findall(r"0x[0-9a-fA-F]+", clients):
        owner = subprocess.run(["xprop", "-id", xid, "_NET_WM_PID"], capture_output=True, text=True)
        if owner.stdout.strip() != f"_NET_WM_PID(CARDINAL) = {dosbox_pid}":
            continue
        sleep(COUNTDOWN_WAIT)
        with RunnerWindow(int(xid, 16)) as window:
            window.key("KP_Up", True)
            try:
                sleep(THROTTLE_HOLD)
            finally:
                window.key("KP_Up", False)
        return
    raise RuntimeError(f"No X11 window belongs to DOSBox PID {dosbox_pid}")


def frame_and_audio(work, observation):
    capture, = observation["dosbox_avi"]
    video = work / capture
    ffmpeg = ["ffmpeg", "-nostdin", "-v", "error", "-i", video]
    # Use the music-read time to sample near the end of the driving sequence.
    requested = observation["asset_events_elapsed_seconds"][ROAD_MUSIC]["read"] + 16
    frame = work / "scotland-driving.png"
    subprocess.run([*ffmpeg, "-ss", str(requested), "-map", "0:v:0",
                    "-frames:v", "1", frame], check=True)
    with Image.open(frame) as image:
        rgb = image.convert("RGB")
        if rgb.size != (320, 200):
            raise ValueError(f"Expected 320x200 VGA capture in {video}")
        frame_hash = sha256(rgb.tobytes()).hexdigest()
        speed_hash = sha256(rgb.crop((247, 175, 294, 192)).tobytes()).hexdigest()
        lap_hash = sha256(rgb.crop((19, 84, 29, 100)).tobytes()).hexdigest()

    pcm = subprocess.check_output([*ffmpeg, "-ss", str(requested - 1), "-t", "2", "-map", "0:a:0",
                                   "-c:a", "pcm_s16le", "-f", "s16le", "-"])
    samples = array("h", pcm)
    if sys.byteorder == "big":
        samples.byteswap()
    if not samples:
        raise ValueError(f"No PCM at the Scotland checkpoint in {video}")
    return {
        "sample_seconds_from_capture_start": requested,
        "frame_rgb_sha256": frame_hash,
        "speed_display_rgb_sha256": speed_hash,
        "lap_display_rgb_sha256": lap_hash,
        "audio_rms_s16": sqrt(sum(sample * sample for sample in samples) / len(samples)),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("game", "dosbox", "boink", "output"):
        parser.add_argument(argument, type=Path)
    args = parser.parse_args()
    game, dosbox, boink, output = (getattr(args, arg).resolve() for arg in ("game", "dosbox", "boink", "output"))
    output.mkdir()

    def capture(name, road_input):
        work = output / name
        result = run(game, dosbox, boink, None, work, 80, CAPTURE_SECONDS, 60000,
                     road_assets=COURSE_ASSETS, road_input=road_input)
        return {**result, **frame_and_audio(work, result)}

    variants = {"idle": None, "throttle": hold_throttle}
    with ThreadPoolExecutor(max_workers=2) as workers:
        pending = {name: workers.submit(capture, name, road_input) for name, road_input in variants.items()}
        result = {name: work.result() for name, work in pending.items()}
    report = {
        "dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
        "course_assets": COURSE_ASSETS,
        "throttle": {"x11_keysym": "KP_Up", "seconds_after_music_read": COUNTDOWN_WAIT,
                     "hold_seconds": THROTTLE_HOLD},
        "cases": result,
    }
    path = output / "scotland-baseline.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    for name, observation in result.items():
        if observation["illegal_reads"] or observation["illegal_writes"] or not observation["audio_rms_s16"]:
            raise SystemExit(f"{name}: unexpected DOSBox memory or audio result; see {path}")
    if result["idle"]["lap_display_rgb_sha256"] == result["throttle"]["lap_display_rgb_sha256"]:
        raise SystemExit(f"The expected throttle response was not observed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
