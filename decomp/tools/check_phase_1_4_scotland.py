#!/usr/bin/env python3
"""Compare the assembled Scotland route against the phase 1.4.3 DOSBox capture."""

import argparse
from fractions import Fraction
from hashlib import sha256
import json
from math import sqrt
from pathlib import Path
import shutil
from statistics import median
import subprocess

from PIL import Image, ImageChops

from capture_phase_1_4 import (
    CONFIG, RGB_BYTES, ROAD_MUSIC, ROUTES, capture_with_retry, extract_media,
    read_handoff, rebuilt_rally_observer, write_json,
)
from check_boink_dosbox_handoff import LEVEL, RALLY, ROAD, digest
from measure_road_dosbox_replay import frame_bytes, lap_digit, music_alignment, read_pcm, speed


def rgb_difference(reference, rebuilt):
    a, b = (Image.frombytes("RGB", (320, 200), raw) for raw in (reference, rebuilt))
    diff = ImageChops.difference(a, b)
    red, green, blue = diff.split()
    pixels = 64000 - ImageChops.lighter(ImageChops.lighter(red, green), blue).histogram()[0]
    return {"changed_pixels": pixels, "bounds": diff.getbbox()}


def road_frames(work, report, ready, lap_one, output, label):
    media = report["media"]
    rate = Fraction(media["video_rate"])
    clip = work / media["avi"]
    clip_hash = digest(clip)
    if clip_hash != media["avi_sha256"]:
        raise ValueError(f"{clip}: AVI differs from the capture report")
    track = report["reads_seconds_after_launch"][ROAD_MUSIC] - report["capture_files"][media["avi"]]
    first = round((track + 0.2) * rate)
    last = min(round((track + 17) * rate), media["frames"] - 1)
    hud = ready[:48 * 320 * 3]
    ready_frames = {}
    first_ready, nearest, first_lap, matched_speed, speeds = None, None, None, None, []
    command = ["ffmpeg", "-nostdin", "-v", "error", "-i", clip, "-map", "0:v:0",
               "-vf", f"select=between(n\\,{first}\\,{last})", "-fps_mode", "passthrough",
               "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    with subprocess.Popen(command, stdout=subprocess.PIPE) as process:
        for index in range(first, last + 1):
            pixels = process.stdout.read(RGB_BYTES)
            if len(pixels) != RGB_BYTES:
                raise ValueError(f"{clip}: incomplete VGA frame {index}")
            at = float(index / rate) - track
            if at < 8 and pixels.startswith(hud):
                if first_ready is None:
                    first_ready = index
                key = sha256(pixels).hexdigest()
                if key not in ready_frames:
                    ready_frames[key] = index
                    difference = rgb_difference(ready, pixels)
                    if nearest is None or difference["changed_pixels"] < nearest[0]["changed_pixels"]:
                        nearest = difference, index, pixels
            elif at >= 8:
                kmh = speed(pixels)
                if kmh is not None:
                    if 14.3 <= at <= 14.8:
                        speeds.append(kmh)
                    if lap_digit(pixels) == lap_one:
                        if first_lap is None:
                            first_lap = {"frame": index, "seconds_since_track_read": at, "kmh": kmh}
                        if kmh == 125 and matched_speed is None:
                            matched_speed = index, pixels
        if process.wait():
            raise ValueError(f"{clip}: ffmpeg could not decode ROAD capture")
    if nearest is None or first_lap is None or matched_speed is None or not speeds:
        raise ValueError(f"{work}: missing full ready, lap-one, or 125 km/h frame")
    difference, index, pixels = nearest
    Image.frombytes("RGB", (320, 200), pixels).save(output / f"{label}-ready.png")
    speed_index, speed_pixels = matched_speed
    Image.frombytes("RGB", (320, 200), speed_pixels).save(output / f"{label}-lap-one.png")
    return ({"avi_sha256": clip_hash, "ready_hud_distinct_frames": len(ready_frames),
             "nearest_ready": {"frame": index, **difference},
             "first_lap_one": first_lap, "lap_one_at_125_kmh_frame": speed_index,
             "speed_before_releasing_kmh": median(speeds),
             "seconds_after_music_read_to_first_ready": float(first_ready / rate) - track},
            ready_frames, speed_pixels,
            {"directory": work.resolve(), "dosbox_avi": [media["avi"]],
             "first_road_frame_seconds": float(first_ready / rate)})


def trace_matches(reference, candidate):
    entries = []
    fields = ("event", "path", "stage", "dos_status", "state_hex")
    for left, right in zip(reference, candidate, strict=True):
        differences = [field for field in fields if left[field] != right[field]]
        entries.append({"event": left["event"], "path": left["path"], "stage": left["stage"],
                        "dos_status": left["dos_status"], "state_sha256": left["state_sha256"],
                        "differences": differences})
    return entries


def audio_levels(work, report):
    levels = {}
    for key in ("opening_audio", "audio"):
        file = work / report["media"][key]["file"]
        pcm = read_pcm(file)
        levels[key] = {"samples_per_channel": len(pcm) // 2, "peak_s16": max(map(abs, pcm)),
                       "rms_s16": sqrt(sum(sample ** 2 for sample in pcm) / len(pcm)),
                       "sha256": digest(file)}
    return levels


def compare(reference, reference_handoff, repeat, candidate, candidate_handoff, output, road_swap=None):
    captures = {"reference": reference, "reference-repeat": repeat, "candidate": candidate}
    if road_swap is not None:
        captures["road-swap"] = road_swap
    reports = {label: json.loads((work / "report.json").read_text()) for label, work in captures.items()}
    left, right = (json.loads((work / "report.json").read_text()) for work in
                   (reference_handoff, candidate_handoff))
    entries = trace_matches(left["handoff"], right["handoff"])
    ready = frame_bytes(reference / reports["reference"]["media"]["checkpoints"]["scotland-ready"]["file"])
    lap_one = lap_digit(frame_bytes(reference / "scotland-driving.png"))
    probes = {label: road_frames(work, reports[label], ready, lap_one, output, label)
              for label, work in captures.items()}
    baseline_frames, baseline_drive, baseline_clock = probes["reference"][1:]
    details = {}
    for label, (summary, frames, drive, clock) in probes.items():
        report = reports[label]
        details[label] = {
            **summary, "same_ready_rgb_frames": len(baseline_frames.keys() & frames.keys()),
            "road_sha256": report["executables_before_probe"][ROAD],
            "course_assets_sha256": {path: digest(captures[label] / path) for path in (LEVEL, ROAD_MUSIC)},
            "lap_one_at_125_kmh": rgb_difference(baseline_drive, drive),
            "start_menu_matches": (report["media"]["checkpoints"]["start-menu"]["rgb_sha256"]
                                  == reports["reference"]["media"]["checkpoints"]["start-menu"]["rgb_sha256"]),
            "before_road_matches": (report["media"]["checkpoints"]["before-road"]["rgb_sha256"]
                                    == reports["reference"]["media"]["checkpoints"]["before-road"]["rgb_sha256"]),
            "audio_levels": audio_levels(captures[label], report),
            "memory_diagnostics": report["memory_diagnostics"],
        }
        if label != "reference":
            details[label]["road_music_alignment"] = music_alignment(
                output, {"reference": baseline_clock, "rebuilt": clock}, offsets=(1, 3, 6, 9, 12))
    result = {"matches_scene_order": reports["reference"]["scene_order"] == reports["candidate"]["scene_order"],
              "matches_all_handoffs": not any(event["differences"] for event in entries),
              "matches_course_assets": (details["reference"]["course_assets_sha256"]
                                        == details["candidate"]["course_assets_sha256"]),
              "handoffs": entries, "cases": details,
              "candidate_probe_memory_diagnostics": right["memory_diagnostics"]}
    write_json(output / "comparison.json", result)
    return result


def game_paths(assembly, role):
    manifest = json.loads((assembly / f"{role}.manifest.json").read_text())
    return {entry["path"]: entry["sha256"] for entry in manifest["executables"]}


def play(assembly, role, dosbox, work, inputs, observer=None):
    result, directory = capture_with_retry(assembly / role, dosbox, work, "scotland",
                                           game_paths(assembly, role), inputs, observer)
    if observer is None:
        result["media"] = extract_media(directory, "scotland", result)
    else:
        result["handoff"] = read_handoff(directory, ROUTES["scotland"]["scenes"])
    write_json(directory / "report.json", result)
    return directory


def check_with_reference_road(assembly, dosbox, output, inputs):
    fixture = output / "road-swap-input"
    fixture.mkdir()
    combined = assembly / "candidate"
    subprocess.run(["cp", "-a", "--reflink=auto", "--", combined / "WorldRal", combined / "wrf", fixture], check=True)
    shutil.copyfile(assembly / "reference" / ROAD, fixture / ROAD)
    paths = game_paths(assembly, "candidate")
    paths[ROAD] = game_paths(assembly, "reference")[ROAD]
    result, directory = capture_with_retry(fixture, dosbox, output / "road-swap", "scotland", paths, inputs)
    result["media"] = extract_media(directory, "scotland", result)
    write_json(directory / "report.json", result)
    return directory


def recorded_route(baseline, name, report_key):
    for directory in (name, name + "-retry"):
        selected = baseline / "scotland" / directory
        report = selected / "report.json"
        if report.is_file() and report_key in json.loads(report.read_text()):
            return selected
    raise ValueError(f"No complete Scotland {name} run in {baseline}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("assembly", "reference_run", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    assembly, baseline, dosbox, output = map(Path.resolve, (args.assembly, args.reference_run, args.dosbox, args.output))
    config = json.loads((baseline / "inputs.json").read_text())
    inputs = baseline / "inputs"
    if (config["config"] != list(CONFIG) or config["dosbox_sha256"] != digest(dosbox)
            or config["routes"]["scotland"] != json.loads(json.dumps(ROUTES["scotland"]))):
        raise ValueError("DOSBox, its configuration and route inputs must match the reference run")
    if any(digest(inputs / name) != expected for name, expected in config["input_sha256"].items()):
        raise ValueError("Input files must match the reference run")
    reference = recorded_route(baseline, "release", "media")
    reference_handoff = recorded_route(baseline, "observed", "handoff")
    output.mkdir(parents=True)
    release = play(assembly, "candidate", dosbox, output / "release", inputs)
    probe = rebuilt_rally_observer(assembly / "candidate" / RALLY, output / "observer")
    observed = play(assembly, "candidate", dosbox, output / "observed", inputs, probe)
    repeat = play(assembly, "reference", dosbox, output / "reference-repeat", inputs)
    result = compare(reference, reference_handoff, repeat, release, observed, output)
    if result["cases"]["candidate"]["nearest_ready"]["changed_pixels"]:
        swap = check_with_reference_road(assembly, dosbox, output, inputs)
        result = compare(reference, reference_handoff, repeat, release, observed, output, swap)
    combined = result["cases"]["candidate"]
    if not (result["matches_scene_order"] and result["matches_all_handoffs"] and result["matches_course_assets"]
            and combined["start_menu_matches"] and combined["before_road_matches"]
            and not combined["nearest_ready"]["changed_pixels"] and not combined["memory_diagnostics"]):
        raise SystemExit(f"Scotland comparison differs; see {output / 'comparison.json'}")
    print(output / "comparison.json")


if __name__ == "__main__":
    main()
