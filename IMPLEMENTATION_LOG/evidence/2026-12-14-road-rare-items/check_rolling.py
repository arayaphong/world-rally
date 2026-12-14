#!/usr/bin/env python3
"""Observe selectors during the real RALLY attract-mode handoff to ROLLING."""

import argparse
from collections import Counter
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
from time import monotonic, sleep


HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-14-road-live-bonus"))
from check_live_bonus import SOUND_CONFIG, TESTS, append_payload, assemble, branch, build, load_le, patch_road, run


ROLLING_SHA256 = "dc9641c0929ada856063ff0be34acb9777292b53fca4f941a3c07198a13748c1"
FRAME = struct.Struct("<Ii" + "iI" * 8)
CALL = struct.Struct("<IIiI")
FRAME_CAP = 1800


def experiment(rolling, output, *, replay=False):
    reference = rolling.read_bytes()
    if sha256(reference).hexdigest() != ROLLING_SHA256:
        raise ValueError("Expected the prepared WAV ROLLING.EXE")
    layout = load_le(reference)
    pad = -layout.file_backed_bytes % 4
    payload, symbols = assemble(
        HERE / "rolling_probe.S", "rolling-observation", output, layout.file_backed_bytes + pad,
        {"original_rolling_dispatch": 0x529B8, "original_rolling_contact": 0x4C1B2},
        defines=("DEMO_STOP=1",) if replay else (),
    )
    edits = []
    for addr, old, label in ((0x5013C, "e877280000", "observe_rolling_dispatch"),
                             (0x64647, "e8667bfeff", "observe_rolling_frame")):
        file_at = layout.data_file_offset + addr
        target = len(reference) + pad + symbols[label]
        edits.append((file_at, old, branch(b"\xe8", file_at, target)))
    instrumented, hooks = patch_road(reference, layout, edits)
    binary, extension = append_payload(instrumented, bytes(pad) + payload)
    displacement = load_le(binary).data_file_offset - layout.data_file_offset
    for hook in hooks:
        hook["output_file_offset"] = hex(int(hook["file_offset"], 16) + displacement)
    return binary, {"reference_sha256": ROLLING_SHA256, "probe_sha256": sha256(binary).hexdigest(),
                    "hooks": hooks, "append": extension}


def observe(dosbox, work, *, stock_control=False):
    cmd = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        cmd.extend(("--set", setting))
    cmd.extend(("-c", "mount c .", "-c", "c:", "-c", "cd WorldRal", "-c", "rally.exe", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    logfile = work / "dosbox.log"
    start = monotonic()
    limit = 45 if stock_control else 115
    saw_error = False
    with logfile.open("w") as capture:
        process = subprocess.Popen(cmd, cwd=work, env=env, stdout=capture, stderr=subprocess.STDOUT)
        marker = work / "DEMODONE.OK"
        while process.poll() is None and not marker.exists() and monotonic() - start < limit:
            if stock_control and re.search(r"Illegal (read|write)", logfile.read_text(errors="replace")):
                saw_error = True
                break
            sleep(0.15)
        alive = process.poll() is None
        if alive:
            process.terminate()
            try:
                process.wait(timeout=8)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()
    return {"checkpoint": marker.exists(), "stopped_after_observation": alive and marker.exists(),
            "stopped_after_illegal_access": saw_error, "dosbox_status": process.returncode,
            "timed_out": (monotonic() - start >= limit and not marker.exists()),
            "illegal_access": bool(re.search(r"Illegal (read|write)", logfile.read_text(errors="replace")))}


def summarize(raw, dispatch):
    rows = list(FRAME.iter_unpack(raw))
    if len(rows) != FRAME_CAP:
        raise ValueError(f"expected {FRAME_CAP} demo frames and received {len(rows)}")
    counts = Counter(selector for row in rows for selector in row[2::2])
    requests = [{"frame": frame, "slot": slot, "selector": selector, "flags": hex(flags)}
                for frame, slot, selector, flags in CALL.iter_unpack(dispatch)]
    return {"frames": len(rows), "first_frame": rows[0][0], "last_frame": rows[-1][0],
            "course_selectors": sorted({row[1] for row in rows}), "first_distances": rows[0][3::2],
            "last_distances": rows[-1][3::2], "selector_samples": {str(k): v for k, v in sorted(counts.items())},
            "requests": requests}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--handoff-replay", type=Path, help="start the demo EXE from a captured ROAD block and set its course")
    parser.add_argument("--course", choices=("02", "03", "13"), default="02")
    parser.add_argument("--stock-control", action="store_true", help="use the uninstrumented demo")
    args = parser.parse_args()
    game, dosbox, output = (getattr(args, name).resolve() for name in ("game", "dosbox", "output"))
    output.mkdir(parents=True)
    rolling = game / "WorldRal/ROLLING.EXE"
    if args.stock_control:
        binary = rolling.read_bytes()
        digest = sha256(binary).hexdigest()
        if digest != ROLLING_SHA256:
            raise ValueError("Expected the prepared WAV ROLLING.EXE")
        diff = {"reference_sha256": digest, "probe_sha256": digest, "hooks": []}
    else:
        binary, diff = experiment(rolling, output, replay=bool(args.handoff_replay))
    work = output / "dosbox"
    report = {"binary": diff}
    if args.handoff_replay is not None:
        state = bytearray.fromhex(json.loads(args.handoff_replay.read_text())["rebuilt"]["road_in_hex"])
        if len(state) != 219 or state[0xC7:0xCB] != b"\xff" * 4:
            raise ValueError("Expected the captured Scotland handoff")
        cup, round_index = map(int, args.course)
        struct.pack_into("<I", state, 0xC7, ~(cup << 8 | round_index) & 0xFFFFFFFF)
        probe, _ = build([TESTS / "road_replay_probe.c"])
        status = run(game, dosbox, work, binary, probe, bytes(state), (0,) * 14, timeout=85)
        status["checkpoint"] = (work / "DEMODONE.OK").exists()
        report["replay"] = {"course": args.course, "modified_handoff_sha256": sha256(state).hexdigest()}
    else:
        work.mkdir()
        subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", work], check=True)
        for directory in ("WorldRal", "wrf"):
            copy = work / directory / "ROLLING.EXE"
            copy.unlink()
            copy.write_bytes(binary)
        status = observe(dosbox, work, stock_control=args.stock_control)
    report["status"] = status
    if status["checkpoint"]:
        frame_data = (work / "DEMOCARS.OUT").read_bytes()
        call_data = (work / "DEMOCALL.OUT").read_bytes()
        report["frame_sha256"] = sha256(frame_data).hexdigest()
        report["dispatch_sha256"] = sha256(call_data).hexdigest()
        report["observations"] = summarize(frame_data, call_data)
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report.get("observations", status), indent=2))
    if status["illegal_access"] or (not args.stock_control and not status["checkpoint"]):
        raise SystemExit(1)


if __name__ == "__main__":
    main()
