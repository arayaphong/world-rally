#!/usr/bin/env python3
"""Install the front scenes' art, music, fonts and writable game data."""
import argparse
import shutil
from pathlib import Path


PAR_LAYERS = [
    *(f"ASIZ{i}.PAR" for i in range(1, 8)),
    "KOSHF.PAR", "MATF.PAR", "SMILSZ1.PAR", "SMILSZ2.PAR", "INTROP1.PAR",
    "INTROP2.PAR",
]
PAR_PALETTES = {
    f"assets/BIGI/{Path(name).stem}.png": (
        f"assets/BIGI/{name}",
        "assets/BIGI/INTROP3.RAW" if name.startswith("INTROP") else "assets/BIGI/INTROBCK.RAW",
    )
    for name in PAR_LAYERS
}
LAYERS = [
    *(f"{Path(name).stem}.png" for name in PAR_LAYERS),
    "INTROP3.png", "INTROBCK.png", "ASIZ9.png", "TITLE.png", "BI_BG1.png",
]
ASSETS = [
    "data/SETUP/SETUP.CFG", "data/HISCORE/HISCORE.DAT",
    "assets/LOGO/LOGO0.png", "assets/LOGO/LOGO1.png",
    "assets/LOGO/SPLIT.png", "assets/START/BG_LOGO.png", "assets/DATA/FONT8X82.png",
    "assets/DATA/FON16X16.png", "assets/DATA/SETUP4.png", "assets/HISCORE/FLG_TILE.png",
    "assets/HISCORE/PORT16.png", "assets/MUSIC/TRACK16.ogg", "assets/MUSIC/TRACK19.ogg",
    "assets/SFX/menu_click.wav", "assets/SFX/menu_select.wav",
    "assets/SETUP/ENGLISH.LNG", "assets/SETUP/FRENCH.LNG",
    "assets/SETUP/BE.KB", "assets/SETUP/UK.KB",
    *(f"assets/BIGI/{name}" for name in LAYERS),
]


def install(source, dest):
    for name in ASSETS:
        target = dest / name
        target.parent.mkdir(parents=True, exist_ok=True)
        if name.endswith(("HISCORE.DAT", "SETUP.CFG")) and (target.exists() or not (source / name).exists()):
            continue
        shutil.copyfile(source / name, target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prepared_root", type=Path)
    parser.add_argument("installation_root", type=Path)
    args = parser.parse_args()
    install(args.prepared_root, args.installation_root)
