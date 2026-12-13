#!/usr/bin/env python3
"""Test selected ROAD LE entry points by reading DOS child exit codes."""

import argparse
import json
import os
from pathlib import Path
import subprocess

from build_rally import build
from check_boink_dosbox_handoff import SOUND_CONFIG, digest
from le_image import load_le


ROAD_SHA256 = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
TESTS = Path(__file__).resolve().parents[1] / "tests"
SETUP_CFG = Path("WorldRal/SETUP/SETUP.CFG")
SELECTOR_MARKER = (0x671f8, "81c600fa0000", "66b85d4ccd21")
EXIT_ROUTINE_MARKER = (0xe0e1, "66b8ff0ccd21", "66b85e4ccd21")
FORCE_EXIT_BRANCH = (0x306d9, "0f85b0020000", "90e9b0020000")


def patch_road(reference, layout, edits):
    binary = bytearray(reference)
    records = []
    for at, before, after in edits:
        old, new = bytes.fromhex(before), bytes.fromhex(after)
        offset = at - layout.data_file_offset
        end = offset + len(old)
        if len(old) != len(new) or not 0 <= offset < end <= layout.file_backed_bytes:
            raise ValueError(f"Out-of-range or size-changing edit at {at:#x}")
        if any(f.source_offset < end and offset < f.source_offset + 4 for f in layout.fixups):
            raise ValueError(f"Edit overlaps a loader fixup at {at:#x}")
        if binary[at:at + len(old)] != old:
            raise ValueError(f"Unexpected original bytes at {at:#x}")
        binary[at:at + len(old)] = new
        records.append({"object_offset": hex(offset), "file_offset": hex(at), "before": before, "after": after})
    load_le(binary)
    return bytes(binary), records


def status_batch(guest=r"probe.exe"):
    lines = ["@echo off", rf"{guest} > C:\GUEST.LOG"]
    lines.extend(f"if errorlevel {code} goto result{code}" for code in range(255, -1, -1))
    for code in range(256):
        lines.extend((f":result{code}", rf"echo {code} > C:\STATUS.TXT", "goto done"))
    lines.append(":done")
    return ("\r\n".join(lines) + "\r\n").encode("ascii")


def run_case(game, dosbox, work, binary, probe, state, bad_cfg, *, video_mode=None, fixture_files=(),
             missing_files=()):
    work.mkdir()
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", work], check=True)
    target = work / "WorldRal/ROAD.EXE"
    target.unlink()
    target.write_bytes(binary)
    if bad_cfg:
        config = work / SETUP_CFG
        data = config.read_bytes()
        if not data or data[0] != 0x0b:
            raise ValueError("Expected the prepared SETUP.CFG version byte 0Bh")
        config.unlink()
        config.write_bytes(b"\x00" + data[1:])
    (work / "PROBE.EXE").write_bytes(probe)
    (work / "STATE.BIN").write_bytes(state)
    if video_mode is not None:
        (work / "VIDEO.BIN").write_bytes(bytes([video_mode]))
    for name, data in fixture_files:
        (work / name).write_bytes(data)
    for name in missing_files:
        (work / name).unlink()
    (work / "CHECK.BAT").write_bytes(status_batch())
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call check.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    timed_out = False
    log = work / "dosbox.log"
    with log.open("w") as stream:
        try:
            execution = subprocess.run(command, cwd=work, env=env, stdout=stream,
                                       stderr=subprocess.STDOUT, timeout=15, check=False)
        except subprocess.TimeoutExpired:
            timed_out = True
    status = work / "STATUS.TXT"
    console = work / "GUEST.LOG"
    return {
        "road_sha256": digest(target),
        "dosbox_exit": None if timed_out else execution.returncode,
        "dos_child_exit": int(status.read_bytes().strip()) if status.is_file() else None,
        "illegal_access": any(term in log.read_text(errors="replace") for term in ("Illegal read", "Illegal write")),
        "console": console.read_text(encoding="cp437").strip() if console.is_file() else None,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = (getattr(args, name).resolve() for name in ("game", "dosbox", "handoff", "output"))
    road = game / "WorldRal/ROAD.EXE"
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    reference = road.read_bytes()
    layout = load_le(reference)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    output.mkdir()
    cases = {}
    markers = (SELECTOR_MARKER, EXIT_ROUTINE_MARKER)
    for name, edits, bad_cfg, expected in (
        ("valid_cfg", markers, False, 0x5d),
        ("forced_exit", (*markers, FORCE_EXIT_BRANCH), False, 0x5e),
        ("bad_cfg", markers, True, 0x5e),
        ("forced_exit_without_markers", (FORCE_EXIT_BRANCH,), False, 1),
    ):
        binary, records = patch_road(reference, layout, edits)
        observed = run_case(game, dosbox, output / name, binary, probe, state, bad_cfg)
        cases[name] = {
            "expected_dos_child_exit": expected, "cfg_version_byte": "00" if bad_cfg else "0b",
            "edits": records, **observed,
        }
        print(name, observed["dos_child_exit"], flush=True)
    result = {"reference_sha256": ROAD_SHA256,
              "dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "cases": cases}
    (output / "checkpoints.json").write_text(json.dumps(result, indent=2) + "\n")
    if any(case["dosbox_exit"] != 0 or case["dos_child_exit"] != case["expected_dos_child_exit"]
           or case["illegal_access"] for case in cases.values()):
        raise SystemExit("ROAD LE checkpoint comparison failed")


if __name__ == "__main__":
    main()
