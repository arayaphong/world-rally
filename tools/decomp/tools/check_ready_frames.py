#!/usr/bin/env python3
"""Check raw RGB frames in a paired DOSBox Scotland recording."""

import argparse
from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path
import subprocess

from PIL import Image


WIDTH, HEIGHT = 320, 200
FRAME_BYTES = WIDTH * HEIGHT * 3


def ready_frames(video, hud, *, full_capture=False):
    stream, = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
        "stream=width,height,avg_frame_rate,nb_frames", "-of", "json", video
    ]))["streams"]
    if (stream["width"], stream["height"]) != (WIDTH, HEIGHT):
        raise ValueError(f"Unexpected VGA dimensions in {video}")
    rate = Fraction(stream["avg_frame_rate"])
    first = 0 if full_capture else max(0, int(stream["nb_frames"]) - int(8 * rate))
    command = ["ffmpeg", "-v", "error", "-i", video, "-map", "0:v:0", "-vf",
               f"select=gte(n\\,{first})", "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    matches = {}
    with subprocess.Popen(command, stdout=subprocess.PIPE) as pipe:
        frame = first
        while pixels := pipe.stdout.read(FRAME_BYTES):
            if len(pixels) != FRAME_BYTES:
                raise ValueError(f"Truncated RGB frame in {video}")
            if pixels.startswith(hud):
                digest = sha256(pixels).hexdigest()
                matches.setdefault(digest, (frame, float(frame / rate), pixels))
            frame += 1
        if pipe.wait() != 0:
            raise RuntimeError(f"ffmpeg could not read {video}")
    return matches


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("handoff_output", type=Path)
    parser.add_argument("--template", type=Path, default=Path(__file__).resolve().parents[1] / "tests/fixtures/scotland-ready.png")
    parser.add_argument("--full-capture", action="store_true", help="also search the earlier part of a driving capture")
    args = parser.parse_args()
    work = args.handoff_output
    report = json.loads((work / "comparison.json").read_text())
    with Image.open(args.template) as template:
        if template.size != (WIDTH, HEIGHT):
            parser.error("expected a 320×200 Scotland ready template")
        expected = template.convert("RGB").tobytes()
    # The top of the frame has the Scotland race HUD with zero elapsed time.
    hud = expected[:WIDTH * 48 * 3]
    choices = {}
    for variant in ("reference", "rebuilt"):
        case = report[variant]
        video = work / case.get("directory", variant) / case["dosbox_avi"][0]
        choices[variant] = ready_frames(video, hud, full_capture=args.full_capture)
    shared = choices["reference"].keys() & choices["rebuilt"].keys()
    target = sha256(expected).hexdigest()
    if not shared:
        raise SystemExit("DOSBox AVIs had no identical RGB frame with the Scotland ready HUD")
    if target not in shared:
        target = min(shared, key=lambda key: choices["reference"][key][0])
    pixels = choices["reference"][target][2]
    Image.frombytes("RGB", (WIDTH, HEIGHT), pixels).save(work / "scotland-ready.png")
    evidence = {variant: dict(zip(("frame_index", "video_seconds"), frames[target][:2]))
                for variant, frames in choices.items()}
    evidence.update(rgb_sha256=target, common_frames_with_selected_hud=len(shared), width=WIDTH, height=HEIGHT)
    (work / "ready-compare.json").write_text(json.dumps(evidence, indent=2) + "\n")
    print(f"PASS: DOSBox showed the same Scotland ready frame, RGB sha256={target}")


if __name__ == "__main__":
    main()
