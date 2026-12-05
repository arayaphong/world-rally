#!/usr/bin/env python3
"""Compare complete BOINK video and audio through the playable Scotland checkpoint."""

import argparse
from filecmp import cmp
from hashlib import sha256
import json
from pathlib import Path
import re
from shutil import copyfile
import struct
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_boink import BOINK, build
from check_split_game import frame_pixels
from patch_scene_copy import C_COPY, ORIGINAL_COPY
from scene_capture import full_timing
from verify_runner import (
    BOINK_FILES, INTRO2_FILES, ROAD_ASSETS, ROAD_MAP, byte_hash, check_event_order,
    check_prerace_reads, check_scene_state, copy_scene_fixture, start_fixture, verify_x11,
)

BOINK_PATH = r"C:\WorldRal\go\boink.exe"
ROAD_PATH = r"C:\WorldRal\road.exe"
RATE = 22_222


def run_case(runner, source, work, output, candidate, alsa):
    program, _ = start_fixture(source, work)
    copy_scene_fixture(source, work, "INTRO2", INTRO2_FILES, "TRACK12")
    copy_scene_fixture(source, work, "BOINK", BOINK_FILES, "TRACK15")
    for name in ROAD_ASSETS:
        target = work / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(source / name, target)
    if candidate:
        copyfile(candidate, work / BOINK)

    output.mkdir()
    video = output / "boink-video.bin"
    pcm = output / "boink-full.u8"
    ready = output / "scotland-ready.ppm"
    env = {"WRF_BOINK_VIDEO": str(video), "WRF_BOINK_PCM": str(pcm), "WRF_ROAD_READY_FRAME": str(ready)}
    if alsa:
        config = output / "alsa-null.conf"
        config.write_text("pcm.!default { type null }\n")
        env.update(ALSA_CONFIG_PATH=str(config), WRF_BOINK_PLAYBACK="1")
    trace = verify_x11(runner, work, "3.8", installed_command=[runner, "--step", "3.8", program / "RALLY.EXE"],
                       extra_env=env)
    (output / "startup.trace").write_text(trace)
    check_event_order(trace, r"intro2_exit_at=\w+:\w+ ah=4c al=0", r"parent_intro2_status=ah=0 al=0 cf=0",
                      re.escape(f"exec_path={BOINK_PATH}"), r"boink_exit_at=\w+:\w+ ah=4c al=0",
                      r"boink_video_end=tick=\d+ samples=\d+", r"parent_boink_status=ah=0 al=0 cf=0",
                      re.escape(f"exec_path={ROAD_PATH}"), r"road_circuit=ffffffff",
                      r"road_read=path=wrf/MAP/LEVEL00\.MAP .*", r"road_checkpoint=ready object_offset=22af0")
    state = check_scene_state(trace, "boink")
    if state != check_scene_state(trace, "intro2") or state[0xc0:0xc3] != b"aaa":
        raise ValueError("BOINK did not carry the Rookie selection and player unchanged into ROAD")
    road_trace = trace.split(f"exec_path={ROAD_PATH}\n", 1)[1]
    incoming = re.search(r"^child_state_vga=([0-9a-f]{438})$", road_trace, re.MULTILINE)
    if not incoming or bytes.fromhex(incoming[1]) != state:
        raise ValueError("ROAD did not receive the complete BOINK state on entry")
    check_prerace_reads(trace, work, "boink", BOINK_FILES, "TRACK15")
    boink_trace = trace.split(f"exec_path={BOINK_PATH}\n", 1)[1].split(f"exec_path={ROAD_PATH}\n", 1)[0]
    copy_events = re.findall(r"^boink_copy_c=(in|out)$", boink_trace, re.MULTILINE)
    if copy_events != (["in", "out"] if candidate else []):
        raise ValueError("both BOINK C copy sites must run only in the patched EXE")

    timing = full_timing(boink_trace, video, pcm, scene="boink", minimum_samples=RATE // 2, minimum_frames=8)
    soundtrack = pcm.read_bytes()
    dma = re.search(
        rf"^boink_dma=.* rate={RATE} .* speaker_bytes={len(soundtrack)} .* stopped=([01])$",
        boink_trace, re.MULTILINE,
    )
    mixer = re.search(r"^boink_mixer_irqs=(\d+) work_ticks=(\d+)$", boink_trace, re.MULTILINE)
    if len(set(soundtrack)) < 16 or not dma or not mixer or min(map(int, mixer.groups())) <= 0:
        raise ValueError("expected non-silent BOINK PCM produced by IRQ7")
    if alsa:
        device = (f"alsa_output=device=default format=U8 channels=1 rate={RATE} "
                  f"submitted={len(soundtrack)} accepted={len(soundtrack)} sample_hash={byte_hash(soundtrack):x} "
                  "underruns=0 dropped=0")
        if device not in boink_trace.splitlines():
            raise ValueError("BOINK did not submit the complete stream to the ALSA test device")
    else:
        device = None

    pixels = frame_pixels(ready)
    ready_hash = re.search(r"^road_ready=.* rgb=([0-9a-f]+)$", trace, re.MULTILINE)
    if not ready_hash or int(ready_hash[1], 16) != byte_hash(pixels):
        raise ValueError("Scotland ready framebuffer disagrees with the ROAD checkpoint")
    return {
        "boink_sha256": sha256((work / BOINK).read_bytes()).hexdigest(),
        "timing": timing, "alsa": device, "c_copy_events": copy_events,
        "mixer_interrupts": int(mixer[1]), "dsp_stopped": dma[1] == "1",
        "shared_hex": state.hex(), "circuit": f"{struct.unpack_from('<I', state, 0xc7)[0]:08x}",
        "road_sha256": sha256((program / "ROAD.EXE").read_bytes()).hexdigest(),
        "road_maps": {name: sha256((work / name).read_bytes()).hexdigest() for name in ROAD_MAP},
        "road_ready_rgb_sha256": sha256(pixels).hexdigest(),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--alsa-test", action="store_true", help="verify delivery to an isolated ALSA null device")
    args = parser.parse_args()
    game, runner, candidate, output = (path.resolve() for path in
                                       (args.game_root, args.runner, args.candidate, args.output))
    expected, offsets = build((game / BOINK).read_bytes())
    if candidate.read_bytes() != expected:
        parser.error("candidate must match the locally built BOINK copy patch")
    output.mkdir(parents=True)
    report = {}
    with TemporaryDirectory(prefix="wrf-boink-") as directory:
        for name, executable in (("reference", None), ("candidate", candidate)):
            report[name] = run_case(runner, game, Path(directory) / name, output / name, executable, args.alsa_test)

    report["patches"] = [{"offset": offset, "before_hex": ORIGINAL_COPY.hex(), "after_hex": C_COPY.hex()}
                         for offset in offsets]
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    for field in ("timing", "alsa", "mixer_interrupts", "dsp_stopped", "shared_hex", "circuit",
                  "road_sha256", "road_maps", "road_ready_rgb_sha256"):
        if report["reference"][field] != report["candidate"][field]:
            raise ValueError(f"reference and patched BOINK differ at {field}")
    for name in ("boink-video.bin", "boink-full.u8", "scotland-ready.ppm"):
        if not cmp(output / "reference" / name, output / "candidate" / name, shallow=False):
            raise ValueError(f"reference and patched BOINK differ at {name}")
    print("PASS: complete BOINK VGA/DMA match and ROAD loaded Scotland to the ready framebuffer")


if __name__ == "__main__":
    main()
