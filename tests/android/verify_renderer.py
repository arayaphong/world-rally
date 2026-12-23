#!/usr/bin/env python3
"""Check the phone's picture without a phone: verify_renderer.py GAME_ROOT OUTPUT_DIR

Plays the intro up to the START menu, draws it with the app's OpenGL ES code in Mesa and compares
every screen pixel with an independent calculation. Writes report.json and one PNG per size.
"""

import argparse
import json
from pathlib import Path
import subprocess

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
CMAKE = ROOT / "build/android-sdk/cmake/3.31.6/bin"
SIZES = ((2992, 1344), (2404, 1080), (1280, 720), (1024, 768), (1000, 1000))


def run(*command, **options):
    return subprocess.run([str(part) for part in command], check=True, cwd=ROOT, text=True, **options)


def axis(length, pixels):
    """For each screen pixel: the two game pixels it may mix and the share of the second."""
    at = (np.arange(length) + .5) * pixels / length
    seam = np.floor(at + .5)
    share = np.clip((at - seam) * length / pixels + .5, 0, 1)
    return np.clip(seam - 1, 0, pixels - 1).astype(int), np.clip(seam, 0, pixels - 1).astype(int), share


def check(width, height, picture, out):
    screen = np.fromfile(out / f"{width}x{height}.rgba", np.uint8).reshape(height, width, 4)[::-1, :, :3]
    Image.fromarray(screen).save(out / f"{width}x{height}.png")
    shown_width, shown_height = min(width, height * 4 // 3), min(height, width * 3 // 4)
    left, top = (width - shown_width) // 2, (height - shown_height) // 2
    shown = screen[top:top + shown_height, left:left + shown_width]
    x0, x1, x = axis(shown_width, 320)
    y0, y1, y = axis(shown_height, 200)
    x, y = x[None, :, None], y[:, None, None]
    wanted = ((picture[y0][:, x0] * (1 - x) + picture[y0][:, x1] * x) * (1 - y)
              + (picture[y1][:, x0] * (1 - x) + picture[y1][:, x1] * x) * y)
    centres = shown[((np.arange(200) + .5) * shown_height / 200).astype(int)][
        :, ((np.arange(320) + .5) * shown_width / 320).astype(int)]
    around = screen.copy()
    around[top:top + shown_height, left:left + shown_width] = 0
    return {
        "picture": [left, top, shown_width, shown_height],
        "wrong_centres": int((centres != picture).any(axis=2).sum()),
        "largest_error": float(np.abs(shown - wanted).max()),
        "black_around": not around.any(),
    }


parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("game", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
game, out = args.game.resolve(), args.output.resolve()
(out / "saves").mkdir(parents=True, exist_ok=True)
build = ROOT / "build/android-tests-gles"
run(CMAKE / "cmake", "-S", "tests/android", "-B", build, "-G", "Ninja", f"-DCMAKE_MAKE_PROGRAM={CMAKE / 'ninja'}",
    stdout=subprocess.DEVNULL)
run(CMAKE / "ninja", "-C", build, "--quiet", "start_screen")
log = run(build / "start_screen", game, out, *(f"{w}x{h}" for w, h in SIZES), stdout=subprocess.PIPE).stdout
frame = np.fromfile(out / "start.frame", np.uint8)
palette = frame[64000:].reshape(256, 3)
picture = palette[frame[:64000].reshape(200, 320)]
assert len(np.unique(frame[:64000])) > 16, "the START picture is empty"
report = {"scenes": [line for line in log.splitlines() if line.startswith("scene ")],
          "sizes": {f"{w}x{h}": check(w, h, picture, out) for w, h in SIZES}}
report["pass"] = all(size["wrong_centres"] == 0 and size["largest_error"] <= 2 and size["black_around"]
                     for size in report["sizes"].values())
(out / "report.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
raise SystemExit(not report["pass"])
