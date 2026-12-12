#!/usr/bin/env python3
"""Compare real SETUP locale callbacks and root labels in offscreen DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
from struct import Struct, unpack_from
import subprocess

from build_road_surface import append_payload
from build_setup import SETUP_REFERENCE_SHA256
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch
from le_image import load_le


FILES = ("ENGLISH.LNG", "FRENCH.LNG", "UK.KB", "BE.KB")
CASES = {
    "english": (0, 0, None), "french": (0, 1, None),
    "uk": (1, 0, None), "belgian": (1, 1, None),
    "language-oversize": (0, 1, 5121), "keyboard-oversize": (1, 1, 2049),
    "startup": (2, 0, None),
}
RECORD = Struct("<4B5I41s41s")


def install_probe(binary, output):
    output.mkdir()
    layout = load_le(binary)
    bindings = {"accept_language": 0x367fd, "accept_keyboard": 0x37d5f}
    for name, site in (("read_language", 0x38820), ("read_keyboard", 0x3883c), ("startup_refresh", 0x38ba0)):
        if layout.image[site] != 0xe8:
            raise ValueError(f"Expected original CALL encoding at {site:#x}")
        bindings[name] = site + 5 + unpack_from("<i", layout.image, site + 1)[0]
    start = layout.file_backed_bytes
    code, symbols = assemble("setup_locale_finish_probe.S", "locale", output, start, bindings)
    entry = layout.entry_offset
    edits = [
        (entry, branch(b"\xe9", entry, 0x38764), branch(b"\xe9", entry, start + symbols["probe_locale"])),
        (0x38bf0, "e88877fdff", branch(b"\xe9", 0x38bf0, start + symbols["probe_locale_abort"])),
    ]
    patched, _ = patch_road(binary, layout, [(layout.data_file_offset + at, old, new) for at, old, new in edits])
    return append_payload(patched, code)[0]


def run(game, dosbox, probe, work, mode, value, oversized):
    assets = work / "SETUP"
    assets.mkdir(parents=True)
    for filename in FILES:
        shutil.copyfile(game / "wrf/SETUP" / filename, assets / filename)
    if oversized is not None:
        (assets / FILES[2 * mode + value]).write_bytes(b" " * oversized)
    (work / "CHECK.EXE").write_bytes(probe)
    (work / "PROBE.IN").write_bytes(bytes((mode, value)))
    (work / "RUN.BAT").write_bytes(status_batch(guest="check.exe"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=work, env=env,
                       stdout=log, stderr=log, check=True, timeout=30)
    status = int((work / "STATUS.TXT").read_text().strip())
    if status:
        raise ValueError(f"Unexpected paired probe exit {status} in {work}")
    return (work / "PROBE.OUT").read_bytes()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = (getattr(args, field).resolve()
                                        for field in ("game", "dosbox", "candidate", "output"))
    reference = (game / "WorldRal/SETUP/SETUP.EXE").read_bytes()
    latest = candidate.read_bytes()
    if sha256(reference).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference SETUP.EXE")
    image = load_le(latest).image
    first_payload_byte = load_le(reference).file_backed_bytes
    for site, opcode in ((0x367fd, 0xe9), (0x37d5f, 0xe9), (0x38ba0, 0xe8)):
        destination = site + 5 + unpack_from("<i", image, site + 1)[0]
        if image[site] != opcode or not first_payload_byte <= destination < len(image):
            raise ValueError(f"Expected the candidate locale adapter at {site:#x}")
    output.mkdir(parents=True)
    probes = {role: install_probe(binary, output / role)
              for role, binary in (("reference", reference), ("candidate", latest))}
    report = {
        "dosbox_sha256": sha256(dosbox.read_bytes()).hexdigest(),
        "reference_sha256": SETUP_REFERENCE_SHA256, "candidate_sha256": sha256(latest).hexdigest(),
        "probe_sha256": {role: sha256(blob).hexdigest() for role, blob in probes.items()},
        "cases": {},
    }
    for name, (mode, value, oversized) in CASES.items():
        left, right = (run(game, dosbox, probe, output / role / name, mode, value, oversized)
                       for role, probe in probes.items())
        if left != right or len(left) != RECORD.size:
            at = next((i for i, pair in enumerate(zip(left, right)) if pair[0] != pair[1]), None)
            raise ValueError(f"{name}: locale state differs at probe byte {at}")
        carry, aborted, language, keyboard, selection, leave, error, lang_arg, key_arg, *labels = RECORD.unpack(right)
        expected_language = value if mode == 0 else 0
        expected_keyboard = value if mode == 1 else 0
        expected_action = (9, 0, 0x01020304) if mode == 2 else (1, 1, mode + 3)
        if ((language, keyboard, lang_arg, key_arg) != (expected_language, expected_keyboard) * 2
                or (selection, leave, error) != expected_action or aborted != int(oversized is not None)
                or (mode != 2 and carry != aborted)):
            raise ValueError(f"{name}: unexpected locale selections, result flags or error code")
        report["cases"][name] = {"language": language, "keyboard": keyboard, "selection": selection,
                                "exit": leave, "handler_error_code": error, "failure_path": bool(aborted),
                                "carry": carry, "oversized_resource_bytes": oversized,
                                "label_sha256": [sha256(label).hexdigest() for label in labels]}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS {len(CASES)} paired SETUP locale action and refresh cases")


if __name__ == "__main__":
    main()
