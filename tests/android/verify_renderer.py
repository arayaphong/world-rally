#!/usr/bin/env python3
"""Check the phone's picture without a phone: verify_renderer.py GAME_ROOT OUTPUT_DIR

Plays the intro up to the START menu, draws it with the app's OpenGL ES code in Mesa and compares
every screen pixel with an independent calculation. Writes report.json and one PNG per size.
"""

import argparse
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
from compiler import cxx  # noqa: E402

CMAKE = ROOT / "build/android-sdk/cmake/3.31.6/bin"
SIZES = ((2992, 1344), (2404, 1080), (1280, 720), (1024, 768), (1000, 1000))


def run(*command, **options):
    return subprocess.run([str(part) for part in command], check=True, cwd=ROOT, text=True, **options)


def crt(picture, width, height):
    """The CRT look: beams spread sideways, wider where they are brighter, behind colour stripes."""
    light = (picture / 255) ** 2.2
    at = (np.arange(width) + .5) * 320 / width - .5
    before = np.floor(at).astype(int)
    weights = np.stack([np.exp(-.5 * ((at - before - i) / .42) ** 2) for i in range(-1, 3)])
    weights /= weights.sum(axis=0)
    rows = sum(light[:, np.clip(before + i, 0, 319)] * w[None, :, None] for i, w in zip(range(-1, 3), weights))
    at = (np.arange(height) + .5) * 200 / height - .5
    nearest = np.floor(at + .5).astype(int)
    total = np.zeros((height, width, 3))
    for i in range(-1, 2):
        row = rows[np.clip(nearest + i, 0, 199)]
        spread = .27 + .13 * np.sqrt(row)
        total += row * np.exp(-.5 * ((at - nearest - i)[:, None, None] / spread) ** 2) / (spread * np.sqrt(2 * np.pi))
    stripes = np.where(np.arange(width)[:, None] % 3 == np.arange(3), 1.24, .88)
    return 255 * np.minimum(total * stripes, 1) ** (1 / 2.2)


def check(width, height, picture, out):
    screen = np.fromfile(out / f"{width}x{height}.rgba", np.uint8).reshape(height, width, 4)[::-1, :, :3]
    Image.fromarray(screen).save(out / f"{width}x{height}.png")
    shown_width, shown_height = min(width, height * 4 // 3), min(height, width * 3 // 4)
    left, top = (width - shown_width) // 2, (height - shown_height) // 2
    shown = screen[top:top + shown_height, left:left + shown_width]
    wanted = crt(picture, shown_width, shown_height)
    around = screen.copy()
    around[top:top + shown_height, left:left + shown_width] = 0
    return {
        "picture": [left, top, shown_width, shown_height],
        "largest_error": float(np.abs(shown - wanted).max()),
        "light_kept": float(((shown / 255) ** 2.2).mean() / ((picture / 255) ** 2.2).mean()),
        "black_around": not around.any(),
    }


parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("game", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
game, out = args.game.resolve(), args.output.resolve()
(out / "saves").mkdir(parents=True, exist_ok=True)
build = ROOT / "build/android-tests-gles"
run(CMAKE / "cmake", "--fresh", f"-DCMAKE_CXX_COMPILER={cxx()}", "-S", "tests/android", "-B", build, "-G", "Ninja",
    f"-DCMAKE_MAKE_PROGRAM={CMAKE / 'ninja'}",
    stdout=subprocess.DEVNULL)
run(CMAKE / "ninja", "-C", build, "--quiet", "start_screen")
log = run(build / "start_screen", game, out, *(f"{w}x{h}" for w, h in SIZES), stdout=subprocess.PIPE).stdout
frame = np.fromfile(out / "start.frame", np.uint8)
palette = frame[64000:].reshape(256, 3)
picture = palette[frame[:64000].reshape(200, 320)]
assert len(np.unique(frame[:64000])) > 16, "the START picture is empty"
report = {"scenes": [line for line in log.splitlines() if line.startswith("scene ")],
          "sizes": {f"{w}x{h}": check(w, h, picture, out) for w, h in SIZES}}
report["pass"] = all(size["largest_error"] <= 2 and .9 < size["light_kept"] < 1.1 and size["black_around"]
                     for size in report["sizes"].values())
(out / "report.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report, indent=2))
raise SystemExit(not report["pass"])
