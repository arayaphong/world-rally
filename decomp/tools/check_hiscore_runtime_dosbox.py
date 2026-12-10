#!/usr/bin/env python3
"""Check HISCORE startup, DPMI allocation fallback, and DOS exit diagnostics."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess

from build_hiscore import HISCORE, REFERENCE_SHA256
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import SOUND_CONFIG
from check_hiscore_dosbox import COD_ASSETS
from check_road_le_c_call import branch
from check_road_le_checkpoints import SETUP_CFG, patch_road, status_batch
from le_image import load_le


REFERENCE_ALLOCATIONS = (0x3ab, 0x3be, 0x3d1)
SETUP_PROBE = Path(__file__).resolve().parents[1] / "tests/hiscore_setup_probe.S"
SETUP_CALL = 0x22b99
DRIVER_PROBE_CALL = 0x21d0e
CASES = {
    "valid-config-text-mode": (0, None, 7, 'run "rally.exe"'),
    "valid-config-vga-mode-12h": (0, "vga-mode-12h", 7, 'run "rally.exe"'),
    "bad-config-version": (0, "version", 1, "bad setup version"),
    "missing-config": (0, "missing", 1, "bad setup version"),
    "empty-config": (0, "empty", 1, "bad setup version"),
    "read-only-mount": (0, "readonly", 7, 'run "rally.exe"'),
    "config-open-denied": (0, "denied", 1, "bad setup version"),
    "version-only-config": (0, "version-only", 7, 'run "rally.exe"'),
    "extra-config-bytes": (0, "extra", 7, 'run "rally.exe"'),
    "changed-config": (0, "changed", 7, 'run "rally.exe"'),
    "optional-driver-missing": (0, "driver", 7, 'run "rally.exe"'),
    "optional-driver-simulated": (0, "mock-driver", 7, 'run "rally.exe"'),
    "missing-asset-directory": (0, "asset-dir", 0, ""),
    "alternate-roots": (0, "alternate-roots", 7, 'run "rally.exe"'),
    "alternate-drive": (0, "asset-drive", 7, 'run "rally.exe"'),
    "alternate-drive-missing-directory": (0, "missing-drive-dir", 0, ""),
    "alternate-drive-status-below-cutoff": (0, "drive-status-19", 7, 'run "rally.exe"'),
    "alternate-drive-status-cutoff": (0, "drive-status-20", 0, ""),
    "missing-roots": (0, "missing-roots", 2, 'Could not open file "roots.dir"'),
    "roots-second-path-at-eof": (0, "roots-at-eof", 7, 'run "rally.exe"'),
    "roots-incomplete": (0, "incomplete-roots", 2, 'Could not open file "roots.dir"'),
    "roots-full-without-delimiter": (0, "unterminated-roots", 2, 'Could not open file "roots.dir"'),
    "fallback": (1, None, 7, 'run "rally.exe"'),
    "minimum-fallback": (2, None, 7, 'run "rally.exe"'),
    "no-arena": (3, None, 12, "RAM not allocated"),
}
SETUP_FIELDS = {
    "carry": 1, "pic_changes": 1, "file_buffer": 0x44, "music": 1,
    "sound": 6, "driver_active": 4, "driver_settings": 12, "joystick_keys": 17,
    "joystick_calibration": 12, "display": 15, "minimum_ticks": 4,
}
ROOTS_FILE = Path("WorldRal/ROOTS.DIR")
CANDIDATE_ROOT_CASES = {"roots-at-eof", "incomplete-roots", "unterminated-roots"}
NO_SETUP_SNAPSHOT = {"missing-roots", "incomplete-roots", "unterminated-roots"}
SETUP_STATUS_FIXTURES = {"drive-status-19": 19, "drive-status-20": 20}
OTHER_DRIVE_CASES = {"asset-drive", "missing-drive-dir", *SETUP_STATUS_FIXTURES}


def candidate_allocations(candidate, source):
    patch = json.loads(candidate.with_name("patch.json").read_text())
    if sha256(source).hexdigest() != patch["hiscore_sha256"]:
        raise ValueError("HISCORE.EXE does not match patch.json")
    startup = subprocess.check_output(
        ["objdump", "-d", "-Mintel", "--disassemble=hiscore_start_runtime", candidate.with_name("payload.elf")],
        text=True)
    interrupts = re.findall(r"^\s*([0-9a-f]+):[^\n]*\tint\s+0x31\s*$", startup, re.MULTILINE)
    functions = re.findall(r"\bmov\s+eax,0x(500|501|6)\s*$", startup, re.MULTILINE)
    sites = tuple(int(address, 16) for address in interrupts)
    if len(sites) != 5 or functions != ["500", "501", "501", "501", "6"]:
        raise ValueError("Cannot locate the three DPMI allocation interrupts in the C startup")
    c_entry = int(patch["symbols"]["hiscore_start_runtime"], 16)
    if sites[0] < c_entry or sites[-1] >= load_le(source).file_backed_bytes:
        raise ValueError("DPMI interrupts are outside the C startup payload")
    return sites[1:4]


def configure_setup(path, config):
    prepared = path.read_bytes()
    if len(prepared) != 0x44 or prepared[0] != 0x0b:
        raise ValueError("Expected the prepared 44h-byte SETUP.CFG version 0Bh")
    data = bytearray(prepared)
    if config == "version":
        data[0] = 0
    elif config == "empty":
        data.clear()
    elif config == "version-only":
        data = data[:1]
    elif config == "extra":
        data.extend(b"extra bytes after the fixed record")
    elif config in ("changed", "driver", "mock-driver"):
        for first, stop in ((0x0d, 0x13), (0x14, 0x2d), (0x3b, 0x42)):
            data[first:stop] = bytes(0x80 + offset for offset in range(first, stop))
        data[0x0a] = 0x71
        if config != "changed":
            data[0x13] = 1
    path.write_bytes(data)


def configure_roots(game, work, config):
    path = work / ROOTS_FILE
    path.parent.mkdir(parents=True, exist_ok=True)
    if config == "missing-roots":
        return
    if config == "asset-dir":
        path.write_bytes(b"C:\\WorldRal\r\nC:\\MISSING\r\n")
    elif config in OTHER_DRIVE_CASES:
        resource_root = b"e:\\ABSENT" if config == "missing-drive-dir" else b"e:\\WRF\\"
        path.write_bytes(b"C:\\WorldRal\r\n" + resource_root + b"\r\n")
        other_drive = work / "ASSETDRV"
        other_drive.mkdir()
        (work / "wrf").rename(other_drive / "WRF")
    elif config == "alternate-roots":
        roots = b"c:\\worldral\r\nc:\\other\\\r\n"
        path.write_bytes(roots.ljust(0x200, b"X"))
        assets = work / "other/DATA"
        assets.parent.mkdir()
        (work / "wrf/DATA").rename(assets)
    elif config == "roots-at-eof":
        path.write_bytes(b"C:\\WorldRal\r\nC:\\wrf\\")
    elif config == "incomplete-roots":
        path.write_bytes(b"C:\\WorldRal\r\n")
    elif config == "unterminated-roots":
        path.write_bytes(b"C:\\WorldRal\r\n" + b"X" * 0x200)
    else:
        copyfile(game / ROOTS_FILE, path)


def run_case(game, dosbox, work, source, rejected, config, free_site, setup_open):
    layout = load_le(source)
    work.mkdir(parents=True)
    # STC/NOP gives the allocation caller the usual DPMI failure flag.
    edits = [(layout.data_file_offset + at, "cd31", "f990") for at in rejected]
    if config == "denied":
        edits.append((layout.data_file_offset + setup_open, "cd21", "f990"))
    setup_call = layout.image[SETUP_CALL:SETUP_CALL + 5]
    if setup_call[0] != 0xe8:
        raise ValueError("Expected the setup invocation to be a near CALL")
    reader = SETUP_CALL + 5 + struct.unpack_from("<i", setup_call, 1)[0]
    if len(rejected) < 3:
        probe = work / "setup-probe.o"
        defines = []
        if config in SETUP_STATUS_FIXTURES:
            defines.extend(("--defsym", f"SETUP_TEST_STATUS={SETUP_STATUS_FIXTURES[config]}"))
        if config == "vga-mode-12h":
            defines.extend(("--defsym", "SETUP_TEST_VIDEO_MODE=0x12"))
        subprocess.run(["as", "--32", *defines, "-o", probe, SETUP_PROBE], check=True)
        payload, symbols = link_payload(work, [probe], layout.file_backed_bytes, "observe_setup",
                                        {"setup_reader": reader})
        edits.append((layout.data_file_offset + SETUP_CALL, setup_call.hex(),
                      branch(b"\xe8", SETUP_CALL, symbols["observe_setup"])))
        if config == "mock-driver":
            edits.append((layout.data_file_offset + DRIVER_PROBE_CALL, "e8d7ebfdff",
                          branch(b"\xe8", DRIVER_PROBE_CALL, symbols["simulate_input_driver"])))
    else:
        payload = b""
    if free_site is not None:
        free_call = branch(b"\xe8", free_site, layout.file_backed_bytes + len(payload))
        edits.append((layout.data_file_offset + free_site, "b802050000cd31", free_call + "9090"))
        # INT 31h/0502h, return on success, otherwise exit to DOS with marker 100.
        payload += bytes.fromhex("b8 02 05 00 00 cd 31 73 07 b8 64 4c 00 00 cd 21 c3")
    binary, patches = patch_road(source, layout, edits)
    if payload:
        binary, _ = append_payload(binary, payload)
    files = [Path("wrf/DATA") / asset for asset in COD_ASSETS]
    if config != "missing":
        files.append(SETUP_CFG)
    for path in files:
        (work / path).parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / path, work / path)
    configure_roots(game, work, config)
    if config in ("version", "empty", "version-only", "extra", "changed", "driver", "mock-driver"):
        configure_setup(work / SETUP_CFG, config)
    (work / HISCORE).parent.mkdir()
    (work / HISCORE).write_bytes(binary)
    (work / "CHECK.BAT").write_bytes(status_batch(r"hiscore\hiscore.exe").replace(b"C:\\", b"D:\\"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    mount = "mount c . -ro" if config == "readonly" else "mount c ."
    command.extend(("-c", mount, "-c", "mount d ."))
    if config in OTHER_DRIVE_CASES:
        command.extend(("-c", "mount e ./ASSETDRV"))
    command.extend(("-c", "c:", "-c", r"cd \WorldRal",
                    "-c", r"call D:\CHECK.BAT", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT, timeout=20, check=True)
    log = (work / "dosbox.log").read_text(errors="replace")
    if "Illegal read" in log or "Illegal write" in log:
        raise ValueError(f"Illegal memory access in {work}")
    status = int((work / "STATUS.TXT").read_bytes().strip())
    console = (work / "GUEST.LOG").read_bytes().decode("cp437").strip()
    settings = None
    snapshot = work / "SETUP.OUT"
    expect_snapshot = len(rejected) < 3 and config not in NO_SETUP_SNAPSHOT
    if snapshot.is_file() != expect_snapshot:
        raise ValueError(f"Unexpected setup snapshot presence in {work}")
    if expect_snapshot:
        data = snapshot.read_bytes()
        if len(data) != sum(SETUP_FIELDS.values()) + 8 + 0x200 + 66 + 1:
            raise ValueError(f"Incomplete setup snapshot in {work}")
        settings = {}
        position = 0
        for field, size in SETUP_FIELDS.items():
            settings[field] = data[position:position + size].hex()
            position += size
        offsets = struct.unpack_from("<II", data, position)
        roots = data[position + 8:position + 8 + 0x200]
        for name, offset in zip(("program_root", "asset_root"), offsets):
            if offset >= len(roots) or b"\0" not in roots[offset:]:
                raise ValueError(f"Invalid {name} pointer in {work}")
            settings[name] = roots[offset:].split(b"\0", 1)[0].decode("cp437")
        drive, directory_error, directory = struct.unpack_from("<BB64s", data, position + 8 + 0x200)
        if drive >= 26 or directory_error or b"\0" not in directory:
            raise ValueError(f"Cannot read the current drive and directory in {work}")
        settings["current_drive"] = chr(ord("A") + drive)
        settings["current_directory"] = directory.split(b"\0", 1)[0].decode("cp437")
        settings["video_mode"] = f"{data[-1]:02x}"
    return {"dos_exit": status, "console": console, "setup": settings, "patches": patches}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = map(Path.resolve, (args.game, args.dosbox, args.candidate, args.output))
    reference, rebuilt = (game / HISCORE).read_bytes(), candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference HISCORE.EXE")
    allocations = candidate_allocations(candidate, rebuilt)
    patch = json.loads(candidate.with_name("patch.json").read_text())
    layout = load_le(rebuilt)
    free_instruction = bytes.fromhex("b802050000cd31")
    exit_entry = int(patch["symbols"]["hiscore_exit_runtime"], 16)
    free_site = layout.image.find(free_instruction, exit_entry, layout.file_backed_bytes)
    if free_site == -1 or layout.image.find(free_instruction, free_site + 1, layout.file_backed_bytes) != -1:
        raise ValueError("Cannot locate a unique DPMI 0502h instruction in the C exit")
    reader = subprocess.check_output(
        ["objdump", "-d", "-Mintel", "--disassemble=hiscore_read_setup", candidate.with_name("payload.elf")], text=True)
    writable_open = re.search(r"\bmov\s+eax,0x3d02[^\n]*\n(?:[^\n]*\n){0,6}?\s*([0-9a-f]+):[^\n]*\bint\s+0x21\s*$",
                              reader, re.MULTILINE)
    if writable_open is None:
        raise ValueError("Cannot locate the C setup file write-access check")
    builds = {"reference": (reference, REFERENCE_ALLOCATIONS, None, 0x8f1),
              "candidate": (rebuilt, allocations, free_site, int(writable_open[1], 16))}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "builds": {name: sha256(source).hexdigest() for name, (source, *_) in builds.items()}, "cases": {}}
    output.mkdir(parents=True)
    report_path = output / "report.json"
    for name, (failures, config, status, diagnostic) in CASES.items():
        results = {build: run_case(game, dosbox, output / name / build, source, sites[:failures], config, free, open_site)
                   for build, (source, sites, free, open_site) in builds.items()
                   if build == "candidate" or config not in CANDIDATE_ROOT_CASES}
        report["cases"][name] = results
        report_path.write_text(json.dumps(report, indent=2) + "\n")
        candidate_result = results["candidate"]
        reference_result = results.get("reference")
        if (candidate_result["dos_exit"] != status or diagnostic not in candidate_result["console"]
                or (reference_result and any(reference_result[key] != candidate_result[key]
                                             for key in ("dos_exit", "console", "setup")))):
            raise ValueError(f"{name}: expected DOS {status} and {diagnostic!r}; see {report_path}")
        settings = candidate_result["setup"]
        if settings:
            expected_driver = "01000000" if config == "mock-driver" else "00000000"
            failed_directory = config in ("asset-dir", "missing-drive-dir", "drive-status-20")
            expected_carry = "01" if failed_directory else "00"
            if (settings["carry"] != expected_carry or settings["pic_changes"] != "00"
                    or settings["driver_active"] != expected_driver):
                raise ValueError(f"{name}: unexpected setup or driver status; see {report_path}")
            expected_video_mode = "12" if config == "vga-mode-12h" else "03"
            if settings["video_mode"] != expected_video_mode:
                raise ValueError(f"{name}: expected BIOS mode {expected_video_mode}h; see {report_path}")
            if config == "mock-driver" and settings["driver_settings"] != bytes(range(0x95, 0xa1)).hex():
                raise ValueError(f"{name}: driver's configuration was not copied; see {report_path}")
            if config == "roots-at-eof" and settings["asset_root"] != "C:\\wrf\\":
                raise ValueError(f"{name}: expected the full asset path; see {report_path}")
            if config in OTHER_DRIVE_CASES:
                expected_directory = "" if failed_directory else "WRF"
                if (settings["current_drive"], settings["current_directory"]) != ("E", expected_directory):
                    raise ValueError(f"{name}: did not select E or change directory as expected; see {report_path}")
        print(f"PASS {name}: DOS {status}", flush=True)


if __name__ == "__main__":
    main()
