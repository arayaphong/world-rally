"""Exercise Scotland using the actual --play entry and measure guest frame presentation."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import sys

SURVEY = Path(__file__).resolve().parents[1] / "2026-12-12-detach-phase1-survey"
sys.path.insert(0, str(SURVEY))
from check_monitor import analyze
from probe_fps import run


def report(folder, game, runner_sha256):
    trace = (folder / "game.trace").read_text()
    rows = re.findall(r"^road_frames=(\d+) wall_ms=(\d+) pit_ticks=(\d+) pcm_samples=(\d+)$", trace, re.M)
    if not rows:
        raise ValueError("The runner did not report driving frames (WRF_ROAD_STATS).")
    frames, wall_ms, ticks, samples = map(int, rows[-1])
    controls = re.findall(r"^road_control=(\w+) player=\d+ bits=([0-9a-f]+) distance=(-?\d+) lane=(-?\d+)", trace, re.M)
    guest_s = ticks / 1193182
    wall_s = wall_ms / 1000
    monitor = analyze(folder / "road-monitor.s16", game)
    result = {
        "runner_sha256": runner_sha256,
        "road_sha256": hashlib.sha256((game / "WorldRal/ROAD.EXE").read_bytes()).hexdigest(),
        "road_frames": frames, "wall_seconds": wall_s, "presents_per_second": round(frames / wall_s, 2),
        "guest_seconds": round(guest_s, 3), "game_seconds_per_wall_second": round(guest_s / wall_s, 3),
        "pcm_samples": samples, "pcm_seconds_at_22222_hz": round(samples / 22222, 3),
        "controls": [dict(action=a, bits=b, distance=int(d), lane=int(l)) for a, b, d, l in controls],
        "monitor": monitor,
    }
    audio = re.findall(r"^road_alsa_output=.* underruns=(\d+) dropped=(\d+)$", trace, re.M)
    if len(audio) >= 2:
        result["alsa_underruns_after_ready"] = int(audio[-1][0]) - int(audio[0][0])
        result["alsa_dropped_after_ready"] = int(audio[-1][1]) - int(audio[0][1])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runner", type=Path)
    parser.add_argument("game", type=Path)
    parser.add_argument("output", type=Path, help="a new output directory or a recorded run with --analyze-only")
    parser.add_argument("--analyze-only", action="store_true")
    parser.add_argument("--min-fps", type=float, default=0)
    parser.add_argument("--direct", action="store_true",
                        help="use the scotland-parent test executable with the recorded BOINK handoff")
    args = parser.parse_args()
    runner, game, folder = (p.resolve() for p in (args.runner, args.game, args.output))
    runner_sha256 = hashlib.sha256(runner.read_bytes()).hexdigest()
    if not args.analyze_only:
        os.environ["WRF_ROAD_STATS"] = "1"
        direct_command = None
        if args.direct:
            handoff = Path(__file__).resolve().with_name("scotland-handoff.bin")
            direct_command = [runner, "--play", game / "WorldRal/ROAD.EXE", handoff]
        status = run(runner, game, folder, menu_only=False, after_steer=33, direct_command=direct_command)
        if status:
            raise SystemExit(status)
    result = report(folder, game, runner_sha256)
    (folder / "drive-report.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result, indent=2))
    issues = []
    if [c["action"] for c in result["controls"]] != ["accelerate", "steer", "release"]:
        issues.append("Missing guest confirmation of acceleration, steering or release")
    if result["guest_seconds"] < 30:
        issues.append("Less than 30 seconds of guest driving")
    if abs(result["guest_seconds"] - result["pcm_seconds_at_22222_hz"]) > 0.1:
        issues.append("Guest time and the 22222-Hz PCM stream diverged")
    if "source_match" not in result["monitor"]:
        issues.append("TRACK05 and Engine were not both identified at the output")
    if result.get("alsa_underruns_after_ready", 0) or result.get("alsa_dropped_after_ready", 0):
        issues.append("The audio device reported underruns or dropped PCM during the drive")
    if result["presents_per_second"] < args.min_fps:
        issues.append(f"Presentation rate is below {args.min_fps} FPS")
    if issues:
        raise SystemExit("\n".join(issues))


if __name__ == "__main__":
    main()
