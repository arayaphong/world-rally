#!/usr/bin/env python3
"""Compare the colors and the flicker of the solid style with the DOS pictures in Scotland, for SCOTLAND_TEXTURE_PLAN.md.

    python3 -B scripts/verify_3d_look.py build/native-game build/3d-look

Colors: the mean difference of each channel, from 0 to 255, over 140 parts of the picture at 22 places. It must be less
than without textures, which PLAIN keeps from commit 73a14f81.
Flicker: how far each picture lies from the middle between the one before and the one after it, in all ticks of two
seconds at four places. What moves smoothly changes this little, and pixels that come and go change it much. It must be
less than in the DOS pictures. OUT_DIR/motion.mp4 shows these seconds, at the 70 ticks per second of the game, with the
DOS picture on the left.
"""
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image, ImageChops, ImageStat

from verify_3d_gpu import build_pc, with_models

WIDE, HIGH = 1280, 800  # of each picture side by side
BLACK = 16  # rows of the DOS picture at the bottom that the scene leaves black after it has moved it up
PLAIN = 15.4
MOMENTS = 4 * 140


def colors(picture, left, top=0):
    """The mean colors of 20x9 parts of what both pictures show, but not of those with the car of the player, which has
    another color in this style."""
    parts = picture.crop((left, top, left + WIDE, top + HIGH - BLACK)).resize((20, 9), Image.Resampling.BOX)
    return [channel for y in range(9) for x in range(20) if y < 5 or not 5 <= x < 15 for channel in parts.getpixel((x, y))]


def compare_colors(program, game, out):
    subprocess.run([program, game, out, "1", "sprites"], check=True, stdout=subprocess.DEVNULL)
    found = {}
    for path in sorted(out.glob("*-1-sprites-*.ppm")):
        with Image.open(path) as picture:
            dos, solid = colors(picture, 0), colors(picture, 2 * WIDE, BLACK)
            found[path.stem] = sum(abs(a - b) for a, b in zip(dos, solid)) / len(dos)
    for path in out.glob("*.ppm"):
        path.unlink()
    for name, off in found.items():
        print(f"  {name}: {off:.1f}")
    return found


def compare_motion(program, game, out):
    film = out / "motion"
    film.unlink(missing_ok=True)
    os.mkfifo(film)
    size = 2 * WIDE * HIGH * 3
    flicker, last = [[], []], []
    with subprocess.Popen([program, game, out, "1", "motion"], stdout=subprocess.DEVNULL) as run, subprocess.Popen(
            ["ffmpeg", "-nostdin", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{2 * WIDE}x{HIGH}", "-r", "70", "-i", "pipe:0",
             "-c:v", "libx264", "-crf", "20", "-pix_fmt", "yuv420p", out / "motion.mp4"], stdin=subprocess.PIPE) as encoder, film.open("rb") as frames:
        for moment in range(MOMENTS):
            data = frames.read(size)
            if len(data) < size:
                sys.exit(f"FAIL: only {moment} pictures")
            encoder.stdin.write(data)
            picture = Image.frombytes("RGB", (2 * WIDE, HIGH), data).crop((0, 0, 2 * WIDE, HIGH - BLACK)).convert("L")
            last = [] if moment % 140 == 0 else last
            last = [*last[-2:], picture]
            if len(last) == 3:
                off = ImageChops.difference(last[1], Image.blend(last[0], last[2], .5))
                for side in (0, 1):
                    flicker[side].append(ImageStat.Stat(off.crop((side * WIDE, 0, (side + 1) * WIDE, off.height))).mean[0])
        encoder.stdin.close()
    film.unlink()
    if run.returncode or encoder.returncode:
        sys.exit("FAIL: no film")
    return [sum(values) / len(values) for values in flicker]


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    out = Path(sys.argv[2]).resolve()
    out.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(prefix="3d-look-") as work:
        work = Path(work)
        game, program = with_models(Path(sys.argv[1]).resolve(), work), build_pc(work)
        found = compare_colors(program, game, out)
        dos, solid = compare_motion(program, game, out)
    mean = sum(found.values()) / len(found)
    print(f"colors: {mean:.1f} from the DOS pictures at {len(found)} places, and {PLAIN} without textures")
    print(f"flicker: {solid:.2f}, and {dos:.2f} in the DOS pictures")
    sys.exit(0 if len(found) == 22 and mean < PLAIN and solid < dos and print("PASS") is None else "FAIL")


if __name__ == "__main__":
    main()
