#!/usr/bin/env python3
"""Launch the latest native game, optionally rebuilding code, assets or both."""

import argparse
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parent
ZIP = ROOT / "game/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
INSTALL = ROOT / "build/native-game"


def rebuild(mode):
    build = ["bash", ROOT / "scripts/build_native_game.sh"]
    if mode == "code":
        subprocess.run([*build, "--code-only", INSTALL], check=True)
        return

    if not ZIP.is_file():
        raise SystemExit(f"Game ZIP not found: {ZIP}")
    if mode == "assets":
        build.append("--assets-only")
    with TemporaryDirectory(prefix="rally-native-assets-") as directory:
        assets = Path(directory) / "assets"
        subprocess.run([sys.executable, "-B", ROOT / "scripts/prepare_native_resources.py", ZIP, assets],
                       check=True)
        subprocess.run([*build, assets, INSTALL], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    parser.add_argument("--build", choices=("code", "assets", "all"),
                        help="rebuild before launch (default: use the last build)")
    args, game_args = parser.parse_known_args()
    rally = INSTALL / "rally"
    if args.build != "all" and not rally.is_file():
        parser.error("No native build found. Run ./run_native.py --build all first.")
    if args.build in ("code", "assets") and not (INSTALL / "manifest.json").is_file():
        parser.error("Missing native manifest. Run ./run_native.py --build all first.")
    if args.build:
        try:
            rebuild(args.build)
        except subprocess.CalledProcessError as error:
            raise SystemExit(f"Native build failed ({args.build}, exit {error.returncode}).") from None
    os.execv(rally, [str(rally), *game_args])


if __name__ == "__main__":
    main()
