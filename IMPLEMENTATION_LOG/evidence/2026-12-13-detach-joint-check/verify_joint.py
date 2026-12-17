#!/usr/bin/env python3
"""Check High Scores, then drive Scotland for 30+ game seconds using one runner and installed C game."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

EVIDENCE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(EVIDENCE.parents[1] / "scripts"))
from verify_runner import byte_hash


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def save(path, data):
    path.write_text(json.dumps(data, indent=2) + "\n")


def check_capture(road):
    trace = (road / "game.trace").read_text()
    stats = re.findall(r"^road_alsa_output=device=default format=(\w+) channels=(\d+) rate=(\d+) "
                       r"submitted=(\d+) accepted=(\d+) sample_hash=(\w+) underruns=\d+ dropped=(\d+)$", trace, re.M)
    if not stats or any(row[:3] != ("U8", "1", "22222") for row in stats):
        raise ValueError("ROAD did not report mono unsigned 8-bit 22222 Hz audio throughout")
    _, _, _, submitted, accepted, digest, dropped = stats[-1]
    submitted, accepted = int(submitted), int(accepted)
    pcm = road / "road-guest.u8"
    data = pcm.read_bytes()
    if int(dropped) or not (22222 * 30 <= accepted <= submitted <= len(data)):
        raise ValueError(f"invalid guest capture: accepted={accepted} submitted={submitted} bytes={len(data)} dropped={dropped}")
    if byte_hash(data[:accepted]) != int(digest, 16):
        raise ValueError("captured PCM prefix differs from the bytes accepted by ALSA")
    monitor = road / "road-monitor.s16"
    if monitor.stat().st_size % 2 or monitor.stat().st_size < 48000 * 2 * 30:
        raise ValueError("default device monitor has less than 30 seconds of complete mono S16LE samples")
    return {"guest": {"file": pcm.name, "format": "U8", "channels": 1, "rate_hz": 22222,
                      "bytes": len(data), "sha256": sha(pcm), "last_submitted": submitted,
                      "last_accepted": accepted, "accepted_prefix_fnv1a32": digest},
            "monitor": {"file": monitor.name, "format": "S16_LE", "channels": 1, "rate_hz": 48000,
                        "bytes": monitor.stat().st_size, "sha256": sha(monitor)}}


def frame_intervals(road):
    previous_ms = previous_frames = 0
    rows = []
    for frames, ms in re.findall(r"^road_frames=(\d+) wall_ms=(\d+) pit_ticks=\d+ pcm_samples=\d+$",
                                 (road / "game.trace").read_text(), re.M):
        frames, ms = int(frames), int(ms)
        if ms <= previous_ms or frames < previous_frames:
            raise ValueError("non-monotonic ROAD presentation statistics")
        rows.append({"until_ms": ms, "interval_ms": ms - previous_ms, "frames": frames - previous_frames,
                     "fps": round((frames - previous_frames) * 1000 / (ms - previous_ms), 3)})
        previous_ms, previous_frames = ms, frames
    if not rows:
        raise ValueError("no timed driving frames")
    return rows


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("runner", type=Path)
    p.add_argument("game", type=Path, help="installed candidate containing WorldRal/RALLY.EXE and wrf/")
    p.add_argument("output", type=Path, help="new directory for both runs, PCM, monitor, logs, frames and joint.json")
    args = p.parse_args()
    runner, game, out = (path.resolve() for path in (args.runner, args.game, args.output))
    out.mkdir(parents=True)
    road = out / "scotland"
    private = out / "game"
    shutil.copytree(game / "WorldRal", private / "WorldRal")
    (private / "wrf").symlink_to(game / "wrf", target_is_directory=True)
    inputs = {str(path.relative_to(game)): sha(path) for name in ("WorldRal", "wrf")
              for path in sorted((game / name).rglob("*")) if path.is_file()}
    save(out / "game-inputs.json", inputs)
    runner_hash = sha(runner)
    summary = {"runner_sha256": runner_hash, "game_inputs_sha256": sha(out / "game-inputs.json"),
               "game_root": str(game), "runner": str(runner), "min_fps": 30, "exit_codes": {}, "issues": []}
    for route, script, extra in (
        ("high-scores", EVIDENCE / "2026-12-13-detach-high-scores/verify_scores.py", []),
        ("scotland", EVIDENCE / "2026-12-12-road-driving-speed/verify_drive.py", ["--min-fps", "30"]),
    ):
        env = os.environ.copy()
        if route == "scotland":
            env["WRF_ROAD_PCM"] = str(road / "road-guest.u8")
        with (out / (route + ".log")).open("w") as log:
            result = subprocess.run([sys.executable, "-B", script, runner, private, out / route, *extra],
                                    stdout=log, stderr=subprocess.STDOUT, env=env)
        summary["exit_codes"][route] = result.returncode
        if result.returncode:
            summary["issues"].append(f"{route} failed (see {route}.log)")
    for label, analyze in (("audio", check_capture), ("frame_intervals", frame_intervals)):
        try:
            summary[label] = analyze(road)
        except (ValueError, OSError) as error:
            summary["issues"].append(str(error))
    try:
        scores = json.loads((out / "high-scores/result.json").read_text())
        drive = json.loads((road / "drive-report.json").read_text())
        if (sha(runner) != runner_hash or scores["runner_sha256"] != runner_hash or drive["runner_sha256"] != runner_hash
                or drive["road_sha256"] != inputs["WorldRal/ROAD.EXE"]
                or any(inputs[name] != digest for name, digest in scores["executables_sha256"].items())):
            summary["issues"].append("game or runner identity differs between runs")
        summary["presents_per_second"] = drive["presents_per_second"]
    except (KeyError, ValueError, OSError) as error:
        summary["issues"].append(f"route report unavailable: {error}")
    summary["pass"] = not summary["issues"]
    save(out / "joint.json", summary)
    print(f"{'PASS' if summary['pass'] else 'FAIL'} — {out / 'joint.json'}", flush=True)
    return 0 if summary["pass"] else 1


if __name__ == "__main__":
    sys.exit(main())
