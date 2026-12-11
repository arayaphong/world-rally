#!/usr/bin/env python3
"""Check HISCORE startup, DPMI allocation fallback, and DOS exit diagnostics."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from functools import reduce
from hashlib import sha256
import json
import os
from operator import xor
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess

from build_hiscore import HISCORE, REFERENCE_SHA256
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_boink_dosbox_handoff import SOUND_CONFIG
from check_hiscore_dosbox import (ASSETS, COD_ASSETS, RALLY, SCORE, guest_probe, mount_fixture, play,
                                 png, rally_probe, read_scene_symbols, varied_scores)
from check_road_le_c_call import branch
from check_road_le_checkpoints import SETUP_CFG, patch_road, status_batch
from le_image import load_le


REFERENCE_ALLOCATIONS = (0x3ab, 0x3be, 0x3d1)
SETUP_PROBE = Path(__file__).resolve().parents[1] / "tests/hiscore_setup_probe.S"
SETUP_CALL = 0x22b99
GRIP_POLL_CALL = 0x22eac
REFERENCE_GRIP_STOP = 0x22d54
GRIP_FIXTURE = SETUP_PROBE.with_name("hiscore_grip_fixture.S")
GRIP_CONFIGS = {"grip-controller", "grip-no-device", "grip-rejected", "grip-invalid"}
GRIP_ACTIVE = {"grip-controller", "grip-no-device"}
GRIP_KEYS = bytes((0x48, 0x50, 0x4b, 0x4d, 0x2d, 0x1e, 0x20, 0x2e, 0x2c, 0x30, 0x39, 0x1c))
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
    "grip-controller": (0, "grip-controller", 7, 'run "rally.exe"'),
    "grip-no-device": (0, "grip-no-device", 7, 'run "rally.exe"'),
    "grip-rejected": (0, "grip-rejected", 7, 'run "rally.exe"'),
    "grip-invalid": (0, "grip-invalid", 7, 'run "rally.exe"'),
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


def candidate_allocations(candidate, source, *, report_key="hiscore_sha256"):
    patch = json.loads(candidate.with_name("patch.json").read_text())
    if sha256(source).hexdigest() != patch[report_key]:
        raise ValueError(f"{candidate.name} does not match patch.json")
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
    elif config in {"changed", "driver", *GRIP_CONFIGS}:
        for first, stop in ((0x0d, 0x13), (0x14, 0x2d), (0x3b, 0x42)):
            data[first:stop] = bytes(0x80 + offset for offset in range(first, stop))
        data[0x0a] = 0x71
        if config != "changed":
            data[0x13] = 1
        if config in GRIP_CONFIGS:
            data[0x15:0x21] = GRIP_KEYS
    path.write_bytes(data)


def write_grip_fixture(work, config):
    build = work / "grip-fixture"
    build.mkdir()
    obj = build / "grip.o"
    conditions = {"grip-no-device": "NO_DEVICE=1", "grip-rejected": "REJECT_INIT=1"}
    defines = ["--defsym", conditions[config]] if config in conditions else []
    subprocess.run(["as", "--32", *defines, "-o", obj, GRIP_FIXTURE], check=True)
    body, _ = link_payload(build, [obj], 0, "dispatch", {})
    size = (len(body) + 15) // 16
    body = body.ljust(size * 16, b"\0")
    checksum = reduce(xor, body, 0) ^ (config == "grip-invalid")
    nibbles = (f"0001{size:04x}{checksum:02x}")
    header = b"DB" + bytes(0x30 | int(digit, 16) for digit in nibbles) + bytes(4)
    (work / "WorldRal/GRIP.GLL").write_bytes(header + body)


def read_grip_snapshot(work):
    values = struct.unpack("<12IB128s", (work / "GRIP.OUT").read_bytes())
    labels = ("linked", "active", "buttons", "state", "horizontal", "vertical", "axis_max", "vertical_high",
              "vertical_low", "horizontal_low", "horizontal_high", "devices", "port")
    poll = dict(zip(labels, values[:-1]))
    keys = values[-1]
    poll["keys"] = keys.hex()
    poll["set_keys"] = [key for key, value in enumerate(keys) if value & 1]
    close = dict(zip(("active_before", "linked_before", "active_after", "linked_after"),
                     struct.unpack("<IIII", (work / "GRIPCLOS.OUT").read_bytes())))
    return {"poll": poll, "close": close}


def check_grip(config, reference, candidate):
    active = config in GRIP_ACTIVE
    for build, state in (("reference", reference), ("candidate", candidate)):
        linked = active or (config == "grip-rejected" and build == "reference")
        close = {"active_before": int(active), "linked_before": int(linked),
                 "active_after": int(active and build == "reference"), "linked_after": int(linked and not active)}
        if state["close"] != close or state["poll"]["linked"] != linked:
            raise ValueError(f"{config}: incorrect GrIP lifecycle for {build}: {state}")
    expected = reference["poll"] | {"linked": candidate["poll"]["linked"]}
    if expected != candidate["poll"]:
        raise ValueError(f"{config}: resulting GrIP state differs")
    poll = candidate["poll"]
    if config == "grip-controller":
        expected_fields = {"port": 1, "devices": 0x12, "axis_max": 100, "horizontal": 50, "vertical": 90,
                           "buttons": 0xa5, "state": 0x4a5, "vertical_high": 75, "vertical_low": 25,
                           "horizontal_low": 25, "horizontal_high": 75}
        if any(poll[field] != value for field, value in expected_fields.items()):
            raise ValueError(f"{config}: incorrect port, axes, or buttons: {poll}")
        pressed = {GRIP_KEYS[i] for i in (0, 4, 6, 9, 11)}
    else:
        pressed = set()
        if config == "grip-no-device" and poll["port"] != 0xff:
            raise ValueError(f"{config}: expected no selected device")
    if bytes.fromhex(poll["keys"]) != bytes(0x80 | (i in pressed) for i in range(128)):
        raise ValueError(f"{config}: incorrect keyboard state after GrIP poll")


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


def call_target(image, site):
    opcode, relative = struct.unpack_from("<Bi", image, site)
    if opcode != 0xe8:
        raise ValueError(f"Expected a near CALL at {site:#x}")
    return site + 5 + relative


def run_case(game, dosbox, work, source, rejected, config, free_site, setup_open, grip_stop, *,
             module=Path(HISCORE), setup_site=SETUP_CALL, poll_site=GRIP_POLL_CALL, probe_defines=(),
             no_setup_snapshot=NO_SETUP_SNAPSHOT):
    layout = load_le(source)
    work.mkdir(parents=True)
    # STC/NOP gives the allocation caller the usual DPMI failure flag.
    edits = [(layout.data_file_offset + at, "cd31", "f990") for at in rejected]
    if config == "denied":
        edits.append((layout.data_file_offset + setup_open, "cd21", "f990"))
    setup_call = layout.image[setup_site:setup_site + 5]
    reader = call_target(layout.image, setup_site)
    if len(rejected) < 3:
        probe = work / "setup-probe.o"
        defines = list(probe_defines)
        if config in SETUP_STATUS_FIXTURES:
            defines.extend(("--defsym", f"SETUP_TEST_STATUS={SETUP_STATUS_FIXTURES[config]}"))
        if config == "vga-mode-12h":
            defines.extend(("--defsym", "SETUP_TEST_VIDEO_MODE=0x12"))
        routines = {"setup_reader": reader}
        if config in GRIP_CONFIGS:
            defines.extend(("--defsym", "GRIP_AUDIT=1"))
            if free_site is not None:
                defines.extend(("--defsym", "C_GRIP=1"))
            routines.update(original_grip_poll=call_target(layout.image, poll_site),
                            original_grip_stop=call_target(layout.image, grip_stop))
        subprocess.run(["as", "--32", *defines, "-o", probe, SETUP_PROBE], check=True)
        payload, symbols = link_payload(work, [probe], layout.file_backed_bytes, "observe_setup",
                                        routines)
        edits.append((layout.data_file_offset + setup_site, setup_call.hex(),
                      branch(b"\xe8", setup_site, symbols["observe_setup"])))
        if config in GRIP_CONFIGS:
            edits.append((layout.data_file_offset + grip_stop, layout.image[grip_stop:grip_stop + 5].hex(),
                          branch(b"\xe8", grip_stop, symbols["observe_grip_stop"])))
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
    if config in {"version", "empty", "version-only", "extra", "changed", "driver", *GRIP_CONFIGS}:
        configure_setup(work / SETUP_CFG, config)
    if config in GRIP_CONFIGS:
        write_grip_fixture(work, config)
    (work / module).parent.mkdir()
    (work / module).write_bytes(binary)
    guest_module = str(module.relative_to("WorldRal")).replace("/", "\\")
    (work / "CHECK.BAT").write_bytes(status_batch(guest_module).replace(b"C:\\", b"D:\\"))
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
    expect_snapshot = len(rejected) < 3 and config not in no_setup_snapshot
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
    result = {"dos_exit": status, "console": console, "setup": settings, "patches": patches}
    if config in GRIP_CONFIGS:
        result["grip"] = read_grip_snapshot(work)
    return result


def run_grip_scene(game, dosbox, work, source, scene_symbols):
    mount_fixture(game, work)
    grip = work / SETUP_CFG
    settings = bytearray(grip.read_bytes())
    settings[0x13:0x15] = b"\x01\x00"
    settings[0x15:0x21] = GRIP_KEYS
    grip.write_bytes(settings)
    write_grip_fixture(work, "grip-controller")
    (work / SCORE).write_bytes(varied_scores())
    (work / HISCORE).write_bytes(guest_probe(source, work, False, False, grip_irq_audit=True,
                                           scene_symbols=scene_symbols))
    launcher = work / RALLY
    launcher.write_bytes(rally_probe(launcher.read_bytes(), work, False, start_at_hiscore=True))
    report = play(dosbox, work, ASSETS, 45, False, False, False, start_at_hiscore=True)
    active, buttons, state, horizontal, vertical = struct.unpack("<5I", (work / "GRIPIRQ.OUT").read_bytes())
    if (active, buttons, state, horizontal, vertical) != (1, 0xa5, 0x4a5, 50, 90):
        raise ValueError(f"{work}: unexpected IRQ0 GrIP sample")
    report["irq0_grip"] = {"guest_frame": 40, "buttons": buttons, "state": state,
                           "horizontal": horizontal, "vertical": vertical}
    report["frame_40_sha256"] = sha256((work / "PAGE0.VGA").read_bytes()).hexdigest()
    report["fade_guest_frame"], = struct.unpack("<I", (work / "GRIPFADE.OUT").read_bytes())
    if report["fade_guest_frame"] <= 40:
        raise ValueError(f"{work}: GrIP test did not reach the scene fade")
    png((work / "PAGE6.VGA").read_bytes(), work / "before-fade.png")
    return report


def runtime_probe_sites(candidate, rebuilt, report_key):
    allocations = candidate_allocations(candidate, rebuilt, report_key=report_key)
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
    exit_code = subprocess.check_output(
        ["objdump", "-d", "-Mintel", "--disassemble=hiscore_exit_runtime", candidate.with_name("payload.elf")],
        text=True)
    grip_stop = re.search(r"^\s*([0-9a-f]+):[^\n]*\bcall\s+[0-9a-f]+\s+<hiscore_grip_stop>\s*$",
                          exit_code, re.MULTILINE)
    if grip_stop is None:
        raise ValueError("Cannot locate the C GrIP shutdown call")
    return allocations, free_site, int(writable_open[1], 16), int(grip_stop[1], 16)


def startup_matrix(game, dosbox, builds, output, *, cases=CASES, **target):
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "builds": {name: sha256(source).hexdigest() for name, (source, *_) in builds.items()}, "cases": {}}
    output.mkdir(parents=True)
    report_path = output / "report.json"
    for name, (failures, config, status, diagnostic) in cases.items():
        results = {build: run_case(game, dosbox, output / name / build, source, sites[:failures], config, free,
                                   open_site, stop_site, **target)
                   for build, (source, sites, free, open_site, stop_site) in builds.items()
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
            expected_driver = "01000000" if config in GRIP_ACTIVE else "00000000"
            failed_directory = status == 0
            expected_carry = "01" if failed_directory else "00"
            if (settings["carry"] != expected_carry or settings["pic_changes"] != "00"
                    or settings["driver_active"] != expected_driver):
                raise ValueError(f"{name}: unexpected setup or driver status; see {report_path}")
            expected_video_mode = "12" if config == "vga-mode-12h" else "03"
            if settings["video_mode"] != expected_video_mode:
                raise ValueError(f"{name}: expected BIOS mode {expected_video_mode}h; see {report_path}")
            if config in GRIP_ACTIVE and settings["driver_settings"] != GRIP_KEYS.hex():
                raise ValueError(f"{name}: driver's configuration was not copied; see {report_path}")
            if config == "roots-at-eof" and settings["asset_root"] != "C:\\wrf\\":
                raise ValueError(f"{name}: expected the full asset path; see {report_path}")
            if config in OTHER_DRIVE_CASES:
                expected_directory = "" if failed_directory else "WRF"
                if (settings["current_drive"], settings["current_directory"]) != ("E", expected_directory):
                    raise ValueError(f"{name}: did not select E or change directory as expected; see {report_path}")
        if config in GRIP_CONFIGS:
            check_grip(config, reference_result["grip"], candidate_result["grip"])
        print(f"PASS {name}: DOS {status}", flush=True)

    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = map(Path.resolve, (args.game, args.dosbox, args.candidate, args.output))
    reference, rebuilt = (game / HISCORE).read_bytes(), candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference HISCORE.EXE")
    builds = {"reference": (reference, REFERENCE_ALLOCATIONS, None, 0x8f1, REFERENCE_GRIP_STOP),
              "candidate": (rebuilt, *runtime_probe_sites(candidate, rebuilt, "hiscore_sha256"))}
    report = startup_matrix(game, dosbox, builds, output)
    report_path = output / "report.json"
    with ThreadPoolExecutor(2) as pool:
        compare = {"reference": pool.submit(run_grip_scene, game, dosbox, output / "grip-scene/reference",
                                            reference, None),
                   "candidate": pool.submit(run_grip_scene, game, dosbox, output / "grip-scene/candidate",
                                            rebuilt, read_scene_symbols(candidate, rebuilt))}
        report["grip_menu"] = {build: job.result() for build, job in compare.items()}
    report_path.write_text(json.dumps(report, indent=2) + "\n")
    menu = report["grip_menu"]
    if menu["reference"]["frame_40_sha256"] != menu["candidate"]["frame_40_sha256"]:
        raise ValueError(f"GrIP mode VGA or DAC differs at frame 40; see {report_path}")
    print("PASS GrIP IRQ0 polling and return to START", flush=True)


if __name__ == "__main__":
    main()
