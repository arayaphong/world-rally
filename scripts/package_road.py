#!/usr/bin/env python3
"""Install the original Scotland graphics, course, and race configuration from a prepared game."""
import argparse
import shutil
from pathlib import Path


ASSETS = [
    "assets/BACK/BLOX00.png", "assets/BACK/SKY00AP1.png", "assets/BACK/SKY00AP2.png",
    *(f"assets/OBJS/OBJS00/{i:02d}.png" for i in range(29)),
    "assets/OBJS/OBJS00_contacts.txt",
    *(f"assets/TEXT/TEXT00/{i:02d}.png" for i in range(20)),
    "assets/MUSIC/TRACK05.ogg",
    "assets/SFX/engine_startup.wav", "assets/SFX/engine.wav", "assets/SFX/car_impact.wav",
    "assets/SFX/countdown_red.wav", "assets/SFX/countdown_green.wav",
    *(f"assets/DATA/CARS/{variant}/{i:02d}.png"
      for variant in ("base", "tyres0", "tyres1", "engine0", "engine1", "engine2", "engine3")
      for i in range(27)),
    "assets/DATA/FONT8X82.png", "assets/DATA/FONT8X16.png",
    "assets/DATA/FNT32X32.png", "assets/DATA/SPD16X16.png", "assets/DATA/FON16X16.png",
    "assets/DATA/DUST.png", "assets/DATA/DUST2.png",
    "assets/DATA/IMPACT1.png",
    *(f"assets/DATA/HERO{hero}/{i:02d}.png" for hero in range(8) for i in range(27)),
    "assets/DATA/SIN512.BIN",
    "assets/MAP/LEVEL00.png",
    *(f"assets/MAP/LEVEL00.{ext}" for ext in ("MAP", "OBJ", "POS")),
]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prepared_root", type=Path)
    parser.add_argument("install_root", type=Path)
    args = parser.parse_args()
    for relative in ASSETS:
        src, dst = args.prepared_root / relative, args.install_root / relative
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)


if __name__ == "__main__":
    main()
