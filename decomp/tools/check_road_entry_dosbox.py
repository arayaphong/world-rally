#!/usr/bin/env python3
"""Compare the prepared ROAD engine directly and through its C DOS entry."""

import argparse
import json
import os
from pathlib import Path
from shutil import copyfile
import subprocess
import sys

from PIL import Image

from build_rally import build
from check_boink_dosbox_handoff import HandoffTimeout, RALLY, build_observed_rally, digest, run
from check_road_dosbox_baseline import CAPTURE_SECONDS, COURSE_ASSETS, frame_and_audio, hold_throttle


EVIDENCE = Path(__file__).resolve().parents[2] / "IMPLEMENTATION_LOG/evidence"
READY_CHECK = EVIDENCE / "2026-12-05-boink-dosbox-handoff/check_ready_frames.py"
LAP_ONE = EVIDENCE / "2026-12-05-road-dosbox-baseline/scotland-driving.png"
TESTS = Path(__file__).resolve().parents[1] / "tests"


def check_contract(dosbox, entry, output):
    output.mkdir()
    probe, _ = build([TESTS / "road_entry_probe.c"])
    engine, _ = build([TESTS / "road_entry_test_engine.c"])
    batch = b"@echo off\r\nprobe.exe\r\nif errorlevel 1 goto failed\r\necho PASS>OUT.TXT\r\n:failed\r\n"
    cases = {}
    for name in ("engine_returns_37", "engine_missing"):
        work = output / name
        work.mkdir()
        (work / "PROBE.EXE").write_bytes(probe)
        copyfile(entry, work / "ROAD.EXE")
        if name == "engine_missing":
            (work / "MISSING.DAT").touch()
        else:
            (work / "ROADREF.EXE").write_bytes(engine)
        (work / "CHECK.BAT").write_bytes(batch)
        env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
        command = [dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .",
                   "-c", "c:", "-c", "call check.bat", "-c", "exit"]
        with (work / "dosbox.log").open("w") as log:
            execution = subprocess.run(command, cwd=work, env=env, stdout=log,
                                       stderr=subprocess.STDOUT, timeout=15, check=False)
        marker = work / "OUT.TXT"
        cases[name] = {"dosbox_exit": execution.returncode,
                       "probe_passed": marker.is_file() and marker.read_bytes().strip() == b"PASS"}
    report = output / "contract.json"
    report.write_text(json.dumps({"entry_sha256": digest(entry), "cases": cases}, indent=2) + "\n")
    if any(value["dosbox_exit"] or not value["probe_passed"] for value in cases.values()):
        raise SystemExit(f"ROAD entry failed the DOS status or VGA-state probe; see {report}")
    return cases


def observe(game, dosbox, boink, observed_rally, output, name, entry):
    timeouts = []
    for directory in (name, f"{name}-retry"):
        work = output / directory
        try:
            capture = run(game, dosbox, boink, observed_rally, work, 85, CAPTURE_SECONDS, 60000,
                          road_assets=COURSE_ASSETS, road_input=hold_throttle, road_entry=entry)
        except HandoffTimeout as error:
            timeouts.append({"directory": directory, "message": str(error)})
            continue
        return {"directory": directory, "prior_timeouts": timeouts, **capture, **frame_and_audio(work, capture)}
    return {"prior_timeouts": timeouts}


def lap_digit_mask(frame):
    with Image.open(frame) as image:
        digit = image.convert("RGB").crop((24, 84, 30, 98))
        # Separate the digit's foreground from the scenery behind the HUD.
        return tuple(digit.getpixel((x, y)) == (255, 243, 243)
                     for y in range(digit.height) for x in range(digit.width))


def verify_driving(output, result):
    lap_one = lap_digit_mask(LAP_ONE)
    return {name: lap_digit_mask(output / result[name]["directory"] / "scotland-driving.png") == lap_one
            for name in ("reference", "rebuilt")}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "boink", "entry", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, boink, entry, output = (getattr(args, name).resolve()
                                        for name in ("game", "dosbox", "boink", "entry", "output"))
    output.mkdir()
    observed_rally = build_observed_rally(game / RALLY, output)
    result = {
        "dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
        "contract": check_contract(dosbox, entry, output / "contract"),
    }
    for name, candidate in (("reference", None), ("rebuilt", entry)):
        result[name] = observe(game, dosbox, boink, observed_rally, output, name, candidate)
    report = output / "comparison.json"
    report.write_text(json.dumps(result, indent=2) + "\n")
    reference, rebuilt = (result[name] for name in ("reference", "rebuilt"))
    if "road_sha256" not in reference or "road_sha256" not in rebuilt:
        raise SystemExit(f"Scotland did not load in both runs; see {report}")
    if reference["road_sha256"] != rebuilt["road_engine_sha256"] or rebuilt["road_sha256"] != digest(entry):
        raise SystemExit(f"Unexpected ROAD engine or entry; see {report}")
    for field in ("road_in_hex", "boink_final_rgb_sha256", "map_sha256"):
        if reference[field] != rebuilt[field]:
            raise SystemExit(f"{field} differs between DOSBox runs; see {report}")
    for case in (reference, rebuilt):
        if case["illegal_reads"] or case["illegal_writes"] or not case["audio_rms_s16"]:
            raise SystemExit(f"Unexpected DOSBox memory or audio result; see {report}")
    result["lap_one_after_throttle"] = verify_driving(output, result)
    report.write_text(json.dumps(result, indent=2) + "\n")
    if not all(result["lap_one_after_throttle"].values()):
        raise SystemExit(f"The first-lap HUD did not appear in both driving checkpoints; see {report}")
    subprocess.run([sys.executable, "-B", READY_CHECK, output, "--full-capture"], check=True)
    print(report)


if __name__ == "__main__":
    main()
