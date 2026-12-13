#!/usr/bin/env python3
"""Compare real INTRO2 keyboard routes and RALLY handoff state in DOSBox."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import struct
import subprocess
from time import monotonic, sleep

from PIL import Image

from build_intro2 import REFERENCE_SHA256
from capture_phase_1_4 import CONFIG, RALLY, rally_observer, trace_matches, write_json
from capture_road_dosbox_replay import RunnerWindow, dosbox_window
from check_boink_dosbox_handoff import digest, save_boink_frame
from check_intro2_handoff_dosbox import FRAME_BYTES, INTRO2, fixture, instrument
from check_start_rally_dosbox import events


CAPTURE_LIMIT = 48
SETUP_CONFIG = "WorldRal/SETUP/SETUP.CFG"
CASES = {
    "cancel-cup": (("CUP", ("Escape",)),),
    "cancel-driver": (("CUP", ("space",)), ("DRIVER", ("Escape",))),
    "cancel-name": (("CUP", ("space",)), ("DRIVER", ("Return",)),
                    ("INITIALS", ("Escape",))),
    "cancel-confirm": (("CUP", ("space",)), ("DRIVER", ("Return",)),
                       ("INITIALS", ("Return", "Return")), ("CONFIRM", ("Escape",))),
    "non-default": (("CUP", ("Right", "space")), ("DRIVER", ("Right", "Return")),
                    ("INITIALS", ("Right", "Return", "Right", "Right", "Return")),
                    ("CONFIRM", ("Right", "Right", "Right", "Return"))),
    "pro-unlocked": (("CUP", ("Left", "space")), ("DRIVER", ("Return",)),
                     ("INITIALS", ("Return", "Return")), ("CONFIRM", ("Return",))),
}
CONFIRMED = {"non-default": (7, "bcd", -3, -257), "pro-unlocked": (0, "aaa", -4, -769)}


def wait_for(process, condition, label, seconds=20):
    deadline = monotonic() + seconds
    while process.poll() is None and monotonic() < deadline:
        result = condition()
        if result:
            return result
        sleep(.035)
    raise ValueError(f"DOSBox did not reach {label}; inspect its case log")


def has_frame(path):
    return path.is_file() and path.stat().st_size >= 4 * FRAME_BYTES


def press(window, key, steps):
    window.key(key, True)
    try:
        sleep(.12)
    finally:
        window.key(key, False)
    steps.append(key)
    sleep(.40)


def capture(game, dosbox, executable, instrumented, observer, work, name):
    fixture(game, work, instrumented)
    if name == "pro-unlocked":
        cfg = work / SETUP_CONFIG
        profile = bytearray(cfg.read_bytes())
        profile[0x39] |= 8
        cfg.write_bytes(profile)
    (work / RALLY).write_bytes(observer.read_bytes())
    batch = b"@echo off\r\ncd \\WorldRal\r\nrally.exe\r\n"
    (work / "PLAY.BAT").write_bytes(batch)
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="x11", SDL_AUDIODRIVER="dummy")
    entered = []
    with (work / "dosbox.log").open("w") as log:
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            wait_for(process, lambda: events(work), "initial START")
            sleep(1.10)
            with RunnerWindow(dosbox_window(process.pid)) as window:
                press(window, "Return", entered)
                for phase, keys in CASES[name]:
                    path = work / f"{phase}.VGA"
                    wait_for(process, lambda: has_frame(path), phase)
                    sleep(.82)
                    for key in keys:
                        press(window, key, entered)

            def finished():
                rows = events(work)
                return rows if len(rows) >= 5 else None

            trace = wait_for(process, finished, "INTRO2 return and RALLY dispatch")
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
    diagnostic = (work / "dosbox.log").read_text(errors="replace")
    next_exe = "boink.exe" if name in CONFIRMED else "start.exe"
    dispatch = [Path(row["path"]).name.lower() for row in trace[:5]]
    if (dispatch != ["start.exe", "start.exe", "intro2.exe", "intro2.exe", next_exe]
            or [r["event"] for r in trace[:5]] != ["exec", "return", "exec", "return", "exec"]
            or trace[1]["dos_status"] != 0 or trace[3]["dos_status"] != 0
            or "Illegal read" in diagnostic or "Illegal write" in diagnostic):
        raise ValueError(f"{work}: unexpected INTRO2 route {dispatch}")
    shared = bytes.fromhex(trace[3]["state_hex"])
    result = int.from_bytes(shared[0xcb:0xcf], byteorder="little")
    if name in CONFIRMED:
        player = struct.unpack_from("<II", shared, 24 * 7)
        initials = shared[0xc0:0xc3].decode("ascii")
        cup_length, circuit = struct.unpack_from("<ii", shared, 0xc3)
        if (result != 0 or trace[3]["state_hex"] != trace[4]["state_hex"]
                or player[1] != 3 or (player[0], initials.lower(), cup_length, circuit) != CONFIRMED[name]):
            raise ValueError(f"{work}: alternate input did not reach BOINK: result={result}, "
                             f"driver={player}, initials={initials!r}, cup={cup_length}, circuit={circuit}")
        selection = {"driver": player[0], "initials": initials, "cup_length": cup_length,
                     "circuit_selector": circuit}
    elif result != 1:
        raise ValueError(f"{work}: Escape returned shared result {result}, expected 1")
    else:
        selection = None
    return {"intro2_sha256": digest(executable), "instrumented_intro2_sha256": digest(work / INTRO2),
            "input_keys": entered, "trace": trace[:5], "intro2_result": result, "selection": selection}


def frames(path):
    data = path.read_bytes()
    count, remainder = divmod(len(data), FRAME_BYTES)
    if remainder or not 4 <= count <= CAPTURE_LIMIT:
        raise ValueError(f"Incomplete native VGA series {path}")
    return [data[i:i + FRAME_BYTES] for i in range(0, len(data), FRAME_BYTES)]


def compare_phases(work, phases):
    checkpoints = {}
    for phase, _ in phases:
        left = frames(work / "reference" / f"{phase}.VGA")
        right = frames(work / "candidate" / f"{phase}.VGA")
        common = set(left) & set(right)
        matching = next((frame for frame in reversed(right)
                         if frame in common and len(set(frame[768:])) >= 16), None)
        if matching is None:
            raise ValueError(f"{work}: no equal display frame at {phase}")
        raw = work / f"{phase.lower()}.vga"
        raw.write_bytes(matching)
        ppm = work / f"{phase.lower()}.ppm"
        rgb = save_boink_frame(raw, ppm)
        with Image.open(ppm) as picture:
            picture.save(work / f"{phase.lower()}.png")
        checkpoints[phase] = {"rgb_sha256": rgb, "native_sha256": sha256(matching).hexdigest(),
                              "common_frames": len(common), "reference_sample": left.index(matching),
                              "candidate_sample": right.index(matching)}
    return checkpoints


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--case", action="append", choices=CASES)
    args = parser.parse_args()
    game, dosbox, candidate, output = (getattr(args, field).resolve()
                                      for field in ("game", "dosbox", "candidate", "output"))
    reference = game / INTRO2
    if digest(reference) != REFERENCE_SHA256:
        parser.error("Expected the prepared DOS INTRO2 reference")
    output.mkdir(parents=True)
    observer = rally_observer(game / RALLY, output)
    image = bytearray(observer.read_bytes())
    # Start RALLY at the ordinary START menu, as in the START regression suite.
    entry = struct.unpack_from("<H", image, 8)[0] * 16 + 0xfe2
    if image[entry:entry + 5] != bytes.fromhex("c606f10402"):
        raise ValueError("Unexpected RALLY initialization")
    image[entry + 4] = 1
    observer.write_bytes(image)
    executables = {"reference": reference, "candidate": candidate}
    probes = {role: instrument(exe, output / f"{role}-probe", capture_limit=CAPTURE_LIMIT)
              for role, exe in executables.items()}
    report = {"dosbox_sha256": digest(dosbox), "settings": CONFIG, "rally_probe_sha256": digest(observer),
              "cases": {}}
    for name in dict.fromkeys(args.case or CASES):
        work = output / name
        pair = {role: capture(game, dosbox, exe, probes[role], observer, work / role, name)
                for role, exe in executables.items()}
        comparison = trace_matches(pair["reference"]["trace"], pair["candidate"]["trace"])
        if any(row["differences"] for row in comparison):
            raise ValueError(f"{work}: raw state differs: {comparison}")
        checkpoints = compare_phases(work, CASES[name])
        report["cases"][name] = {**pair, "handoff": comparison, "checkpoints": checkpoints}
        print(f"PASS {name}: {len(checkpoints)} native checkpoint(s), matching RALLY state", flush=True)
    write_json(output / "report.json", report)


if __name__ == "__main__":
    main()
