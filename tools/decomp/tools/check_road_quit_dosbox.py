#!/usr/bin/env python3
"""Quit Scotland through the real ROAD pause menu and check RALLY's return to START."""

import argparse
import json
import os
from pathlib import Path
import struct
import subprocess
from time import monotonic, sleep

from capture_road_dosbox_replay import drive
from check_boink_dosbox_handoff import BOINK, LEVEL, RALLY, ROAD, ROAD_MUSIC, SOUND_CONFIG, digest, watch_assets
from check_road_finish_dosbox import GOV, HISORT, STATE_SIZE, TRANSITION, rally_probe
from check_road_le_checkpoints import ROAD_SHA256


START = "WorldRal/START/START.EXE"
ASSETS = (START, BOINK, ROAD, LEVEL, ROAD_MUSIC, HISORT, GOV)
EXPECTED_READS = (START, BOINK, ROAD, LEVEL, ROAD_MUSIC, START)
QUIT_KEYS = (
    (8, "KP_Up", True), (15, "KP_Up", False),
    (15.5, "Escape", True), (15.72, "Escape", False),
    (17.0, "KP_Up", True), (17.22, "KP_Up", False),
    (18.4, "Return", True), (18.62, "Return", False),
)


def capture(dosbox, work):
    captures = work / "capture"
    captures.mkdir()
    batch = ("cd \\WorldRal", "config -avistart",
             "autotype -w 4 -p 0.5 " + " ".join(["enter", ",", ","] * 13), "rally.exe", "config -avistop")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(batch) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", f"capture_dir={captures}"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="x11", SDL_AUDIODRIVER="dummy")
    reads = []
    observed = set()
    keys = []
    return_at = None
    failure = None
    with watch_assets(work, ASSETS) as pending, (work / "dosbox.log").open("w") as log:
        start = monotonic()
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while process.poll() is None:
                now = monotonic()
                music_read = None
                for path, event in pending():
                    if event != "read":
                        continue
                    returning = (path == START and ROAD_MUSIC in observed and return_at is None
                                 and (work / "RALLY.OUT").is_file())
                    if path in observed and not returning:
                        continue
                    observed.add(path)
                    reads.append({"path": path, "seconds_after_launch": now - start})
                    if path == ROAD_MUSIC:
                        music_read = now
                    if returning:
                        return_at = now
                if music_read is not None:
                    keys = drive(process.pid, start, music_read, keys=QUIT_KEYS)
                if return_at is not None and now >= return_at + 2:
                    break
                if now >= start + 105:
                    failure = "DOSBox timed out waiting for the return to START.EXE"
                    break
                sleep(.02)
            else:
                failure = f"DOSBox exited before the capture completed (exit {process.returncode})"
        except (OSError, ValueError, subprocess.SubprocessError) as error:
            failure = str(error)
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
    log = (work / "dosbox.log").read_text(errors="replace")
    return {"asset_reads": reads, "keys": keys, "failure": failure,
            "illegal_access": any(term in log for term in ("Illegal read", "Illegal write")),
            "captures": [str(path.relative_to(work)) for path in sorted(captures.glob("*.avi"))]}


def read_result(work):
    road, rally = ((work / name).read_bytes() for name in ("ROAD.OUT", "RALLY.OUT"))
    if len(road) != STATE_SIZE or road != rally:
        raise ValueError("RALLY did not receive the complete ROAD result block")
    transition, = struct.unpack_from("<I", road, TRANSITION)
    magic, = struct.unpack_from("<I", road, 0xd3)
    if transition != 1 or magic != 0x12345678:
        raise ValueError(f"Unexpected ROAD quit record: transition {transition}, magic {magic:#x}")
    return {"transition": transition, "magic": hex(magic), "state_bytes": len(road),
            "state_sha256": digest(work / "ROAD.OUT"), "road_equals_rally": True}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "boink", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--road", type=Path, help="verify QUIT with a rebuilt ROAD.EXE")
    args = parser.parse_args()
    game, dosbox, boink, output = map(Path.resolve, (args.game, args.dosbox, args.boink, args.output))
    if digest(game / ROAD) != ROAD_SHA256:
        raise SystemExit("Expected the prepared WAV build of ROAD.EXE")
    output.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", output], check=True)
    patched_rally, rally_report = rally_probe(game / RALLY, output)
    for name, data in ((BOINK, boink.read_bytes()), (RALLY, patched_rally)):
        (output / name).unlink()
        (output / name).write_bytes(data)
    if args.road is not None:
        (output / ROAD).unlink()
        (output / ROAD).write_bytes(args.road.read_bytes())
    run = capture(dosbox, output)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "road_sha256": digest(output / ROAD), "boink_sha256": digest(boink),
              "rally_probe": rally_report, "capture": run}
    destination = output / "quit-report.json"
    try:
        report["quit"] = read_result(output)
    except (OSError, ValueError) as error:
        report["result_error"] = str(error)
    destination.write_text(json.dumps(report, indent=2) + "\n")
    if ("quit" not in report or run["failure"] or run["illegal_access"]
            or tuple(event["path"] for event in run["asset_reads"]) != EXPECTED_READS):
        raise SystemExit(f"Unexpected DOSBox quit result or asset order; see {destination}")
    print(destination)


if __name__ == "__main__":
    main()
