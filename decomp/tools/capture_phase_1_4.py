#!/usr/bin/env python3
"""Capture the two phase 1.4 menu routes and their RALLY handoffs in DOSBox."""

import argparse
from array import array
from contextlib import ExitStack
from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path
import os
import shutil
import struct
import subprocess
import sys
from time import monotonic, sleep

from PIL import Image

from build_rally import RALLY_SOURCES, compile_image, encode_mz, encode_single_segment_mz
from capture_road_dosbox_replay import RunnerWindow, dosbox_window
from check_boink_dosbox_handoff import (
    EXEC_AT, EXEC_CODE, LEVEL, RALLY, RALLY_SHA256, ROAD, ROAD_MUSIC, SOUND_CONFIG, digest, watch_assets,
)
from check_hiscore_dosbox import HISCORE, HISCORE_FILES, SCORE, START, varied_scores
from check_road_finish_dosbox import assemble


ROOTS = "WorldRal/ROOTS.DIR"
SETUP = "WorldRal/SETUP/SETUP.CFG"
INTRO_MUSIC = "wrf/MUSIC/TRACK19.WAV"
SCORE_MUSIC = HISCORE_FILES[-1]
RETURN_CALL = 0x1009
EVENT = struct.Struct("<BBHI64s219s")
OPENING = ("setup.exe", "fade.exe", "split.exe", "bigi.exe", "start.exe")
ROUTES = {
    "scotland": {
        "autotype": "-w 4 -p 0.5 " + " ".join(["enter", ",", ","] * 13),
        "scenes": (*OPENING, "intro2.exe", "boink.exe", "road.exe"),
        "key_anchor": ROAD_MUSIC,
        "keys": ((8, "KP_Up", True), (15, "KP_Up", False)),
    },
    "high-scores": {
        "autotype": "-w 10 -p 0.5 enter , enter " + ", " * 5 + "down down enter",
        "scenes": (*OPENING, "hiscore.exe", "start.exe"),
        "key_anchor": SCORE_MUSIC,
        "keys": ((5, "Escape", True), (5.2, "Escape", False)),
    },
}
MENU_KEYS = ((1.8, "Down", True), (2, "Down", False), (2.6, "Up", True), (2.8, "Up", False))
SKIP_BIGI_KEYS = ((.65, "Return", True), (.83, "Return", False))
HIGH_SCORE_KEYS = ((1.0, "Down", True), (1.18, "Down", False),
                   (1.5, "Down", True), (1.68, "Down", False),
                   (2.0, "Return", True), (2.18, "Return", False))
HIGH_SCORE_ANCHORS = {"autotype": "-w 10 -p 0.5 enter", "keys": {INTRO_MUSIC: SKIP_BIGI_KEYS, START: HIGH_SCORE_KEYS}}
CONFIG = (*SOUND_CONFIG, "machine=svga_s3", "rate=48000", "blocksize=1024", "prebuffer=40")
RGB_BYTES = 320 * 200 * 3


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def game_paths(assembly, role):
    manifest = json.loads((assembly / f"{role}.manifest.json").read_text())
    return {entry["path"]: entry["sha256"] for entry in manifest["executables"]}


def recorded_route(baseline, route, name, report_key):
    for directory in (name, name + "-retry"):
        selected = baseline / route / directory
        report = selected / "report.json"
        if report.is_file() and report_key in json.loads(report.read_text()):
            return selected
    raise ValueError(f"No complete {route} {name} run in {baseline}")


def checked_inputs(baseline, route, dosbox):
    config = json.loads((baseline / "inputs.json").read_text())
    inputs = baseline / "inputs"
    if (config["config"] != list(CONFIG) or config["dosbox_sha256"] != digest(dosbox)
            or config["routes"][route] != json.loads(json.dumps(ROUTES[route]))):
        raise ValueError("DOSBox, its configuration and route inputs must match the reference run")
    if route == "high-scores" and (config["menu_after_return_keys"] != json.loads(json.dumps(MENU_KEYS))
            or ("high_scores_anchors" in config
                and config["high_scores_anchors"] != json.loads(json.dumps(HIGH_SCORE_ANCHORS)))):
        raise ValueError("High Scores key anchors must match the reference run")
    if any(digest(inputs / name) != expected for name, expected in config["input_sha256"].items()):
        raise ValueError("Input files must match the reference run")
    return inputs


def rally_observer(reference, output):
    if digest(reference) != RALLY_SHA256:
        raise ValueError("Expected the reference DOS RALLY for the handoff observer")
    image = bytearray(reference.read_bytes())
    header = struct.unpack_from("<H", image, 8)[0] * 16
    if image[header + EXEC_AT:header + EXEC_AT + 5] != EXEC_CODE:
        raise ValueError("Unexpected RALLY EXEC call site")
    site = header + RETURN_CALL
    if image[site:site + 3] != b"\xe8\x96\xfa":
        raise ValueError("Unexpected RALLY DOS status call site")
    address = len(image) - header
    payload, symbols = assemble("rally_integration_observer.S", "rally-observer", output, address,
                                {"resume_exec": EXEC_AT + 5, "original_status": 0xaa2})
    if address + len(payload) + 0x100 > 0x282 * 16:
        raise ValueError("RALLY observer exceeds the parent's retained DOS allocation")
    image[header + EXEC_AT:header + EXEC_AT + 5] = b"\xe9" + struct.pack(
        "<h", address + symbols["observe_exec"] - EXEC_AT - 3) + b"\x90\x90"
    image[site:site + 3] = b"\xe8" + struct.pack("<h", address + symbols["observe_return"] - RETURN_CALL - 3)
    image.extend(payload)
    struct.pack_into("<HH", image, 2, len(image) % 512, (len(image) + 511) // 512)
    result = output / "RALLY-observed.EXE"
    result.write_bytes(image)
    return result


def rebuilt_rally_observer(candidate, output):
    output.mkdir(parents=True, exist_ok=True)
    code, symbols = compile_image(output, RALLY_SOURCES)
    if encode_mz(code, symbols) != candidate.read_bytes() or symbols["rally_stage"] != 0x4f1:
        raise ValueError("RALLY observer requires the checked build and its stage layout")
    exec_area = (symbols["rally_dos_exec"], symbols["rally_dos_child_status"])
    status_area = (exec_area[1], symbols["dos_word_result"])
    status_code = b"\xb8\x00\x4d\xcd\x21"
    if code[slice(*exec_area)].count(EXEC_CODE) != 1 or code[slice(*status_area)].count(status_code) != 1:
        raise ValueError("Expected one DOS EXEC and one status interrupt in the RALLY runtime")
    exec_site = code.index(EXEC_CODE, *exec_area)
    status_site = code.index(status_code, *status_area)
    address = symbols["__bss_end"]
    payload, labels = assemble("rally_integration_observer.S", "rally-observer", output, address,
                               {"resume_exec": exec_site + 5, "resume_status": status_site + 5},
                               defines=("C_STATUS=1",))
    stack = symbols["__stack_top"]
    if address + len(payload) + 1024 > stack:
        raise ValueError("RALLY observer leaves less than the original 1024-byte stack reserve")
    image = bytearray(code.ljust(address, b"\0"))
    patches = {}
    for site, original, label in ((exec_site, EXEC_CODE, "observe_exec"),
                                  (status_site, status_code, "observe_return")):
        target = address + labels[label]
        patch = b"\xe9" + struct.pack("<h", target - site - 3) + b"\x90\x90"
        image[site:site + len(original)] = patch
        patches[hex(site)] = {"old": original.hex(), "new": patch.hex(), "target": hex(target)}
    result = output / "RALLY-observed.EXE"
    result.write_bytes(encode_single_segment_mz(bytes(image) + payload, stack))
    write_json(output / "probe.json", {"source_sha256": digest(candidate), "probe_sha256": digest(result),
                                       "payload_at": hex(address), "patches": patches})
    return result


def read_handoff(work, expected):
    data = (work / "HANDOFF.BIN").read_bytes()
    events = []
    for kind, stage, status, tick, path, state in EVENT.iter_unpack(data):
        events.append({"event": ("exec", "return")[kind],
                       "path": path.split(b"\0", 1)[0].decode("ascii").replace("\\", "/"),
                       "stage": stage, "bios_tick": tick, "dos_status": status if kind else None,
                       "state_hex": state.hex(), "state_sha256": sha256(state).hexdigest()})
    if len(events) != 2 * len(expected) - 1:
        raise ValueError(f"{work}: incomplete RALLY handoff trace")
    for index, event in enumerate(events):
        if (event["event"] != ("exec", "return")[index % 2] or
                event["path"].split("/")[-1].lower() != expected[index // 2] or
                (index % 2 and event["dos_status"] != 0)):
            raise ValueError(f"{work}: unexpected handoff event {event}")
    if expected[-1] == "road.exe":
        intro_return, boink_exec, boink_return, road_exec = events[-4:]
        state = bytes.fromhex(road_exec["state_hex"])
        if (any(event["state_hex"] != state.hex() for event in (intro_return, boink_exec, boink_return))
                or state[0xc0:0xc3].lower() != b"aaa" or state[0xc7:0xcb] != b"\xff" * 4):
            raise ValueError(f"{work}: INTRO2 and BOINK did not preserve the Scotland handoff")
    elif expected[-2] == "hiscore.exe" and events[-3]["state_hex"] != events[-2]["state_hex"]:
        raise ValueError(f"{work}: HISCORE changed the shared VGA state")
    return events


def trace_matches(reference, candidate):
    rows = []
    fields = ("event", "path", "stage", "dos_status", "state_hex")
    for left, right in zip(reference, candidate, strict=True):
        differences = [field for field in fields if left[field] != right[field]]
        rows.append({"event": left["event"], "path": left["path"], "stage": left["stage"],
                     "dos_status": left["dos_status"], "state_sha256": left["state_sha256"],
                     "differences": differences})
    return rows


def capture(game, dosbox, work, name, paths, inputs, observer=None, *,
            anchor_menu_keys=False, hiscore_observer=None):
    if name != "high-scores" and (anchor_menu_keys or hiscore_observer):
        raise ValueError("The menu selection and HISCORE observer require the High Scores route")
    scenario = ROUTES[name]
    work.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", "--", game / "WorldRal", game / "wrf", work], check=True)
    for path in (ROOTS, SETUP, SCORE):
        shutil.copyfile(inputs / Path(path).name, work / path)
    mounted_hashes = {path: digest(work / path) for path in paths}
    if mounted_hashes != paths:
        raise ValueError(f"{work}: mounted EXEs do not match the manifest")
    if observer:
        shutil.copyfile(observer, work / RALLY)
    if hiscore_observer:
        shutil.copyfile(hiscore_observer, work / HISCORE)

    capture_dir = work / "capture"
    capture_dir.mkdir()
    autotype = HIGH_SCORE_ANCHORS["autotype"] if anchor_menu_keys else scenario["autotype"]
    lines = (r"cd \WorldRal", "config -avistart", f"autotype {autotype}",
             "rally.exe", "config -avistop")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(lines) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in (*CONFIG, f"capture_dir={capture_dir}"):
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="x11", SDL_AUDIODRIVER="dummy")
    watched = (*paths, INTRO_MUSIC, LEVEL, ROAD_MUSIC, SCORE_MUSIC, SCORE)
    reads, clips, keys = {}, {}, []
    scheduled, held = [], set()
    returned, end, window, timed_out = None, None, None, False
    escape_sent = False
    with ExitStack() as windows, watch_assets(work, watched) as pending, (work / "dosbox.log").open("w") as log:
        epoch = monotonic()
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while process.poll() is None:
                now = monotonic() - epoch
                for clip in capture_dir.glob("*.avi"):
                    clips.setdefault(clip.relative_to(work).as_posix(), now)
                for path, event in pending():
                    if event != "read":
                        continue
                    if path == START and name == "high-scores" and returned is None and escape_sent:
                        returned = now
                        scheduled.extend((now + delay, key, down) for delay, key, down in MENU_KEYS)
                        end = now + 3.4
                    if path not in reads:
                        reads[path] = now
                        if path == INTRO_MUSIC and anchor_menu_keys:
                            scheduled.extend((now + delay, key, down) for delay, key, down in SKIP_BIGI_KEYS)
                        if path == START and anchor_menu_keys:
                            scheduled.extend((now + delay, key, down) for delay, key, down in HIGH_SCORE_KEYS)
                        if path == scenario["key_anchor"]:
                            scheduled.extend((now + delay, key, down) for delay, key, down in scenario["keys"])
                            if name == "scotland":
                                end = now + 17.5
                while scheduled and now >= scheduled[0][0]:
                    _, key, down = scheduled.pop(0)
                    if window is None:
                        window = windows.enter_context(RunnerWindow(dosbox_window(process.pid)))
                    window.key(key, down)
                    keys.append({"key": key, "pressed": down, "seconds_after_launch": monotonic() - epoch})
                    if key == "Escape" and down:
                        escape_sent = True
                    if down:
                        held.add(key)
                    else:
                        held.discard(key)
                if end is not None and now >= end:
                    break
                if now > 65:
                    timed_out = True
                    break
                sleep(.02)
            else:
                raise ValueError(f"{work}: DOSBox exited early with {process.returncode}")
        finally:
            if window:
                for key in held:
                    window.key(key, False)
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
    diagnostic = (work / "dosbox.log").read_text(errors="replace")
    expected = scenario["scenes"]
    scenes = [Path(path).name.lower() for path in reads if path in paths and path != RALLY]
    if returned is not None:
        scenes.append("start.exe")
    report = {"executables_before_probe": mounted_hashes, "rally_in_guest": digest(work / RALLY),
              "reads_seconds_after_launch": reads, "returned_to_menu_seconds": returned,
              "host_keys": keys, "capture_files": clips, "scene_order": scenes,
              "memory_diagnostics": [line for line in diagnostic.splitlines()
                                     if "Illegal read" in line or "Illegal write" in line]}
    if hiscore_observer:
        report["hiscore_in_guest"] = digest(work / HISCORE)
    write_json(work / "report.json", report)
    if timed_out:
        raise TimeoutError(f"{work}: route timed out; files read: {list(reads)}")
    if tuple(scenes) != expected or (name == "scotland" and LEVEL not in reads):
        raise ValueError(f"{work}: expected {expected}, opened {scenes}")
    return report


def capture_excerpt(ffmpeg, clip, path, offset, duration, audio):
    subprocess.run([*ffmpeg, "-y", "-ss", f"{offset:.6f}", "-i", clip, "-t", f"{duration:.6f}",
                    "-map", "0:a:0", "-c:a", "pcm_s16le", path], check=True)
    pcm = subprocess.check_output([*ffmpeg, "-i", path, "-f", "s16le", "-"])
    samples = array("h", pcm)
    if not any(samples):
        raise ValueError(f"{clip}: missing audio at {offset:.3f}s")
    return {"file": path.name, "start_in_avi_seconds": offset, "channels": audio["channels"],
            "rate_hz": int(audio["sample_rate"]), "samples_per_channel": len(samples) // audio["channels"],
            "sha256": digest(path), "pcm_sha256": sha256(pcm).hexdigest()}


def frame_report(path, index):
    with Image.open(path) as image:
        pixels = image.convert("RGB").tobytes()
    return {"file": path.name, "frame_index": index, "rgb_sha256": sha256(pixels).hexdigest(),
            "png_sha256": digest(path)}


def extract_media(work, name, report, *, include_opening=True):
    for file, opened in report["capture_files"].items():
        clip = work / file
        streams = json.loads(subprocess.check_output(
            ["ffprobe", "-v", "error", "-show_streams", "-of", "json", clip], text=True))["streams"]
        video = next((stream for stream in streams if stream["codec_type"] == "video"), {})
        if (video.get("codec_name"), video.get("width"), video.get("height")) == ("zmbv", 320, 200):
            break
    else:
        raise ValueError(f"{work}: no 320x200 DOSBox AVI")
    audio = next(stream for stream in streams if stream["codec_type"] == "audio")
    rate = Fraction(video["r_frame_rate"])
    frames = int(video["nb_frames"])
    reads = report["reads_seconds_after_launch"]
    checkpoints = {"start-menu": reads[START] + 0.58}
    if name == "scotland":
        checkpoints.update({"before-road": reads[ROAD] - 0.08,
                            "scotland-ready": reads[ROAD_MUSIC] + 7.5,
                            "scotland-driving": reads[ROAD_MUSIC] + 14.6})
        audio_at = reads[ROAD_MUSIC] + 12
    else:
        checkpoints.update({"high-scores": reads[SCORE_MUSIC] + 4,
                            "returned-menu": report["returned_to_menu_seconds"] + 2.2})
        audio_at = reads[SCORE_MUSIC] + 1.5
    ffmpeg = ["ffmpeg", "-nostdin", "-v", "error"]
    image_checks = {}
    for label, seconds in checkpoints.items():
        index = round((seconds - opened) * rate)
        if not 0 <= index < frames:
            raise ValueError(f"{work}: frame {index} for {label} is outside the VGA clip")
        path = work / f"{label}.png"
        subprocess.run([*ffmpeg, "-y", "-i", clip, "-vf", f"select=eq(n\\,{index})",
                        "-frames:v", "1", path], check=True)
        image_checks[label] = frame_report(path, index)

    excerpt = capture_excerpt(ffmpeg, clip, work / f"{name}.wav", audio_at - opened, 2, audio)
    result = {"avi": file, "avi_sha256": digest(clip), "video_rate": str(rate), "frames": frames,
              "checkpoints": image_checks, "audio": excerpt}
    if include_opening:
        result["opening_audio"] = opening_media(ffmpeg, clip, work, reads, opened, rate, audio, image_checks)
    return result


def opening_media(ffmpeg, clip, work, reads, opened, rate, audio, image_checks):
    intro_at = reads[INTRO_MUSIC] - opened
    intro_end = min(reads[START] - opened, intro_at + 2)
    first, last = round(intro_at * rate), round(intro_end * rate) - 1
    rgb = subprocess.check_output([*ffmpeg, "-i", clip, "-vf", f"select=between(n\\,{first}\\,{last})",
                                   "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"])
    if len(rgb) != (last - first + 1) * RGB_BYTES or not rgb:
        raise ValueError(f"{work}: incomplete BIGI frame window")
    opening = [rgb[i:i + RGB_BYTES] for i in range(0, len(rgb), RGB_BYTES)]
    index, frame = max(enumerate(opening, start=first), key=lambda pair: sum(pair[1]))
    path = work / "bigi.png"
    Image.frombytes("RGB", (320, 200), frame).save(path)
    image_checks["bigi"] = frame_report(path, index)
    return capture_excerpt(ffmpeg, clip, work / "bigi.wav", intro_at, intro_end - intro_at, audio)


def record(game, manifest, dosbox, output, *, anchor_high_scores=False):
    paths = {row["path"]: row["sha256"] for row in json.loads(manifest.read_text())["executables"]}
    if len(paths) != 10 or any(digest(game / path) != expected for path, expected in paths.items()):
        raise ValueError("Game root does not match the phase 1.4.2 manifest")
    inputs = output / "inputs"
    inputs.mkdir(parents=True)
    for path in (ROOTS, SETUP):
        shutil.copyfile(game / path, inputs / Path(path).name)
    (inputs / Path(SCORE).name).write_bytes(varied_scores())
    observer = rally_observer(game / RALLY, output)
    profiles = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
                "dosbox_sha256": digest(dosbox), "config": CONFIG, "routes": ROUTES,
                "menu_after_return_keys": MENU_KEYS, "input_sha256": {p.name: digest(p) for p in inputs.iterdir()}}
    if anchor_high_scores:
        profiles["high_scores_anchors"] = HIGH_SCORE_ANCHORS
    write_json(output / "inputs.json", profiles)
    for name in ("high-scores", "scotland"):
        scenario = ROUTES[name]
        play = output / name / "release"
        observed = output / name / "observed"
        anchored = anchor_high_scores and name == "high-scores"
        release, play = capture_with_retry(game, dosbox, play, name, paths, inputs, anchor_menu_keys=anchored)
        write_json(play / "report.json", {**release, "media": extract_media(play, name, release, include_opening=not anchored)})
        probe, observed = capture_with_retry(game, dosbox, observed, name, paths, inputs, observer, anchor_menu_keys=anchored)
        write_json(observed / "report.json", {**probe, "handoff": read_handoff(observed, scenario["scenes"])})
        print(f"PASS {name}: native VGA, audio and RALLY handoff", flush=True)


def capture_with_retry(game, dosbox, work, name, paths, inputs, observer=None, *, anchor_menu_keys=False):
    try:
        return capture(game, dosbox, work, name, paths, inputs, observer, anchor_menu_keys=anchor_menu_keys), work
    except TimeoutError as error:
        if name != "scotland":
            raise
        print(error, file=sys.stderr, flush=True)
        retry = work.with_name(work.name + "-retry")
        return capture(game, dosbox, retry, name, paths, inputs, observer), retry


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "manifest", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--anchor-high-scores", action="store_true", help="use the score route's event-based input")
    args = parser.parse_args()
    record(*(path.resolve() for path in (args.game, args.manifest, args.dosbox, args.output)),
           anchor_high_scores=args.anchor_high_scores)


if __name__ == "__main__":
    main()
