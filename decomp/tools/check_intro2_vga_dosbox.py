#!/usr/bin/env python3
"""Compare the original and C VGA adapters on synthetic indexed buffers in DOSBox."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_intro2 import REFERENCE_SHA256
from build_rally import CC_FLAGS
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from le_image import load_le


def installed_call(layout, address):
    if layout.image[address] != 0xe8:
        raise ValueError(f"Expected INTRO2 call at {address:#x}")
    return address + 5 + struct.unpack_from("<i", layout.image, address + 1)[0]


def run(binary, dosbox, work):
    work.mkdir()
    layout = load_le(binary)
    # The compiled WAV ring is idle at LE entry. The probe uses a portion of
    # its storage for synthetic surfaces and exits without starting the game.
    if any(layout.image[0x70000:0xba000]):
        raise ValueError("Synthetic surfaces overlap initialized INTRO2 memory")
    abi, payload = work / "probe-abi.o", work / "probe.o"
    subprocess.run(["as", "--32", "-o", abi, TESTS / "intro2_vga_probe.S"], check=True)
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "intro2_vga_probe.c", "-o", payload], check=True)
    bindings = {"blit": 0x2ed87, "clear_frame": 0x2eda6, "rgb8": 0x9ba, "rgb6": 0x2e59a,
                "quantize": 0x2e5b8, "reset_fade": installed_call(layout, 0x2d553),
                "step_fade": installed_call(layout, 0x2f07b), "background": installed_call(layout, 0x2f08a)}
    code, symbols = link_payload(work, [abi, payload], layout.file_backed_bytes, "test_intro2_vga", bindings)
    entry = layout.entry_offset
    patched, _ = patch_road(binary, layout, [(layout.data_file_offset + entry, branch(b"\xe9", entry, 0x22ebd),
                                            branch(b"\xe9", entry, symbols["test_intro2_vga"]))])
    program, _ = append_payload(patched, code)
    (work / "CHECK.EXE").write_bytes(program)
    (work / "RUN.BAT").write_bytes(
        b"@echo off\r\ncheck\r\nif errorlevel 1 goto end\r\necho ok>STATUS.TXT\r\n:end\r\n")
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=30000",
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"], cwd=work,
                       stdout=log, stderr=subprocess.STDOUT, env=env, timeout=30, check=True)
    if (work / "STATUS.TXT").read_text().strip() != "ok":
        raise ValueError(f"VGA probe failed at {work}")
    return (work / "VGA.OUT").read_bytes(), {name: hex(addr) for name, addr in bindings.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("reference", "candidate", "dosbox", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    reference, candidate = args.reference.read_bytes(), args.candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected prepared INTRO2")
    output, dosbox = args.output.resolve(), args.dosbox.resolve()
    output.mkdir(parents=True)
    left, original = run(reference, dosbox, output / "reference")
    right, rebuilt = run(candidate, dosbox, output / "candidate")
    cases = {"blit": 64002, "clear": 64002,
             **{f"tile_mask_{i}": 66586 for i in range(4)},
             "rgb8_palette": 780, "quantize_rgb6_palette": 1548, "fade_reset": 22,
             **{f"fade_{i}": 790 for i in range(8)}}
    if len(left) != len(right) or len(left) != sum(cases.values()):
        raise ValueError(f"Incomplete VGA output: {len(left)} / {len(right)}")
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": sha256(candidate).hexdigest(),
              "compared_bytes": len(left), "reference_bindings": original, "candidate_bindings": rebuilt,
              "cases": {}}
    offset = 0
    for name, size in cases.items():
        expected, actual = left[offset:offset + size], right[offset:offset + size]
        if actual != expected:
            difference = next(i for i, (a, b) in enumerate(zip(expected, actual)) if a != b)
            raise ValueError(f"{name} mismatch at byte {difference}: {expected[difference]} vs {actual[difference]}")
        report["cases"][name] = {"bytes": size, "sha256": sha256(actual).hexdigest()}
        offset += size
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS INTRO2 VGA frame, tiles, DAC and fade: {len(cases)} cases and {len(left)} exact bytes")


if __name__ == "__main__":
    main()
