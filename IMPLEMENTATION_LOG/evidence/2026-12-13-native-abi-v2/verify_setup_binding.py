"""Rebind acceleration in SETUP and drive with it in the native game."""

import argparse
import json
from pathlib import Path
import re
import shutil
import sys
from tempfile import TemporaryDirectory
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "scripts"))
from verify_native_routes import REFERENCE, launch, require, startup


def verify(install, out):
    checkpoint = json.loads((REFERENCE / "scotland/candidate-observed.json").read_text())["handoff"][-1]
    with TemporaryDirectory(prefix="wrf-rebind-") as folder:
        work = Path(folder)
        root = Path(shutil.copytree(install, work / "game"))
        config = root / "WorldRal/SETUP/SETUP.CFG"
        original = config.read_bytes()
        with launch(root, work, out, "setup") as game:
            startup(game)
            game.tap("Down")
            game.wait(r"^native_start_selection=1$")
            game.tap("Return")
            game.wait(r"^module_load=front scene=0$")
            for key in (
                "Down", "Return", "Return",  # Controls, then Keyboard
                "Return", "space",            # Bind accelerate to Space
                "Up", "Up", "Return",        # Save Keyboard
                "Up", "Up", "Return",        # Save Controls
                "Up", "Up", "Up", "Return",  # Save SETUP.CFG
            ):
                game.tap(key)
            game.wait(r"^native_start_selection=0$")
            game.exit_menu()
        updated = config.read_bytes()
        require(updated == original[:13] + bytes([57]) + original[14:],
                "SETUP did not encode Space as the original key byte")

        state = work / "scotland.bin"
        state.write_bytes(bytes.fromhex(checkpoint["state_hex"]))
        with launch(root, work, out, "rebound-road", "--scotland", str(state)) as game:
            game.wait(r"^road_green$")
            game.window.key("Up", True)
            time.sleep(.25)
            game.window.key("Up", False)
            game.wait(r"^native_key=1 pressed=0$")
            require(not re.search(r"^road_state .*throttle=1 ", game.trace.read_text(), re.M),
                    "old Up binding still accelerates")
            game.window.key("space", True)
            game.wait(r"^road_state .*speed=[1-9]\d* .*throttle=1 ", timeout=5)
            game.window.key("space", False)
            game.wait(r"^road_state .*throttle=0 ", timeout=5)
            game.window.close()
            require(game.proc.wait(timeout=5) == 0, "road failed to close")
    return {"setup_bytes": len(updated), "offset": 13, "stored_accelerate_byte": updated[13],
            "old_up_inactive": True, "space_accelerates": True, "space_release": True}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    result = verify(args.install.resolve(), args.output.resolve())
    (args.output / "binding.json").write_text(json.dumps(result, indent=2) + "\n")
