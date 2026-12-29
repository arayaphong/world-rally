#!/usr/bin/env python3
"""Measure the automatic courses against the DOS pictures, and make the pictures for the designer to judge.

    build/3d-python/bin/python -B scripts/compare_3d_courses.py build/native-game build/3d-compare 01 11

For each LEVEL, or all without one, it saves in OUT_DIR:
  LEVEL-things.png  every picture beside what its model shows from the front, with the ellipse of its shadow. The outline
                    is red if it covers less than ALIKE of the picture, or of what both cover together.
  LEVEL-course.png  the places with the largest difference in color, the DOS picture on the left and the models on the
                    right, and as many spread over the course.
It prints what to ask about. Colors are compared as in verify_3d_look.py, in the upper part, which has no car.
The models come from make_3d_files.sh each time. A course takes about 20 seconds.
"""
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from PIL import Image, ImageDraw

import make_3d_courses as courses
from verify_3d_gpu import build_pc, with_models
from verify_3d_look import BLACK, HIGH, WIDE
from verify_3d_textures import textured_corners

IDS = {f"{group}{number}": 4 * group + number + 1 for group in range(4) for number in range(4)}
ALIKE = .85
WORST = 4
BACK = (150, 170, 190)


def things(game, models, level, names, out):
    """One row of pictures after the other, and the numbers of those that differ."""
    width, x, y, high, asked = 1800, 6, 6, 0, []
    sheet = Image.new("RGB", (width, 6000), BACK)
    draw = ImageDraw.Draw(sheet)
    for path in sorted((game / f"assets/OBJS/OBJS{level}").glob("*.png")):
        number = int(path.stem)
        file = models / level / f"object-{number:02}.glb"
        outline = courses.outline_of(path)
        if not file.exists() or outline in names.shaped:
            continue
        picture = courses.models.Picture(path)
        shadow = courses.shadow_of(picture) & (outline not in names.without_shadow)
        size = picture.width, picture.height
        body, shown = Image.new("1", size), Image.new("1", size)
        for at in picture.colors:
            if not shadow[at[1], at[0]]:
                body.putpixel(at, 1)
        paint = ImageDraw.Draw(shown)
        points = [(across + picture.width / 2, picture.height / 2 - up) for (across, up, _), _ in textured_corners(file).get("paint", [])]
        for i in range(0, len(points), 3):
            paint.polygon([(a - .5, b - .5) for a, b in points[i:i + 3]], fill=1)
        pairs = list(zip(body.tobytes(), shown.tobytes()))
        both, either, all_body = (sum(bin(f(a, b)).count("1") for a, b in pairs) for f in (lambda a, b: a & b, lambda a, b: a | b, lambda a, _: a))
        good = both >= ALIKE * all_body and both >= ALIKE * either
        dos, model = Image.new("RGB", size, BACK), Image.new("RGB", size, BACK)
        filled = Image.new("RGB", size)
        for at, color in picture.colors.items():
            dos.putpixel(at, color)
            filled.putpixel(at, color)
        if shadow.any():
            rows, columns = shadow.nonzero()
            ImageDraw.Draw(model).ellipse((columns.min(), rows.min(), columns.max(), rows.max()), fill=(0, 0, 0))
        model.paste(filled, mask=shown)
        scale = min(1, 150 / picture.height, 200 / picture.width)
        small = max(1, int(picture.width * scale)), max(1, int(picture.height * scale))
        wide = max(2 * small[0] + 4, 90)
        if x + wide > width:
            x, y, high = 6, y + high + 8, 0
        draw.text((x, y), f"{number:02} {'board' if outline in names.boards else 'round'} {both / max(either, 1):.0%}", fill=(0, 0, 0) if good else (200, 0, 0))
        for i, image in enumerate((dos, model)):
            sheet.paste(image.resize(small, Image.Resampling.BOX), (x + i * (small[0] + 4), y + 14))
        x, high = x + wide + 10, max(high, small[1] + 14)
        if not good:
            asked.append(number)
    sheet.crop((0, 0, width, y + high + 6)).save(out / f"{level}-things.png")
    return asked


def upper(picture, left, top):
    parts = picture.crop((left, top, left + WIDE, top + HIGH * 6 // 10)).resize((32, 12), Image.Resampling.BOX)
    return [channel for y in range(12) for x in range(32) for channel in parts.getpixel((x, y))]


def course(program, both, level, work, out):
    folder = work / level
    folder.mkdir()
    subprocess.run([program, both, folder, str(IDS[level]), "sprites"], check=True, stdout=subprocess.DEVNULL)
    paths, off = sorted(folder.glob("drive-*.ppm"), key=lambda path: int(path.stem.rsplit("-", 1)[1])), {}
    for path in paths:
        with Image.open(path) as picture:
            dos, solid = upper(picture, 0, 0), upper(picture, 2 * WIDE, BLACK)
            off[path] = sum(abs(a - b) for a, b in zip(dos, solid)) / len(dos)
    worst = sorted(paths, key=off.get)[-WORST:]
    others = [path for path in paths if path not in worst]
    spread = [others[i * len(others) // WORST] for i in range(min(WORST, len(others)))]
    wide, high = WIDE // 2, HIGH // 2
    sheet = Image.new("RGB", (4 * wide + 12, WORST * (high + 6)))
    for column, chosen in enumerate((worst, spread)):
        for row, path in enumerate(chosen):
            left, top = column * (2 * wide + 12), row * (high + 6)
            with Image.open(path) as picture:
                for i, (x, y) in enumerate(((0, 0), (2 * WIDE, BLACK))):
                    part = picture.crop((x, y, x + WIDE, y + HIGH - BLACK)).resize((wide, high - BLACK // 2), Image.Resampling.BOX)
                    sheet.paste(part, (left + i * wide, top))
            ImageDraw.Draw(sheet).text((left + 6, top + 4), f"{path.stem.rsplit('-', 1)[1]}: {off[path]:.1f}", fill=(255, 0, 0))
    sheet.save(out / f"{level}-course.png")
    return sum(off.values()) / len(off), {path.stem.rsplit("-", 1)[1]: off[path] for path in worst}


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    game, out, levels = Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve(), sys.argv[3:] or courses.LEVELS
    out.mkdir(parents=True, exist_ok=True)
    names = courses.Names(game / "assets")
    with TemporaryDirectory(prefix="3d-compare-") as folder:
        work = Path(folder)
        both, program = with_models(game, work), build_pc(work)
        with ThreadPoolExecutor(os.cpu_count()) as pool:
            measured = pool.map(lambda level: course(program, both, level, work, out), levels)
            for level, (mean, worst) in zip(levels, measured):
                asked = things(game, both / "assets/MODELS", level, names, out)
                print(f"{level}: colors differ by {mean:.1f}, most at " + ", ".join(f"{at} ({off:.1f})" for at, off in reversed(worst.items())) +
                      f"; outlines to look at: {', '.join(map(str, asked)) or 'none'}", flush=True)
    print(f"Pictures in {out}")


if __name__ == "__main__":
    main()
