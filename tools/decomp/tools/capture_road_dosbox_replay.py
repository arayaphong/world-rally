#!/usr/bin/env python3
"""Capture the prepared ROAD engine with isolated music, countdown, and driving."""

import argparse
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess
from time import monotonic, sleep

from build_rally import build
from check_boink_dosbox_handoff import LEVEL, ROAD, ROAD_ENGINE, ROAD_MUSIC, SOUND_CONFIG, digest, watch_assets
from check_road_dosbox_baseline import RunnerWindow


TESTS = Path(__file__).resolve().parents[1] / "tests"
EFFECT_BANK = "wrf/SPL/ENGLAND.MOD"
AUDIO_MODES = ("music", "countdown", "driving")
CAPTURE_SECONDS = 19
DRIVE_KEYS = (
    (8, "KP_Up", True), (13.5, "KP_Right", True), (13.8, "KP_Right", False),
    (15, "KP_Up", False), (15, "KP_Down", True), (17, "KP_Down", False),
)


def mute_wav(path):
    data = bytearray(path.read_bytes())
    if data[:4] != b"RIFF" or data[8:12] != b"WAVE":
        raise ValueError(f"Expected a prepared RIFF/WAVE file: {path}")
    offset = 12
    while offset + 8 <= len(data):
        chunk, size = struct.unpack_from("<4sI", data, offset)
        first, end = offset + 8, offset + 8 + size
        if end > len(data):
            raise ValueError(f"Truncated RIFF chunk in {path}")
        if chunk == b"data":
            data[first:end] = bytes(size)
            path.unlink()
            path.write_bytes(data)
            return
        offset = end + (size & 1)
    raise ValueError(f"No PCM data in {path}")


def mute_mod(path, keep=()):
    data = bytearray(path.read_bytes())
    if data[1080:1084] != b"M.K." or not 1 <= data[950] <= 128:
        raise ValueError(f"Expected a 31-instrument, four-channel MOD: {path}")
    offset = 1084 + (1 + max(data[952:952 + data[950]])) * 1024
    for index in range(31):
        size, = struct.unpack_from(">H", data, 42 + index * 30)
        end = offset + 2 * size
        if end > len(data):
            raise ValueError(f"Truncated MOD sample in {path}")
        if index + 1 not in keep:
            data[offset:end] = bytes(end - offset)
        offset = end
    if offset != len(data):
        raise ValueError(f"Unexpected MOD trailer in {path}")
    path.unlink()
    path.write_bytes(data)


def dosbox_window(pid):
    clients = subprocess.check_output(["xprop", "-root", "_NET_CLIENT_LIST"], text=True)
    for xid in re.findall(r"0x[0-9a-fA-F]+", clients):
        owner = subprocess.run(["xprop", "-id", xid, "_NET_WM_PID"], capture_output=True, text=True)
        if owner.stdout.strip() == f"_NET_WM_PID(CARDINAL) = {pid}":
            return int(xid, 16)
    raise ValueError(f"No X11 window belongs to DOSBox PID {pid}")


def drive(pid, start, music_read, keys=DRIVE_KEYS):
    keys_down = set()
    events = []
    with RunnerWindow(dosbox_window(pid)) as window:
        try:
            for delay, key, down in keys:
                sleep(max(0, music_read + delay - monotonic()))
                window.key(key, down)
                events.append({"key": key, "down": down, "seconds_after_launch": monotonic() - start})
                if down:
                    keys_down.add(key)
                else:
                    keys_down.remove(key)
        finally:
            for key in keys_down:
                window.key(key, False)
    return events


def capture(game, dosbox, entry, probe, state, work, mode, *, road_override=None,
            keys=DRIVE_KEYS, capture_seconds=CAPTURE_SECONDS):
    work.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", work], check=True)
    if road_override is not None:
        (work / ROAD).unlink()
        copyfile(road_override, work / ROAD)
    if entry is not None:
        (work / ROAD).rename(work / ROAD_ENGINE)
        copyfile(entry, work / ROAD)
    if mode == "music":
        mute_mod(work / EFFECT_BANK)
    if mode == "countdown":
        mute_wav(work / ROAD_MUSIC)
        mute_mod(work / EFFECT_BANK, (30, 31))
    (work / "PROBE.EXE").write_bytes(probe)
    (work / "STATE.BIN").write_bytes(state)
    (work / "PLAY.BAT").write_bytes(b"config -avistart\r\nprobe.exe\r\nconfig -avistop\r\n")
    (work / "capture").mkdir()

    env = dict(os.environ, SDL_VIDEODRIVER="x11" if mode == "driving" else "offscreen",
               SDL_AUDIODRIVER="dummy")
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", f"capture_dir={work / 'capture'}"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    assets = [ROAD, LEVEL, EFFECT_BANK, ROAD_MUSIC]
    if entry is not None:
        assets.insert(1, ROAD_ENGINE)
    reads = {}
    key_events = []
    with watch_assets(work, assets) as pending, (work / "dosbox.log").open("w") as log:
        start = monotonic()
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while True:
                now = monotonic()
                for asset, event in pending():
                    if event == "read":
                        reads.setdefault(asset, now)
                if set(reads) == set(assets):
                    music_read = reads[ROAD_MUSIC]
                    if mode == "driving" and not key_events:
                        key_events = drive(process.pid, start, music_read, keys)
                    if now >= music_read + capture_seconds:
                        break
                if process.poll() is not None or now - start > 35:
                    raise RuntimeError(f"ROAD replay did not reach Scotland: {work}")
                sleep(.01)
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()

    log = (work / "dosbox.log").read_text(errors="replace")
    if "Illegal read" in log or "Illegal write" in log:
        raise RuntimeError(f"Illegal access during ROAD replay: {work}")
    avi, = (work / "capture").glob("*.avi")
    result = {"directory": work.name, "dosbox_avi": [str(avi.relative_to(work))],
              "files_read_at_seconds_after_launch": {name: value - start for name, value in reads.items()},
              "keys": key_events, "entry_sha256": digest(work / ROAD),
              "engine_sha256": digest(work / (ROAD_ENGINE if entry is not None else ROAD)),
              "music_sha256": digest(work / ROAD_MUSIC), "effects_sha256": digest(work / EFFECT_BANK)}
    (work / "capture.json").write_text(json.dumps(result, indent=2) + "\n")
    return result


def capture_pair(game, dosbox, entry, probe, state, output, mode):
    work = output / mode
    work.mkdir()
    pair = {name: capture(game, dosbox, candidate, probe, state, work / name, mode)
            for name, candidate in (("reference", None), ("rebuilt", entry))}
    for field in ("engine_sha256", "music_sha256", "effects_sha256"):
        if pair["reference"][field] != pair["rebuilt"][field]:
            raise ValueError(f"Mismatched {field} in {mode}")
    (work / "comparison.json").write_text(json.dumps(pair, indent=2) + "\n")
    print(work, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("game", "dosbox", "entry", "handoff", "output"):
        parser.add_argument(argument, type=Path)
    parser.add_argument("--modes", nargs="+", choices=AUDIO_MODES, default=AUDIO_MODES)
    args = parser.parse_args()
    game, dosbox, entry, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.entry, args.handoff, args.output))
    output.mkdir()
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != bytes.fromhex("ffffffff"):
        raise ValueError("Expected the captured 219-byte Scotland handoff")
    probe, _ = build([TESTS / "road_replay_probe.c"])
    for mode in args.modes:
        capture_pair(game, dosbox, entry, probe, state, output, mode)


if __name__ == "__main__":
    main()
