#!/usr/bin/env python3
"""Check the complete six-key truth table of the original DOSBox input block."""

import argparse
import gzip
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "tools/decomp/tools"))
from build_rally import build
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road, run_case
from le_image import load_le

KEYS_IN = struct.Struct("<Iiii6B2x")
KEYS_OUT = struct.Struct("<4I")
BASE_BINDINGS = (0x48, 0x50, 0x4b, 0x4d, 0x39, 0x1d)
REMAPPED = (0x1e, 0x30, 0x2e, 0x20, 0x12, 0x21)
FLAGS = (0x20000000, 0x10000000, 0x80000000, 0x40000000, 0x08000000, 0x10000)
HANDOFF = "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a"


def scenarios():
    for reverse, lock, keys in product((-1, 0, 1), (0, 1), range(64)):
        yield ("all_subsets", keys, reverse, lock, 3, BASE_BINDINGS)
    for role in (0, 1, 2):
        yield ("role_gate", 63, 0, 0, role, BASE_BINDINGS)
    for keys in (0, 1, 2, 4, 8, 16, 32, 63):
        yield ("remapped", keys, 0, 0, 3, REMAPPED)
    for role in (0, 3):
        # The signed input field carries the original 32 flag bits.
        yield ("old_direction_bits", 0, 0, 0, -0x07ff0000 + role, BASE_BINDINGS)


def inputs():
    return b"".join(KEYS_IN.pack(keys, reverse, lock, flags, *bindings)
                    for _, keys, reverse, lock, flags, bindings in scenarios())


def expected(keys, reverse, lock, initial):
    value = initial & 0x0fffffff
    masks = list(FLAGS)
    if reverse > 0:
        masks[2], masks[3] = masks[3], masks[2]
    if lock:
        masks[4] = 0
    if initial & 3 == 3:
        for bit, mask in enumerate(masks):
            if keys & (1 << bit):
                value |= mask
    return value, masks[2], masks[3]


def decode(raw):
    cases = list(scenarios())
    if len(raw) != KEYS_OUT.size * len(cases):
        raise ValueError(f"Expected {len(cases)} key rows, got {len(raw)} bytes")
    for (group, keys, reverse, lock, initial, bindings), actual in zip(cases, KEYS_OUT.iter_unpack(raw), strict=True):
        want = expected(keys, reverse, lock, initial)
        if initial & 3 == 3:
            want += (bindings[-1],)
        else:
            actual = actual[:1]
            want = want[:1]
        yield {"group": group, "keys": keys, "reverse": reverse, "lock": lock, "initial_flags": f"{initial & 0xffffffff:#010x}",
               "bindings": list(bindings), "expected": list(want), "actual": list(actual), "passed": actual == want}


def build_fixture(original, output):
    source = original.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    payload, symbols = assemble(HERE / "key_truth_probe.S", "key-truth-probe", output,
                                layout.file_backed_bytes + padding, {"original_key_entry": 0x500FA})
    scene = layout.data_file_offset + 0x646C3
    capture = layout.data_file_offset + 0x501B1
    appended = len(source) + padding
    patched, edits = patch_road(source, layout, [
        (scene, "e8a67bfeff", branch(b"\xe8", scene, appended + symbols["key_truth_scene"])),
        (capture, "8986cc000000", branch(b"\xe8", capture, appended + symbols["key_truth_return"]) + "90"),
    ])
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"hooks": edits, "append": extension, "experiment_sha256": sha256(binary).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = (getattr(args, field).resolve() for field in ("game", "dosbox", "handoff", "output"))
    road = game / "WorldRal/ROAD.EXE"
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if sha256(road.read_bytes()).hexdigest() != ROAD_SHA256 or sha256(state).hexdigest() != HANDOFF:
        raise ValueError("Expected prepared WAV ROAD.EXE and the captured Scotland handoff")
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    binary, patch = build_fixture(road, output)
    raw_in = inputs()
    work = output / "dosbox"
    status = run_case(game, dosbox, work, binary, launcher, state, False, fixture_files=(("KEYS.IN", raw_in),))
    path = work / "KEYS.OUT"
    raw_out = path.read_bytes() if path.exists() else b""
    report = {"reference_sha256": ROAD_SHA256, "handoff_sha256": HANDOFF,
              "dosbox_sha256": sha256(dosbox.read_bytes()).hexdigest(), "patch": patch, "run": status,
              "trace_sha256": {"KEYS.IN": sha256(raw_in).hexdigest(), "KEYS.OUT": sha256(raw_out).hexdigest()}}
    for name, data in (("KEYS.IN", raw_in), ("KEYS.OUT", raw_out)):
        (output / f"{name}.gz").write_bytes(gzip.compress(data, mtime=0))
    try:
        report["cases"] = list(decode(raw_out))
    except ValueError as error:
        report["error"] = str(error)
    cases = report.get("cases", [])
    report["passed"] = bool(cases) and all(row["passed"] for row in cases) and (
        status["dosbox_exit"] == status["dos_child_exit"] == 0 and not status["illegal_access"])
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"Original input truth table failed, see {output / 'report.json'}")
    print(f"{len(cases)} original input truth-table cases passed")


if __name__ == "__main__":
    main()
