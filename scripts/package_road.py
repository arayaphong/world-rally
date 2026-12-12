#!/usr/bin/env python3
"""Install the original Scotland graphics, course, and race configuration from a prepared game."""
import argparse
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("prepared_root", type=Path)
    parser.add_argument("install_root", type=Path)
    args = parser.parse_args()
    assets = ["wrf/BACK/BLOX00.RAW", "wrf/BACK/SKY00AP1.RAW",
              "wrf/BACK/SKY00AP2.RAW", "wrf/OBJS/OBJS00.MAW", "wrf/TEXT/TEXT00.MAW",
              "wrf/MUSIC/TRACK05.WAV", "wrf/SPL/ENGLAND.MOD",
              "wrf/DATA/CARS.MAW", "wrf/DATA/FONT8X82.COD", "wrf/DATA/FONT8X16.COD",
              "wrf/DATA/FNT32X32.COD", "wrf/DATA/SPD16X16.COD", "wrf/DATA/FON16X16.COD"]
    assets += [f"wrf/DATA/{part}.{ext}" for part in ("TYRES", "ENGINES") for ext in ("OFF", "256")]
    assets += [f"wrf/DATA/HERO{i}A.MAW" for i in range(8)]
    assets.append("wrf/DATA/SIN512.BIN")
    assets += [f"wrf/MAP/LEVEL00.{ext}" for ext in ("MAP", "OBJ", "POS", "COD")]
    for relative in assets:
        src, dst = args.prepared_root / relative, args.install_root / relative
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)


if __name__ == "__main__":
    main()
