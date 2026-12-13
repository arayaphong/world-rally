#!/usr/bin/env python3
"""Compare the ROAD countdown and shadow timing with a recorded Scotland handoff."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct

from build_rally import build
from build_road_present import PRESENT_CALL, direct_call
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from le_image import load_le


FIRST_FRAME, END_FRAME = 2, 314
RECORD = struct.Struct("<IiHHhHhHIII")
FIELDS = ("ticks", "countdown", "car_phase", "car_counter", "shadow_phase", "shadow_frame",
          "shadow_period", "shadow_counter", "car0_distance", "car1_distance", "zoom")


def capture(game, dosbox, source, output, launcher, state, config):
    code = source.read_bytes()
    layout = load_le(code)
    original, target = direct_call(layout, PRESENT_CALL)
    pad = -layout.file_backed_bytes % 4
    address = layout.file_backed_bytes + pad
    output.mkdir()
    payload, symbols = assemble("road_ready_timing_probe.S", "ready-probe", output, address, {"present": target})
    branched = branch(b"\xe8", PRESENT_CALL, address + symbols["observe_ready_timing"])
    patched, edits = patch_road(code, layout, [(layout.data_file_offset + PRESENT_CALL, original.hex(), branched)])
    binary, extension = append_payload(patched, bytes(pad) + payload)
    report = run_case(game, dosbox, output / "guest", binary, launcher, state, False,
                      fixture_files=((str(SETUP_CFG), config),))
    raw = (output / "guest/CLOCK.OUT").read_bytes()
    if len(raw) != (END_FRAME - FIRST_FRAME) * RECORD.size:
        raise ValueError(f"{output}: incorrect timing capture length")
    rows = list(RECORD.iter_unpack(raw))
    steps = [row[0] for row in rows]
    return rows, {"road_sha256": sha256(code).hexdigest(), "run": report, "edits": edits, "extension": extension,
                  "samples_sha256": sha256(raw).hexdigest(), "game_ticks": dict(Counter(steps)),
                  "tick_total": sum(steps), "first_frame": dict(zip(FIELDS, rows[0], strict=True))}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, handoff, candidate, output = map(Path.resolve,
                                                  (args.game, args.dosbox, args.handoff, args.candidate, args.output))
    road = game / "WorldRal/ROAD.EXE"
    if sha256(road.read_bytes()).hexdigest() != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV ROAD.EXE")
    event = json.loads(handoff.read_text())["handoff"][-1]
    state = bytes.fromhex(event["state_hex"])
    if (event["event"], event["path"], len(state), state[0xc7:0xcb]) != ("exec", "road.exe", 219, b"\xff" * 4):
        raise ValueError("Expected the integrated Scotland EXEC handoff")
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[59] != 1:
        raise ValueError("Expected the Scotland graphics mode 1 configuration")
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    left, reference = capture(game, dosbox, road, output / "reference", launcher, state, config)
    right, rebuilt = capture(game, dosbox, candidate, output / "candidate", launcher, state, config)
    different = {key: sum(a[i] != b[i] for a, b in zip(left, right, strict=True))
                 for i, key in enumerate(FIELDS)}
    passed = not any(different.values()) and all(run["dosbox_exit"] == run["dos_child_exit"] == 0
                                                and not run["illegal_access"]
                                                for run in (reference["run"], rebuilt["run"]))
    report = {"frames": [FIRST_FRAME, END_FRAME - 1], "cfg_sha256": sha256(config).hexdigest(),
              "state_sha256": sha256(state).hexdigest(), "reference": reference, "candidate": rebuilt,
              "different_frames_by_field": different, "passed": passed}
    path = output / "ready-timing.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD ready timing differs; see {path}")
    print(path)


if __name__ == "__main__":
    main()
