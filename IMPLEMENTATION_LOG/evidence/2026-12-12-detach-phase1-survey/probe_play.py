"""Drive the ordinary --play entry without requiring original LE instruction addresses."""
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


def probe(runner, root, route, output, escape_hold):
    output.mkdir(parents=True)
    events = []
    trace = output / "play.trace"
    clock = time.monotonic
    start = clock()

    def event(name):
        events.append([round(clock() - start, 3), name])

    def log():
        return trace.read_text(errors="replace")

    def wait(pattern, seconds, offset=0):
        deadline = clock() + seconds
        while clock() < deadline:
            found = re.search(pattern, log()[offset:], re.MULTILINE)
            if found:
                return found
            if child.poll() is not None:
                break
            time.sleep(0.12)
        return None

    def tap(window, key, duration=0.25):
        window.key(key, True)
        time.sleep(duration)
        window.key(key, False)
        event(key)
        time.sleep(0.30)

    def snap(window, name):
        window.save_frame(output / (name + ".png"))
        event(name)

    with trace.open("w") as stream:
        child = subprocess.Popen(["stdbuf", "-oL", "-eL", runner, "--play", root / "WorldRal/RALLY.EXE"],
                                 env=dict(os.environ, WRF_TRACE="1"), stdout=stream, stderr=subprocess.STDOUT)
        try:
            xid = wait(r"^x11_window=([a-f0-9]+)$", 5)
            if not xid or not wait(r"^x11_menu_presented=1$", 70):
                return
            with RunnerWindow(int(xid[1], 16)) as window:
                time.sleep(0.35)
                snap(window, "menu")
                if route == "scores":
                    tap(window, "Down")
                    snap(window, "down-one")
                    tap(window, "Down")
                    snap(window, "down-two")
                offset = len(log())
                tap(window, "Return")
                if route == "scores":
                    wait(r"^hiscore_read=|^x11_hiscore_presented=", 12, offset)
                    time.sleep(2)
                    if child.poll() is None:
                        snap(window, "after-enter")
                        tap(window, "Escape", escape_hold)
                        returned = wait(r"^x11_menu_presented=1$", 15 if escape_hold > 1 else 8, offset)
                        if child.poll() is None:
                            snap(window, "after-escape")
                            if returned:
                                tap(window, "Down")
                                snap(window, "returned-down")
                                tap(window, "Up")
                                snap(window, "returned-up")
                else:
                    for page in ("cup", "driver", "name"):
                        if not wait("^x11_" + page + "_presented=1$", 20, offset):
                            if child.poll() is None:
                                snap(window, "waiting-" + page)
                            break
                        snap(window, page)
                        for _ in range(3 if page == "name" else 1):
                            tap(window, "Return", 0.35)
                    else:
                        if wait(r"^x11_road_presented=1$", 85, offset):
                            snap(window, "road-ready")
                            window.key("Up", True)
                            event("Up held")
                            try:
                                wait(r"^road_control=accelerate ", 12, offset)
                                time.sleep(4.0)
                                tap(window, "Right", 0.45)
                                snap(window, "accelerating")
                            finally:
                                window.key("Up", False)
                                event("Up released")
                            time.sleep(0.6)
                            snap(window, "after-throttle")
                        elif child.poll() is None:
                            snap(window, "waiting-road")
                if child.poll() is None:
                    window.close()
                    event("WM_DELETE_WINDOW")
        finally:
            try:
                child.wait(timeout=2)
            except subprocess.TimeoutExpired:
                child.terminate()
                child.wait(timeout=5)
                event("probe terminated runner")
            (output / "observations.json").write_text(json.dumps({"route": route, "runner_exit": child.returncode,
                                                                  "events": events}, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runner", type=Path)
    parser.add_argument("root", type=Path)
    parser.add_argument("route", choices=("scores", "race"))
    parser.add_argument("output", type=Path)
    parser.add_argument("--escape-hold", type=float, default=0.25)
    args = parser.parse_args()
    probe(args.runner.resolve(), args.root.resolve(), args.route, args.output, args.escape_hold)
