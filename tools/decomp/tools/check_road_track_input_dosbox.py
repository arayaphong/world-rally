#!/usr/bin/env python3
"""Verify ROAD config, course handoff, and four track files in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_surface import append_payload
from build_road_track_input import build as build_track_input
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from le_image import load_le

CONFIG_CALL = 0x228e6
MAP_CALL = 0x645b5
MAP_RESULTS = (
    ("MAP", 0x20d0, 0x4b), ("COD", 0x1200, 0x65), ("POS", 0x07d0, 0x83), ("OBJ", 0x3800, 0xa3),
)
CONFIG_RESULTS = (
    ("file", 68), ("joystick", 4), ("main_gain", 1), ("sound", 9), ("mix", 12),
    ("channel_gain", 4), ("keyboard", 6), ("device", 17), ("axes", 12), ("joy_keys", 12),
    ("display", 6), ("extra_graphics", 1), ("extra_options", 12),
)


def build_fixture(road, output, *, config_only=False, joystick=False):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    at = 0x23413
    apply_bytes = layout.image[at:at + 6]
    apply_entry = at + 6
    if apply_bytes[0] == 0xe9:
        apply_entry = at + 5 + int.from_bytes(apply_bytes[1:5], "little", signed=True)
    elif apply_bytes != bytes.fromhex("0f8271020000"):
        raise ValueError("Unexpected carry branch before applying SETUP.CFG")
    payload, entries = assemble("road_track_input_probe.S", "track-input-probe", output,
                                layout.file_backed_bytes + padding,
                                {"track_config_next": 0x144fc, "track_files_entry": 0x67ea8,
                                 "track_apply_entry": apply_entry, "track_apply_error": 0x2368a},
                                defines=("TRACK_CONFIG_ONLY=1",) if config_only else ())
    edits = []
    for address, before, opcode, label in (
            (CONFIG_CALL, "e8111cffff", b"\xe8", "observe_track_config"),
            (MAP_CALL, "e8ee380000", b"\xe8", "observe_track_files"),
            (0x681c8, "bf00500a00", b"\xe9", "observe_track_error"),
            *((at, apply_bytes.hex(), b"\xe9", "force_track_joystick"),) * joystick):
        site = layout.data_file_offset + address
        dest = len(source) + padding + entries[label]
        edits.append((site, before, branch(opcode, site, dest) + "90" * (len(before) // 2 - 5)))
    # The original operand begins at +1 and retains its LE fixup.
    edits.append((layout.data_file_offset + 0x67fc0, "be", "c3"))
    patched, report = patch_road(source, layout, edits)
    binary, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in report:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": append, "hooks": report}


def config_snapshot(raw):
    if len(raw) != sum(size for _, size in CONFIG_RESULTS):
        raise ValueError("Unexpected size for the captured config")
    result = {}
    start = 0
    for name, size in CONFIG_RESULTS:
        result[name] = raw[start:start + size]
        start += size
    return result


def check_config(raw, data):
    snap = config_snapshot(raw)
    config = snap["file"]
    checks = {
        "read_file_bytes": config[:len(data)] == data,
        "main_gain": snap["main_gain"] == config[10:11],
        "keyboard": snap["keyboard"] == config[13:19],
        "display": snap["display"] == config[59:61] + struct.pack("<I", config[61]),
        "extra_graphics": snap["extra_graphics"] == config[62:63],
        "extra_options": snap["extra_options"] == struct.pack("<3I", *config[63:66]),
    }
    channels = 4 if config[8] else 0
    device = config[1] if channels or config[11] else 0
    sound = snap["sound"]
    checks["sound"] = (sound[0], sound[2:4], sound[4:6], sound[6], sound[8]) == (
        device, config[2:4], config[6:8], config[4], config[5])
    gain, configured_channels, effects = struct.unpack("<3I", snap["mix"])
    checks["mix"] = (configured_channels, effects) == (channels, config[11]) and (not device or gain == config[12])
    if device and channels and config[9] <= 64:
        checks["channel_gain"] = snap["channel_gain"] == config[9:10] * 4
    if snap["joystick"] == b"\x01\0\0\0":
        checks["input_device"] = snap["device"][0] == 0 and snap["joy_keys"] == config[21:33]
    else:
        axes = b"".join(config[offset:offset + 2] for offset in (33, 37, 41, 35, 39, 43))
        checks["input_device"] = snap["device"][::2] == config[20:29] and snap["axes"] == axes
    return checks, {key: value.hex() for key, value in snap.items()}


def check_track(raw, game, number, selector):
    if len(raw) != 68 + sum(size for _, size, _ in MAP_RESULTS):
        raise ValueError("Unexpected size for the captured track files")
    course, = struct.unpack_from("<I", raw)
    at = 68
    checks = {"selector": course == selector}
    files = {}
    for i, (extension, capacity, _) in enumerate(MAP_RESULTS):
        name = f"LEVEL{number}.{extension}"
        expected = (game / "wrf/MAP" / name).read_bytes()
        observed = raw[at:at + len(expected)]
        path = raw[4 + i * 16:20 + i * 16].split(b"\0")[0].decode("ascii")
        checks[extension] = path.upper() == f"MAP\\{name}" and observed == expected
        files[extension] = {"path": path, "bytes": len(expected), "sha256": sha256(observed).hexdigest()}
        at += capacity
    return checks, {"selector": hex(course), "files": files}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("le", "c"), default="c")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    road = game / "WorldRal/ROAD.EXE"
    if digest(road) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    ready_state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(ready_state) != 219 or ready_state[0xc7:0xcb] != b"\xff" * 4 or ready_state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured valid Scotland state")
    original_config = (game / SETUP_CFG).read_bytes()
    if len(original_config) != 68 or original_config[0] != 11:
        raise ValueError("Expected the prepared 68-byte SETUP.CFG")
    silenced = bytearray(original_config)
    silenced[8], silenced[11] = 0, 0
    silenced[10], silenced[59], silenced[61] = 3, 0, 2
    silenced[13:19] = bytes((0x11, 0x1f, 0x26, 0x27, 0x39, 0x0f))
    altered = bytearray(original_config)
    altered[9] = 0x81
    altered[21:33] = bytes(range(0x20, 0x2c))
    cases = (
        ("scotland", original_config, "00", 0xffffffff, False, False, 0, (), ()),
        ("alternate_course", original_config, "01", 0xfffffffe, False, False, 0, (), ()),
        ("bad_magic_uses_default_course", original_config, "10", 0xfffffeff, False, False, 0, (), ()),
        ("changed_values_and_sound_off", bytes(silenced), None, 0xffffffff, True, False, 0, (), ()),
        ("joystick_mapping_and_gain_range", bytes(altered), None, 0xffffffff, True, True, 0, (), ()),
        ("short_cfg_with_valid_version", b"\x0b", None, 0xffffffff, True, False, 0, (), ()),
        ("wrong_cfg_version", bytes([0]) + original_config[1:], None, 0xffffffff, False, False, 1, (), ()),
        ("empty_cfg", b"", None, 0xffffffff, False, False, 1, (), ()),
        ("missing_cfg", None, None, 0xffffffff, False, False, 1, (), (str(SETUP_CFG),)),
        ("missing_map", original_config, None, 0xffffffff, False, False, 2, (), ("wrf/MAP/LEVEL00.MAP",)),
        *((f"{extension.lower()}_too_big", original_config, None, 0xffffffff, False, False, code,
           ((f"wrf/MAP/LEVEL00.{extension}", bytes(capacity + (extension == "OBJ"))),), ())
          for extension, capacity, code in MAP_RESULTS),
    )
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    build_report = None
    if args.implementation == "c":
        road = build_track_input(road, output / "track-input-c")
        build_report = json.loads((road.parent / "patch.json").read_text())
    fixtures = {mode: build_fixture(road, output, config_only=mode[0], joystick=mode[1])
                for mode in ((False, False), (True, False), (True, True))}
    results = {}
    for name, config, number, selector, config_only, joystick, expected_exit, extras, missing in cases:
        work = output / name
        binary, patch = fixtures[config_only, joystick]
        state = bytearray(ready_state)
        struct.pack_into("<I", state, 0xc7, 0 if name == "bad_magic_uses_default_course" else selector)
        if name == "bad_magic_uses_default_course":
            struct.pack_into("<I", state, 0xd3, 0)
        paths = extras if config is None else (*extras, (str(SETUP_CFG), config))
        run = run_case(game, dosbox, work, binary, probe, state, False, fixture_files=paths, missing_files=missing)
        cfg_probe = work / "CONFIG.OUT"
        map_probe = work / "TRACK.OUT"
        checks = {"exit": run["dosbox_exit"] == 0 and run["dos_child_exit"] == expected_exit,
                  "road_sha256": run["road_sha256"] == sha256(binary).hexdigest(),
                  "no_illegal_memory_access": not run["illegal_access"],
                  "config_snapshot": cfg_probe.is_file() == (expected_exit != 1),
                  "track_snapshot": map_probe.is_file() == (number is not None)}
        fields = {}
        if expected_exit == 1:
            checks["setup_error"] = "bad setup version" in (run["console"] or "").lower()
        try:
            if cfg_probe.is_file():
                verify, fields["config"] = check_config(cfg_probe.read_bytes(), config)
                checks.update(verify)
                checks["joystick"] = fields["config"]["joystick"] == ("01000000" if joystick else "00000000")
            if map_probe.is_file() and number is not None:
                verify, fields["track"] = check_track(map_probe.read_bytes(), game, number, selector)
                checks.update(verify)
        except ValueError as error:
            fields["snapshot_error"] = str(error)
            checks["snapshot_read"] = False
        results[name] = {**run, **fields, "expected_dos_child_exit": expected_exit,
                         "fixture_patch": patch, "checks": checks, "passed": all(checks.values())}
        print(f"{name}: {'pass' if all(checks.values()) else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "implementation": args.implementation,
              "build": build_report, "cases": results, "passed": all(case["passed"] for case in results.values())}
    dest = output / "track-input-report.json"
    dest.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD track input DOSBox check failed; see {dest}")
    print(dest)


if __name__ == "__main__":
    main()
