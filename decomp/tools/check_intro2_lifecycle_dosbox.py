#!/usr/bin/env python3
"""Compare INTRO2's scene routing and 219-byte output on both builds in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road, status_batch
from le_image import load_le


CASES = ("cup_wait", "cup_to_driver", "driver_wait", "driver_finish", "fallback_finish",
         "escape_cup", "escape_driver")
STATE_BYTES = 219
SETUP_BYTES = 6 + STATE_BYTES
RECORD_BYTES = 6 + 2 * STATE_BYTES


def observe(binary, dosbox, directory):
    directory.mkdir()
    layout = load_le(binary)
    abi, code = directory / "abi.o", directory / "test.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_lifecycle_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-o", code, "-c", TESTS / "intro2_lifecycle_probe.c"],
                   check=True)
    data, symbols = link_payload(directory, [abi, code], layout.file_backed_bytes, "intro2_lifecycle_test",
                                 {"intro2_test_frame_entry": 0x59f70, "intro2_test_prepare_entry": 0x2eec6})
    entry = layout.entry_offset
    preamble = 0x2f07b
    patches = [(entry, branch(b"\xe9", entry, 0x22ebd), branch(b"\xe9", entry, symbols["intro2_lifecycle_test"])),
               (preamble, layout.image[preamble:preamble + 5].hex(), branch(b"\xe9", preamble, 0x2f08f)),
               (0x2de53, "6083", "eb12"), (0x2c711, "833d", "eb11"),
               (0x242e0, "60ba", "eb09"), (0x2bc04, "608b", "eb05"),
               (0x2d174, "608b", "eb05"), (0x2d444, "60c7", "eb06")]
    # Substitute input-driven stage completions while running each build's real
    # Escape check, dispatcher, grid construction and shared-state publication.
    # Substitute startup asset calls so the probe can check their order without RALLY.
    for offset, before, target in ((0x2de67, "6650665366", "intro2_stub_cup"),
                                   (0x2c724, "6650665366", "intro2_stub_driver"),
                                   (0x2bd85, "60b8000000", "intro2_stub_prepare_driver"),
                                   (0x242eb, "e884c5fdff", "intro2_stub_background"),
                                   (0x2bc0b, "83c300bd00", "intro2_stub_drivers"),
                                   (0x2d17b, "83c300bd00", "intro2_stub_cups"),
                                   (0x2d44c, "000000c705", "intro2_stub_prepare_cup")):
        patches.append((offset, before, branch(b"\xe9", offset, symbols[target])))
    changed, _ = patch_road(binary, layout, [(layout.data_file_offset + at, before, after)
                                            for at, before, after in patches])
    probe, _ = append_payload(changed, data)
    (directory / "CHECK.EXE").write_bytes(probe)
    (directory / "RUN.BAT").write_bytes(status_batch("CHECK.EXE"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (directory / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                        "-c", "call run.bat", "-c", "exit"], cwd=directory, env=env, stdout=log,
                       stderr=subprocess.STDOUT, timeout=30, check=True)
    status = int((directory / "STATUS.TXT").read_text())
    if status:
        raise ValueError(f"INTRO2 lifecycle check exited with DOS status {status} in {directory}")
    trace = (directory / "STAGE.OUT").read_bytes()
    if len(trace) != SETUP_BYTES + len(CASES) * RECORD_BYTES:
        raise ValueError(f"Unexpected INTRO2 lifecycle trace length in {directory}")
    return trace, {"exe_sha256": sha256(binary).hexdigest(), "probe_sha256": sha256(probe).hexdigest(),
                   "dos_status": status}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference, candidate = args.reference.read_bytes(), args.candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared INTRO2 EXE as reference")
    candidate_image = load_le(candidate).image
    if (candidate_image[0x2f08f:0x2f091] != b"\xeb\x12"
            or any(candidate_image[site] != 0xe9 for site in (0x2eec6, 0x2f0a3, 0x59f70))):
        raise ValueError("Expected the linked INTRO2 lifecycle hooks in the candidate")
    output = args.output.resolve()
    output.mkdir(parents=True)
    dosbox = args.dosbox.resolve()
    left, ref_info = observe(reference, dosbox, output / "reference")
    right, cand_info = observe(candidate, dosbox, output / "candidate")
    if left != right:
        byte = next(i for i, (a, b) in enumerate(zip(left, right)) if a != b)
        location = "setup" if byte < SETUP_BYTES else CASES[(byte - SETUP_BYTES) // RECORD_BYTES]
        raise ValueError(f"INTRO2 lifecycle trace differs at byte {byte} in {location}")
    cases = {}
    for index, key in enumerate(CASES):
        start = SETUP_BYTES + index * RECORD_BYTES
        record = right[start:start + RECORD_BYTES]
        cases[key] = {"stage": record[0], "cup_callbacks": record[1], "driver_callbacks": record[2],
                      "driver_initializations": record[3], "busy": record[4], "done": record[5],
                      "state_sha256": sha256(record[6:6 + STATE_BYTES]).hexdigest(),
                      "transfer_sha256": sha256(record[6 + STATE_BYTES:]).hexdigest()}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference": ref_info, "candidate": cand_info, "trace_bytes": len(right),
              "setup": {"call_order": list(right[:5]), "music_track": right[5],
                        "loaded_state_sha256": sha256(right[6:SETUP_BYTES]).hexdigest()}, "cases": cases}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS INTRO2 scene setup and {len(CASES)} frame routes with byte-identical state traces")


if __name__ == "__main__":
    main()
