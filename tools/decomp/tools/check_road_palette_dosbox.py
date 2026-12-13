#!/usr/bin/env python3
"""Compare ROAD's VGA palette paths in DOSBox and capture palette with race frames."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_palette import PALETTE_CALLS, TRACK_PATCH, build as build_palette
from build_road_present import direct_call
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import FRAMES, PALETTE_BYTES, PIXELS, STAGES, image_file
from le_image import load_le

HEADER = struct.Struct("<IIIiIIIiIIiII")
FIELDS = ("event", "frame", "tick", "fade_ticks", "exit_state", "track_flag", "track_ticks",
          "track_shift", "speed", "lap", "countdown", "result_calls", "ram_or")
EVENTS = ("", "before_entry_fade", "after_entry_fade", "installed_palette", "seeded_palette",
          "before_exit_tick", "after_exit_tick", "before_track_update", "after_track_update",
          "ready", "driving", "finish_result", "quit_selection", "fade_start", "fade_middle", "handoff")
TRACK_BYTES = 96
FRAME_BYTES = HEADER.size + 3 * PALETTE_BYTES + TRACK_BYTES + PIXELS
RESULT_CALL = 0x59583

EXIT_CASES = {
    "idle": (0, 199, 1), "before": (1, 198, 1), "first": (1, 199, 1),
    "middle": (1, 236, 4), "last": (1, 278, 1), "handoff": (1, 279, 1), "quit": (2, 200, 1),
}
TRACK_CASES = {
    "idle": (-1, 25, 1, 0), "expires": (0, 1, 1, 0), "red": (0, 17, 1, 0),
    "full_after_timer": (0, 16, 1, 0), "full_by_option": (0, 19, 1, -1),
}
CASES = {"startup": ("startup", {})}
CASES.update((f"exit_{name}", ("exit", dict(zip(("STATE", "ELAPSED", "TICK"), values))))
             for name, values in EXIT_CASES.items())
CASES.update((f"track_{name}", ("track", dict(zip(("FLAG", "DURATION", "TICK", "COLOR"), values))))
             for name, values in TRACK_CASES.items())


def reference_variant(road, dest):
    data = road.read_bytes()
    layout = load_le(data)
    edits = []
    for site, (original, _) in PALETTE_CALLS.items():
        call, _ = direct_call(layout, site)
        if call.hex() == original:
            raise ValueError(f"Missing C palette routine at {site:#x}")
        edits.append((layout.data_file_offset + site, call.hex(), original))
    site, original = TRACK_PATCH
    jump = layout.image[site:site + len(bytes.fromhex(original))]
    if jump[0] != 0xe9 or jump[-2:] != b"\x90\x90":
        raise ValueError(f"Missing C track palette routine at {site:#x}")
    edits.append((layout.data_file_offset + site, jump.hex(), original))
    result, report = patch_road(data, layout, edits)
    dest.write_bytes(result)
    return report


def startup_step_call(road, layout, candidate):
    if not candidate:
        return 0x594fb
    metadata = json.loads((road.parent / "patch.json").read_text())
    if metadata["road_sha256"] != digest(road):
        raise ValueError("Expected patch.json for the integrated palette build")
    symbols = metadata["symbols"]
    start = int(symbols["road_palette_enter"], 16)
    end = int(symbols["road_palette_setup"], 16)
    step = int(symbols["road_palette_fade_step"], 16)
    calls = [site for site in range(start, end) if layout.image[site] == 0xe8 and site + 5 +
             int.from_bytes(layout.image[site + 1:site + 5], "little", signed=True) == step]
    if len(calls) != 1:
        raise ValueError("Expected one direct startup fade-step CALL in C")
    return calls[0]


def probe(road, output, kind, params=None, *, candidate=False):
    data = road.read_bytes()
    layout = load_le(data)
    defines = [f"FIX_{key}={value}" for key, value in (params or {}).items()]
    if kind == "startup":
        defines.append("TEST_STARTUP=1")
        if candidate:
            defines.append("C_STEP_ABI=1")
        routes = {0x64628: ("observe_enter", "enter_palette"), 0x6462d: ("observe_setup", "setup_palette"),
                  0x64637: ("observe_seed", "seed_palette"),
                  startup_step_call(road, layout, candidate): ("observe_entry_step", "entry_step")}
    elif kind == "exit":
        defines.append("TEST_EXIT=1")
        routes = {0x64664: ("observe_exit", "exit_palette"), RESULT_CALL: ("count_result", None)}
    elif kind == "track":
        defines.append("TEST_TRACK=1")
        routes = {0x6469b: ("observe_track", "track_palette")}
    elif kind == "live":
        defines.append("LIVE_RACE=1")
        routes = {0x64683: ("observe_present", "present_frame"), 0x64664: ("observe_live_tick", "exit_palette"),
                  RESULT_CALL: ("observe_result", "result_writer")}
    else:
        raise ValueError(f"Unexpected probe kind {kind}")
    targets, edits = {}, []
    for site, (label, external) in routes.items():
        call, target = direct_call(layout, site)
        if external:
            targets[external] = target
        edits.append((site, call.hex(), label))
    pad = -layout.file_backed_bytes % 4
    address = layout.file_backed_bytes + pad
    payload, symbols = assemble("road_palette_probe.S", "palette-probe", output, address, targets, defines=defines)
    patched, records = patch_road(data, layout, [(layout.data_file_offset + site, before,
                                                 branch(b"\xe8", site, address + symbols[label]))
                                                for site, before, label in edits])
    binary, append = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in records:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"road_sha256": digest(road), "probe_sha256": sha256(binary).hexdigest(),
                    "targets": {name: hex(target) for name, target in targets.items()},
                    "edits": records, "append": append}


def decode_capture(data):
    if not data or len(data) % FRAME_BYTES:
        raise ValueError(f"Unexpected PALFRM.OUT size {len(data)}")
    records = []
    for start in range(0, len(data), FRAME_BYTES):
        fields = dict(zip(FIELDS, HEADER.unpack_from(data, start)))
        palette_start = start + HEADER.size
        dac = data[palette_start:palette_start + PALETTE_BYTES]
        work = data[palette_start + PALETTE_BYTES:palette_start + 2 * PALETTE_BYTES]
        race = data[palette_start + 2 * PALETTE_BYTES:palette_start + 3 * PALETTE_BYTES]
        track_start = palette_start + 3 * PALETTE_BYTES
        track = data[track_start:track_start + TRACK_BYTES]
        pixels = data[track_start + TRACK_BYTES:start + FRAME_BYTES]
        if not 1 <= fields["event"] < len(EVENTS) or max(dac) > 63:
            raise ValueError("Unexpected event or non-VGA DAC value")
        records.append((fields, dac, work, race, track, pixels))
    return records


def save_frames(records, output):
    summary = []
    for fields, dac, work, race, track, pixels in records:
        name = EVENTS[fields["event"]]
        rgb = image_file(pixels, dac, output / f"{name}.png")
        summary.append({**fields, "name": name, "pixels_sha256": sha256(pixels).hexdigest(),
                        "rgb_sha256": rgb, "dac_sha256": sha256(dac).hexdigest(),
                        "work_sha256": sha256(work).hexdigest(), "race_palette_sha256": sha256(race).hexdigest(),
                        "track_colors_sha256": sha256(track).hexdigest(), "dac_sum": sum(dac), "dac_max": max(dac)})
    return summary


def check_startup(records, steps, output):
    if [r[0]["event"] for r in records] != [1, 2, 3, 4] or len(steps) != 64 * PALETTE_BYTES:
        raise ValueError("Expected four startup captures and 64 fade steps")
    before, dark, installed, seeded = records
    expected_steps = b"".join(bytes(max(0, i - n) for i in before[1]) for n in range(64))
    for n in (0, 31, 63):
        image_file(before[5], steps[n * PALETTE_BYTES:(n + 1) * PALETTE_BYTES], output / f"entry_step_{n + 1}.png")
    return {"seeded_dac": before[1] == bytes(i & 63 for i in range(PALETTE_BYTES)),
            "all_64_steps": steps == expected_steps,
            "fade_preserves_pixels": before[5] == dark[5],
            "black_before_setup": not any(dark[1]) and not any(dark[2]),
            "installed_race_palette": installed[1] == seeded[1] == installed[3] and max(installed[1]) == 63,
            "black_buffers_at_install": not any(installed[5]) and installed[0]["ram_or"] == 0,
            "seeded_exit_work": seeded[2] == seeded[3]}


def check_exit(records, params):
    if [r[0]["event"] for r in records] != [5, 6]:
        raise ValueError("Expected two exit fade captures")
    before, after = records
    elapsed = params["ELAPSED"] + (params["TICK"] if params["STATE"] else 0)
    publishes = bool(params["STATE"] and elapsed >= 280)
    writes = bool(params["STATE"] and 200 <= elapsed < 280)
    expected_work = bytes(max(0, i - params["TICK"]) for i in before[2]) if writes else before[2]
    return {"scheduled_elapsed": after[0]["fade_ticks"] == elapsed,
            "published_result": after[0]["result_calls"] == publishes,
            "writes_prior_work_palette": after[1] == (before[2] if writes else before[1]),
            "decreased_palette_for_next_tick": after[2] == expected_work,
            "pixels_unchanged": before[5] == after[5]}


def check_track(records, params):
    if [r[0]["event"] for r in records] != [7, 8]:
        raise ValueError("Expected two on-track palette captures")
    before, after = records
    active = params["FLAG"] != -1
    ticks = params["DURATION"] - (params["TICK"] if active else 0)
    writes = active and ticks > 0
    colors = bytes(value & 63 for value in before[4])
    if ticks >= 16 and params["COLOR"] >= 0:
        colors = bytes(value if i % 3 == 0 else 0 for i, value in enumerate(colors))
    first, last = 192 * 3, 224 * 3
    expected = before[1][:first] + colors + before[1][last:] if writes else before[1]
    return {"elapsed_ticks": after[0]["track_ticks"] == ticks,
            "track_expiration": after[0]["track_flag"] == (params["FLAG"] if writes else 0xffff),
            "track_color_range": after[1] == expected,
            "pixels_unchanged": before[5] == after[5], "fade_palette_unchanged": before[2] == after[2]}


def compare(args):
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
    candidate = args.road.resolve() if args.road else build_palette(original, output / "build")
    reference = output / "ROAD-LE.EXE"
    restorations = reference_variant(candidate, reference)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    results = {}
    for name in args.case or CASES:
        kind, params = CASES[name]
        work = output / name
        work.mkdir()
        captures, runs = {}, {}
        for variant, road in (("le", reference), ("c", candidate)):
            assembly = work / f"probe-{variant}"
            assembly.mkdir()
            binary, patch = probe(road, assembly, kind, params, candidate=variant == "c")
            dest = work / variant
            result = run_case(game, dosbox, dest, binary, launcher, state, False,
                              fixture_files=((str(SETUP_CFG), config),))
            checks = {"guest_exit": result["dosbox_exit"] == result["dos_child_exit"] == 0,
                      "no_illegal_access": not result["illegal_access"],
                      "expected_probe": result["road_sha256"] == patch["probe_sha256"]}
            details = {}
            try:
                raw = (dest / "PALFRM.OUT").read_bytes()
                rows = decode_capture(raw)
                steps = (dest / "PALSTEP.OUT").read_bytes() if kind == "startup" else b""
                if kind == "startup":
                    checks.update(check_startup(rows, steps, dest))
                elif kind == "exit":
                    checks.update(check_exit(rows, params))
                else:
                    checks.update(check_track(rows, params))
                details = {"events": save_frames(rows, dest), "raw_sha256": sha256(raw).hexdigest(),
                           "steps_sha256": sha256(steps).hexdigest() if steps else None}
                captures[variant] = (raw, steps)
            except (OSError, ValueError, struct.error) as error:
                checks["capture"] = False
                details["capture_error"] = str(error)
            runs[variant] = {**result, **details, "checks": checks, "probe": patch, "passed": all(checks.values())}
        equal = len(captures) == 2 and captures["c"] == captures["le"]
        passed = equal and all(run["passed"] for run in runs.values())
        results[name] = {"inputs": params, "runs": runs, "exact_capture": equal, "passed": passed}
        print(f"{name}: {'pass' if passed else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "graphics_mode": args.mode, "candidate": digest(candidate), "reference": digest(reference),
              "restored_calls": restorations, "cases": results, "passed": all(row["passed"] for row in results.values())}
    path = output / "palette-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD palette comparison failed; see {path}")
    print(path)


def instrument(args):
    args.output.mkdir(parents=True)
    binary, patch = probe(args.road.resolve(), args.output, "live")
    path = args.output / "ROAD.EXE"
    path.write_bytes(binary)
    (args.output / "palette-probe.json").write_text(json.dumps(patch, indent=2) + "\n")
    print(path)


def validate_race(args):
    records = decode_capture((args.run / "PALFRM.OUT").read_bytes())
    expected = [9, 10, 12 if args.quit else 11, 13, 14, 15]
    outcome = "quit" if args.quit else "finish"
    race = json.loads((args.run / f"{outcome}-report.json").read_text())["capture"]
    checks = {"event_order": [record[0]["event"] for record in records] == expected,
              "clean_dosbox_run": not race["failure"] and not race["illegal_access"]}
    if checks["event_order"]:
        ready, driving, result, start, middle, dark = records
        checks.update({"ready": ready[0]["countdown"] > 0 and ready[1] == ready[3],
                       "active_driving": driving[0]["speed"] >= 40 and driving[0]["countdown"] <= -70,
                       "result_visible": sum(result[1]) > 0 and any(result[5]),
                       "fade_starts_with_race_colors": start[1] == start[3],
                       "fade_decreases_components": (all(x >= y for x, y in zip(start[1], middle[1]))
                                                     and 0 < sum(middle[1]) < sum(start[1])),
                       "dark_at_handoff": not any(dark[1]) and dark[0]["fade_ticks"] >= 280})
    result = (args.run / "ROAD.OUT").read_bytes()
    checks["rally_result"] = len(result) == 219 and result == (args.run / "RALLY.OUT").read_bytes()
    args.output.mkdir(parents=True)
    report = {"run": str(args.run), "events": save_frames(records, args.output), "checks": checks,
              "state_sha256": sha256(result).hexdigest(), "passed": all(checks.values())}
    path = args.output / "race-palette-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD race palette capture failed; see {path}")
    print(path)


def validate_render(args):
    reference = json.loads(args.reference.read_text())
    candidate = json.loads(args.candidate.read_text())
    frames = {}
    for mode in range(4):
        for frame in FRAMES:
            key = f"frame-{frame}"
            first = reference["modes"][str(mode)]["frames"][key]
            second = candidate["modes"][str(mode)]["frames"][key]
            pixels = {name: first["stages"][name]["pixel_sha256"] == second["stages"][name]["pixel_sha256"]
                      for name in STAGES}
            dac = first["palette_sha256"] == second["palette_sha256"]
            frames[f"{mode}/{frame}"] = {"pixel_indices_equal": pixels, "dac_equal": dac,
                                        "passed": first["passed"] and second["passed"] and all(pixels.values()) and dac}
    report = {"reference_sha256": reference["road_sha256"], "candidate_sha256": candidate["road_sha256"],
              "pixel_buffers": len(frames) * len(STAGES), "dac_palettes": len(frames), "frames": frames,
              "passed": all(row["passed"] for row in frames.values())}
    args.output.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD render regression failed; see {args.output}")
    print(args.output)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(required=True)
    focus = commands.add_parser("compare")
    for name in ("game", "dosbox", "handoff", "output"):
        focus.add_argument(name, type=Path)
    focus.add_argument("--road", type=Path)
    focus.add_argument("--mode", type=int, choices=range(4), default=0)
    focus.add_argument("--case", action="append", choices=CASES)
    focus.set_defaults(action=compare)
    live = commands.add_parser("instrument")
    live.add_argument("road", type=Path)
    live.add_argument("output", type=Path)
    live.set_defaults(action=instrument)
    review = commands.add_parser("validate-race")
    review.add_argument("run", type=Path)
    review.add_argument("output", type=Path)
    review.add_argument("--quit", action="store_true")
    review.set_defaults(action=validate_race)
    render = commands.add_parser("validate-render")
    render.add_argument("reference", type=Path)
    render.add_argument("candidate", type=Path)
    render.add_argument("output", type=Path)
    render.set_defaults(action=validate_render)
    args = parser.parse_args()
    args.action(args)


if __name__ == "__main__":
    main()
