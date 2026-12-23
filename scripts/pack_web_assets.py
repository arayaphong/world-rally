#!/usr/bin/env python3
"""Pack prepared images and sound effects for the web build: pack_web_assets.py GAME_ROOT SITE_DIR

Images that share a palette go into one indexed PNG sheet. Effects are joined into one WAV.
SITE_DIR receives sheets/*.png, sfx.wav and assets.json, which tells the page how to split them.
"""
import base64
import json
from pathlib import Path
import sys
import wave

from PIL import Image


def pack(images, width):
    """Place the tallest images first in rows and return the height used."""
    x = y = row = 0
    for image in sorted(images, key=lambda i: (-i["image"].height, i["paths"][0])):
        w, h = image["image"].size
        if x + w > width:
            x, y, row = 0, y + row, 0
        image["at"] = (x, y)
        x, row = x + w, max(row, h)
    return y + row


def main():
    root, site = map(Path, sys.argv[1:3])
    palettes = {}
    for path in sorted((root / "assets").rglob("*.png")):
        with Image.open(path) as image:
            image.load()
        if image.mode != "P" or len(image.getpalette()) != 768:
            raise SystemExit(f"expected a 256-color indexed PNG: {path}")
        group = palettes.setdefault(bytes(image.getpalette()), {})
        tile = group.setdefault((image.size, image.tobytes()), {"image": image, "paths": []})
        tile["paths"].append(path.relative_to(root).as_posix())

    (site / "sheets").mkdir(parents=True)
    sheets = []
    for number, (palette, group) in enumerate(palettes.items()):
        tiles = list(group.values())
        width = max(max(t["image"].width for t in tiles), 1024 if len(tiles) > 1 else 0)
        height = pack(tiles, width)
        sheet = Image.new("P", (width, height))
        sheet.putpalette(palette)
        for tile in tiles:
            sheet.paste(tile["image"], tile["at"])
        name = f"sheets/{number:02}.png"
        sheet.save(site / name, optimize=True, bits=8)
        with Image.open(site / name) as saved:
            if bytes(saved.getpalette()) != palette:
                raise SystemExit(f"palette changed in {name}")
            for tile in tiles:
                (x, y), (w, h) = tile["at"], tile["image"].size
                if saved.crop((x, y, x + w, y + h)).tobytes() != tile["image"].tobytes():
                    raise SystemExit(f"pixels changed in {name}: {tile['paths'][0]}")
        sheets.append({"file": name, "tiles": [[*t["at"], *t["image"].size, t["paths"]] for t in tiles]})

    # Each effect keeps the bytes around its samples, which hold the rate and the loop points.
    effects, sound = [], b""
    for path in sorted((root / "assets/SFX").glob("*.wav")):
        with wave.open(str(path)) as source:
            if source.getparams()[:2] != (1, 1):
                raise SystemExit(f"expected 8-bit mono WAV: {path}")
            data = source.readframes(source.getnframes())
        whole = path.read_bytes()
        start = whole.index(data, whole.index(b"data") + 8)
        around = [base64.b64encode(part).decode() for part in (whole[:start], whole[start + len(data):])]
        effects.append([path.relative_to(root).as_posix(), len(sound), len(data), *around])
        sound += data
    with wave.open(str(site / "sfx.wav"), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(1)
        output.setframerate(11025)
        output.writeframes(sound)
    layout = {"sheets": sheets, "effects": effects}
    (site / "assets.json").write_text(json.dumps(layout, separators=(",", ":")))
    print(f"{sum(map(len, palettes.values()))} images in {len(sheets)} sheets, {len(effects)} effects")


if __name__ == "__main__":
    main()
