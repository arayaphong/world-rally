#!/usr/bin/env python3
"""Install all 16 courses' graphics, maps, music, and shared race resources from a prepared game."""
import argparse
import shutil
from pathlib import Path

from course_catalog import COURSES

ASSETS = [
    *(asset
      for course in COURSES
      for asset in (
          f"assets/BACK/BLOX{course.level}.png",
          f"assets/BACK/SKY{course.level}AP1.png",
          f"assets/BACK/SKY{course.level}AP2.png",
          *(f"assets/OBJS/OBJS{course.level}/{i:02d}.png" for i in range(course.objects)),
          f"assets/OBJS/OBJS{course.level}_contacts.txt",
          *(f"assets/TEXT/TEXT{course.level}/{i:02d}.png" for i in range(course.textures)),
          f"assets/MAP/LEVEL{course.level}.png",
          *(f"assets/MAP/LEVEL{course.level}.{ext}" for ext in ("MAP", "OBJ", "POS")),
      )),
    *(f"assets/MUSIC/TRACK{track:02d}.ogg" for track in sorted({course.music for course in COURSES})),
    "assets/SFX/engine_startup.wav", "assets/SFX/engine.wav", "assets/SFX/lap_beep.wav",
    "assets/SFX/long_fall.wav", "assets/SFX/hit_wall.wav", "assets/SFX/jump_up.wav",
    "assets/SFX/landing.wav", "assets/SFX/skid_turn.wav", "assets/SFX/skid_brake.wav", "assets/SFX/car_impact.wav",
    "assets/SFX/ai_weapon.wav", "assets/SFX/crash_rock.wav", "assets/SFX/crash_wood.wav",
    "assets/SFX/crash_tree.wav", "assets/SFX/crash_pole.wav", "assets/SFX/crash_bush.wav",
    "assets/SFX/crash_iron.wav", "assets/SFX/crash_special.wav", "assets/SFX/use_weapon.wav",
    "assets/SFX/hit_crate.wav", "assets/SFX/bomb_explode.wav", "assets/SFX/reverse_hit.wav",
    "assets/SFX/collect_weapon.wav", "assets/SFX/finish_boo.wav", "assets/SFX/finish_cheer.wav",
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
