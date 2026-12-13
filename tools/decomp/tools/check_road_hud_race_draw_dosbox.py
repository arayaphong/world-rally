#!/usr/bin/env python3
"""Compare the C and LE race HUD draws on the same Scotland state in DOSBox."""

import argparse
from dataclasses import astuple, dataclass, replace
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_hud_lap import build as build_lap
from build_road_hud_race import RANK_CALLS, SPEED_CALLS, build as build_race
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import PALETTE_BYTES, PIXELS, VGA, WIDTH, difference, image_file
from le_image import load_le

STAGES = ("rank_before", "rank_after", "speed_before", "speed_after")
FIELDS = ("stage", "edi", "esi", "ebp", "esp", "ebx", "edx", "ecx", "eax",
          "frame", "mode", "data_base", "destination", "font", "font_width", "glyph_variant",
          "flash", "minimap", "total", "lap", "best", "rank", "speed", "credit", "icon",
          "best_state", "nearby_state", "delta", "finish", "track_position")
HEADER = struct.Struct("<30I")
SNAPSHOT_BYTES = HEADER.size + PIXELS
BACKGROUND = bytes.fromhex("c33ca55a") * (PIXELS // 4)
ROUTES = {"rank": RANK_CALLS, "speed": SPEED_CALLS}


@dataclass(frozen=True)
class HudInput:
    rank: int = 0
    icon: int = 9
    total: int = 0
    lap: int = 0
    best: int = 0
    flash: int = 0
    best_state: int = -4
    speed: int = 0
    credit: int = 0
    nearby_state: int = 0
    finish: int = -1
    delta: int = 2
    follower_one: int = 860
    follower_two: int = 850
    follower_three: int = 840

    def encode(self):
        counters = replace(self, credit=~self.credit)
        return struct.pack("<15I", *(value & 0xffffffff for value in astuple(counters)))


READY = HudInput()
CLOCK_BEFORE = replace(READY, total=419999, lap=4199, best=69)
CLOCK_AFTER = replace(READY, total=420000, lap=4200, best=70)
NEARBY = replace(READY, follower_one=990, follower_two=872, follower_three=871)
CASES = {
    "ready": READY,
    "clock_before": CLOCK_BEFORE,
    "clock_after": CLOCK_AFTER,
    "signed_clocks": replace(READY, total=-70, lap=-4199, best=-1),
    "eighth": replace(READY, rank=7),
    "moving": replace(READY, icon=12, speed=124, credit=3),
    "nearby": NEARBY,
    "too_close": replace(NEARBY, follower_one=991),
    "inhibited": replace(NEARBY, nearby_state=-1),
    "finished": replace(NEARBY, finish=0),
    "flash_hidden": replace(CLOCK_AFTER, flash=1),
    "flash_visible": replace(CLOCK_AFTER, flash=1, best_state=-3),
}


def build_probe(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    targets, routes = {}, []
    for name, sites in ROUTES.items():
        symbol = f"{name}_entry"
        for site, _ in sites:
            call = layout.image[site:site + 5]
            target = site + 5 + int.from_bytes(call[1:], "little", signed=True)
            if call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
                raise ValueError(f"Expected an internal {name} HUD CALL at LE {site:#x}")
            if targets.setdefault(symbol, target) != target:
                raise ValueError(f"Both {name} HUD routes must call the same renderer")
            routes.append((site, call.hex(), f"observe_{name}"))
    payload, symbols = assemble("road_hud_race_draw_probe.S", "hud-race-probe", output,
                                layout.file_backed_bytes + padding, targets)
    hooks = []
    for site, before, label in routes:
        at = layout.data_file_offset + site
        destination = len(source) + padding + symbols[label]
        hooks.append((at, before, branch(b"\xe8", at, destination)))
    patched, edits = patch_road(source, layout, hooks)
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "edits": edits,
                    "targets": {name: hex(address) for name, address in targets.items()}}


def decode(raw):
    if len(raw) != len(STAGES) * SNAPSHOT_BYTES + PALETTE_BYTES:
        raise ValueError(f"Unexpected {len(raw)} bytes in race HUD snapshots")
    metadata, frames = {}, {}
    for index, stage in enumerate(STAGES):
        offset = index * SNAPSHOT_BYTES
        metadata[stage] = dict(zip(FIELDS, HEADER.unpack_from(raw, offset)))
        frames[stage] = raw[offset + HEADER.size:offset + SNAPSHOT_BYTES]
    return metadata, frames, raw[-PALETTE_BYTES:]


def crop(pixels, box, row_shift):
    left, top, right, bottom = box
    return b"".join(pixels[WIDTH * y + left:WIDTH * y + right]
                    for y in range(top + row_shift, bottom + row_shift))


def check_capture(raw, work, mode, fixture):
    metadata, frames, palette = decode(raw)
    checks = {}
    destination = metadata["rank_before"]["destination"]
    checks["actual_hud_route"] = (all((row["stage"], row["frame"], row["mode"], row["destination"])
                                      == (i, 65, mode, destination)
                                      for i, row in enumerate(metadata.values(), start=1))
                                  and (destination == VGA if mode else destination > VGA))
    expected = replace(fixture, credit=~fixture.credit)
    checks["inputs"] = all(row[key] == getattr(expected, key) & 0xffffffff
                           for row in metadata.values()
                           for key in ("rank", "icon", "total", "lap", "best", "speed",
                                       "credit", "best_state", "nearby_state", "finish", "delta"))
    a, b = metadata["rank_before"], metadata["rank_after"]
    checks["flash_timer"] = a["flash"] == fixture.flash and b["flash"] == (
        (fixture.flash - fixture.delta) & 0xffffffff if fixture.flash > 0 else fixture.flash)
    checks["minimap_argument"] = b["minimap"] == b["track_position"] * 4
    checks["text_font_selected"] = all(
        (metadata[stage]["font"], metadata[stage]["font_width"], metadata[stage]["glyph_variant"])
        == (0x14628, 8, 0x63) for stage in ("rank_after", "speed_after"))
    checks["controlled_background"] = frames["rank_before"] == frames["speed_before"] == BACKGROUND
    diffs = {name: difference(frames[f"{name}_before"], frames[f"{name}_after"]) for name in ROUTES}
    checks["both_passes_draw"] = all(diff["pixels_changed"] > 0 for diff in diffs.values())
    checks["usable_palette"] = max(palette) <= 63 and len(set(palette)) > 4
    if checks["usable_palette"]:
        for stage in ("rank_after", "speed_after"):
            image_file(frames[stage], palette, work / f"{stage}.png")

    row_shift = 0 if mode else 2
    regions = {
        "rank": ("rank_after", (269, 6, 301, 38)),
        "icon": ("rank_after", (144, 3, 176, 35)),
        "total_clock": ("rank_after", (4, 16, 72, 25)),
        "lap_clock": ("rank_after", (4, 34, 72, 43)),
        "best_clock": ("rank_after", (4, 52, 72, 68)),
        "speed": ("speed_after", (248, 176, 296, 194)),
        "credit": ("speed_after", (44, 180, 52, 198)),
        "left_banner": ("speed_after", (0, 182, 40, 198)),
        "right_banner": ("speed_after", (280, 182, 320, 198)),
    }
    hashes = {name: sha256(crop(frames[stage], box, row_shift)).hexdigest()
              for name, (stage, box) in regions.items()}
    return checks, {"capture_sha256": sha256(raw).hexdigest(), "metadata": metadata,
                    "pixel_sha256": {name: sha256(frame).hexdigest() for name, frame in frames.items()},
                    "palette_sha256": sha256(palette).hexdigest(), "region_sha256": hashes,
                    "differences": diffs}


def compare_cases(cases):
    if not all(case["passed"] for case in cases.values()):
        return {"complete_snapshots": False}

    def same(region, *names):
        return len({cases[name]["region_sha256"][region] for name in names}) == 1

    return {
        "first_and_eighth_have_distinct_glyphs": not same("rank", "ready", "eighth"),
        "vehicle_icons_differ": not same("icon", "ready", "moving"),
        "total_clock_wraps_two_minute_digits": not same("total_clock", "clock_before", "clock_after"),
        "lap_clock_crosses_a_minute": not same("lap_clock", "clock_before", "clock_after"),
        "best_clock_crosses_a_second": not same("best_clock", "clock_before", "clock_after"),
        "best_clock_flash_gate": (same("best_clock", "clock_after", "flash_visible")
                                  and not same("best_clock", "flash_hidden", "flash_visible")),
        "speed_zero_and_moving": not same("speed", "ready", "moving"),
        "credit_digits_differ": not same("credit", "ready", "moving"),
        "nearby_drivers_draw_at_both_screen_edges": all(
            not same(region, "ready", "nearby") for region in ("left_banner", "right_banner")),
        "distance_nine_skips_left_banner_only": (same("left_banner", "ready", "too_close")
                                                and same("right_banner", "nearby", "too_close")),
        "finish_and_inhibit_suppress_driver_banners": all(
            same(region, "ready", "inhibited", "finished") for region in ("left_banner", "right_banner")),
    }


def differences(a, b):
    ma, fa, pa = decode(a)
    mb, fb, pb = decode(b)
    return {"metadata": {stage: {key: [value, mb[stage][key]] for key, value in row.items()
                                 if value != mb[stage][key]} for stage, row in ma.items()},
            "pixels": {stage: difference(fa[stage], fb[stage]) for stage in STAGES},
            "palette_matches": pa == pb}


def run_mode(game, dosbox, state, config, launcher, output, mode, candidates, selected):
    work = output / f"mode-{mode}"
    work.mkdir()
    results = {kind: {} for kind in candidates}
    pairs = {}
    for name, fixture in selected.items():
        captured = {}
        for kind, (binary, _) in candidates.items():
            directory = work / name / kind
            directory.parent.mkdir(exist_ok=True)
            run = run_case(game, dosbox, directory, binary, launcher, state, False,
                           fixture_files=((str(SETUP_CFG), config), ("RACEHUD.IN", fixture.encode())))
            path = directory / "RACEHUD.OUT"
            checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
                      "no_illegal_memory_access": not run["illegal_access"],
                      "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
                      "snapshots": path.is_file()}
            details = {}
            if path.is_file():
                raw = path.read_bytes()
                try:
                    observed, details = check_capture(raw, directory, mode, fixture)
                    checks.update(observed)
                    captured[kind] = raw
                except ValueError as error:
                    checks["valid_snapshots"] = False
                    details["capture_error"] = str(error)
            results[kind][name] = {**run, **details, "checks": checks, "passed": all(checks.values())}
        equal = len(captured) == 2 and captured["le"] == captured["c"]
        passed = equal and all(cases[name]["passed"] for cases in results.values())
        pairs[name] = {"equal": equal, "passed": passed}
        if len(captured) == 2 and not equal:
            pairs[name]["differences"] = differences(captured["le"], captured["c"])
        print(f"mode {mode}, {name}: {'pass' if passed else 'fail'}", flush=True)

    coverage = {kind: compare_cases(cases) if selected == CASES else {} for kind, cases in results.items()}
    return {"setup_cfg_sha256": sha256(config).hexdigest(), "cases": results,
            "comparison": pairs, "coverage": coverage,
            "passed": all(row["passed"] for row in pairs.values())
            and all(all(checks.values()) for checks in coverage.values())}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--case", choices=CASES, action="append", help="run only the selected fixture(s)")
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

    candidates, hashes = {}, {}
    selected = CASES if not args.case else {name: CASES[name] for name in args.case}
    for kind, builder in (("le", build_lap), ("c", build_race)):
        directory = output / kind
        road = builder(original, directory / "build")
        candidates[kind] = build_probe(road, directory)
        hashes[kind] = digest(road)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    results = {}
    for mode in (0, 1):
        config = cfg[:59] + bytes([mode]) + cfg[60:]
        results[mode] = run_mode(game, dosbox, state, config, launcher, output, mode, candidates, selected)

    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "road_sha256": hashes,
              "fixtures": {kind: patch for kind, (_, patch) in candidates.items()},
              "inputs": {name: vars(fixture) for name, fixture in selected.items()},
              "modes": results, "passed": all(result["passed"] for result in results.values())}
    path = output / "hud-race-draw-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD race HUD DOSBox checks failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
