"""Check that the files rebuilt in the browser equal the prepared ones: compare_assets.py GAME_ROOT REBUILT"""
from pathlib import Path
import sys
import wave

from PIL import Image


def content(path):
    if path.suffix == ".png":
        with Image.open(path) as image:
            return image.mode, image.size, bytes(image.getpalette()), image.tobytes()
    if path.suffix == ".wav":
        with wave.open(str(path)) as sound:
            return sound.getparams(), sound.readframes(sound.getnframes())
    return path.read_bytes()


wanted, rebuilt = map(Path, sys.argv[1:3])
files = [p.relative_to(wanted) for p in (wanted / "assets").rglob("*") if p.is_file() and "MUSIC" not in p.parts]
for name in files:
    if content(wanted / name) != content(rebuilt / name):
        raise SystemExit(f"different content: {name}")
print(len(files))
