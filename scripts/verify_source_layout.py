#!/usr/bin/env python3
"""Build and play both rally distributions from the current source layout."""

import argparse
from filecmp import cmp
import os
from pathlib import Path
from shutil import copy2
import subprocess
import sys
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / "IMPLEMENTATION_LOG/evidence"
RETAIL_ZIP = ROOT / "game/World_Rally_Fever_-_Born_on_the_Road_1996.zip"


def run_python(script, *args, **options):
    subprocess.run([sys.executable, "-B", script, *args], cwd=ROOT, check=True, **options)


def verify(assets, output):
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="rally-layout-") as directory:
        scratch = Path(directory)
        native = scratch / "native-game"
        probe = scratch / "probe"
        emulator = scratch / "rally"
        bundle = scratch / "install-test.pyz"
        installed = scratch / "Installed World Rally"

        subprocess.run(["bash", ROOT / "scripts/build_native_game.sh", assets, native], check=True)
        subprocess.run(["bash", ROOT / "scripts/build_native_runtime.sh", probe], check=True)
        subprocess.run(["bash", ROOT / "scripts/build_runner.sh", emulator], check=True)
        run_python("tools/prepare-world-rally/build_bundle.py", ROOT, bundle,
                   env={**os.environ, "PYTHONPATH": str(ROOT / "scripts")})
        copy2(RETAIL_ZIP, scratch / RETAIL_ZIP.name)
        run_python(bundle, "--output", installed)
        if not cmp(emulator, installed / "runtime/rally", shallow=False):
            raise ValueError("Standalone and bundled emulator executables differ")

        run_python("scripts/verify_native_module.py", probe, "--output", output / "loader.json")
        with (output / "native-boundary.json").open("w") as report:
            run_python(EVIDENCE / "2026-12-13-native-dos-boundary/check_native_boundary.py", native, stdout=report)
        run_python("scripts/verify_native_opening.py", native, native, output / "opening")
        run_python("scripts/verify_native_routes.py", native, output / "routes")
        run_python(EVIDENCE / "2026-12-13-runner-split/check_emulator.py",
                   installed, "runtime/rally", output / "emulator")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_assets", type=Path, help="prepared game root with wrf/ and WorldRal/")
    parser.add_argument("output", type=Path, help="new folder for reports and frames")
    args = parser.parse_args()
    verify(args.native_assets.resolve(), args.output.resolve())
