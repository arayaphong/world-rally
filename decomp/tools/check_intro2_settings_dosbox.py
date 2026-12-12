#!/usr/bin/env python3
"""Compare INTRO2's actual DOS configuration entry under the reference and C hooks."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch
from le_image import load_le


RECORD = struct.Struct("<B64s68s34sB4s17s12sI12s6s15sI")
SETTINGS_ENTRY = 0x23a37


def install(binary, work):
    work.mkdir()
    layout = load_le(binary)
    start = layout.file_backed_bytes
    code, labels = assemble("intro2_settings_probe.S", "settings", work, start, {"read_settings": SETTINGS_ENTRY})
    entry = layout.entry_offset
    edit = (layout.data_file_offset + entry, branch(b"\xe9", entry, 0x22ebd),
            branch(b"\xe9", entry, start + labels["observe_settings"]))
    patched, _ = patch_road(binary, layout, [edit])
    return append_payload(patched, code)[0]


def run(dosbox, probe, work, settings, roots, media):
    work.mkdir()
    (work / "CHECK.EXE").write_bytes(probe)
    (work / "RUN.BAT").write_bytes(status_batch(guest="check.exe"))
    (work / "SETUP").mkdir()
    if settings is not None:
        (work / "SETUP/SETUP.CFG").write_bytes(settings)
    if media:
        (work / "MEDIA").mkdir()
    if roots:
        (work / "ROOTS.DIR").write_bytes(b"C:\\\r\nC:\\MEDIA\r\n")

    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env, stdout=log, stderr=log,
                       timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    console = (work / "GUEST.LOG").read_bytes().decode("cp437").strip()
    record = (work / "CONFIG.OUT").read_bytes() if status == 0 else b""
    return status, console, record


def validate(name, result):
    status, console, record = result
    if name == "missing-roots":
        if status != 2 or "roots.dir" not in console.lower():
            raise ValueError(f"Missing ROOTS.DIR returned DOS {status}: {console!r}")
        return {"dos_exit": status, "console": console}
    if status or len(record) != RECORD.size:
        raise ValueError(f"{name}: unexpected DOS status or incomplete snapshot")

    carry, path, cfg, mixer, music_volume, voices, controls, axes, grip, _, keys, graphics, extra = RECORD.unpack(
        record)
    expected_directory = "" if name == "missing-media-directory" else "MEDIA"
    directory = path.rstrip(b"\0").decode("ascii")
    if (carry, directory) != (int(not expected_directory), expected_directory):
        raise ValueError(f"{name}: unexpected directory transition")
    if not carry:
        if music_volume != cfg[10] or keys != cfg[0x0d:0x13] or extra != cfg[0x41]:
            raise ValueError(f"{name}: stored values did not reach INTRO2")
        songs = 4 if cfg[8] else 0
        card = cfg[1] if songs or cfg[11] else 0
        if mixer[0] != card or mixer[0x1a] != songs or mixer[0x1e] != cfg[11]:
            raise ValueError(f"{name}: unexpected mixer options")
        if grip or controls[::2] != cfg[0x14:0x1d]:
            raise ValueError(f"{name}: unexpected fallback device or input mapping")
    return {"dos_exit": status, "carry": carry, "directory": directory, "config": cfg.hex(),
            "audio_card": mixer[0], "music_volume": music_volume, "voice_volumes": list(voices),
            "controls": controls.hex(), "axes": axes.hex(), "graphics": graphics.hex(),
            "snapshot_sha256": sha256(record).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, candidate, dosbox, output = (getattr(args, field).resolve() for field in
                                        ("game", "candidate", "dosbox", "output"))
    reference = (game / "WorldRal/GO/INTRO2.EXE").read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected prepared INTRO2 reference")
    built = candidate.read_bytes()
    if load_le(built).image[SETTINGS_ENTRY] != 0xe9:
        raise ValueError("Candidate must link the configuration C entry")
    stock = (game / "WorldRal/SETUP/SETUP.CFG").read_bytes()
    analog = bytearray(stock)
    analog[0x14:0x2d] = bytes(range(1, 0x1a))
    analog[9] = 64
    invalid_volume = bytearray(analog)
    invalid_volume[9] = 0x80
    no_audio = bytearray(stock)
    no_audio[8] = no_audio[11] = 0
    grip_absent = bytearray(analog)
    grip_absent[0x13] = 1
    cases = {
        "installed": stock, "analog": analog, "invalid-volume": invalid_volume, "no-audio": no_audio,
        "missing-grip": grip_absent, "short": stock[:12], "oversize": stock + bytes(16),
        "invalid-version": b"\x0c" + stock[1:], "missing-cfg": None,
        "missing-roots": stock, "missing-media-directory": stock,
    }
    output.mkdir(parents=True)
    probes = {name: install(binary, output / name) for name, binary in
              (("reference", reference), ("candidate", built))}
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": sha256(built).hexdigest(), "cases": {}}
    for name, cfg in cases.items():
        results = [run(dosbox, probe, output / role / name, cfg,
                       roots=name != "missing-roots", media=name != "missing-media-directory")
                   for role, probe in probes.items()]
        if results[0] != results[1]:
            offset = next((i for i, (a, b) in enumerate(zip(results[0][2], results[1][2])) if a != b), None)
            raise ValueError(f"{name}: reference and candidate settings differ, first snapshot byte {offset}")
        report["cases"][name] = validate(name, results[1])
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS INTRO2 settings: {len(cases)} DOSBox case pairs")


if __name__ == "__main__":
    main()
