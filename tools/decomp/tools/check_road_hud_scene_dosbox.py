#!/usr/bin/env python3
"""Compare ROAD's C minimap and notice queue with LE at their DOSBox call sites."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_hud_race import build as build_race
from build_road_hud_scene import MINIMAP_CALLS, NOTICE_CALLS, build as build_scene
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import PALETTE_BYTES, PIXELS, VGA, WIDTH, difference, image_file
from le_image import load_le

STAGES = ("map_before", "map_after", "notices_before", "notices_after")
FIELDS = ("stage", "edi", "esi", "ebp", "esp", "ebx", "edx", "ecx", "eax",
          "frame", "mode", "data_base", "destination", "font", "font_width", "glyph_variant",
          "queue_size", "minimap", "track_position", "human_mask",
          *(f"distance{i}" for i in range(8)), *(f"notice{i}" for i in range(4)))
HEADER = struct.Struct("<32I")
SNAPSHOT_BYTES = HEADER.size + PIXELS
BACKGROUND = bytes.fromhex("c33ca55a") * (PIXELS // 4)
MAP_X, MAP_Y = 224, 60
SPREAD = tuple(index * 64 for index in (0, 31, 52, 74, 91, 111, 132, 149))
SHIFT = tuple(index * 64 for index in (10, 40, 63, 170, 181, 193, 206, 254))
BETWEEN = (-1, *(distance + 63 for distance in SPREAD[1:]))
COUNTDOWN = (0x5a085, 0x5a090, 0x5a09b, 0x5a0a6)
LAP, WAIT = 0x496f8, 0x49708
WIN, PODIUM, LOSS = 0x5a0e2, 0x5a0f1, 0x5a102
FONTS = {0: (0x174bc, 16, 0x2b), 1: (0x14628, 8, 0x63), 2: (0x1b938, 32, 0x16)}
CASES = {
    "empty": (SPREAD, ()),
    "positions_shifted": (SHIFT, ()),
    "positions_overlap": ((0,) * 8, ()),
    "countdown_one": (BETWEEN, COUNTDOWN[:1]),
    "countdown_two": (SPREAD, COUNTDOWN[1:2]),
    "countdown_three": (SPREAD, COUNTDOWN[2:3]),
    "countdown_go": (SPREAD, COUNTDOWN[3:]),
    "lap_and_wait": (SPREAD, (LAP, WAIT)),
    "win": (SPREAD, (WIN,)),
    "podium": (SPREAD, (PODIUM,)),
    "loss": (SPREAD, (LOSS,)),
    "win_then_loss": (SPREAD, (WIN, LOSS)),
    "loss_then_win": (SPREAD, (LOSS, WIN)),
}


def build_probe(road, output):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    targets, routes = {}, []
    for name, (site, _) in (("map", MINIMAP_CALLS[0]), ("notice", NOTICE_CALLS[0])):
        call = layout.image[site:site + 5]
        target = site + 5 + int.from_bytes(call[1:], "little", signed=True)
        if call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
            raise ValueError(f"Expected an internal {name} CALL at LE {site:#x}")
        targets[f"{name}_entry"] = target
        routes.append((site, call.hex(), "observe_map" if name == "map" else "observe_notices"))
    payload, symbols = assemble("road_hud_scene_probe.S", "hud-scene-probe", output,
                                layout.file_backed_bytes + padding, targets)
    hooks = []
    for site, before, label in routes:
        at = layout.data_file_offset + site
        dest = len(source) + padding + symbols[label]
        hooks.append((at, before, branch(b"\xe8", at, dest)))
    patched, edits = patch_road(source, layout, hooks)
    binary, extension = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "edits": edits,
                    "targets": {name: hex(address) for name, address in targets.items()}}


def decode(raw):
    if len(raw) != len(STAGES) * SNAPSHOT_BYTES + PALETTE_BYTES:
        raise ValueError(f"Unexpected {len(raw)} bytes in map and notice snapshots")
    metadata, frames = {}, {}
    for i, stage in enumerate(STAGES):
        offset = i * SNAPSHOT_BYTES
        metadata[stage] = dict(zip(FIELDS, HEADER.unpack_from(raw, offset)))
        frames[stage] = raw[offset + HEADER.size:offset + SNAPSHOT_BYTES]
    return metadata, frames, raw[-PALETTE_BYTES:]


def marker_points(positions, mode, distances):
    points = []
    for distance in distances:
        # x86 idiv truncates toward zero, including the -1 fixture.
        index = distance // 64 if distance >= 0 else -(-distance // 64)
        x, y = positions[2 * index:2 * index + 2]
        points.append((MAP_X + x, MAP_Y + y + (0 if mode else 2)))
    return points


def local_pixels(pixels, point):
    x, y = point
    return b"".join(pixels[WIDTH * row + x - 2:WIDTH * row + x + 6]
                    for row in range(y - 2, y + 6))


def check_capture(raw, work, mode, fixture, positions, reference):
    metadata, frames, palette = decode(raw)
    distances, queue = fixture
    a, b, c, d = (metadata[stage] for stage in STAGES)
    destination = a["destination"]
    points = marker_points(positions, mode, distances)
    human_x, human_y = points[0]
    pointer = a["destination"] - a["data_base"] + (human_y - (0 if mode else 2)) * WIDTH + human_x
    reads = tuple(distance & 0xffffffff for distance in distances)
    checks = {
        "actual_hud_route": (all((row["stage"], row["frame"], row["mode"], row["destination"])
                                 == (i, 65, mode, destination)
                                 for i, row in enumerate(metadata.values(), start=1))
                             and (destination == VGA if mode else destination > VGA)),
        "distances_and_human_slot": all(row["human_mask"] == 1 and
                                         tuple(row[f"distance{i}"] for i in range(8)) == reads
                                         for row in metadata.values()),
        "queue_consumed_once": ([row["queue_size"] for row in metadata.values()] == [len(queue)] * 3 + [0]
                                and all(tuple(row[f"notice{i}"] for i in range(len(queue))) == queue
                                        for row in (a, b, c))),
        "minimap_registers": (b["minimap"] == b["track_position"] * 4 == b["edx"]
                              and b["ebp"] == pointer and b["edi"] == pointer - 2 * WIDTH - 2
                              and b["ecx"] == 0 and b["eax"] == 0x20000000),
        "controlled_background": frames["map_before"] == frames["notices_before"] == BACKGROUND,
        "usable_palette": max(palette) <= 63 and len(set(palette)) > 4,
    }
    diff = {name: difference(frames[f"{name}_before"], frames[f"{name}_after"]) for name in ("map", "notices")}
    checks["visible_track_outline"] = diff["map"]["pixels_changed"] > 400
    checks["expected_notice_pixels"] = bool(queue) == (diff["notices"]["pixels_changed"] > 0)
    if queue:
        style = int.from_bytes(reference[queue[-1]:queue[-1] + 2], "little")
        checks["last_notice_font"] = (d["font"], d["font_width"], d["glyph_variant"]) == FONTS[style]
        checks["notice_return"] = (d["eax"] == d["esi"] - 4 * len(queue) - 0x4a18d + queue[-1] + 6
                                   and d["ecx"] == 0)
    else:
        checks["empty_preserves_font"] = all(c[key] == d[key] for key in ("font", "font_width", "glyph_variant"))
    if checks["usable_palette"]:
        for stage in ("map_after", "notices_after"):
            image_file(frames[stage], palette, work / f"{stage}.png")
    return checks, {"metadata": metadata, "difference": diff, "marker_centres": points,
                    "capture_sha256": sha256(raw).hexdigest(),
                    "pixel_sha256": {name: sha256(frame).hexdigest() for name, frame in frames.items()}}


def coverage(captures, mode, positions):
    if set(captures) != set(CASES):
        return {"all_fixture_captures": False}
    decoded = {name: decode(raw)[1] for name, raw in captures.items()}
    maps = {name: frames["map_after"] for name, frames in decoded.items()}
    notices = {name: frames["notices_after"] for name, frames in decoded.items()}
    old = marker_points(positions, mode, SPREAD)
    new = marker_points(positions, mode, SHIFT)
    affected = {WIDTH * row + col for x, y in old + new
                for row in range(y - 2, y + 6) for col in range(x - 2, x + 6)}
    changed = {i for i, (a, b) in enumerate(zip(maps["empty"], maps["positions_shifted"])) if a != b}
    player_box = local_pixels(maps["empty"], old[0])
    return {
        "eight_old_and_eight_new_marker_regions_changed": all(
            local_pixels(maps["empty"], point) != local_pixels(maps["positions_shifted"], point) for point in old + new),
        "outline_pixels_away_from_moving_dots_unchanged": bool(changed) and changed <= affected,
        "distance_fraction_truncation": maps["empty"] == maps["countdown_one"],
        "player_marker_drawn_last": player_box == local_pixels(maps["positions_overlap"], old[0]),
        "four_countdown_frames_differ": len({notices[key] for key in CASES if key.startswith("countdown")}) == 4,
        "three_race_results_differ": len({notices[key] for key in ("win", "podium", "loss")}) == 3,
        "overlapping_notices_follow_queue_order": notices["win_then_loss"] != notices["loss_then_win"],
    }


def mismatch(a, b):
    ma, fa, pa = decode(a)
    mb, fb, pb = decode(b)
    return {"register_and_state": {name: {k: [v, mb[name][k]] for k, v in ma[name].items()
                                         if v != mb[name][k]} for name in STAGES},
            "pixels": {name: difference(fa[name], fb[name]) for name in STAGES},
            "palette_matches": pa == pb}


def run_mode(game, dosbox, output, mode, state, config, launcher, variants, chosen, positions, reference):
    work = output / f"mode-{mode}"
    work.mkdir()
    pairs, observations = {}, {"le": {}, "c": {}}
    all_captures = {"le": {}, "c": {}}
    for name, (distances, queue) in chosen.items():
        fixture = struct.pack("<8i5I", *distances, len(queue), *queue, *([0] * (4 - len(queue))))
        for kind, (binary, _) in variants.items():
            target = work / name / kind
            target.parent.mkdir(exist_ok=True)
            run = run_case(game, dosbox, target, binary, launcher, state, False,
                           fixture_files=((str(SETUP_CFG), config), ("SCENEHUD.IN", fixture)))
            path = target / "SCENEHUD.OUT"
            checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
                      "no_illegal_memory_access": not run["illegal_access"],
                      "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
                      "capture": path.is_file()}
            details = {}
            if path.is_file():
                raw = path.read_bytes()
                try:
                    observed, details = check_capture(raw, target, mode, (distances, queue), positions, reference)
                    all_captures[kind][name] = raw
                    checks.update(observed)
                except ValueError as error:
                    details["capture_error"] = str(error)
                    checks["valid_capture"] = False
            observations[kind][name] = {**run, **details, "checks": checks, "passed": all(checks.values())}
        a, b = (all_captures[kind].get(name) for kind in ("le", "c"))
        equal = a is not None and a == b
        passed = equal and all(cases[name]["passed"] for cases in observations.values())
        pairs[name] = {"equal": equal, "passed": passed}
        if not equal and a is not None and b is not None:
            pairs[name]["mismatch"] = mismatch(a, b)
        print(f"mode {mode}, {name}: {'pass' if passed else 'fail'}", flush=True)
    combined = {kind: coverage(captures, mode, positions) if chosen == CASES else {}
                for kind, captures in all_captures.items()}
    return {"cases": observations, "pairs": pairs, "coverage": combined,
            "passed": all(pair["passed"] for pair in pairs.values())
            and all(all(checks.values()) for checks in combined.values())}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--case", action="append", choices=CASES, help="run only the selected fixture(s)")
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    reference = load_le(original.read_bytes()).image
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected a valid Scotland state captured from RALLY")
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[0] != 0x0b:
        raise ValueError("Expected prepared 68-byte SETUP.CFG")
    asset_dir = game / "wrf/MAP"
    positions = (asset_dir / "LEVEL00.POS").read_bytes()
    outline = (asset_dir / "LEVEL00.COD").read_bytes()
    chosen = CASES if not args.case else {name: CASES[name] for name in args.case}
    variants, hashes = {}, {}
    for kind, builder in (("le", build_race), ("c", build_scene)):
        work = output / kind
        road = builder(original, work / "build")
        variants[kind] = build_probe(road, work)
        hashes[kind] = digest(road)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    modes = {}
    for mode in (0, 1):
        cfg = config[:59] + bytes([mode]) + config[60:]
        modes[mode] = run_mode(game, dosbox, output, mode, state, cfg, launcher,
                               variants, chosen, positions, reference)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "road_sha256": hashes,
              "assets": {"LEVEL00.COD": sha256(outline).hexdigest(), "LEVEL00.POS": sha256(positions).hexdigest()},
              "fixtures": {kind: details for kind, (_, details) in variants.items()},
              "inputs": chosen, "modes": modes, "passed": all(row["passed"] for row in modes.values())}
    path = output / "hud-scene-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD minimap and notice DOSBox checks failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
