#!/usr/bin/env python3
"""Install the selection and 16-course prerace scenes' named external resources."""
import argparse
from pathlib import Path
import shutil

DRIVERS = "DEWEYDEL KOSHIRO HAMADA AMBROISE MATHIAS CHUCKIE ROSEMARY BANNER".split()
ART = [
    "CUPBCK", "DRVBCK", "MAP", *DRIVERS,
    *(f"CUP{i}" for i in range(1, 5)),
    *(f"FLAG{i}{phase}" for phase in "AB" for i in range(1, 5)),
    "INTENGL", "INTBRAZ", "INTFRAN", "INTNY", "INTTOKY",
    "INTUTAH", "INTHAWA", "INTKYOT", "INTITAL", "INTHIMA",
    "INTCAR", "INTCAR2", "INTCAR3", "INTSMK", "INTSMK2", "INTSMK3", "INTSMK4",
]
ASSETS = [
    *(f"assets/GO/{name}.png" for name in ART),
    "data/SETUP/SETUP.CFG",
    "assets/DATA/FON16X16.png", "assets/DATA/FONT8X82.png",
    "assets/HISCORE/PORT16.png",
    "assets/SFX/select_appear.wav", "assets/SFX/select_whoosh.wav",
    "assets/SFX/select_move.wav", "assets/SFX/select_confirm.wav",
    "assets/SFX/select_bounce.wav",
    "assets/MUSIC/TRACK12.ogg", "assets/MUSIC/TRACK15.ogg",
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prepared", type=Path)
    parser.add_argument("install", type=Path)
    args = parser.parse_args()
    for name in ASSETS:
        dest = args.install / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(args.prepared / name, dest)


if __name__ == "__main__":
    main()
