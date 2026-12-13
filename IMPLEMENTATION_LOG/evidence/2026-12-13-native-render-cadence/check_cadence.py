"""Measure ROAD callbacks and pause cursor latency in the X11 drawable."""
import argparse
import ctypes
import hashlib
import json
from pathlib import Path
import statistics
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from verify_native_routes import REFERENCE, launch


def callbacks(probe, install, handoff):
    rows = subprocess.check_output([probe, install, handoff], text=True).splitlines()
    return {stage: {"submissions": int(total), "identical_consecutive": int(duplicates),
                    "longest_gap_ms": float(gap)}
            for stage, total, duplicates, gap in map(str.split, rows)}


def drawable(window, x, y, width, height):
    image = window._read_image(x, y, width, height)
    try:
        data = image.contents
        return ctypes.string_at(data.data, data.bytes_per_line * height)
    finally:
        window.xlib.XDestroyImage(image)


def x11(install, handoff, out):
    with launch(install, handoff.parent, out, install.name, "--scotland", str(install), str(handoff)) as game:
        game.wait(r"^road_green$")
        game.window.key("Up", True)
        clock = drawable(game.window, 4, 16, 64, 8)
        change_times = []
        end = time.monotonic() + 1.5
        while time.monotonic() < end:
            value = drawable(game.window, 4, 16, 64, 8)
            if value != clock:
                clock = value
                change_times.append(time.monotonic())
            time.sleep(.003)
        game.window.key("Up", False)
        game.tap("Escape")
        game.wait(r"^road_pause active=1$")
        time.sleep(.08)
        cursor_image = drawable(game.window, 124, 99, 80, 24)
        samples = []
        for i in range(12):
            # Sample different phases of the game clock.
            time.sleep(.025 + (i * 7 % 14) * .001)
            start = time.monotonic()
            game.window.key("Up", True)
            while True:
                image = drawable(game.window, 124, 99, 80, 24)
                elapsed = time.monotonic() - start
                if image != cursor_image:
                    cursor_image = image
                    samples.append(round(elapsed * 1000, 2))
                    break
                if elapsed >= .25:
                    raise RuntimeError("pause cursor did not update")
                time.sleep(.001)
            game.window.key("Up", False)
        game.frame(out / f"{install.name}-pause.png")
        game.window.close()
        if game.proc.wait(timeout=5) != 0:
            raise RuntimeError("direct Scotland did not close")
    gaps = [1000 * (b - a) for a, b in zip(change_times, change_times[1:])]
    return {"pause_key_to_drawable_ms": samples, "pause_median_ms": round(statistics.median(samples), 2),
            "pause_max_ms": max(samples), "driving_clock_changes_in_1_5_s": len(change_times),
            "driving_median_gap_ms": round(statistics.median(gaps), 2),
            "driving_max_gap_ms": round(max(gaps), 2)}


def check(baseline, candidate, out):
    out.mkdir(parents=True, exist_ok=True)
    ref = json.loads((REFERENCE / "scotland/candidate-observed.json").read_text())["handoff"][-1]
    with tempfile.TemporaryDirectory(prefix="road-cadence-") as tmp:
        work = Path(tmp)
        handoff = work / "scotland.bin"
        handoff.write_bytes(bytes.fromhex(ref["state_hex"]))
        probe = work / "count_frames"
        subprocess.run(["c++", "-std=c++17", "-O2", "-I", ROOT / "runner", "-I", ROOT / "modules",
                        HERE / "count_frames.cpp", "-ldl", "-o", probe], check=True)
        report = {}
        for label, install in (("baseline", baseline), ("candidate", candidate)):
            report[label] = {"road_sha256": hashlib.sha256((install / "modules/road.so").read_bytes()).hexdigest(),
                             "callbacks": callbacks(probe, install, handoff), "x11": x11(install, handoff, out)}
    new = report["candidate"]["callbacks"]
    assert new["paused"]["submissions"] == 0
    assert new["pause_selection"]["submissions"] == 1
    assert new["accelerating"]["identical_consecutive"] == 0
    assert new["grid_and_countdown"]["identical_consecutive"] == 0
    (out / "cadence.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("baseline", "candidate", "output"):
        parser.add_argument(name, type=lambda path: Path(path).resolve())
    args = parser.parse_args()
    print(json.dumps(check(args.baseline, args.candidate, args.output), indent=2))
