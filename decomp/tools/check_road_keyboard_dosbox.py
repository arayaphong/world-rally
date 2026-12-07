#!/usr/bin/env python3
"""Drive Scotland through the C keyboard code and check car motion in DOSBox."""

import argparse
from itertools import groupby
import json
from pathlib import Path
from statistics import median
import struct
import subprocess

from build_rally import build as build_probe
from build_road_car_contact import build as build_car_contact
from build_road_distance import build as build_distance
from build_road_ground import build as build_ground
from build_road_height import build as build_height
from build_road_hud import build as build_hud
from build_road_impact import build as build_impact
from build_road_keyboard import build
from build_road_lap import build as build_lap
from build_road_lateral import build as build_lateral
from build_road_moving import build as build_moving
from build_road_powerup import build as build_powerup
from build_road_object_contact import build as build_object_contact
from build_road_speed import build as build_speed
from build_road_steering import build as build_steering
from build_road_surface import build as build_surface
from build_road_timers import build as build_timers
from capture_road_dosbox_replay import ROAD, ROAD_MUSIC, TESTS, capture
from measure_road_dosbox_replay import LAP_ONE, READY, capture_clock, frame_bytes, lap_digit, read_video


KEYS = (
    (8, "KP_Up", True),
    (10.4, "KP_Left", True), (10.72, "KP_Left", False),
    (11.7, "KP_Right", True), (12.24, "KP_Right", False),
    (14.8, "KP_Up", False), (14.8, "KP_Down", True), (16.7, "KP_Down", False),
)
ACCELERATE, BRAKE, LEFT, RIGHT = 0x20000000, 0x10000000, 0x80000000, 0x40000000
SAMPLE = struct.Struct("<IIiiIIHh")
WINDOWS = (("idle", 6.9, 7.6), ("accelerate", 13.9, 14.6), ("brake", 16.0, 16.6))


def motion(work, *, steering_settle_ticks=0):
    source = work / "ROADKEY.BIN"
    data = source.read_bytes()
    samples = list(SAMPLE.iter_unpack(data))
    if not samples or any(left[0] > right[0] for left, right in zip(samples, samples[1:])):
        raise ValueError("Missing or unordered ROAD keyboard samples")
    stretches = [(mask, list(rows)) for mask, rows in groupby(samples, key=lambda sample: sample[1])]
    if [mask for mask, _ in stretches if mask] != [ACCELERATE, ACCELERATE | LEFT, ACCELERATE,
                                                  ACCELERATE | RIGHT, ACCELERATE, BRAKE]:
        raise ValueError("The C reader did not report the expected press and release sequence")
    if stretches[0][0] != 0 or stretches[-1][0] != 0 or not any(row[6] == 1 for row in samples):
        raise ValueError("Missing idle, key release, or first lap")

    events = []
    for index, (mask, rows) in enumerate(stretches):
        first, last = rows[0], rows[-1]
        lateral_delta = (last[3] - first[3]) + (last[4] - first[4]) / 2**32
        events.append({"mask": f"{mask:#010x}", "first_tick": first[0], "last_tick": last[0],
                       "samples": len(rows), "first_speed_raw": first[2], "last_speed_raw": last[2],
                       "lateral_delta_track_units": lateral_delta, "first_lap": first[6], "last_lap": last[6]})
        if mask in (ACCELERATE | LEFT, ACCELERATE | RIGHT):
            steering_delta = lateral_delta
            if steering_settle_ticks:
                # The car can still carry lateral momentum at key release.
                following = stretches[index + 1][1]
                end = max((row for row in following if row[0] <= last[0] + steering_settle_ticks),
                          key=lambda row: row[0], default=last)
                steering_delta = (end[3] - first[3]) + (end[4] - first[4]) / 2**32
                events[-1].update(settled_lateral_delta_track_units=steering_delta, settled_tick=end[0])
            if mask == ACCELERATE | LEFT and steering_delta >= -1:
                raise ValueError("Left input did not move the car left")
            if mask == ACCELERATE | RIGHT and steering_delta <= 1:
                raise ValueError("Right input did not move the car right")
        if mask == BRAKE and not 0 <= last[2] < first[2]:
            raise ValueError("Brake input did not slow the car")
    if stretches[0][1][-1][2] != 0 or stretches[1][1][-1][2] <= 0:
        raise ValueError("The car did not accelerate from rest")
    return {"samples": len(samples), "events": events}


def save_frame(clip, dest, frame):
    subprocess.run(["ffmpeg", "-v", "error", "-nostdin", "-i", clip, "-vf", f"select=eq(n\\,{frame})",
                    "-frames:v", "1", dest], check=True)


def hud(work, observation):
    clip = work / observation["dosbox_avi"][0]
    rate, _ = capture_clock(clip)
    _, _, _, lap_one, speeds = read_video(clip, rate, frame_bytes(READY), lap_digit(frame_bytes(LAP_ONE)), work)
    origin = observation["files_read_at_seconds_after_launch"][ROAD_MUSIC]
    results = {}
    for name, start, end in WINDOWS:
        values = [(at, speed) for at, speed in speeds if start <= at - origin <= end and speed is not None]
        if not values:
            raise ValueError(f"No readable speed on the DOSBox HUD for {name}")
        kmh = median(speed for _, speed in values)
        middle = origin + (start + end) / 2
        at, sampled_kmh = min(values, key=lambda reading: (abs(reading[1] - kmh), abs(reading[0] - middle)))
        frame = round(at * rate)
        save_frame(clip, work / f"{name}.png", frame)
        results[name] = {"median_kmh": kmh, "sample_kmh": sampled_kmh, "frame": frame, "video_seconds": at}
    if lap_one is None or not results["idle"]["median_kmh"] == 0 < results["accelerate"]["median_kmh"]:
        raise ValueError("The VGA HUD did not show the car accelerating and reaching lap one")
    if not 0 <= results["brake"]["median_kmh"] < results["accelerate"]["median_kmh"]:
        raise ValueError("The VGA HUD did not show a lower speed under braking")
    for key, seconds in (("left", 10.67), ("right", 12.12)):
        frame = round((origin + seconds) * rate)
        save_frame(clip, work / f"{key}.png", frame)
        results[key] = {"frame": frame, "video_seconds": frame / rate}
    return {"lap_one_video_seconds": lap_one, "frame_rate": rate, "checkpoints": results}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    implementation = parser.add_mutually_exclusive_group()
    implementation.add_argument("--speed", action="store_true", help="drive with the C speed block enabled")
    implementation.add_argument("--surface", action="store_true", help="drive with the C surface and speed blocks")
    implementation.add_argument("--ground", action="store_true", help="drive with C ground sampling enabled")
    implementation.add_argument("--steering", action="store_true", help="drive with C steering enabled")
    implementation.add_argument("--height", action="store_true", help="drive with C height and recovery enabled")
    implementation.add_argument("--car-contact", action="store_true", help="drive with the C car-pair detector")
    implementation.add_argument("--object-contact", action="store_true", help="drive with the C track-object detector")
    implementation.add_argument("--impact", action="store_true", help="drive with the C collision response")
    implementation.add_argument("--distance", action="store_true", help="drive with the C longitudinal distance update")
    implementation.add_argument("--lap", action="store_true", help="drive with C lap timing and ranking")
    implementation.add_argument("--lateral", action="store_true", help="drive with C lateral motion and curvature")
    implementation.add_argument("--powerup", action="store_true", help="drive with C car power-up dispatch")
    implementation.add_argument("--timers", action="store_true", help="drive with the C race timers")
    implementation.add_argument("--hud", action="store_true", help="drive with the C player HUD publisher")
    implementation.add_argument("--moving", action="store_true", help="drive with the C moving-object update")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir(parents=True)
    probe, _ = build_probe([TESTS / "road_replay_probe.c"])
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "cases": {}}
    if args.moving:
        build_road, report_name = build_moving, "moving-driving-report.json"
    elif args.hud:
        build_road, report_name = build_hud, "hud-driving-report.json"
    elif args.timers:
        build_road, report_name = build_timers, "timers-driving-report.json"
    elif args.powerup:
        build_road, report_name = build_powerup, "powerup-driving-report.json"
    elif args.lateral:
        build_road, report_name = build_lateral, "lateral-driving-report.json"
    elif args.lap:
        build_road, report_name = build_lap, "lap-driving-report.json"
    elif args.distance:
        build_road, report_name = build_distance, "distance-driving-report.json"
    elif args.impact:
        build_road, report_name = build_impact, "impact-driving-report.json"
    elif args.object_contact:
        build_road, report_name = build_object_contact, "object-contact-driving-report.json"
    elif args.car_contact:
        build_road, report_name = build_car_contact, "car-contact-driving-report.json"
    elif args.height:
        build_road, report_name = build_height, "height-driving-report.json"
    elif args.steering:
        build_road, report_name = build_steering, "steering-driving-report.json"
    elif args.ground:
        build_road, report_name = build_ground, "ground-driving-report.json"
    elif args.surface:
        build_road, report_name = build_surface, "surface-driving-report.json"
    elif args.speed:
        build_road, report_name = build_speed, "speed-driving-report.json"
    else:
        build_road, report_name = build, "keyboard-report.json"
    destination = output / report_name
    for name, observe in (("road-c", False), ("road-c-observed", True)):
        target = build_road(game / ROAD, output / name, observe=observe)
        case = {"build": json.loads((target.parent / "patch.json").read_text())}
        report["cases"][name] = case
        work = target.parent / "dosbox"
        try:
            case["capture"] = capture(game, dosbox, None, probe, state, work, "driving", road_override=target, keys=KEYS)
            if case["capture"]["engine_sha256"] != case["build"]["road_sha256"]:
                raise ValueError("DOSBox did not load the newly built ROAD.EXE")
            if observe:
                settle_ticks = 12 if any((args.surface, args.ground, args.steering, args.height,
                                          args.car_contact, args.object_contact, args.impact, args.distance,
                                          args.lap, args.lateral, args.powerup, args.timers, args.hud,
                                          args.moving)) else 0
                case["motion"] = motion(work, steering_settle_ticks=settle_ticks)
            case["hud"] = hud(work, case["capture"])
        except (ValueError, OSError, RuntimeError, subprocess.SubprocessError) as error:
            case["failure"] = str(error)
        destination.write_text(json.dumps(report, indent=2) + "\n")
    if any("failure" in case for case in report["cases"].values()):
        raise SystemExit(f"ROAD keyboard DOSBox check failed; see {destination}")
    print(destination)


if __name__ == "__main__":
    main()
