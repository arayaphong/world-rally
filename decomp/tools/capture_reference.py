#!/usr/bin/env python3
"""Capture the patched DOS reference through the Scotland race-ready frame."""

import argparse
import json
from pathlib import Path
import re
import struct
import subprocess
import sys
import zlib


sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from verify_runner import (
    byte_hash, check_bigi_output, check_event_order, check_scene_state, expected_mono_pcm,
    verify_x11, write_capture_wav,
)


def framebuffer_hash(path):
    data = path.read_bytes()
    width, height = struct.unpack_from(">II", data, 16)
    idat_bytes, chunk = struct.unpack_from(">I4s", data, 33)
    if (width, height, chunk) != (320, 200, b"IDAT"):
        raise ValueError(f"unexpected framebuffer PNG format: {path}")
    # RunnerWindow.save_frame writes RGB24 with one IDAT and unfiltered scanlines.
    rows = zlib.decompress(data[41:41 + idat_bytes])
    stride = width * 3 + 1
    if len(rows) != height * stride or any(rows[::stride]):
        raise ValueError(f"unexpected framebuffer scanlines: {path}")
    return f"{byte_hash(b''.join(rows[i + 1:i + stride] for i in range(0, len(rows), stride))):08x}"


def capture(game, output):
    roots = subprocess.run([game / "run.sh", "--step", "1.2"], check=True, text=True,
                           stdout=subprocess.PIPE, timeout=10).stdout
    (output / "rally-roots.trace").write_text(roots)
    trace = verify_x11(
        None, game, "3.10", installed_command=[game / "run.sh", "--step", "3.10"],
        opening_frames=(("0", output / "microprose.png"), ("4544", output / "team17.png")),
        menu_frame=output / "start-menu.png", road_ready_frame=output / "scotland-ready.png",
    )
    (output / "boot-to-scotland.trace").write_text(trace)
    check_event_order(
        trace,
        r"parent_child_status=ah=0 al=0 cf=0",
        r"parent_fade_status=ah=0 al=0 cf=0",
        r"parent_split_status=ah=0 al=0 cf=0",
        r"parent_bigi_status=ah=0 al=0 cf=0",
        r"menu_activate=selected=0",
        r"parent_start_status=ah=0 al=0 cf=0",
        r"intro2_confirm=cup", r"intro2_confirm=driver", r"intro2_name_chars=3",
        r"parent_intro2_status=ah=0 al=0 cf=0",
        r"parent_boink_status=ah=0 al=0 cf=0",
        r"road_read=path=wrf/MAP/LEVEL00\.MAP .*",
        r"road_ready=.*", r"x11_road_presented=1",
    )
    shared = {name: check_scene_state(trace, name) for name in ("start", "intro2", "boink")}
    intro = shared["intro2"]
    if intro[0xc0:0xc3] != b"aaa" or struct.unpack_from("<I", intro, 0xc7)[0] != 0xffffffff:
        raise ValueError("INTRO2 did not pass AAA and the Scotland circuit selection")

    wav = game / "wrf/MUSIC/TRACK19.WAV"
    bigi_frames, transferred, sample_hash = check_bigi_output(trace, wav)
    write_capture_wav(output / "bigi-expected-mono.wav", expected_mono_pcm(wav, 22222, 1024), 22222, 1)
    menu_hash = framebuffer_hash(output / "start-menu.png")
    road_hash = framebuffer_hash(output / "scotland-ready.png")
    if (not re.search(rf"^start_rgb=background=\w+ frame={menu_hash}$", trace, re.MULTILINE)
            or not re.search(rf"^road_ready=.* rgb={road_hash}$", trace, re.MULTILINE)):
        raise ValueError("X11 images did not match the exact guest checkpoints")
    report = {
        "game": "World Rally Fever",
        "exec_order": re.findall(r"^exec_path=(.+)$", trace, re.MULTILINE),
        "shared_state_219_bytes": {name: state.hex() for name, state in shared.items()},
        "selection": {"cup": "Rookie", "driver": "default", "name": "AAA", "circuit": "Scotland"},
        "framebuffer_rgb_fnv1a32": {"start-menu.png": menu_hash, "scotland-ready.png": road_hash},
        "opening_pcm": {"source": "wrf/MUSIC/TRACK19.WAV", "dma_channel": 1, "rate": 22222,
                        "transferred_bytes": int(transferred), "sample_bytes": 1024,
                        "sample_fnv1a32": sample_hash, "bigi_frame_fnv1a32": bigi_frames,
                        "expected_wav": "bigi-expected-mono.wav"},
        "road_ready": re.search(r"^road_ready=(.+)$", trace, re.MULTILINE)[1],
    }
    (output / "reference.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"Recorded {len(report['exec_order'])} EXEC requests and the Scotland race-ready frame")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="freshly prepared game root")
    parser.add_argument("output", type=Path, help="new directory for the reference evidence")
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    capture(args.game.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
