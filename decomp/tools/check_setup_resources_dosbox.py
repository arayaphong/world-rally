#!/usr/bin/env python3
"""Compare SETUP's existing language-file and keyboard-label tables under DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess

from build_road_surface import append_payload
from build_setup import SETUP_REFERENCE_SHA256
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch
from le_image import load_le


CASES = {
    "english": ("ENGLISH.LNG", (0, 0), None),
    "french": ("FRENCH.LNG", (1, 0), None),
    "uk": ("UK.KB", (0, 1), None),
    "belgian": ("BE.KB", (1, 1), None),
    "language-empty": ("ENGLISH.LNG", (0, 0), b""),
    "language-truncated": ("FRENCH.LNG", (1, 0), b'ignored "first"\r\n"partial'),
    "keyboard-truncated": ("BE.KB", (1, 1), b'noise "A"\r\n"BCD'),
    "language-oversize": ("ENGLISH.LNG", (0, 0), b" " * 5121),
    "keyboard-oversize": ("UK.KB", (0, 1), b" " * 2049),
    "language-missing": ("ENGLISH.LNG", (0, 0), False),
    "keyboard-missing": ("UK.KB", (0, 1), False),
}


def install_probe(binary, output):
    output.mkdir()
    layout = load_le(binary)
    bindings = {}
    for name, site in (("read_language", 0x38820), ("read_keys", 0x3883c)):
        if layout.image[site] != 0xe8:
            raise ValueError(f"No real SETUP resource call at {site:#x}")
        relative = struct.unpack_from("<i", layout.image, site + 1)[0]
        bindings[name] = site + 5 + relative
    start = layout.file_backed_bytes
    code, symbols = assemble("setup_config_resource_probe.S", "resource", output, start, bindings)
    entry = layout.entry_offset
    patched, _ = patch_road(binary, layout, [(layout.data_file_offset + entry, branch(b"\xe9", entry, 0x38764),
                                            branch(b"\xe9", entry, start + symbols["observe_resources"]))])
    probe, _ = append_payload(patched, code)
    return probe


def run(dosbox, assets, probe, work, filename, selector, contents):
    work.mkdir()
    (work / "CHECK.EXE").write_bytes(probe)
    (work / "PROBE.IN").write_bytes(bytes(selector))
    (work / "RUN.BAT").write_bytes(status_batch(guest="check.exe"))
    folder = work / "SETUP"
    folder.mkdir()
    if contents is None:
        shutil.copyfile(assets / filename, folder / filename)
    elif contents is not False:
        (folder / filename).write_bytes(contents)
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env, stdout=log, stderr=log,
                       timeout=30, check=True)
    status = int((work / "STATUS.TXT").read_text().strip())
    console = (work / "GUEST.LOG").read_bytes().decode("cp437").strip()
    snapshot = (work / "PROBE.OUT").read_bytes() if status == 0 else None
    return status, console, snapshot


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = (getattr(args, field).resolve()
                                        for field in ("game", "dosbox", "candidate", "output"))
    reference = (game / "WorldRal/SETUP/SETUP.EXE").read_bytes()
    if sha256(reference).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference SETUP.EXE")
    built = candidate.read_bytes()
    output.mkdir(parents=True)
    variants = {role: install_probe(binary, output / role)
                for role, binary in (("reference", reference), ("candidate", built))}
    report = {"reference_sha256": SETUP_REFERENCE_SHA256, "candidate_sha256": sha256(built).hexdigest(), "cases": {}}
    for name, (filename, selector, contents) in CASES.items():
        cases = [run(dosbox, game / "wrf/SETUP", probe, output / role / name, filename, selector, contents)
                 for role, probe in variants.items()]
        if cases[0] != cases[1]:
            left, right = cases[0][2], cases[1][2]
            offset = next((i for i, (a, b) in enumerate(zip(left, right)) if a != b), None) if left and right else None
            raise ValueError(f"{name}: DOS status or label table differs, first differing table byte {offset}")
        status, console, snapshot = cases[1]
        expected_status = 2 if contents is False else 0
        if status != expected_status:
            raise ValueError(f"{name}: expected DOS {expected_status}, observed {status}")
        row = {"path": filename, "dos_exit": status, "console": console}
        if snapshot is not None:
            if len(snapshot) != 5 + 0x3ecb - 0x13a1:
                raise ValueError(f"{name}: incomplete data and register snapshot")
            carry, count = struct.unpack_from("<BI", snapshot)
            if carry != int(name.endswith("-oversize")):
                raise ValueError(f"{name}: unexpected callback carry flag {carry}")
            row.update(carry=carry, resource_bytes=count, table_sha256=sha256(snapshot[5:]).hexdigest())
        report["cases"][name] = row
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS {len(CASES)} language and keymap resource comparisons")


if __name__ == "__main__":
    main()
