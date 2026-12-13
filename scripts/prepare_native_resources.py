#!/usr/bin/env python3
"""Prepare native game data directly from the retail ZIP without installing the DOS program."""
import argparse
from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from rip_wrf_audio import rip
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools/prepare-world-rally"))
from disc import DataTrack

ROAD_DATA = {
    "DATA/SIN512.BIN",
    "DATA/TYRES.256", "DATA/TYRES.OFF",
    "DATA/ENGINES.256", "DATA/ENGINES.OFF",
}
DATA_SUFFIXES = {".RAW", ".MAW", ".DAT", ".COD", ".PAR", ".MAP", ".OBJ", ".POS", ".MOD", ".KB", ".LNG"}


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
            for name in ("WorldRal/LOGO/LOGO.DAT", "WorldRal/SETUP/SETUP.CFG"):
                path = game / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(z.read(name))
        # rip verifies both CUE and full BIN before exposing the PCM.
        rip(cue, image, game / "wrf/MUSIC", only={5, 12, 15, 16, 19})
        with image.open("rb") as src:
            track = DataTrack(src)
            assets = game / "wrf"
            for path, sector, size in track.entries(track.root, assets, set()):
                if path.suffix not in DATA_SUFFIXES and path.relative_to(assets).as_posix() not in ROAD_DATA:
                    continue
                path.parent.mkdir(parents=True, exist_ok=True)
                with path.open("xb") as dst:
                    for block in track.payload(sector, size):
                        dst.write(block)
        game.replace(target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("retail_zip", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    prepare(args.retail_zip, args.destination)
