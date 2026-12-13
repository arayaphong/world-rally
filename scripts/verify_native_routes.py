#!/usr/bin/env python3
"""Play both native routes from one relocated installation, using the actual X11 window and ALSA."""
import argparse
from contextlib import contextmanager
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
import time
import wave

from PIL import Image
from install_native_game import SAVES
from runner_x11 import RunnerWindow
from verify_native_opening import inventory, require

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-12-modern-os-port-phase-1-closure"


def image_diff(actual, reference):
    with Image.open(actual) as a, Image.open(reference) as b:
        require(a.size == b.size == (320, 200), "unexpected framebuffer dimensions")
        rgb, old = a.convert("RGB").tobytes(), b.convert("RGB").tobytes()
    require(len(set(rgb)) >= 10, f"blank or unreadable capture {actual}")
    changed = sum(rgb[i:i+3] != old[i:i+3] for i in range(0, len(rgb), 3))
    dac = bytes(i >> 2 for i in range(256))
    actual_dac, old_dac = rgb.translate(dac), old.translate(dac)
    changed_dac = sum(actual_dac[i:i+3] != old_dac[i:i+3] for i in range(0, len(rgb), 3))
    return {"changed_of_64000": changed, "changed_vga6_pixels": changed_dac, "reference": reference.name,
            "rgb_sha256": hashlib.sha256(rgb).hexdigest()}


class Game:
    def __init__(self, proc, trace, install):
        self.proc, self.trace, self.install = proc, trace, install
        self.offset = 0
        self.maps = {}
        self.window = RunnerWindow(int(self.wait(r"^x11_window=([a-fA-F0-9]+)$")[1], 16))
        self.window.wait_mapped()
        procfs = Path("/proc", str(proc.pid))
        require((procfs / "exe").resolve() == install / "rally", "wrong process launched")
        self.map_path = procfs / "maps"

    def mapped(self, name):
        paths = sorted({line.split(maxsplit=5)[-1] for line in self.map_path.read_text().splitlines()
                        if len(line.split(maxsplit=5)) == 6})
        require(str(self.install / "modules" / f"{name}.so") in paths, f"missing live mapping for {name}")
        require(not any("x86emu" in line or line.lower().endswith(".exe") for line in paths), "guest loaded")
        self.maps[name] = paths

    def wait(self, pattern, timeout=22):
        deadline = time.monotonic() + timeout
        pattern = re.compile(pattern, re.M)
        while True:
            data = self.trace.read_text(errors="replace")
            match = pattern.search(data, self.offset)
            if match:
                self.offset = match.end()
                return match
            if self.proc.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError(f"waiting for {pattern.pattern} in {self.trace}, exit={self.proc.poll()}\n{data[-1200:]}")
            time.sleep(.02)

    def tap(self, key):
        self.window.key(key, True)
        time.sleep(.055)
        self.window.key(key, False)
        time.sleep(.045)

    def frame(self, path):
        self.window.save_frame(path)

    def exit_menu(self):
        self.tap("Up")
        self.wait(r"^native_start_selection=3$")
        self.tap("Return")
        require(self.proc.wait(timeout=5) == 0, "menu quit did not exit successfully")


@contextmanager
def launch(root, work, out, label, *args):
    trace = out / f"{label}.log"
    pcm = out / f"{label}.u8"
    with trace.open("wb") as log:
        child = subprocess.Popen([root / "rally", *args], cwd=work,
                                 env={**os.environ, "LC_ALL": "C", "WRF_TRACE": "1",
                                      "WRF_NATIVE_PCM_CAPTURE": str(pcm)}, stdout=log, stderr=subprocess.STDOUT)
        try:
            game = Game(child, trace, root)
            with game.window:
                yield game
        finally:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)


def startup(game):
    game.wait(r"^module_load=front scene=3$")
    game.wait(r"^native_track=19 ")
    time.sleep(.16)
    game.tap("Return")
    game.wait(r"^native_start_selection=0$")
    game.mapped("front")


def handoffs(trace):
    return [(act, int(scene), dict(item.split("=") for item in data.split()))
            for act, scene, data in re.findall(r"^native_handoff=(enter|leave) scene=(\d+) (.+)$", trace, re.M)]


def check_race_fields(state, checkpoint):
    name = checkpoint[0xc0:0xc3].hex()
    credits = checkpoint[0xc3] ^ 0xff
    laps = 3 if checkpoint[0xcf] == 0xff else 4
    grid = [struct.unpack_from("<II", checkpoint, i * 24) for i in range(8)]
    expected = {"course": "1", "credits": str(credits), "lap_limit": str(laps),
                "grid_ready": "1", "name_hex": name,
                "grid": ",".join(f"{driver}:{(flags >> 1) & 1}:{flags & 1}" for driver, flags in grid)}
    require(all(state.get(field) == value for field, value in expected.items()),
            f"race state differs: {state}, expected {expected}")


def check_states(label, trace):
    phases = {"setup/setup.exe": 0, "logo/fade.exe": 1, "logo/split.exe": 2, "bigi/bigi.exe": 3,
              "start/start.exe": 4, "hiscore/hiscore.exe": 5, "go/boink.exe": 9, "road.exe": 10}
    ref = json.loads((REFERENCE / label / "candidate-observed.json").read_text())["handoff"]
    all_events = handoffs(trace)
    events = [(act, scene, state) for act, scene, state in all_events
              if scene not in (6, 7, 8) or (scene, act) in ((6, "enter"), (8, "leave"))]
    require(len(events) >= len(ref), "incomplete native handoff trace")
    for i, ((act, scene, state), old) in enumerate(zip(events, ref)):
        direction = "enter" if old["event"] == "exec" else "leave"
        want_scene = (6 if act == "enter" else 8) if old["path"] == "go/intro2.exe" else phases[old["path"]]
        require((act, scene) == (direction, want_scene),
                f"{label} handoff {i} ({act} scene {scene}) differs from {direction} {want_scene}")
        checkpoint = bytes.fromhex(old["state_hex"])
        require(state["skip_setup"] == str(int(i == 0)), f"{label}: unexpected boot setup at handoff {i}")
        if scene == 4 and act == "enter":
            fades_in = int(any(checkpoint[0xcb:0xcf]))
            require(state["fade_in_menu"] == str(fades_in), f"{label}: menu fade differs at handoff {i}")
        if int.from_bytes(checkpoint[0xd3:0xd7], "little") == 0x12345678:
            check_race_fields(state, checkpoint)
    if label == "scotland":
        road_leave, = [state for act, scene, state in all_events if (act, scene) == ("leave", 10)]
        require(road_leave["grid_ready"] == "0" and road_leave["fade_in_menu"] == "1",
                f"road did not consume the grid and request the menu fade: {road_leave}")
    return len(ref)


def verify_scotland_checkpoints(root, cwd, out):
    ref = json.loads((REFERENCE / "scotland/candidate-observed.json").read_text())["handoff"][-1]
    original = bytes.fromhex(ref["state_hex"])
    three_laps = bytearray(original)
    three_laps[0xc0:0xc3] = b"xyz"
    three_laps[0xcf] = 0xff
    course = bytearray(original)
    course[0xc7] = 0
    marker = bytearray(original)
    marker[0xd3] = 0
    duplicate = bytearray(original)
    duplicate[0:4] = duplicate[24:28]
    playerless = bytearray(original)
    playerless[7 * 24 + 4] = 0
    path = cwd / "scotland.bin"
    args = [root / "rally", "--scotland", path]
    result = {}
    for label, state, error in (
        ("short", original[:-1], "219-byte"),
        ("long", original + b"\x00", "219-byte"),
        ("other_course", course, "expected a Scotland race handoff"),
        ("missing_marker", marker, "expected a Scotland race handoff"),
        ("duplicate_driver", duplicate, "invalid race grid"),
        ("missing_player", playerless, "race grid needs one selected driver"),
    ):
        path.write_bytes(state)
        completed = subprocess.run(args, cwd=cwd, capture_output=True, text=True, timeout=5)
        require(completed.returncode == 1 and error in completed.stderr, f"bad {label} diagnostic: {completed}")
        result[label] = "rejected"

    for label, state in (("direct", original), ("three_laps", three_laps)):
        path.write_bytes(state)
        with launch(root, cwd, out, label, "--scotland", str(path)) as g:
            ready = g.wait(r"^road_ready course=Scotland lap_limit=(\d+) driver=(\d+) name=(.{3})$")
            action, scene, fields = handoffs(g.trace.read_text())[0]
            require((action, scene) == ("enter", 10), "expected direct ROAD entry")
            check_race_fields(fields, state)
            require(ready[1] == fields["lap_limit"] and ready[3].encode("ascii").hex() == fields["name_hex"],
                    f"Scotland did not use the imported lap limit and name: {ready[0]}")
            g.mapped("road")
            g.window.close()
            require(g.proc.wait(timeout=5) == 0, "direct Scotland close failed")
        result[label] = "passed"
    return result


def verify_resources_and_audio(root, log):
    assets = set()
    for path in re.findall(r"^native_asset_read=(.+?) offset=|^native_audio_asset=(.+)$", log, re.M):
        asset = Path(next(item for item in path if item))
        require(asset.is_relative_to(root) and asset.is_file(), f"unexpected resource {asset}")
        assets.add(str(asset.relative_to(root)))
    match = re.search(r"^alsa_output=.+ submitted=(\d+) accepted=(\d+) sample_hash=(\w+) underruns=(\d+) dropped=(\d+)$", log, re.M)
    require(match and int(match[1]) > 0 and match[1] == match[2] and int(match[5]) == 0,
            "ALSA did not accept all submitted samples")
    return {"assets_read": sorted(assets), "alsa_samples_accepted": int(match[2]),
            "alsa_hash": match[3], "alsa_underruns": int(match[4]), "alsa_samples_dropped": int(match[5])}


def high_scores(root, work, out):
    with launch(root, work, out, "high-scores") as g:
        startup(g)
        g.frame(out / "start.png")
        g.tap("Down")
        g.wait(r"^native_start_selection=1$")
        g.tap("Down")
        g.wait(r"^native_start_selection=2$")
        g.tap("Return")
        g.wait(r"^native_scores_table=1$")
        g.frame(out / "high-scores.png")
        time.sleep(1)
        g.tap("Escape")
        g.wait(r"^native_start_selection=0$")
        g.tap("Down")
        g.wait(r"^native_start_selection=1$")
        g.frame(out / "returned-down.png")
        g.tap("Up")
        g.wait(r"^native_start_selection=0$")
        g.frame(out / "returned-up.png")
        g.exit_menu()
    log = g.trace.read_text()
    require(re.search(r"/WorldRal/HISCORE/HISCORE.DAT offset=0 bytes=512$", log, re.M), "score file not read")
    track = re.search(r"^native_track=16 sample=(\d+)", log, re.M)
    require(track, "High Scores music missing")
    raw = (out / "high-scores.u8").read_bytes()
    start = int(track[1])
    from verify_runner import expected_mono_pcm
    expected = expected_mono_pcm(root / "wrf/MUSIC/TRACK16.WAV", 22222, 22222)
    require(raw[start:start+len(expected)] == expected, "first second of High Scores PCM differs")
    report = {"handoffs": check_states("high-scores", log), "score_bytes": 512,
              "track16_exact_samples": len(expected), "maps": g.maps}
    for frame, ref in [("start", "before-down"), ("returned-down", "after-down"), ("returned-up", "after-up"),
                       ("high-scores", "candidate-high-scores")]:
        report[frame] = image_diff(out / f"{frame}.png", REFERENCE / "high-scores" / f"{ref}.png")
    for frame in ("start", "returned-down", "returned-up"):
        require(report[frame]["changed_vga6_pixels"] == 0, f"{frame}: menu pixels differ")
    require(report["returned-down"]["rgb_sha256"] != report["returned-up"]["rgb_sha256"], "menu cursor did not move")
    report.update(verify_resources_and_audio(root, log))
    return report


def scotland(root, work, out):
    with launch(root, work, out, "scotland") as g:
        startup(g)
        g.tap("Return")
        for scene, name in [(6, "cup"), (7, "driver"), (8, "name")]:
            g.wait(fr"^module_load=selection scene={scene}$")
            time.sleep(.24)
            g.mapped("selection")
            g.frame(out / f"{name}.png")
            g.tap("Return")
        g.tap("Return")
        g.tap("Return")
        g.wait(r"^native_track=15 ")
        g.wait(r"^native_prerace_final=1$")
        g.frame(out / "prerace.png")
        g.wait(r"^road_ready")
        g.mapped("road")
        g.wait(r"^road_first_red")
        time.sleep(.12)
        g.frame(out / "ready.png")
        g.wait(r"^road_green")
        g.window.key("Up", True)
        g.wait(r"^road_state .*lap=1\b")
        g.window.key("Right", True)
        time.sleep(.45)
        g.window.key("Right", False)
        g.window.key("Left", True)
        time.sleep(.38)
        g.window.key("Left", False)
        time.sleep(3)
        g.frame(out / "driving.png")
        g.window.key("Up", False)
        time.sleep(5.5)
        g.tap("Escape")
        g.wait(r"^road_pause")
        g.frame(out / "pause.png")
        g.tap("Up")
        g.tap("Return")
        g.wait(r"^road_quit")
        g.wait(r"^native_start_selection=0$")
        g.frame(out / "after-race.png")
        g.exit_menu()
    log = g.trace.read_text()
    rows = [dict((k, int(v)) for k,v in re.findall(r"(\w+)=(-?\d+)", line)) for line in
            log.splitlines() if line.startswith("road_state ")]
    require(rows and max(r["speed"] for r in rows) > 0 and {r["steer"] for r in rows} >= {-1, 0, 1},
            "driving inputs or positive speed missing")
    moving = [r for r in rows if r["speed"] > 0 and r["throttle"] == 0]
    require(moving and rows[-1]["speed"] == 0, "car did not coast to a stop on release")
    require(rows[0]["lap"] == 0 and any(r["lap"] == 1 and r["speed"] > 0 for r in rows),
            "lap did not advance from the starting grid")
    turns = {}
    for i, r in enumerate(rows):
        if r["steer"] in (-1, 1):
            after = next((x for x in rows[i+1:] if x["steer"] != r["steer"]), None)
            if after and r["steer"] not in turns:
                turns[r["steer"]] = after["lateral"] - r["lateral"]
    require(turns.get(1, 0) > 0 and turns.get(-1, 0) < 0, f"unexpected steering movement {turns}")
    tracks = [(int(t),int(pos)) for t,pos in re.findall(r"^native_track=(\d+) sample=(\d+)$", log, re.M)]
    i = next(i for i, event in enumerate(tracks) if event[0] == 5)
    pcm = (out / "scotland.u8").read_bytes()[tracks[i][1]:tracks[i+1][1]]
    audio = out / "race.wav"
    with wave.open(str(audio), "wb") as w:
        w.setparams((1, 1, 22222, 0, "NONE", ""))
        w.writeframes(pcm)
    from runner_race_audio import verify_mix
    report = {"handoffs": check_states("scotland", log), "maps": g.maps, "road_state": rows, "lateral_change_by_direction": turns,
              "music_and_engine": verify_mix(root, audio), "exit": g.proc.returncode}
    for name, ref in [("ready","candidate-ready"), ("driving","candidate-lap-one"), ("prerace","before-road")]:
        report[name] = image_diff(out / f"{name}.png", REFERENCE / "scotland" / f"{ref}.png")
    report.update(verify_resources_and_audio(root, log))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True)
    report = {"pass": False}
    try:
        with TemporaryDirectory(prefix="native-world-rally-") as tmp:
            cwd = Path(tmp) / "empty"
            cwd.mkdir()
            staged = Path(tmp) / "first"
            shutil.copytree(args.install, staged, symlinks=True)
            root = staged.rename(Path(tmp) / "Relocated World Rally")
            manifest = inventory(root)
            del manifest["manifest.json"]
            installed = json.loads((root / "manifest.json").read_text())
            require({k: v for k, v in manifest.items() if k not in SAVES} ==
                    {k: v for k, v in installed.items() if k not in SAVES}, "manifest mismatch")
            report["manifest"] = manifest
            # Reference recordings use 64 deliberately distinct records. Install
            # them only in the verification copy, leaving the player's save alone.
            score_file = root / "WorldRal/HISCORE/HISCORE.DAT"
            score_file.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-11-modern-os-port-1-4-3/inputs/HISCORE.DAT",
                            score_file)
            for obj in [root / "rally", *sorted((root / "modules").glob("*.so"))]:
                dynamic = subprocess.check_output(["readelf", "-d", obj], text=True)
                require("x86emu" not in dynamic, f"unexpected guest dependency in {obj.name}")
            report["high-scores"] = high_scores(root, cwd, out)
            report["scotland"] = scotland(root, cwd, out)
            report["checkpoints"] = verify_scotland_checkpoints(root, cwd, out)
            report["direct"] = True
            report["pass"] = True
    finally:
        (out / "report.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
