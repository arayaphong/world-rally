#!/usr/bin/env python3
"""Verify BIGI's actual fade function and WAV hooks with DOSBox function probes."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess
import wave

from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road, status_batch
from le_image import load_le

DIAGNOSTICS = {
    "valid": "",
    "missing": "Cannot open ",
    "invalid-header": "Invalid WAV ",
    "short-data": "Error reading ",
    "no-card": "Sound output unavailable for ",
}
DOS_WAV = r"C:\wrf\MUSIC\TRACK19.WAV"


def branch_target(image, site, opcode):
    if image[site] != opcode:
        raise ValueError(f"unexpected opcode at object offset {site:#x}")
    return site + 5 + struct.unpack_from("<i", image, site + 1)[0]


def instrument(binary, output):
    layout = load_le(binary)
    image = layout.image
    scene_hook = branch_target(image, 0x22cd2, 0xe8)
    targets = {
        "fade": branch_target(image, 0x22d05, 0xe8),
        "volume_adapter": branch_target(image, 0x222f5, 0xe9),
        "play": 0x22071, "stop": 0x2208e,
        "poll": branch_target(image, scene_hook + 6, 0xe8),
    }
    obj = output / "probe.o"
    subprocess.run(["as", "--32", "-o", obj, TESTS / "bigi_audio_probe.S"], check=True)
    payload, symbols = link_payload(output, [obj], layout.file_backed_bytes, "probe_entry", targets)
    edits = []
    for site, name in ((layout.entry_offset, "probe_entry"), (0x692, "observe_wait"),
                       (0x222f5, "observe_volume")):
        offset = layout.data_file_offset + site
        edits.append((offset, binary[offset:offset + 5].hex(), branch(b"\xe9", site, symbols[name])))
    edited, records = patch_road(binary, layout, edits)
    probe, appended = append_payload(edited, payload)
    return probe, {"targets": {name: hex(site) for name, site in targets.items()}, "edits": records,
                   "appended": appended, "probe_sha256": sha256(probe).hexdigest()}


def expected_trace():
    stream = bytearray()
    for original in range(256):
        for level in range(original, -1, -3):
            stream.extend((ord("W"), level))
        negative = (level - 3) & 255
        flags = 0x80 | (4 if negative.bit_count() % 2 == 0 else 0)
        stream.extend(struct.pack("<IBH", original, original, flags))
    return bytes(stream)


def run_case(dosbox, probe, work, case):
    music = work / "wrf/MUSIC"
    music.mkdir(parents=True)
    path = music / "TRACK19.WAV"
    if case == "invalid-header":
        path.write_bytes(b"invalid header")
    elif case != "missing":
        with wave.open(str(path), "wb") as stream:
            stream.setparams((2, 2, 44100, 0, "NONE", "not compressed"))
            stream.writeframes(struct.pack("<hh", 12345, -4567) * 4096)
        if case == "short-data":
            with path.open("r+b") as stream:
                stream.truncate(128)
    sound = "none" if case == "no-card" else "sbpro2"
    config = work / "sound.conf"
    config.write_text(f"[sblaster]\nsbtype={sound}\nsbbase=220\nirq=7\ndma=1\n")
    (work / "PROBE.EXE").write_bytes(probe)
    (work / "RUN.BAT").write_bytes(status_batch())
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-conf", config, "--set", "cpu_cycles=60000",
               "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"]
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                       "SDL_VIDEODRIVER": "offscreen"}, stdout=log, stderr=subprocess.STDOUT,
                       timeout=60, check=True)
    status = int((work / "STATUS.TXT").read_text())
    trace = (work / "AUDIO.OUT").read_bytes()
    error = work / "WAVERROR.TXT"
    message = error.read_text() if error.exists() else ""
    prefix = DIAGNOSTICS[case]
    if status or trace != expected_trace() or message != (prefix + DOS_WAV if prefix else ""):
        raise ValueError(f"{work}: unexpected exit {status}, trace or WAV diagnostic {message!r}")
    return {"dos_exit": status, "trace_sha256": sha256(trace).hexdigest(), "diagnostic": message}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True)
    report = {"starting_volumes": 256, "trace_bytes": len(expected_trace()), "runs": {}}
    for name in ("reference", "candidate"):
        work = output / name
        work.mkdir()
        binary = getattr(args, name).read_bytes()
        probe, instrumented = instrument(binary, work)
        results = {case: run_case(args.dosbox.resolve(), probe, work / case, case) for case in DIAGNOSTICS}
        report["runs"][name] = {"input_sha256": sha256(binary).hexdigest(),
                                "instrumentation": instrumented, "cases": results}
    (output / "audio.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS: 256 fade levels, {len(DIAGNOSTICS)} paired WAV cases in DOSBox")


if __name__ == "__main__":
    main()
