"""Summarize the cumulative Scotland timing samples and frame counters."""
import argparse
import json
from pathlib import Path
import re


FRAME = re.compile(r"^road_frames=(\d+) wall_ms=(\d+) pit_ticks=(\d+) pcm_samples=(\d+)$", re.M)
DRAW = ("present_hud", "prepare", "backdrop", "sprites", "ground", "effects")
GUEST = (*DRAW, "update", "race_tick_wait", "guest_other", "irq7")
VIDEO = ("events", "rgb", "pack", "x11")


def summarize(path):
    report = json.loads((path / "drive-report.json").read_text())
    frames = [tuple(map(int, match)) for match in FRAME.findall((path / "game.trace").read_text())]
    if not frames:
        raise ValueError(f"no ROAD frame counters in {path}")
    report["fps_by_report_interval"] = [
        round((count - old_count) * 1000 / (ms - old_ms), 2)
        for (old_count, old_ms, _, _), (count, ms, _, _) in zip(frames, frames[1:])
    ]
    report["game_lag_s_range"] = [
        round(limit(ms / 1000 - ticks / 1193182 for _, ms, ticks, _ in frames), 3)
        for limit in (min, max)
    ]
    samples = [
        dict((key, int(value)) for key, value in re.findall(r"(\w+)=(\d+)", line))
        for line in (path / "fps.trace").read_text().splitlines()
        if line.startswith("road_timing ")
    ]
    if not samples:
        return report
    final = samples[-1]
    if final["wall_ms"] != frames[-1][1]:
        raise ValueError(f"frame and profile endpoints differ in {path}")
    wall_us = final["wall_ms"] * 1_000
    groups = {"guest_total": GUEST, "game_draw": DRAW, "host_video": VIDEO}
    report["timing"] = {
        "sections": {
            section: {
                "wall_s": round(final[section + "_wall_us"] / 1_000_000, 6),
                "wall_percent": round(final[section + "_wall_us"] * 100 / wall_us, 2),
                "thread_cpu_s": round(final[section + "_cpu_us"] / 1_000_000, 6),
            }
            for section in (*GUEST, *VIDEO, "audio", "sleep")
        },
        "groups": {
            name: {
                "wall_s": round(sum(final[s + "_wall_us"] for s in group) / 1_000_000, 6),
                "wall_percent": round(sum(final[s + "_wall_us"] for s in group) * 100 / wall_us, 2),
                "thread_cpu_s": round(sum(final[s + "_cpu_us"] for s in group) / 1_000_000, 6),
            }
            for name, group in groups.items()
        },
        "events": {name: final[name] for name in ("rate2", "rate4", "rate8", "late", "xputs", "retrace_reads")},
    }
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runs", type=Path, nargs="+")
    args = parser.parse_args()
    print(json.dumps({path.name: summarize(path) for path in args.runs}, indent=2))
