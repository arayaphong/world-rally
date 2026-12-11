#!/usr/bin/env python3
"""Compare reference and C SETUP in DOSBox from START through Save and return."""

import argparse
from contextlib import ExitStack
from fractions import Fraction
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import subprocess
from time import monotonic, sleep

from PIL import Image

from capture_phase_1_4 import (
    CONFIG, INTRO_MUSIC, OPENING, RGB_BYTES, SETUP, SKIP_BIGI_KEYS, frame_report, rally_observer,
    read_handoff, trace_matches, write_json,
)
from capture_road_dosbox_replay import RunnerWindow, dosbox_window
from check_boink_dosbox_handoff import RALLY, digest, watch_assets
from check_hiscore_dosbox import START


SETUP_EXE = "WorldRal/SETUP/SETUP.EXE"
EXPECTED = (*OPENING, "setup.exe", "start.exe")
SCENES = (SETUP_EXE, "WorldRal/LOGO/FADE.EXE", "WorldRal/LOGO/SPLIT.EXE", "WorldRal/BIGI/BIGI.EXE", START)
KEYS = (
    ("Down", None), ("Down", None), ("Return", "graphics"),
    ("Return", "rotation-normal"), ("Down", "rotation-huge"), ("Return", None),
    *((("Down", None),) * 6), ("Return", None),
    ("Down", None), ("Down", None), ("Down", "save"), ("Return", None),
)
GRAPHICS_EDIT = (
    ("Return", "rotation-normal"), ("Down", "rotation-huge"), ("Return", None),
    ("Down", None), ("Return", None), ("Up", "camera-tiny"), ("Return", None),
    ("Down", None), ("Return", None), ("Up", "depth-medium"), ("Return", None),
    ("Down", None), ("Return", "objects-off"),
    ("Down", None), ("Return", "road-off"),
    ("Down", None), ("Return", "dust-off"),
)
GRAPHICS_KEYS = (
    ("Down", None), ("Down", None), ("Return", "graphics"),
    *GRAPHICS_EDIT,
    ("Escape", "cancelled"), ("Return", "restored"),
    *((key, None) for key, _ in GRAPHICS_EDIT),
    ("Down", "accept"), ("Return", None),
    ("Down", None), ("Down", None), ("Down", "save"), ("Return", None),
)
AUDIO_KEYS = (
    ("Return", "audio"), *((("Down", None),) * 7),
    ("Return", "fx-volume-max"), ("Up", "fx-volume-lower"), ("Return", None),
    ("Escape", None), ("Return", "audio-restored"), *((("Down", None),) * 6),
    ("Return", "fx-voices-max"), ("Up", "fx-voices-lower"), ("Return", None),
    ("Down", None), ("Return", None), ("Up", None), ("Return", None),
    ("Down", "audio-accept"), ("Return", None),
    *((("Down", None),) * 4), ("Down", "save"), ("Return", None),
)
KEYBOARD_KEYS = (
    ("Down", None), ("Return", "controls"), ("Return", "keyboard"),
    ("Return", "waiting-for-key"), ("c", "rebound-key"),
    ("Escape", None), ("Return", "keyboard-restored"),
    ("Return", None), ("c", None),
    *((("Down", None),) * 6), ("Return", None),
    ("Up", None), ("Up", "controls-accept"), ("Return", None),
    *((("Down", None),) * 3), ("Down", "save"), ("Return", None),
)
SCENARIOS = {
    "rotation": (KEYS, ((0x3b, 1, 2),)),
    "graphics": (GRAPHICS_KEYS, ((0x3b, 1, 2), (0x3c, 2, 1), (0x3d, 4, 3),
                                 (0x3e, 1, 0), (0x3f, 1, 0), (0x40, 1, 0))),
    "audio": (AUDIO_KEYS, ((0x0b, 8, 4), (0x0c, 100, 80))),
    "keyboard": (KEYBOARD_KEYS, ((0x0d, 0x48, 0x2e), (0x15, 0x48, 0x2e))),
}


def key_pair(at, key, checkpoint=None):
    return [(at, key, True, None), (at + .16, key, False, checkpoint)]


def play(game, executable, dosbox, work, *, observe=False, scenario="rotation"):
    setup_keys, cfg_changes = SCENARIOS[scenario]
    work.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", "--", game / "WorldRal", game / "wrf", work], check=True)
    if executable:
        shutil.copyfile(executable, work / SETUP_EXE)
    cfg = work / SETUP
    before = cfg.read_bytes()
    expected = bytearray(before)
    for offset, initial, saved in cfg_changes:
        if before[offset] != initial:
            raise ValueError(f"SETUP fixture must start with {initial:#x} at {offset:#x}")
        expected[offset] = saved
    (work / "before.cfg").write_bytes(before)
    hashes = {path: digest(work / path) for path in (RALLY, *SCENES)}
    if observe:
        observer = rally_observer(work / RALLY, work)
        shutil.copyfile(observer, work / RALLY)
    capture = work / "capture"
    capture.mkdir()
    (work / "PLAY.BAT").write_bytes(
        b"cd \\WorldRal\r\nconfig -avistart\r\nautotype -w 10 -p 0.5 enter\r\nrally.exe\r\nconfig -avistop\r\n")
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in (*CONFIG, f"capture_dir={capture}"):
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="x11", SDL_AUDIODRIVER="dummy")
    reads, keys, checkpoints, clips, scenes = {}, [], {}, {}, []
    queue, held = [], set()
    window, end = None, None
    menu_enter_at = save_at = None
    with ExitStack() as windows, watch_assets(work, (*SCENES, INTRO_MUSIC)) as pending, (work / "dosbox.log").open("w") as log:
        epoch = monotonic()
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while process.poll() is None:
                now = monotonic() - epoch
                for clip in capture.glob("*.avi"):
                    clips.setdefault(clip.relative_to(work).as_posix(), now)
                for path, event in pending():
                    if event != "read":
                        continue
                    if path not in reads:
                        reads[path] = [now]
                        if path in SCENES:
                            scenes.append(Path(path).name.lower())
                        if path == INTRO_MUSIC:
                            queue.extend((now + delay, key, down, None) for delay, key, down in SKIP_BIGI_KEYS)
                        if path == START:
                            menu_enter_at = now + 1.5
                            queue.extend((*key_pair(now + 1, "Down"), *key_pair(menu_enter_at, "Return")))
                    elif path == SETUP_EXE and menu_enter_at is not None and now >= menu_enter_at and len(reads[path]) == 1:
                        reads[path].append(now)
                        scenes.append("setup.exe")
                        checkpoints["setup"] = now + 1.40
                        for index, (key, checkpoint) in enumerate(setup_keys):
                            at = now + 1.8 + .50 * index
                            queue.extend(key_pair(at, key, checkpoint))
                        save_at = at
                    elif path == START and save_at is not None and now >= save_at and len(reads[path]) == 1:
                        reads[path].append(now)
                        scenes.append("start.exe")
                        checkpoints["returned"] = now + 1.20
                        end = now + 1.8
                while queue and now >= queue[0][0]:
                    _, key, down, checkpoint = queue.pop(0)
                    if window is None:
                        window = windows.enter_context(RunnerWindow(dosbox_window(process.pid)))
                    window.key(key, down)
                    keys.append([now, key, down])
                    if down:
                        held.add(key)
                    else:
                        held.discard(key)
                    if checkpoint:
                        checkpoints[checkpoint] = now + .08
                if (end is not None and now >= end) or now > 35 + .5 * len(setup_keys):
                    break
                sleep(.01)
        finally:
            for key in held:
                window.key(key, False)
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()

    after = cfg.read_bytes()
    (work / "after.cfg").write_bytes(after)
    diagnostics = []
    with (work / "dosbox.log").open(errors="replace") as log:
        for line in log:
            if any(message in line for message in ("Illegal read", "Illegal write", "BIOS: Reboot requested")):
                diagnostics.append(line.rstrip())
                if len(diagnostics) == 32:
                    break
    changes = [[hex(i), a, b] for i, (a, b) in enumerate(zip(before, after)) if a != b]
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "dosbox_sha256": digest(dosbox), "config": CONFIG, "scenario": scenario,
              "executables": hashes, "scenes": scenes,
              "rally_in_guest": digest(work / RALLY),
              "reads": reads, "keys": keys, "capture_files": clips, "checkpoints": checkpoints,
              "cfg": {"before": digest(work / "before.cfg"), "after": digest(work / "after.cfg"),
                      "size": [len(before), len(after)], "changes": changes},
              "memory_diagnostics": diagnostics}
    write_json(work / "report.json", report)
    if tuple(scenes) != EXPECTED or after != expected or diagnostics:
        raise ValueError(f"{work}: expected Setup, saved values and returned START; scenes={scenes}, CFG changes={changes}")
    if observe:
        report["handoff"] = read_handoff(work, EXPECTED)
        write_json(work / "report.json", report)
    return report


def frame_windows(work, report):
    command = ["ffmpeg", "-nostdin", "-v", "error"]
    for file, opened in report["capture_files"].items():
        clip = work / file
        streams = json.loads(subprocess.check_output(
            ["ffprobe", "-v", "error", "-show_streams", "-of", "json", clip], text=True))["streams"]
        video = next(stream for stream in streams if stream["codec_type"] == "video")
        if (video["width"], video["height"], video["codec_name"]) == (320, 200, "zmbv"):
            break
    else:
        raise ValueError(f"{work}: no native 320x200 DOSBox AVI")
    rate = Fraction(video["r_frame_rate"])
    centers = {label: round((at - opened) * rate) for label, at in report["checkpoints"].items()}
    windows = {label: range(center - 14, center + 15) for label, center in centers.items()}
    indices = sorted({i for window in windows.values() for i in window})
    selection = "+".join(f"between(n\\,{window.start}\\,{window.stop - 1})" for window in windows.values())
    rgb = subprocess.check_output([*command, "-i", clip, "-vf", f"select={selection}",
                                   "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"])
    if len(rgb) != len(indices) * RGB_BYTES:
        raise ValueError(f"{clip}: incomplete frame capture")
    report["video"] = {"file": file, "sha256": digest(clip), "rate": str(rate), "centers": centers}
    frames = {index: rgb[i * RGB_BYTES:(i + 1) * RGB_BYTES] for i, index in enumerate(indices)}
    return {label: {index: frames[index] for index in window} for label, window in windows.items()}


def save_frames(work, report, selections):
    report["frames"] = {}
    for label, (index, rgb) in selections.items():
        path = work / f"{label}.png"
        Image.frombytes("RGB", (320, 200), rgb).save(path)
        report["frames"][label] = frame_report(path, index)
    write_json(work / "report.json", report)


def different_pixels(left, right):
    return sum(left[i:i + 3] != right[i:i + 3] for i in range(0, RGB_BYTES, 3))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--candidate", type=Path)
    parser.add_argument("--reuse-reference", type=Path)
    parser.add_argument("--observe", action="store_true", help="also record each DOS child status and shared state in RALLY")
    parser.add_argument("--scenario", choices=SCENARIOS, default="rotation")
    args = parser.parse_args()
    output = args.output.resolve()
    reference = args.reuse_reference or output / "reference"
    if args.reuse_reference:
        original = json.loads((reference / "report.json").read_text())
        if original.get("scenario", "rotation") != args.scenario:
            parser.error("the saved run must use the same menu scenario")
        if ("handoff" in original) != args.observe:
            parser.error("the saved run must use the same RALLY observer setting")
        if original["dosbox_sha256"] != digest(args.dosbox) or original["config"] != list(CONFIG):
            parser.error("the saved run used a different DOSBox or configuration")
    else:
        original = play(args.game.resolve(), None, args.dosbox.resolve(), reference, observe=args.observe,
                        scenario=args.scenario)
    windows = frame_windows(reference, original)
    if not args.candidate:
        save_frames(reference, original, {label: (original["video"]["centers"][label],
                                                 frames[original["video"]["centers"][label]])
                                          for label, frames in windows.items()})
        return
    candidate = output / "candidate"
    result = play(args.game.resolve(), args.candidate, args.dosbox.resolve(), candidate, observe=args.observe,
                  scenario=args.scenario)
    if original["executables"][SETUP_EXE] == result["executables"][SETUP_EXE]:
        raise ValueError("Both runs mounted the same SETUP.EXE")
    trial = frame_windows(candidate, result)
    a, b, missing = {}, {}, []
    for label, frames in windows.items():
        center = original["video"]["centers"][label]
        other_center = result["video"]["centers"][label]
        pairs = [(i, j) for i, left in frames.items() for j, right in trial[label].items() if left == right and any(left)]
        if pairs:
            i, j = min(pairs, key=lambda pair: abs(pair[0] - center) + abs(pair[1] - other_center))
        else:
            i, j = center, other_center
            missing.append(label)
        a[label] = i, frames[i]
        b[label] = j, trial[label][j]
    if args.reuse_reference:
        reference = output / "matched-reference"
        reference.mkdir()
    save_frames(reference, original, a)
    save_frames(candidate, result, b)
    summary = {"frames": {label: {"reference_index": a[label][0], "candidate_index": b[label][0],
                                  "different_pixels": different_pixels(a[label][1], b[label][1]),
                                  "reference_rgb_sha256": sha256(a[label][1]).hexdigest(),
                                  "candidate_rgb_sha256": sha256(b[label][1]).hexdigest()} for label in a},
               "non_setup_exes_equal": all(result["executables"][path] == original["executables"][path]
                                          for path in (*SCENES[1:], RALLY)),
               "cfg_equal": original["cfg"] == result["cfg"]}
    if args.observe:
        summary["handoff"] = trace_matches(original["handoff"], result["handoff"])
    write_json(output / "comparison.json", summary)
    if missing or not all((summary["non_setup_exes_equal"], summary["cfg_equal"])):
        raise ValueError(f"SETUP comparison failed. Frame windows without a match: {missing}")
    if args.observe and any(row["differences"] for row in summary["handoff"]):
        raise ValueError("RALLY child statuses or shared state differed")
    print(f"PASS DOSBox SETUP {args.scenario}: native VGA, saved values and return to START")


if __name__ == "__main__":
    main()
