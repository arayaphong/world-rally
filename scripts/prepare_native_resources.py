#!/usr/bin/env python3
"""Prepare native game data directly from the retail ZIP without installing the DOS program."""
import argparse
from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from package_front import ASSETS as FRONT_ASSETS
from package_road import ASSETS as ROAD_ASSETS
from package_selection import ASSETS as SELECTION_ASSETS
from rip_wrf_audio import rip
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools/prepare-world-rally"))
from disc import DataTrack

ASSETS = set(FRONT_ASSETS) | set(ROAD_ASSETS) | set(SELECTION_ASSETS)
OPTIONAL_ASSETS = {"WorldRal/HISCORE/HISCORE.DAT"}
INSTALL_ASSETS = {name for name in ASSETS if name.startswith("WorldRal/")}
MUSIC = {name for name in ASSETS if name.startswith("wrf/MUSIC/")}
TRACKS = {int(Path(name).stem.removeprefix("TRACK")) for name in MUSIC}
DISC_ASSETS = ASSETS - INSTALL_ASSETS - MUSIC


def prepare(archive, target):
    target = target.resolve()
    if target.exists() and (not target.is_dir() or any(target.iterdir())):
        raise ValueError("resource destination must be new or empty")
    target.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=target.parent, prefix=".wrf-disc-") as scratch:
        tmp = Path(scratch)
        game = tmp / "resources"
        image, cue = tmp / "WRF.bin", tmp / "WRF.cue"
        with ZipFile(archive) as z:
            with z.open("WorldRal/WRF.GOG") as src, image.open("wb") as dst:
                shutil.copyfileobj(src, dst, 1024 * 1024)
            cue.write_bytes(z.read("WorldRal/WRF.DAT").replace(b'"WRF.GOG"', b'"WRF.bin"', 1))
            members = set(z.namelist())
            for name in sorted(INSTALL_ASSETS):
                if name in OPTIONAL_ASSETS and name not in members:
                    continue
                path = game / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(z.read(name))
        # rip verifies both CUE and full BIN before exposing the PCM.
        rip(cue, image, game / "wrf/MUSIC", only=TRACKS)
        with image.open("rb") as src:
            track = DataTrack(src)
            assets = game / "wrf"
            for path, sector, size in track.entries(track.root, assets, set()):
                if path.relative_to(game).as_posix() not in DISC_ASSETS:
                    continue
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as dst:
                    for block in track.payload(sector, size):
                        dst.write(block)
        missing = sorted(name for name in ASSETS - OPTIONAL_ASSETS if not (game / name).is_file())
        if missing:
            raise ValueError("Missing native resources: " + ", ".join(missing))
        game.replace(target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("retail_zip", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    prepare(args.retail_zip, args.destination)
