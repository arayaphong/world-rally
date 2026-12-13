#!/usr/bin/env python3
"""Drive the native Scotland checkpoint through the first water crossing."""
import argparse
import json
from pathlib import Path
import shutil
import sys
from tempfile import TemporaryDirectory
import time

from PIL import Image

REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "scripts"))
from verify_native_routes import REFERENCE, launch, require


def capture(game, out, kind, timeout):
    event = game.wait(rf"^road_spray tick=(\d+) kind={kind} distance=([\d.]+) lateral=([-\d.]+)$",
                      timeout=timeout)
    # Let the presenter display the tick that emitted the event.
    time.sleep(.05)
    frame = out / f"{kind}.png"
    game.frame(frame)
    with Image.open(frame) as image:
        require(image.size == (320, 200), "unexpected native framebuffer size")
    return {"tick": int(event[1]), "distance": float(event[2]), "lateral": float(event[3]),
            "frame": frame.name}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True)
    reference = json.loads((REFERENCE / "scotland/candidate-observed.json").read_text())
    with TemporaryDirectory(prefix="rally-surface-") as name:
        work = Path(name)
        install = work / "game"
        shutil.copytree(args.install, install, symlinks=True)
        setup = install / "WorldRal/SETUP/SETUP.CFG"
        config = bytearray(setup.read_bytes())
        config[64] = 1
        setup.write_bytes(config)
        checkpoint = work / "scotland.bin"
        checkpoint.write_bytes(bytes.fromhex(reference["handoff"][-1]["state_hex"]))
        with launch(install, work, out, "scotland", "--scotland", checkpoint) as game:
            game.wait(r"^road_green$")
            game.window.key("Up", True)
            game.wait(r"^road_state .*lap=1\b")
            report = {"dust": capture(game, out, "dust", 8)}
            report["water"] = capture(game, out, "water", 42)
            game.window.key("Up", False)
            game.tap("Escape")
            game.wait(r"^road_pause active=1$")
            game.tap("Up")
            game.tap("Return")
            game.wait(r"^road_quit transition=1$")
            game.wait(r"^native_start_selection=0$")
            game.exit_menu()
            report["quit_to_menu_and_exit"] = True
    (out / "drive.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
