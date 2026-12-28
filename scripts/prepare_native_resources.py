#!/usr/bin/env python3
"""Prepare native game data directly from the retail ZIP without installing the DOS program."""
import argparse
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory
from zipfile import ZipFile

from audio_convert import DESERT_SFX, ENGLAND_SFX, EXTRA_SFX, NEWYORK_SFX, extract_mod_sfx, wav_to_ogg
from disc import DataTrack
from indexed_png import (
    apply_car_details, cod_to_png, encode_indexed_png, logo_dat_to_pngs,
    maw_indexed_frames, maw_motion_frames, maw_object_contacts_text,
    par_to_png, raw_to_png,
)
from package_front import ASSETS as FRONT_ASSETS, PAR_PALETTES
from course_catalog import COURSES
from course_json import BINARY as COURSE_FILES, to_json
from package_road import ASSETS as ROAD_ASSETS
from package_selection import ASSETS as SELECTION_ASSETS
from rip_wrf_audio import rip

ASSETS = set(FRONT_ASSETS) | set(ROAD_ASSETS) | set(SELECTION_ASSETS)
OPTIONAL_ASSETS = {"data/HISCORE/HISCORE.DAT"}
INSTALL_ASSETS = {name for name in ASSETS if name.startswith("data/")}
MUSIC = {name for name in ASSETS if name.startswith("assets/MUSIC/")}
SFX_ASSETS = {name for name in ASSETS if name.startswith("assets/SFX/")}
TRACKS = {int(Path(name).stem.removeprefix("TRACK")) for name in MUSIC}
LOGO_ASSETS = {"assets/LOGO/LOGO0.png", "assets/LOGO/LOGO1.png"}
COD_SPECS = {
    "assets/DATA/FONT8X82.png": ("assets/DATA/FONT8X82.COD", 8, 8, 99, "assets/START/BG_LOGO.RAW"),
    "assets/DATA/FON16X16.png": ("assets/DATA/FON16X16.COD", 16, 16, 43, "assets/START/BG_LOGO.RAW"),
    "assets/DATA/FONT8X16.png": ("assets/DATA/FONT8X16.COD", 8, 16, 11, "assets/BACK/BLOX00.RAW"),
    "assets/DATA/SPD16X16.png": ("assets/DATA/SPD16X16.COD", 16, 16, 11, "assets/BACK/BLOX00.RAW"),
    "assets/DATA/FNT32X32.png": ("assets/DATA/FNT32X32.COD", 32, 32, 22, "assets/BACK/BLOX00.RAW"),
    **{f"assets/MAP/LEVEL{code}.png": (f"assets/MAP/LEVEL{code}.COD", 96, 96, 1, f"assets/BACK/BLOX{code}.RAW")
       for code, *_ in COURSES},
    "assets/DATA/IMPACT1.png": ("assets/DATA/IMPACT1.COD", 24, 24, 4, "assets/BACK/BLOX00.RAW"),
    "assets/DATA/DUST.png": ("assets/DATA/DUST.COD", 176, 51, 18, "assets/BACK/BLOX00.RAW"),
    "assets/DATA/DUST2.png": ("assets/DATA/DUST2.COD", 152, 40, 18, "assets/BACK/BLOX00.RAW"),
}
COURSE_ASSETS = {f"assets/MAP/LEVEL{course.level}.json" for course in COURSES}
MAW_ASSETS = {
    name for name in ASSETS
    if name.startswith(("assets/OBJS/OBJS", "assets/TEXT/TEXT", "assets/DATA/CARS/", "assets/DATA/HERO"))
}
DISC_ASSETS = ASSETS - INSTALL_ASSETS - MUSIC - LOGO_ASSETS - SFX_ASSETS


def _write_bytes(path, payload):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(payload)


def _write_frames(game, prefix, frames, palette, *, transparent_zero):
    for i, (w, h, pixels) in enumerate(frames):
        _write_bytes(game / f"{prefix}/{i:02d}.png",
                     encode_indexed_png(w, h, palette, bytes(pixels), transparent_zero=transparent_zero))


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
                zip_name = "WorldRal/" + name.removeprefix("data/")
                if name in OPTIONAL_ASSETS and zip_name not in members:
                    continue
                _write_bytes(game / name, z.read(zip_name))
            if LOGO_ASSETS & ASSETS:
                for idx, png in enumerate(logo_dat_to_pngs(z.read("WorldRal/LOGO/LOGO.DAT"))):
                    _write_bytes(game / f"assets/LOGO/LOGO{idx}.png", png)
        # rip verifies both CUE and full BIN before exposing the PCM.
        wav_dir = tmp / "music-wav"
        rip(cue, image, wav_dir, only=TRACKS)
        for num in sorted(TRACKS):
            wav_to_ogg(wav_dir / f"TRACK{num:02}.WAV", game / f"assets/MUSIC/TRACK{num:02}.ogg")
        par_targets = {}
        cod_targets = {}
        raw_targets = {}
        copy_targets = set()
        needed_palettes = {f"assets/BACK/BLOX{code}.RAW" for code, *_ in COURSES}
        maw_sources = {
            *(f"assets/OBJS/OBJS{code}.MAW" for code, *_ in COURSES),
            *(f"assets/TEXT/TEXT{code}.MAW" for code, *_ in COURSES),
            "assets/DATA/CARS.MAW", "assets/DATA/TYRES.256", "assets/DATA/TYRES.OFF",
            "assets/DATA/ENGINES.256", "assets/DATA/ENGINES.OFF",
            *(f"assets/DATA/HERO{i}A.MAW" for i in range(8)),
        }
        course_sources = {f"assets/MAP/LEVEL{course.level}.{kind}" for course in COURSES for kind in COURSE_FILES}
        mod_sources = {"assets/SPL/EXTRA.MOD", "assets/SPL/ENGLAND.MOD", "assets/SPL/NEWYORK.MOD", "assets/SPL/DESERT.MOD"}
        for name in DISC_ASSETS:
            if name in PAR_PALETTES:
                par_src, pal_src = PAR_PALETTES[name]
                par_targets[par_src] = (name, pal_src)
                needed_palettes.add(pal_src)
            elif name in COD_SPECS:
                cod_src, w, h, count, pal_src = COD_SPECS[name]
                cod_targets[cod_src] = (name, w, h, count, pal_src)
                needed_palettes.add(pal_src)
            elif name in MAW_ASSETS or name in COURSE_ASSETS:
                continue
            elif name.endswith(".png"):
                raw_targets[name[:-4] + ".RAW"] = name
            else:
                copy_targets.add(name)
        disc_sources = (
            set(par_targets) | set(cod_targets) | set(raw_targets) | copy_targets
            | needed_palettes | maw_sources | mod_sources | course_sources
        )

        palettes = {}
        blobs = {}
        with image.open("rb") as src:
            track = DataTrack(src)
            assets = game / "assets"
            for path, sector, size in track.entries(track.root, assets, set()):
                rel = path.relative_to(game).as_posix()
                if rel not in disc_sources:
                    continue
                payload = b"".join(track.payload(sector, size))
                if rel in copy_targets:
                    _write_bytes(path, payload)
                if rel in raw_targets:
                    _write_bytes(game / raw_targets[rel], raw_to_png(payload))
                if rel in needed_palettes:
                    palettes[rel] = payload[32:800]
                if rel in par_targets or rel in cod_targets or rel in maw_sources | mod_sources | course_sources:
                    blobs[rel] = payload
        for par_src, (dest_name, pal_src) in par_targets.items():
            _write_bytes(game / dest_name, par_to_png(blobs[par_src], palettes[pal_src]))
        for cod_src, (dest_name, w, h, count, pal_src) in cod_targets.items():
            _write_bytes(game / dest_name, cod_to_png(blobs[cod_src], w, h, count, palettes[pal_src]))

        for course in COURSES:
            code = course.level
            pal = palettes[f"assets/BACK/BLOX{code}.RAW"]
            files = (blobs[f"assets/MAP/LEVEL{code}.{kind}"] for kind in COURSE_FILES)
            _write_bytes(game / f"assets/MAP/LEVEL{code}.json", to_json(*files).encode("ascii"))
            _write_frames(game, f"assets/OBJS/OBJS{code}",
                          maw_indexed_frames(blobs[f"assets/OBJS/OBJS{code}.MAW"], course.objects, 120, 800),
                          pal, transparent_zero=True)
            _write_bytes(game / f"assets/OBJS/OBJS{code}_contacts.txt",
                         maw_object_contacts_text(blobs[f"assets/OBJS/OBJS{code}.MAW"], course.objects).encode("ascii"))
            _write_frames(game, f"assets/TEXT/TEXT{code}",
                          maw_indexed_frames(blobs[f"assets/TEXT/TEXT{code}.MAW"], course.textures, 408, 72),
                          pal, transparent_zero=False)
        road_pal = palettes["assets/BACK/BLOX00.RAW"]
        body = maw_motion_frames(blobs["assets/DATA/CARS.MAW"], is_body=True)
        _write_frames(game, "assets/DATA/CARS/base", body, road_pal, transparent_zero=True)
        tyres = blobs["assets/DATA/TYRES.256"]
        tyre_parts = blobs["assets/DATA/TYRES.OFF"]
        engines = blobs["assets/DATA/ENGINES.256"]
        engine_parts = blobs["assets/DATA/ENGINES.OFF"]
        for tyre in range(2):
            rolling = apply_car_details(body, tyre_parts, tyres, 4, tyre)
            _write_frames(game, f"assets/DATA/CARS/tyres{tyre}", rolling, road_pal, transparent_zero=True)
            for phase in range(2):
                close = apply_car_details(rolling, engine_parts, engines, 1, phase)
                _write_frames(game, f"assets/DATA/CARS/engine{2 * tyre + phase}",
                              close, road_pal, transparent_zero=True)
        for hero in range(8):
            _write_frames(game, f"assets/DATA/HERO{hero}",
                          maw_motion_frames(blobs[f"assets/DATA/HERO{hero}A.MAW"], is_body=False),
                          road_pal, transparent_zero=True)
        for rel_path, wav_bytes in {
            **extract_mod_sfx(blobs["assets/SPL/EXTRA.MOD"], EXTRA_SFX),
            **extract_mod_sfx(blobs["assets/SPL/ENGLAND.MOD"], ENGLAND_SFX),
            **extract_mod_sfx(blobs["assets/SPL/NEWYORK.MOD"], NEWYORK_SFX),
            **extract_mod_sfx(blobs["assets/SPL/DESERT.MOD"], DESERT_SFX),
        }.items():
            if rel_path in SFX_ASSETS:
                _write_bytes(game / rel_path, wav_bytes)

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
