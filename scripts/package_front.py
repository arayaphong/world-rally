#!/usr/bin/env python3
"""Install the front scenes' art, music, fonts and writable game data."""
import argparse
import shutil
from pathlib import Path


def install(source, dest):
    paths = [
        "WorldRal/SETUP/SETUP.CFG", "WorldRal/HISCORE/HISCORE.DAT", "WorldRal/LOGO/LOGO.DAT",
        "wrf/LOGO/SPLIT.RAW", "wrf/START/BG_LOGO.RAW", "wrf/DATA/FONT8X82.COD",
        "wrf/DATA/FON16X16.COD", "wrf/DATA/SETUP4.RAW", "wrf/HISCORE/FLG_TILE.RAW",
        "wrf/HISCORE/PORT16.RAW", "wrf/MUSIC/TRACK16.WAV", "wrf/MUSIC/TRACK19.WAV",
        "wrf/SPL/EXTRA.MOD", "wrf/SETUP/ENGLISH.LNG", "wrf/SETUP/FRENCH.LNG",
        "wrf/SETUP/BE.KB", "wrf/SETUP/UK.KB",
    ]
    layers = [f"ASIZ{i}.PAR" for i in range(1, 8)]
    layers += ["KOSHF.PAR", "MATF.PAR", "SMILSZ1.PAR", "SMILSZ2.PAR", "INTROP1.PAR",
               "INTROP2.PAR", "INTROP3.RAW", "INTROBCK.RAW", "ASIZ9.RAW", "TITLE.RAW", "BI_BG1.RAW"]
    paths.extend("wrf/BIGI/" + name for name in layers)
    for name in paths:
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
