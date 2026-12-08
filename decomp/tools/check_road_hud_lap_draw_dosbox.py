#!/usr/bin/env python3
"""Check the ROAD lap-number renderer at its real RAM and VGA entry points."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_hud_lap import LAP_CALLS, build as build_lap
from build_road_opponent_update import build as build_opponent_update
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import PALETTE_BYTES, PIXELS, VGA, difference, image_file
from le_image import load_le

REGISTER_NAMES = ("edi", "esi", "ebp", "esp", "ebx", "edx", "ecx", "eax")
HEADER_NAMES = (*REGISTER_NAMES, "frame", "mode", "data_base", "destination", "font",
                "font_width", "glyph_variant", "lap", "limit", "minimap_argument")
HEADER = struct.Struct("<18I")
VALUES = struct.Struct("<2H")
SNAPSHOT_BYTES = HEADER.size + PIXELS
TEST_FRAME = 65
BACKGROUND = bytes.fromhex("c33ca55a") * (PIXELS // 4)
CASES = (("ready", 0, 4), ("first", 1, 4), ("last", 4, 4), ("clamp", 5, 4),
         ("signed_word", 0xffff, 4), ("single_digit_zero", 10, 14), ("single_digit_five", 5, 14))


def build_probe(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    calls = []
    for site, _ in LAP_CALLS:
        call = layout.image[site:site + 5]
        target = site + 5 + int.from_bytes(call[1:], "little", signed=True)
        if call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
            raise ValueError(f"Expected an internal lap renderer CALL at LE {site:#x}")
        calls.append((site, call.hex(), target))
    if calls[0][2] != calls[1][2]:
        raise ValueError("Both display modes must call the same lap renderer")
    targets = {"lap_entry": calls[0][2], "lap_minimap": 0x4a20d, "lap_resume": 0x49ecc}
    payload, symbols = assemble("road_hud_lap_draw_probe.S", "hud-lap-probe", output,
                                layout.file_backed_bytes + padding, targets)
    hooks = [(site, before, b"\xe8", "observe_lap_before") for site, before, _ in calls]
    hooks.append((0x49ec7, "e841030000", b"\xe9", "observe_lap_after"))
    entries = []
    for site, before, opcode, label in hooks:
        address = layout.data_file_offset + site
        dest = len(source) + padding + symbols[label]
        entries.append((address, before, branch(opcode, address, dest)))
    patched, edits = patch_road(source, layout, entries)
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "edits": edits,
                    "targets": {name: hex(address) for name, address in targets.items()}}


def decode(raw):
    if len(raw) != 2 * SNAPSHOT_BYTES + PALETTE_BYTES:
        raise ValueError(f"Unexpected {len(raw)} bytes in the lap snapshot")
    a = dict(zip(HEADER_NAMES, HEADER.unpack_from(raw)))
    b = dict(zip(HEADER_NAMES, HEADER.unpack_from(raw, SNAPSHOT_BYTES)))
    return a, raw[HEADER.size:SNAPSHOT_BYTES], b, raw[SNAPSHOT_BYTES + HEADER.size:2 * SNAPSHOT_BYTES], raw[-PALETTE_BYTES:]


def check_pixels(raw, work, mode, lap, limit):
    a, before, b, after, palette = decode(raw)
    changed = difference(before, after)
    bounds = changed["bounds_xyxy"]
    row_shift = 0 if mode else 2
    checks = {
        "actual_hud_route": (a["mode"] == b["mode"] == mode and a["frame"] == b["frame"] == TEST_FRAME
                             and a["destination"] == b["destination"]
                             and (a["destination"] == VGA if mode else a["destination"] > VGA)),
        "input_values_preserved": (a["lap"], a["limit"]) == (b["lap"], b["limit"]) == (lap, limit),
        "controlled_input_pixels": before == BACKGROUND,
        "lap_label_and_digits_drawn": bool(bounds and 24 <= bounds[0] <= bounds[2] <= 47
                                           and 74 + row_shift <= bounds[1] < bounds[3] <= 98 + row_shift),
        "continuation_contract": (b["eax"] == limit and b["edi"] + b["data_base"] == b["destination"] + 0x67e0
                                  and b["edx"] == b["minimap_argument"]
                                  and all(a[r] == b[r] for r in ("esi", "ebp", "esp", "ebx", "ecx"))),
        "number_font_remains_selected": (b["font"], b["font_width"], b["glyph_variant"]) == (0x16c18, 8, 0x0b),
        "usable_palette": max(palette) <= 63 and len(set(palette)) > 4,
    }
    details = {"before": a, "after": b, "pixel_difference": changed, "capture_sha256": sha256(raw).hexdigest(),
               "before_pixel_sha256": sha256(before).hexdigest(), "after_pixel_sha256": sha256(after).hexdigest(),
               "palette_sha256": sha256(palette).hexdigest()}
    if checks["usable_palette"]:
        details["before_rgb_sha256"] = image_file(before, palette, work / "before.png")
        details["after_rgb_sha256"] = image_file(after, palette, work / "after.png")
    return checks, details


def compare_cases(cases):
    required = ("ready", "first", "last", "clamp", "signed_word", "single_digit_zero", "single_digit_five")
    if not all(cases[name]["passed"] for name in required):
        return {"complete_snapshots": False}
    checks = {"same_input_background": len({case["before_pixel_sha256"] for case in cases.values()}) == 1}
    for name, bounded, raw in (("clamp_to_limit", "last", "clamp"),
                               ("number_helper_uses_units_digit", "ready", "single_digit_zero"),
                               ("signed_word_comparison", "single_digit_five", "signed_word")):
        checks[name] = cases[bounded]["after_pixel_sha256"] == cases[raw]["after_pixel_sha256"]
    checks["normal_laps_display_different_digits"] = len({
        cases[name]["after_pixel_sha256"] for name in ("ready", "first", "last", "signed_word")}) == 4
    return checks


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--implementation", choices=("c", "le"), default="c")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected a valid Scotland state captured from RALLY")
    cfg = (game / SETUP_CFG).read_bytes()
    if len(cfg) != 68 or cfg[0] != 0x0b:
        raise ValueError("Expected prepared 68-byte SETUP.CFG")

    output.mkdir(parents=True)
    builder = build_lap if args.implementation == "c" else build_opponent_update
    road = builder(original, output / "build")
    binary, patch = build_probe(road, output)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    results = {}
    for mode in (0, 1):
        mode_dir = output / f"mode-{mode}"
        mode_dir.mkdir()
        config = cfg[:59] + bytes([mode]) + cfg[60:]
        cases = {}
        for name, lap, limit in CASES:
            work = mode_dir / name
            run = run_case(game, dosbox, work, binary, launcher, state, False,
                           fixture_files=((str(SETUP_CFG), config), ("LAPDRAW.IN", VALUES.pack(lap, limit))))
            path = work / "LAPDRAW.OUT"
            checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
                      "no_illegal_memory_access": not run["illegal_access"],
                      "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
                      "snapshot": path.is_file()}
            details = {}
            if path.is_file():
                try:
                    observed, details = check_pixels(path.read_bytes(), work, mode, lap, limit)
                    checks.update(observed)
                except ValueError as error:
                    checks["valid_snapshot"] = False
                    details["capture_error"] = str(error)
            passed = all(checks.values())
            failures = [key for key, ok in checks.items() if not ok]
            print(f"mode {mode}, {name}: {'pass' if passed else 'fail ' + ', '.join(failures)}", flush=True)
            cases[name] = {**run, **details, "values": [lap, limit], "checks": checks, "passed": passed}
        checks = compare_cases(cases)
        results[mode] = {"cases": cases, "checks_across_cases": checks, "setup_cfg_sha256": sha256(config).hexdigest(),
                         "passed": all(row["passed"] for row in cases.values()) and all(checks.values())}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "implementation": args.implementation, "reference_sha256": ROAD_SHA256,
              "build": json.loads((road.parent / "patch.json").read_text()), "fixture": patch,
              "modes": results, "passed": all(result["passed"] for result in results.values())}
    path = output / "hud-lap-draw-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD lap renderer DOSBox checks failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
