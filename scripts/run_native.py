#!/usr/bin/env python3
"""Prepare the required assets, build the native game, and launch rally."""

import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
ZIP = ROOT / "game/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
INSTALL = ROOT / "build/native-game"


def main():
    if not ZIP.is_file():
        raise SystemExit(f"Game ZIP not found: {ZIP}")
    with TemporaryDirectory(prefix="rally-native-assets-") as directory:
        assets = Path(directory) / "assets"
        subprocess.run([sys.executable, "-B", ROOT / "scripts/prepare_native_resources.py", ZIP, assets],
                       check=True)
        subprocess.run(["bash", ROOT / "scripts/build_native_game.sh", assets, INSTALL], check=True)
    rally = INSTALL / "rally"
    os.execv(rally, [str(rally), *sys.argv[1:]])


if __name__ == "__main__":
    main()
