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
from scene_capture import VIDEO_HEADER, VIDEO_PLANE_SIZE, full_timing
from verify_runner import (
    BOINK_FILES, INTRO2_FILES, ROAD_ASSETS, ROAD_MAP, byte_hash, check_event_order,
    check_prerace_reads, check_scene_state, copy_scene_fixture, start_fixture, verify_x11,
)

BOINK_PATH = r"C:\WorldRal\go\boink.exe"
ROAD_PATH = r"C:\WorldRal\road.exe"
RATE = 22_222
FRAME_ALIGNMENT_SAMPLES = RATE // 1000


def run_case(runner, source, work, output, candidate, alsa, *, rebuilt=False, capture_blits=False):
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
    if capture_blits:
        env["WRF_BOINK_BLITS"] = str(output / "boink-blits.bin")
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
    if rebuilt and "boink_rebuild=1" not in boink_trace.splitlines():
        raise ValueError("runner did not use the rebuilt BOINK checkpoint record")
    if copy_events != (["in", "out"] if candidate and not rebuilt else []):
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


def completed_frame_differences(reference, candidate):
    def records(path):
        frames = []
        with path.open("rb") as stream:
            while header := stream.read(VIDEO_HEADER.size):
                tick, sample, mask = VIDEO_HEADER.unpack(header)
                plane = stream.read(VIDEO_PLANE_SIZE)
                if len(plane) != VIDEO_PLANE_SIZE:
                    raise ValueError(f"incomplete BOINK blit capture {path}")
                frames.append((tick, sample, mask, sha256(plane).hexdigest()))
        if not frames:
            raise ValueError(f"empty BOINK blit capture {path}")
        return frames

    original, rebuilt = records(reference), records(candidate)
    same = [a[2:] == b[2:] for a, b in zip(original, rebuilt)]
    return {
        "reference_frames": len(original),
        "candidate_frames": len(rebuilt),
        "frame_matches_in_order": sum(same),
        "first_frame_difference": next((i + 1 for i, equal in enumerate(same) if not equal), None),
        "first_reference_pcm": original[0][1],
        "first_candidate_pcm": rebuilt[0][1],
        "maximum_pcm_frame_skew": max(abs(a[1] - b[1]) for a, b in zip(original, rebuilt)),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--alsa-test", action="store_true", help="verify delivery to an isolated ALSA null device")
    parser.add_argument("--rebuilt", action="store_true", help="verify the full C BOINK executable")
    args = parser.parse_args()
    game, runner, candidate, output = (path.resolve() for path in
                                       (args.game_root, args.runner, args.candidate, args.output))
    if args.rebuilt:
        from build_boink_c import build as build_c
        expected = build_c(game / "WorldRal/SETUP/SETUP.EXE")
        offsets = ()
    else:
        expected, offsets = build((game / BOINK).read_bytes())
    if candidate.read_bytes() != expected:
        parser.error("candidate must match the selected local BOINK build")
    output.mkdir(parents=True)
    report = {}
    with TemporaryDirectory(prefix="wrf-boink-") as directory:
        for name, executable in (("reference", None), ("candidate", candidate)):
            report[name] = run_case(runner, game, Path(directory) / name, output / name,
                                    executable, args.alsa_test, rebuilt=args.rebuilt and name == "candidate",
                                    capture_blits=args.rebuilt)

    report["patches"] = [{"offset": offset, "before_hex": ORIGINAL_COPY.hex(), "after_hex": C_COPY.hex()}
                         for offset in offsets]
    if args.rebuilt:
        report["completed_blits"] = completed_frame_differences(
            output / "reference/boink-blits.bin", output / "candidate/boink-blits.bin")
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    fields = ("alsa", "mixer_interrupts", "dsp_stopped", "shared_hex", "circuit",
              "road_sha256", "road_maps", "road_ready_rgb_sha256")
    differences = [field for field in fields if report["reference"][field] != report["candidate"][field]]
    filenames = ("boink-full.u8", "scotland-ready.ppm")
    if args.rebuilt:
        blits = report["completed_blits"]
        if not (blits["reference_frames"] == blits["candidate_frames"] == blits["frame_matches_in_order"]):
            differences.append("completed VGA blits")
        if blits["maximum_pcm_frame_skew"] > FRAME_ALIGNMENT_SAMPLES:
            differences.append("frame-to-PCM alignment beyond 1 ms")
    else:
        filenames += ("boink-video.bin",)
        if report["reference"]["timing"] != report["candidate"]["timing"]:
            differences.append("timing")
    differences.extend(name for name in filenames
                       if not cmp(output / "reference" / name, output / "candidate" / name, shallow=False))
    if differences:
        raise ValueError(f"reference and candidate BOINK differ at {', '.join(differences)}")
    if args.rebuilt:
        print(f"PASS: {blits['reference_frames']} identical BOINK VGA blits, exact DMA PCM, "
              f"max phase skew {blits['maximum_pcm_frame_skew']} samples, and Scotland ready")
    else:
        print("PASS: complete BOINK VGA/DMA match and ROAD loaded Scotland to the ready framebuffer")


if __name__ == "__main__":
    main()
