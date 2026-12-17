#!/usr/bin/env python3
"""Read the live special-object base and descriptors in all 16 DOSBox courses."""

import argparse
from hashlib import sha256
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
from check_road_track_tables_dosbox import COURSES, OBSERVE_CALL
from le_image import load_le

SNAPSHOT = struct.Struct("<I3H")


def make_observer(original, output):
    layout = load_le(original)
    pad = -layout.file_backed_bytes % 4
    code, symbols = assemble(HERE / "observe_effect_base.S", "effect-base", output,
                             layout.file_backed_bytes + pad, {"original_setup_oscillators": 0x5291A})
    hook = layout.data_file_offset + OBSERVE_CALL
    destination = len(original) + pad + symbols["observe_effect_base"]
    patched, edits = patch_road(original, layout, [(hook, "e80be3feff", branch(b"\xe8", hook, destination))])
    binary, extension = append_payload(patched, bytes(pad) + code)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"hooks": edits, "append": extension}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = (game / "WorldRal/ROAD.EXE").read_bytes()
    if sha256(original).hexdigest() != ROAD_SHA256:
        raise ValueError("expected the prepared WAV build of ROAD.EXE")
    state = bytearray.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xD3:0xD7] != bytes.fromhex("78563412"):
        raise ValueError("expected captured ROAD handoff")
    output.mkdir(parents=True)
    probe, _ = build([TESTS / "road_replay_probe.c"])
    binary, patch = make_observer(original, output)
    checks = {}
    for number in COURSES:
        level = f"LEVEL{number}"
        struct.pack_into("<I", state, 0xC7, ~(int(number[0]) * 256 + int(number[1])) & 0xFFFFFFFF)
        work = output / level
        run = run_case(game, dosbox, work, binary, probe, state, False)
        if run["dosbox_exit"] != 0 or run["dos_child_exit"] != 0 or run["illegal_access"]:
            raise RuntimeError(f"{level}: failed to read live descriptor data: {run}")
        raw = (work / "FXBASE.OUT").read_bytes()
        base, *tags = SNAPSHOT.unpack(raw)
        checks[level] = {"base": base, "ids": [base, base + 4, base + 9],
                         "tags": [f"0x{tag:04x}" for tag in tags], "capture_sha256": sha256(raw).hexdigest()}
        print(level, checks[level]["ids"], checks[level]["tags"], flush=True)
    report = {"road_sha256": ROAD_SHA256, "experiment_sha256": sha256(binary).hexdigest(),
              "patch": patch, "courses": checks}
    (output / "effect-base-report.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
