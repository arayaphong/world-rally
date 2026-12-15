"""Measure untraced --play and deliver the same X11 inputs around the same scene markers."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "scripts"))
from runner_x11 import RunnerWindow
from verify_runner import record_default_audio


def clients():
    reply = subprocess.check_output(["xprop", "-root", "_NET_CLIENT_LIST"], text=True)
    return set(re.findall(r"0x[0-9a-fA-F]+", reply))


def run(runner, root, out, menu_only, after_steer, direct_command=None):
    out.mkdir(parents=True)
    before = clients()
    begin = time.monotonic()
    issued = []
    env = dict(os.environ, WRF_SURVEY_FPS="1")
    env.pop("WRF_TRACE", None)
    with (out / "game.trace").open("w") as game, (out / "fps.trace").open("w") as stats:
        command = direct_command or [runner, "--play", root / "WorldRal/RALLY.EXE"]
        child = subprocess.Popen(["stdbuf", "-oL", "-eL", *command],
                                 stdout=game, stderr=stats, env=env)
        try:
            def wait(marker, limit):
                until = time.monotonic() + limit
                while time.monotonic() < until and child.poll() is None:
                    if marker in (out / "game.trace").read_text():
                        return
                    time.sleep(0.25)
                raise RuntimeError("missing scene marker: " + marker)

            def key(window, name, seconds):
                window.key(name, True)
                time.sleep(seconds)
                window.key(name, False)
                issued.append([round(time.monotonic() - begin, 3), name, seconds])
                time.sleep(0.3)

            wait("road_ready=object_offset=" if direct_command else "start_menu_frame=width=", 125)
            matches = [w for w in clients() - before if "World Rally Fever" in
                       subprocess.check_output(["xprop", "-id", w, "WM_NAME"], text=True)]
            if len(matches) != 1:
                raise RuntimeError("unique new game window expected: " + repr(matches))
            with RunnerWindow(int(matches[0], 16)) as window:
                if not direct_command:
                    (out / "start-begin.offset").write_text(str((out / "fps.trace").stat().st_size))
                    time.sleep(7)
                    (out / "start-end.offset").write_text(str((out / "fps.trace").stat().st_size))
                if not menu_only and not direct_command:
                    key(window, "Return", 0.35)
                    for page in ("cup", "driver", "name"):
                        wait("intro2_frame=page=" + page + " ", 25)
                        time.sleep(4.5 if page == "driver" else 0.45)
                        for _ in range(3 if page == "name" else 1):
                            key(window, "Return", 0.35)
                if not menu_only:
                    wait("road_ready=object_offset=", 100)
                    (out / "road-begin.offset").write_text(str((out / "fps.trace").stat().st_size))
                    (out / "road-ready.time").write_text(str(time.monotonic() - begin))
                    with record_default_audio(out / "road-monitor.s16"):
                        window.key("Up", True)
                        issued.append([round(time.monotonic() - begin, 3), "Up pressed"])
                        try:
                            time.sleep(6)
                            window.save_frame(out / "accelerating.png")
                            key(window, "Right", 0.4)
                            time.sleep(after_steer)
                        finally:
                            window.key("Up", False)
                            issued.append([round(time.monotonic() - begin, 3), "Up released"])
                        time.sleep(1.5)
                        window.save_frame(out / "driving.png")
                    (out / "road-end.offset").write_text(str((out / "fps.trace").stat().st_size))
                window.close()
            child.wait(timeout=6)
        finally:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)
            (out / "keys.json").write_text(json.dumps(issued, indent=2) + "\n")
        return child.returncode


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runner", type=Path)
    parser.add_argument("root", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--menu-only", action="store_true")
    parser.add_argument("--after-steer", type=float, default=5.0,
                        help="seconds to keep accelerating after the steering input (default 5)")
    args = parser.parse_args()
    sys.exit(run(args.runner.resolve(), args.root.resolve(), args.output, args.menu_only, args.after_steer))
