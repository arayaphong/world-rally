"""Run a single cup from START with the existing grid driver, in a disposable DOS tree."""
from pathlib import Path
import gzip
import sys

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / "2026-12-15-menu-to-finish"
SAVES = HERE.parent / "2026-12-16-cup-restart/recorded"
sys.path.insert(0, str(BASE))
import drive
from collect import archive, events
from drive import digest, require

CFG = "WorldRal/SETUP/SETUP.CFG"
CUPS = {1: "amateur", 2: "pro-am", 3: "pro"}
ASSETS = [CFG] + ["WorldRal/" + k for k in drive.REF] + [
    f"wrf/MAP/LEVEL{a}{b}.MAP" for a in range(4) for b in range(4)
] + [f"wrf/MUSIC/TRACK{n:02d}.WAV" for n in range(2, 20)]


def profile(cup):
    data = gzip.decompress((SAVES / "save-7/AFTER.CFG.gz").read_bytes())
    require(len(data) == 68 and data[57] == 7, "Pro unlock")
    stock = data[:57] + b"\0" + data[58:]
    require(digest(stock) == "a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076", "CFG")
    return data if cup == 3 else stock


def intro(cup):
    source = (drive.TESTS / "intro2_checkpoints.S").read_text()
    at = "    lea edx,[ebp + cup]"
    require(cup in CUPS and source.count(at) == 1, "cup checkpoint")
    return f".set CUP_ID,{cup}\n" + source.replace(at, (HERE / "cup.S").read_text() + at)


def run(root, dosbox, cup, cycles):
    name = f"{CUPS[cup]}-{cycles}"
    out = root / name
    drive.run(root / "game", dosbox, out, cycles, 780, intro_source=intro(cup),
              config=profile(cup), assets=ASSETS)
    work = out / "work"
    require((work / CFG).read_bytes() == profile(cup), "config changed")
    archive(out, root / "recorded" / name)


if __name__ == "__main__":
    run(Path(sys.argv[1]).resolve(), Path(sys.argv[2]).resolve(), *map(int, sys.argv[3:]))
