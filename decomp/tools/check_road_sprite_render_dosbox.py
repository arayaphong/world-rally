#!/usr/bin/env python3
"""Compare ROAD's three sprite-list producers, both passes and occlusion in DOSBox."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_ground_render import build as build_ground
from build_road_sprite_render import build as build_sprites
from check_boink_dosbox_handoff import digest
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, run_case
from check_road_render_dosbox import (DRAW_CLASSES, HEADER, PALETTE_BYTES, PIXELS, SAMPLER_BYTES,
                                    STAGES, build_probe, difference, image_file)

START_FRAME, READY_FRAME = 0, 64
RECORD = struct.Struct("<Hhhh")
SECTION = struct.Struct("<IIi")
DRAW = struct.Struct("<HHHhhh")
PASS_PIXELS = ("sky", "first_sprites", "silhouette", "second_sprites")
SEED = bytes.fromhex("c33ca55a") * (PIXELS // 4)
CASES = {
    "scotland": None,
    "moving_merge": None,
    "both": 0,
    "cars_only": 1,
    "objects_only": 2,
}


def decode_trace(raw):
    offset = 0
    lists, camera = [], []
    for expected in (1, 2, 3):
        stage, count, height = SECTION.unpack_from(raw, offset)
        if stage != expected or count > 1536:
            raise ValueError(f"Unexpected draw list at {offset}")
        offset += SECTION.size
        end = offset + count * RECORD.size
        entries = tuple(RECORD.iter_unpack(raw[offset:end]))
        if len(entries) != count:
            raise ValueError("Truncated draw-list records")
        lists.append(entries)
        camera.append(height)
        offset = end
    stage, count, _ = SECTION.unpack_from(raw, offset)
    if stage != 4 or len(raw) != offset + SECTION.size + count * DRAW.size:
        raise ValueError("Unexpected leaf trace length")
    calls = {0x7c: [], 0x7f: []}
    for variant, layer, *record in DRAW.iter_unpack(raw[offset + SECTION.size:]):
        if layer not in calls or variant >= len(DRAW_CLASSES):
            raise ValueError(f"Unexpected sprite leaf {layer:#x}/{variant}")
        calls[layer].append((variant, *record))
    return lists, camera, calls


def decode_frames(raw, mode, frame):
    stages = STAGES[:5]
    end = len(stages) * (HEADER.size + PIXELS)
    if len(raw) != end + PALETTE_BYTES + SAMPLER_BYTES:
        raise ValueError("Unexpected render snapshot length")
    palette = raw[end:end + PALETTE_BYTES]
    if max(palette) > 63 or len(set(palette)) < 5:
        raise ValueError("Invalid DAC palette")
    images = {}
    for i, stage in enumerate(stages):
        offset = i * (HEADER.size + PIXELS)
        if HEADER.unpack_from(raw, offset)[:3] != (i + 1, frame, mode):
            raise ValueError(f"Misordered render snapshot {stage}")
        if stage in PASS_PIXELS:
            images[stage] = raw[offset + HEADER.size:offset + HEADER.size + PIXELS]
    return images, palette


def drawn_class(id):
    if id < 0x20 or id >= 0x8000:
        return 0
    if id >= 0x1000:
        return 1
    return 2 if id < 0xc0 else 3


def fixture_entries(entries, fixture):
    if fixture == 1:
        return [row for row in entries if 0x20 <= row[0] < 0x1000]
    if fixture == 2:
        return [row for row in entries if not 0x20 <= row[0] < 0x1000]
    return entries


def check_capture(trace, capture, mode, frame, name, fixture, output):
    lists, camera, calls = decode_trace(trace)
    images, palette = decode_frames(capture, mode, frame)
    target = fixture_entries(lists[-1], fixture)
    height = camera[-1]
    entries = [(drawn_class(id), id, x, y, depth) for id, x, y, depth in reversed(target)]
    expected_far = [entry for entry in entries if entry[3] >= height]
    expected_near = [entry for entry in entries if entry[3] <= height]
    passes = {
        "far": difference(images["sky"], images["first_sprites"]),
        "near": difference(images["silhouette"], images["second_sprites"]),
    }
    checks = {
        "stationary_records": bool(lists[0]) and all(54 <= record[3] < 2624 for record in lists[0]),
        "producer_counts": len(lists[0]) <= len(lists[1]) <= len(lists[2]) and len(set(camera)) == 1,
        "leaf_order": calls[0x7c] == expected_far and calls[0x7f] == expected_near,
    }
    if fixture is None:
        checks["natural_draws_objects_and_cars"] = (passes["near"]["pixels_changed"] > 0 and
                                                   {row[0] for row in expected_near} >= {0, 2})
    else:
        checks["controlled_pixels"] = images["sky"] == images["silhouette"] == SEED
        checks["near_pass_draws"] = passes["near"]["pixels_changed"] > 0
        if name == "both":
            bounds = passes["near"]["bounds_xyxy"]
            checks["horizontal_clipping"] = bool(bounds and bounds[0] == 0 and bounds[2] == 319)
    if name == "moving_merge":
        target_depth = next(record[3] for record in lists[1] if 0x20 <= record[0] < 0xc0)
        added = list((Counter(lists[2]) - Counter(lists[1])).elements())
        equal = [record for record in lists[2] if record[3] == target_depth]
        checks["moving_merge_matches_car_depth"] = (len(added) == 2 and all(record[0] == 1 for record in added)
                                                    and sorted(record[3] for record in added)
                                                    == [target_depth - 1, target_depth])
        checks["moving_entry_follows_equal_depth"] = bool(equal and equal[-1] in added)
    for stage, pixels in images.items():
        image_file(pixels, palette, output / f"{stage}.png")
    return checks, {
        "list_counts": dict(zip(("stationary", "with_cars", "with_moving"), map(len, lists))),
        "camera_height": camera[-1], "trace_sha256": sha256(trace).hexdigest(),
        "passes": passes,
        "calls": {hex(layer): dict(Counter(DRAW_CLASSES[row[0]] for row in sequence))
                  for layer, sequence in calls.items()},
        "frame_sha256": {stage: sha256(pixels).hexdigest() for stage, pixels in images.items()},
        "palette_sha256": sha256(palette).hexdigest(),
    }, (trace, images, palette)


def check_overlap(images):
    report = {}
    for stage in ("first_sprites", "second_sprites"):
        car = images["cars_only"][stage]
        scenery = images["objects_only"][stage]
        combined = images["both"][stage]
        overlap, car_visible, scenery_visible = 0, 0, 0
        for seed, a, b, result in zip(SEED, car, scenery, combined):
            if a != seed and b != seed and a != b:
                overlap += 1
                car_visible += result == a
                scenery_visible += result == b
        report[stage] = {"competing_pixels": overlap, "cars_cover_scenery": car_visible,
                         "scenery_covers_cars": scenery_visible}
    return report


def run_pair(game, dosbox, output, launcher, state, config, mode, frame, name, fixture, variants):
    output.mkdir()
    inputs = ((str(SETUP_CFG), config),)
    if fixture is not None:
        inputs += (("SPRLIST.IN", bytes([fixture])),)
    details, samples = {}, {}
    for kind, binary in variants.items():
        work = output / kind
        result = run_case(game, dosbox, work, binary, launcher, state, False, fixture_files=inputs)
        trace, frames = work / "SPRITES.OUT", work / "RENDER.OUT"
        checks = {"exit": result["dosbox_exit"] == result["dos_child_exit"] == 0,
                  "no_illegal_access": not result["illegal_access"],
                  "capture": trace.is_file() and frames.is_file(),
                  "expected_binary": result["road_sha256"] == sha256(binary).hexdigest()}
        data = {}
        if checks["capture"]:
            try:
                extra, data, sample = check_capture(trace.read_bytes(), frames.read_bytes(), mode, frame,
                                                     name, fixture, work)
                checks.update(extra)
                samples[kind] = sample
            except (ValueError, struct.error) as error:
                checks["decode"] = False
                data["capture_error"] = str(error)
        details[kind] = {**result, **data, "checks": checks, "passed": all(checks.values())}
    exact = len(samples) == 2 and samples["c"] == samples["le"]
    comparison = {}
    if len(samples) == 2 and not exact:
        comparison = {"trace_equal": samples["c"][0] == samples["le"][0],
                      "palette_equal": samples["c"][2] == samples["le"][2],
                      "pixel_differences": {stage: difference(samples["c"][1][stage], samples["le"][1][stage])
                                            for stage in PASS_PIXELS}}
    passed = exact and all(run["passed"] for run in details.values())
    return {"equal": exact, "passes": details, "comparison": comparison, "passed": passed}, samples


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--mode", type=int, choices=range(4), default=0)
    parser.add_argument("--case", action="append", choices=CASES)
    parser.add_argument("--ready-frame", type=int, default=READY_FRAME)
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the valid Scotland handoff")
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[0] != 0x0b:
        raise ValueError("Expected the prepared 68-byte SETUP.CFG")
    config = config[:59] + bytes([args.mode]) + config[60:]
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    names = args.case or list(CASES)
    programs, hashes, instrumentation = {}, {}, {}
    categories = {name: "moving" if name == "moving_merge" else
                  "normal" if CASES[name] is None else "fixture" for name in names}
    frames = {"normal": START_FRAME, "moving": START_FRAME, "fixture": args.ready_frame}
    for kind, builder in (("le", build_ground), ("c", build_sprites)):
        work = output / kind
        road = builder(original, work / "build")
        hashes[kind] = digest(road)
        programs[kind], instrumentation[kind] = {}, {}
        for category in sorted(set(categories.values())):
            target = work / category
            target.mkdir()
            programs[kind][category], instrumentation[kind][category] = build_probe(
                road, target, frames[category], trace_sprites=True, sprite_fixture=category == "fixture",
                moving_fixture=category == "moving")

    results, images = {}, {"le": {}, "c": {}}
    for name in names:
        fixture = CASES[name]
        binaries = {kind: variants[categories[name]] for kind, variants in programs.items()}
        result, samples = run_pair(game, dosbox, output / name, launcher, state, config, args.mode,
                                   frames[categories[name]], name, fixture, binaries)
        results[name] = result
        for kind, (_, pixels, _) in samples.items():
            images[kind][name] = pixels
        print(f"{name}: {'pass' if result['passed'] else 'fail'}", flush=True)
    overlap = {kind: check_overlap(pixels) for kind, pixels in images.items()
               if {"cars_only", "objects_only", "both"} <= pixels.keys()}
    passed = (all(row["passed"] for row in results.values()) and
              all(case["second_sprites"]["cars_cover_scenery"] > 0 for case in overlap.values()))
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "mode": args.mode, "frames": {name: frames[category] for name, category in categories.items()},
              "road_sha256": hashes, "fixtures": {name: CASES[name] for name in names},
              "instrumentation": instrumentation, "cases": results, "overlap": overlap, "passed": passed}
    path = output / "sprite-render-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not passed:
        raise SystemExit(f"ROAD sprite comparison failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
