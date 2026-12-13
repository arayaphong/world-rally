#!/usr/bin/env python3
"""Drive the native Scotland checkpoint into a wall and capture the result."""
import argparse
import json
from pathlib import Path
import re
import shutil
import sys
from tempfile import TemporaryDirectory

from PIL import Image

REPO = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(REPO / "scripts"))
from verify_native_routes import REFERENCE, launch, require


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True)

    reference = REFERENCE / "scotland/candidate-observed.json"
    state = json.loads(reference.read_text())["handoff"][-1]["state_hex"]
    with TemporaryDirectory(prefix="rally-wall-") as tmp:
        root = Path(tmp)
        install = root / "game"
        shutil.copytree(args.install, install, symlinks=True)
        checkpoint = root / "scotland.bin"
        checkpoint.write_bytes(bytes.fromhex(state))
        with launch(install, root, output, "wall", "--scotland", checkpoint) as game:
            game.wait(r"^road_green$")
            game.window.key("Up", True)
            game.wait(r"^road_state tick=140\b")
            game.window.key("Right", True)
            hit = game.wait(r"^road_contact tick=(\d+) object=(0x10[0-1][0-9a-f]) "
                            r"distance=([\d.]+) lateral=([-\d.]+) speed=(\d+)->(\d+)$", timeout=12)
            image = output / "wall-contact.png"
            game.frame(image)
            game.window.key("Right", False)
            game.window.key("Left", True)
            hit_distance = float(hit[3])
            while True:
                recovered = game.wait(r"^road_state tick=(\d+) speed=(\d+) distance=(\d+) lateral=(-?\d+)")
                require(int(recovered[1]) <= int(hit[1]) + 420, "car could not steer away from the wall")
                if int(recovered[3]) > hit_distance + 60 and int(recovered[4]) < 500:
                    break
            game.window.key("Left", False)
            game.window.key("Up", False)
            game.tap("Escape")
            game.wait(r"^road_pause active=1$")
            game.tap("Up")
            game.tap("Return")
            game.wait(r"^road_quit transition=1$")
            game.wait(r"^native_start_selection=0$")
            game.exit_menu()
        with Image.open(image) as frame:
            require(frame.size == (320, 200) and len(frame.convert("RGB").getcolors(64000)) >= 10,
                    "missing wall-contact framebuffer")
        tick, object_id, distance, lateral, before, after = hit.groups()
        require(0 <= int(after) < int(before), f"wall contact did not cut speed: {hit[0]}")
        result = {"tick": int(tick), "wall": object_id, "distance": float(distance),
                  "lateral": float(lateral), "speed_before": int(before), "speed_after": int(after),
                  "recovered": {"tick": int(recovered[1]), "speed": int(recovered[2]),
                                "distance": int(recovered[3]), "lateral": int(recovered[4])},
                  "frame": image.name, "quit_to_menu_and_exit": True}
        (output / "wall.json").write_text(json.dumps(result, indent=2) + "\n")


if __name__ == "__main__":
    main()
