#!/usr/bin/env python3
"""Make a disposable DOS WAV input from the user's retail ZIP, without launching the game."""
import argparse
from hashlib import file_digest
from pathlib import Path
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts"))
from disc import extract
from rip_wrf_audio import rip


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    dest = args.output.resolve()
    dest.mkdir(parents=True)
    with TemporaryDirectory(dir=dest) as scratch:
        image, cue = Path(scratch) / "WRF.bin", Path(scratch) / "WRF.cue"
        with ZipFile(args.archive) as z:
            for name in z.namelist():
                if name.startswith("WorldRal/") and not name.startswith("WorldRal/DOSBOX/") and (
                        name.endswith(".EXE") or name in ("WorldRal/LOGO/LOGO.DAT", "WorldRal/SETUP/SETUP.CFG")):
                    z.extract(name, dest)
            with z.open("WorldRal/WRF.GOG") as src, image.open("wb") as out:
                shutil.copyfileobj(src, out, 1024 * 1024)
            cue.write_bytes(z.read("WorldRal/WRF.DAT").replace(b'"WRF.GOG"', b'"WRF.bin"', 1))
        extract(image, dest / "wrf")
        rip(cue, image, dest / "wrf/MUSIC")
    (dest / "WorldRal/ROOTS.DIR").write_bytes(b"C:\\WorldRal\r\nC:\\wrf\\\r\n")
    shutil.copyfile(ROOT / "tools/dosbox/dosbox-world-rally.conf", dest / "dosbox-world-rally.conf")
    subprocess.run([sys.executable, "-B", ROOT / "scripts/apply_wav_patch.py", "--root", dest,
                    "--report", dest / "wav-patch.json"], check=True)
    with (dest / "WorldRal/ROAD.EXE").open("rb") as exe:
        if file_digest(exe, "sha256").hexdigest() != "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a":
            raise ValueError("unexpected DOS WAV build")


if __name__ == "__main__":
    main()
