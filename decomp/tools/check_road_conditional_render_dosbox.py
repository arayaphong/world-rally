#!/usr/bin/env python3
"""Compare the three conditional ROAD renderers at their real DOSBox CALL sites."""

import argparse
from dataclasses import dataclass
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_conditional_render import build as build_conditional
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import PALETTE_BYTES, PIXELS, difference, image_file
from le_image import load_le

FRAME = 64
STATE = struct.Struct("<5I")
CALL_SITES = {1: 0x6470b, 2: 0x6471c, 3: 0x64721}
LE_TARGETS = {1: 0x45a90, 2: 0x64748, 3: 0x24207}
LAYER_NAMES = {1: "shadow", 2: "impact", 3: "driver"}


@dataclass
class Case:
    layer: int
    params: dict
    before: tuple
    after: tuple
    draws: bool
    rows: tuple | None = None


def shadow(period, y, after, *, draws=False, rows=None):
    return Case(1, {"PERIOD": period, "Y": y}, (period & 0xffff, 0, 7), after, draws, rows)


def impact(frame, x, y, step, after, *, draws=False):
    return Case(2, {"FRAME": frame, "X": x, "Y": y, "STEP": step},
                (frame & 0xffffffff, 0, step), after, draws)


def driver(kind, frame, side, *, x=0, y=0, draws=False):
    state = (kind & 0xffffffff, frame & 0xffff, side)
    return Case(3, {"KIND": kind, "FRAME": frame, "SIDE": side, "X": x, "Y": y}, state, state, draws)


CASES = {
    "shadow_disabled": shadow(-1, 0, (65535, 0, 7)),
    "shadow_wait": shadow(2, 0, (2, 1, 7)),
    "shadow_draw": shadow(0, 0, (65535, 0, 65529), draws=True, rows=(80, 103)),
    "shadow_bottom": shadow(0, -118, (65535, 0, 65529), draws=True, rows=(198, 198)),
    "shadow_above": shadow(0, 81, (65535, 0, 65529)),
    "impact_disabled": impact(-1, 0, 0, 2, (0xffffffff, 0, 2)),
    "impact_frame0": impact(0, 0, 0, 2, (0, 2, 2), draws=True),
    "impact_frame1": impact(1, -24, -5, 4, (2, 0, 4), draws=True),
    "impact_frame2": impact(2, 24, 5, 4, (3, 0, 4), draws=True),
    "impact_frame3": impact(3, 0, 0, 4, (0xffffffff, 0, 4), draws=True),
    "impact_x_out": impact(0, 161, 0, 2, (0, 0, 2)),
    "impact_y_out": impact(0, 0, -86, 2, (0, 0, 2)),
    "driver_kind_disabled": driver(-1, 0, 0),
    "driver_frame_disabled": driver(0, -1, 0),
    "driver_x_out": driver(0, 0, 0, x=-161),
    "driver_bottom": driver(0, 0, 0, y=120),
    "driver_primary": driver(0, 0, 0, draws=True),
    "driver_alternate": driver(0, 10, 1, draws=True),
    "driver_dust2": driver(1, 4, 0, draws=True),
    "driver_dust3": driver(2, 8, 1, draws=True),
}


def call_target(layout, site):
    call = layout.image[site:site + 5]
    target = site + len(call) + int.from_bytes(call[1:], "little", signed=True)
    if len(call) != 5 or call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
        raise ValueError(f"Unexpected CALL at {site:#x}")
    return call, target


def reference_variant(road):
    """Use the exact integrated build with these three CALLs restored to LE."""
    layout = load_le(road)
    edits = []
    for layer, site in CALL_SITES.items():
        at = layout.data_file_offset + site
        call, target = call_target(layout, site)
        if target == LE_TARGETS[layer]:
            raise ValueError(f"Missing C target at {site:#x}")
        edits.append((at, call.hex(), branch(b"\xe8", site, LE_TARGETS[layer])))
    return patch_road(road, layout, edits)


def build_probe(road, output, case):
    layout = load_le(road)
    site = CALL_SITES[case.layer]
    call, target = call_target(layout, site)
    padding = -layout.file_backed_bytes % 4
    defines = [f"LAYER={case.layer}", f"CAPTURE_FRAME={FRAME}"]
    defines += [f"FIX_{key}={value}" for key, value in case.params.items()]
    payload, symbols = assemble("road_conditional_render_probe.S", "conditional-probe", output,
                                layout.file_backed_bytes + padding, {"draw_conditional": target}, defines=defines)
    hook = layout.file_backed_bytes + padding + symbols["observe_conditional"]
    at = layout.data_file_offset + site
    patched, edits = patch_road(road, layout, [(at, call.hex(), branch(b"\xe8", site, hook))])
    result, append = append_payload(patched, bytes(padding) + payload)
    shift = load_le(result).data_file_offset - layout.data_file_offset
    edits[0]["output_file_offset"] = hex(at + shift)
    return result, {"site": hex(site), "renderer": hex(target), "edits": edits, "append": append}


def capture(raw, mode, case, work):
    record = STATE.size + PIXELS
    if len(raw) != 2 * record + PALETTE_BYTES:
        raise ValueError(f"Unexpected capture length {len(raw)}")
    before_state = STATE.unpack_from(raw)
    after_state = STATE.unpack_from(raw, record)
    before = raw[STATE.size:record]
    after = raw[record + STATE.size:2 * record]
    palette = raw[2 * record:]
    delta = difference(before, after)
    checks = {"frame_and_mode": before_state[:2] == after_state[:2] == (FRAME, mode),
              "before_state": before_state[2:] == case.before, "after_state": after_state[2:] == case.after,
              "expected_draw": (delta["pixels_changed"] > 0) == case.draws}
    bounds = delta["bounds_xyxy"]
    if case.rows is not None:
        checks["row_bounds"] = bool(bounds and (bounds[1], bounds[3]) == case.rows)
        checks["shadow_color"] = all(a == b or b == 0x3f for a, b in zip(before, after))
    image_file(before, palette, work / "before.png")
    image_file(after, palette, work / "after.png")
    return {"before_state": before_state, "after_state": after_state, "difference": delta,
            "before_sha256": sha256(before).hexdigest(), "after_sha256": sha256(after).hexdigest(),
            "palette_sha256": sha256(palette).hexdigest(), "capture_sha256": sha256(raw).hexdigest(),
            "checks": checks}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--road", type=Path, help="use a specified integrated ROAD build")
    parser.add_argument("--mode", type=int, choices=range(4), default=0)
    parser.add_argument("--case", action="append", choices=CASES)
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected a valid Scotland handoff")
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[0] != 0x0b:
        raise ValueError("Expected the prepared 68-byte SETUP.CFG")
    config = config[:59] + bytes([args.mode]) + config[60:]
    output.mkdir(parents=True)
    road = args.road if args.road else build_conditional(original, output / "build")
    candidate = road.read_bytes()
    reference, edits = reference_variant(candidate)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    results = {}
    for name in args.case or CASES:
        case = CASES[name]
        details, captures = {}, {}
        for variant, fixture in (("le", reference), ("c", candidate)):
            work = output / name / variant
            work.parent.mkdir(parents=True, exist_ok=True)
            binary, instrumentation = build_probe(fixture, work.parent, case)
            run = run_case(game, dosbox, work, binary, launcher, state, False,
                           fixture_files=((str(SETUP_CFG), config),))
            checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
                      "no_illegal_access": not run["illegal_access"],
                      "expected_binary": run["road_sha256"] == sha256(binary).hexdigest()}
            path = work / "COND.OUT"
            result = {}
            try:
                raw = path.read_bytes()
                result = capture(raw, args.mode, case, work)
                checks.update(result.pop("checks"))
                captures[variant] = raw
            except (FileNotFoundError, ValueError, struct.error) as error:
                checks["capture"] = False
                result["capture_error"] = str(error)
            details[variant] = {**run, **result, "instrumentation": instrumentation,
                                "checks": checks, "passed": all(checks.values())}
        equal = len(captures) == 2 and captures["le"] == captures["c"]
        passed = equal and all(row["passed"] for row in details.values())
        results[name] = {"layer": LAYER_NAMES[case.layer], "fixture": case.params, "equal": equal,
                         "runs": details, "passed": passed}
        print(f"{name}: {'pass' if passed else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference": ROAD_SHA256, "variants": {"le": sha256(reference).hexdigest(), "c": digest(road)},
              "reference_call_restorations": edits, "frame": FRAME, "mode": args.mode,
              "cases": results, "passed": all(result["passed"] for result in results.values())}
    path = output / "conditional-render-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD conditional render comparison failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
