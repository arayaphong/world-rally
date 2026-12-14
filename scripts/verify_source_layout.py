#!/usr/bin/env python3
"""Build and verify the native rally distribution from the current source layout."""

import argparse
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / "IMPLEMENTATION_LOG/evidence"


def run_python(script, *args, **options):
    subprocess.run([sys.executable, "-B", script, *args], cwd=ROOT, check=True, **options)


def verify(assets, output):
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="rally-layout-") as directory:
        native = Path(directory) / "native-game"

        subprocess.run(["bash", ROOT / "scripts/build_native_game.sh", assets, native], check=True)

        with (output / "native-boundary.json").open("w") as report:
            run_python(EVIDENCE / "2026-12-13-native-dos-boundary/check_native_boundary.py", native, stdout=report)
        with (output / "front-scores.json").open("w") as report:
            run_python("scripts/verify_front_scores.py", native, stdout=report)
        run_python("scripts/verify_native_routes.py", native, output / "routes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_assets", type=Path, help="prepared game root with wrf/ and WorldRal/")
    parser.add_argument("output", type=Path, help="new folder for reports and frames")
    args = parser.parse_args()
    verify(args.native_assets.resolve(), args.output.resolve())
