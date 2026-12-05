#!/usr/bin/env python3
"""Compare both routes through run.sh in private copies of a prepared game."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from verify_runner import verify_x11
from capture_reference import framebuffer_hash

ORIGINAL = "e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b"
EVENT = re.compile(r"^(?:exec_(?:path|state|params)|state_(?:source|vga|vga_after)|"
                   r"child_state_vga|\w+_state_vga|parent_state_readback|"
                   r"parent_\w+_status|start_rgb|hiscore_frame)=")


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_variant(source, runner, parent, output):
    with TemporaryDirectory(prefix="wrf-rally-game-") as work:
        game = Path(work) / "game"
        shutil.copytree(source, game)
        shutil.copyfile(runner, game / "runtime/wrf-runner")
        target = game / "WorldRal/RALLY.EXE"
        shutil.copyfile(parent, target)
        command = [game / "run.sh", "--step"]
        output.mkdir()
        summary = {"parent_sha256": sha(target), "runner_sha256": sha(runner)}

        def check_process(pid):
            argv = Path(f"/proc/{pid}/cmdline").read_bytes().split(b"\0")
            if argv[-2].decode() != str(target) or sha(target) != sha(parent):
                raise ValueError(f"launcher did not select the expected parent: {argv}")

        roots = subprocess.check_output([*command, "1.2"], text=True, timeout=10)
        summary["roots"] = [line for line in roots.splitlines() if line.startswith("roots_")]
        if summary["roots"] != ["roots_read_bytes=22", r"roots_program=C:\WorldRal", "roots_resources=C:\\wrf\\"]:
            raise ValueError(roots)
        for route, step in (("race", "3.8"), ("scores", "3.4")):
            args = ({"road_ready_frame": output / "scotland.png", "menu_frame": output / "menu.png"}
                    if route == "race" else {"frame": output / "scores.png"})
            trace = verify_x11(None, game, step, installed_command=[*command, step],
                               inspect_process=check_process, **args)
            # Compare observable ABI and scene events in order, independent of the C link map.
            events = [line for line in trace.splitlines() if EVENT.match(line)]
            for line in events:
                key, value = line.split("=", 1)
                if key in ("state_source", "state_vga", "parent_state_readback") or key.endswith("_state_vga"):
                    if not re.fullmatch("[0-9a-f]{438}", value):
                        raise ValueError(f"invalid 219-byte block in {line}")
            (output / f"{route}.trace").write_text("\n".join(events) + "\n")
            summary[route] = {"exec": [s.split("=", 1)[1] for s in events if s.startswith("exec_path=")],
                              "readbacks": sum(s.startswith("parent_state_readback=") for s in events),
                              "events_sha256": sha(output / f"{route}.trace")}
        summary["frame_rgb_fnv1a32"] = {n: framebuffer_hash(output / n) for n in ("menu.png", "scotland.png")}
        (game / "WorldRal/SETUP/SETUP.EXE").unlink()
        fail = subprocess.run([game / "run.sh", "--play"], capture_output=True, timeout=15)
        message = b"WRF loader error #7: int 21,4b - undefined error.\r\n"
        if fail.returncode != 7 or message not in fail.stdout:
            raise ValueError(f"missing SETUP: {fail.returncode}, {fail.stdout[-500:]}, {fail.stderr}")
        summary["missing_setup"] = {"exit": fail.returncode, "message": message.decode().rstrip()}
        return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("prepared_game", "runner", "rebuilt_exe", "new_output"):
        parser.add_argument(name, type=Path)
    a = parser.parse_args()
    src = a.prepared_game.resolve()
    original = src / "WorldRal/RALLY.EXE"
    if sha(original) != ORIGINAL or sha(a.rebuilt_exe) == ORIGINAL:
        raise ValueError("expected the reference game and a separately rebuilt RALLY.EXE")
    a.new_output.mkdir(parents=True)
    results = {}
    for name, parent in (("reference", original), ("rebuilt", a.rebuilt_exe)):
        results[name] = check_variant(src, a.runner, parent, a.new_output / name)
    (a.new_output / "comparison.json").write_text(json.dumps(results, indent=2) + "\n")
    for observation, expected in results["reference"].items():
        if observation != "parent_sha256" and results["rebuilt"][observation] != expected:
            raise ValueError(f"{observation} differs; inspect comparison.json and the event traces")
    print("Both game routes and missing SETUP match the reference.")


if __name__ == "__main__":
    main()
