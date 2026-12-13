#!/usr/bin/env python3
"""Trace ROAD's RAM layers, HUD passes, and final VGA image in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from PIL import Image

from build_rally import build
from build_road_palette import build as build_road
from build_road_present import HUD_SITES, LE_PRESENTER, PRESENT_CALL, direct_call
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from le_image import load_le

HOOKS = {
    0x64683: ("e8a150feff", "render_present", "scene_present"),
    0x646f5: ("e8cab7fcff", "render_sky", "scene_sky"),
    0x64701: ("e810050000", "render_far_sprites", "scene_sprites"),
    0x64706: ("e839eefeff", "render_road", "scene_road"),
    0x6470b: ("e88013feff", "render_silhouette", "scene_silhouette"),
    0x64717: ("e8fa040000", "render_near_sprites", "scene_sprites"),
    0x6471c: ("e827000000", "render_impact", "scene_impact"),
    0x64721: ("e8e1fafbff", "render_driver", "scene_driver"),
    0x4981e: ("e85e000000", "render_rank", "scene_rank"),
    0x49823: ("e8a1050000", "render_lap", "scene_lap"),
    0x49828: ("e8a5060000", "render_speed", "scene_speed"),
    0x4892d: ("e84f0f0000", "render_rank", "scene_rank"),
    0x48964: ("e860140000", "render_lap", "scene_lap"),
    0x4899d: ("e830150000", "render_speed", "scene_speed"),
}
SPRITE_LEAVES = {
    0x344e2: ("66ad9869c020050000", "count_object", "resume_object"),
    0x28bf9: ("66ad982d00100000", "count_wall", "resume_wall"),
    0x435f2: ("0fb70683e82083f835", "count_car", "resume_car"),
    0x46e2a: ("0fb7063da6020000", "count_hero", "resume_hero"),
}
SPRITE_PREPARATION = {
    0x646d2: ("observe_stationary", "scene_stationary"),
    0x646d7: ("observe_cars", "scene_cars"),
    0x646dc: ("observe_moving", "scene_moving"),
}
STAGES = ("sky", "first_sprites", "road", "silhouette", "second_sprites", "impact", "driver",
          "before_present", "before_rank_hud", "rank_time_hud", "before_lap_hud", "lap_map_hud",
          "before_speed_hud", "speed_credits_hud", "vga")
HUD_DRAWS = ("rank_time_hud", "lap_map_hud", "speed_credits_hud")
FRAMES = (64, 292)
WIDTH, HEIGHT = 320, 200
PIXELS = WIDTH * HEIGHT
HEADER = struct.Struct("<4Ii8I8I")
DRAW_CLASSES = ("object", "wall", "car", "hero_or_effect")
PALETTE_BYTES = 768
SAMPLER_BYTES = 128
PRESENT_STATE = struct.Struct("<iIIIII")
VGA = 0xa0000


def build_probe(road, output, frame, *, trace_sprites=False, sprite_fixture=False, moving_fixture=False,
                angle=None, blank=None):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    targets = {}
    routes = []
    hooks = dict(HOOKS)
    _, presenter = direct_call(layout, PRESENT_CALL)
    sampled_in_c = presenter != LE_PRESENTER
    if sampled_in_c:
        info = json.loads((road.parent / "patch.json").read_text())
        if info["road_sha256"] != sha256(source).hexdigest() or int(info["symbols"]["road_present_abi"], 16) != presenter:
            raise ValueError("The C presenter requires the patch.json from the same ROAD build")
        for name, sites in HUD_SITES.items():
            if angle is None and blank is None:
                for site in sites:
                    del hooks[site]
            hooks[int(info["hud_calls"][name], 16)] = (None, f"render_{name}", f"scene_{name}")
    if trace_sprites:
        hooks.update((site, (None, label, routine)) for site, (label, routine) in SPRITE_PREPARATION.items())
    for site, (before, label, routine) in hooks.items():
        if before is None or routine in ("scene_present", "scene_sky", "scene_road", "scene_sprites",
                                         "scene_silhouette", "scene_impact", "scene_driver", "scene_rank",
                                         "scene_lap", "scene_speed"):
            # Follow the renderer calls in the selected ROAD build.
            before = layout.image[site:site + 5].hex()
        call = bytes.fromhex(before)
        target = site + len(call) + int.from_bytes(call[1:], "little", signed=True)
        if call[0] != 0xe8 or not 0 <= target < layout.file_backed_bytes:
            raise ValueError(f"Unexpected renderer CALL for {routine} at {site:#x}")
        if targets.setdefault(routine, target) != target:
            raise ValueError(f"Conflicting original targets for {routine}")
        routes.append((site, before, label))
    for site, (before, _, resume) in SPRITE_LEAVES.items():
        targets[resume] = site + len(bytes.fromhex(before))
    defines = [f"CAPTURE_FRAME={frame}"]
    if trace_sprites:
        defines.append("TRACE_SPRITES=1")
    if sprite_fixture:
        defines.append("SPRITE_FIXTURE=1")
    if moving_fixture:
        defines.append("MOVING_FIXTURE=1")
    if angle is not None or blank is not None:
        defines.append("TRACE_PRESENT=1")
        targets["warmup_presenter"] = LE_PRESENTER
    if angle is not None:
        defines.append(f"PRESENT_ANGLE={angle * 32768}")
    if blank is not None:
        defines.append(f"PRESENT_BLANK={blank}")
    payload, symbols = assemble("road_render_probe.S", f"render-probe-{frame}", output,
                                layout.file_backed_bytes + padding, targets, defines=defines)
    entries = []
    for site, before, label in routes:
        address = layout.data_file_offset + site
        dest = len(source) + padding + symbols[label]
        entries.append((address, before, branch(b"\xe8", address, dest)))
    for site, (before, label, _) in SPRITE_LEAVES.items():
        address = layout.data_file_offset + site
        dest = len(source) + padding + symbols[label]
        jump = branch(b"\xe9", address, dest) + "90" * (len(bytes.fromhex(before)) - 5)
        entries.append((address, before, jump))
    patched, edits = patch_road(source, layout, entries)
    binary, report = append_payload(patched, bytes(padding) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": report, "edits": edits, "sampled_in_c": sampled_in_c,
                    "targets": {name: hex(address) for name, address in targets.items()}}


def difference(before, after):
    count = 0
    left, top, right, bottom = WIDTH, HEIGHT, -1, -1
    for i, (a, b) in enumerate(zip(before, after)):
        if a == b:
            continue
        count += 1
        y, x = divmod(i, WIDTH)
        left, top = min(left, x), min(top, y)
        right, bottom = max(right, x), max(bottom, y)
    return {"pixels_changed": count, "bounds_xyxy": [left, top, right, bottom] if count else None}


def image_file(pixels, palette, path):
    rgb = bytes((value << 2) | (value >> 4) for value in palette)
    image = Image.frombytes("P", (WIDTH, HEIGHT), pixels)
    image.putpalette(rgb)
    image.save(path)
    return sha256(image.convert("RGB").tobytes()).hexdigest()


def parse(raw, mode, frame, frame_dir, original_sampler, *, sampled_in_c=False, angle=None, blank=None):
    offset = 0
    images, metadata = {}, {}
    for stage, name in enumerate(STAGES, start=1):
        values = HEADER.unpack_from(raw, offset)
        stage_id, tick, option, address, countdown, lap, speed, rank, stage_blank, sprites, text, impact, driver = values[:13]
        if (stage_id, tick, option) != (stage, frame + (stage >= 8), mode):
            raise ValueError(f"Unexpected render record at {offset}: {values[:4]}")
        first = offset + HEADER.size
        pixels = raw[first:first + PIXELS]
        if len(pixels) != PIXELS:
            raise ValueError(f"Truncated render pixels at {offset}")
        offset = first + PIXELS
        images[name] = pixels
        metadata[name] = {"scene_frame": tick, "physical_address": hex(address), "countdown": countdown,
                          "lap": lap, "speed": speed, "rank": rank, "blank_dwords": stage_blank,
                          "sprite_entries": sprites, "queued_text": text, "impact_frame": hex(impact),
                          "driver_frame": hex(driver), "pixel_sha256": sha256(pixels).hexdigest()}
        if name in ("first_sprites", "second_sprites"):
            count_offset = 13 if name == "first_sprites" else 17
            metadata[name]["calls"] = dict(zip(DRAW_CLASSES, values[count_offset:count_offset + 4]))

    palette = raw[offset:offset + PALETTE_BYTES]
    offset += PALETTE_BYTES
    sampler = raw[offset:offset + SAMPLER_BYTES]
    offset += SAMPLER_BYTES
    if len(sampler) != SAMPLER_BYTES or len(palette) != PALETTE_BYTES or max(palette) > 63:
        raise ValueError(f"Invalid palette or sampler for frame {frame}")
    for name, before in zip(STAGES[1:], STAGES):
        metadata[name]["previous_stage"] = difference(images[before], images[name])

    back = metadata["before_present"]["physical_address"]
    hud = [metadata[name]["physical_address"] for name in STAGES[8:-1]]
    vga = images["vga"]
    hud_final = images["speed_credits_hud"]
    blank_bytes = 4 * metadata["vga"]["blank_dwords"]
    if blank_bytes > 198 * WIDTH:
        raise ValueError(f"Invalid VGA blanking count for frame {frame}")
    copy_rows = hud_final[WIDTH + blank_bytes:199 * WIDTH] + bytes(blank_bytes)
    generated_sampler = sampler != original_sampler
    checks = {
        "same_back_buffer_before_present": (images["before_present"] == images["driver"]
                                            and all(metadata[name]["physical_address"] == back for name in STAGES[:7])),
        "hud_draws_to_expected_buffer": set(hud) == {hex(VGA) if mode else back},
        "vga_destination": metadata["vga"]["physical_address"] == hex(VGA),
        "drawn_road_and_sprites": (metadata["road"]["previous_stage"]["pixels_changed"] > 1000
                                   and metadata["second_sprites"]["previous_stage"]["pixels_changed"] > 0
                                   and metadata["second_sprites"]["calls"]["car"] > 0),
        "hud_draws_change_pixels": all(metadata[name]["previous_stage"]["pixels_changed"] > 0
                                      for name in HUD_DRAWS),
        "usable_palette": len(set(palette)) > 4 and max(palette) > 0,
    }
    presentation = {}
    sampler_before = original_sampler
    if angle is not None or blank is not None:
        values = PRESENT_STATE.unpack_from(raw, offset)
        names = ("angle", "shift_ticks", "signal_ticks", "restored_buffer", "present_count", "shift_cursor")
        presentation.update(zip(names, values))
        offset += PRESENT_STATE.size
        sampler_before = raw[offset:offset + SAMPLER_BYTES]
        offset += SAMPLER_BYTES
        checks["back_buffer_restored"] = hex(presentation["restored_buffer"]) == back
        checks["presentation_ticks"] = presentation["shift_ticks"] == 0 and presentation["signal_ticks"] == 1
    sampled_frame = sampler == sampler_before if sampled_in_c else generated_sampler
    checks["copy_or_sample_frame"] = (vga[WIDTH:199 * WIDTH] == copy_rows if mode == 0
                                     else sampled_frame and vga != images["before_present"])
    if angle is not None:
        checks["angle"] = presentation["angle"] == min(max(angle, -3 * mode), 3 * mode)
    if blank is not None:
        checks["blank_dwords"] = blank_bytes == 4 * blank
        checks["copy_borders_preserved"] = vga[:WIDTH] == vga[-WIDTH:] == b"\x5a" * WIDTH
    if offset != len(raw):
        raise ValueError(f"Unexpected {len(raw) - offset} trailing bytes")
    (frame_dir / "palette.bin").write_bytes(palette)
    (frame_dir / "sampler.bin").write_bytes(sampler)
    for stage in STAGES:
        metadata[stage]["rgb_sha256"] = image_file(images[stage], palette, frame_dir / f"{stage}.png")
    return {"scene_frame": frame, "shown_at_scene_frame": frame + 1,
            "palette_sha256": sha256(palette).hexdigest(), "sampler_sha256": sha256(sampler).hexdigest(),
            "sampler_differs_from_disk": generated_sampler, "sampler_same_as_before": sampler == sampler_before,
            "presentation": presentation,
            "checks": checks, "stages": metadata}


def check_frame(game, dosbox, work, probe, launcher, state, cfg, mode, frame, original_sampler,
                *, angle=None, blank=None):
    binary, patch = probe
    config = cfg[:59] + bytes([mode]) + cfg[60:]
    run = run_case(game, dosbox, work, binary, launcher, state, False,
                   fixture_files=((str(SETUP_CFG), config),))
    capture = work / "RENDER.OUT"
    details = {}
    if capture.is_file():
        raw = capture.read_bytes()
        details = {"capture_bytes": len(raw), "capture_sha256": sha256(raw).hexdigest()}
        try:
            details.update(parse(raw, mode, frame, work, original_sampler, sampled_in_c=patch["sampled_in_c"],
                                 angle=angle, blank=blank))
        except (ValueError, struct.error) as error:
            details["capture_error"] = str(error)
    checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
              "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
              "no_illegal_memory_access": not run["illegal_access"],
              "render_stages": all(details.get("checks", {}).values()) and "stages" in details}
    return {**run, **details, "execution_checks": checks, "passed": all(checks.values())}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--road", type=Path, help="use a specified integrated ROAD build")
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
    road = args.road.resolve() if args.road else build_road(original, output / "build")
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    probes = {frame: build_probe(road, output, frame) for frame in FRAMES}
    image = load_le(original.read_bytes()).image
    sampler = image[0x48a10:0x48a10 + SAMPLER_BYTES]
    results = {}
    for mode in range(4):
        work = output / f"mode-{mode}"
        work.mkdir()
        config = cfg[:59] + bytes([mode]) + cfg[60:]
        groups = {}
        for frame, probe in probes.items():
            name = f"frame-{frame}"
            record = check_frame(game, dosbox, work / name, probe, launcher, state, cfg, mode, frame, sampler)
            print(f"mode {mode}, frame {frame}: {'pass' if record['passed'] else 'fail'}", flush=True)
            groups[name] = record
        results[mode] = {"setup_cfg_sha256": sha256(config).hexdigest(), "frames": groups,
                         "passed": all(group["passed"] for group in groups.values())}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference_sha256": ROAD_SHA256, "road_sha256": digest(road), "default_graphics_byte": cfg[59],
              "fixtures": {frame: patch for frame, (_, patch) in probes.items()},
              "modes": results, "passed": all(result["passed"] for result in results.values())}
    path = output / "render-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"ROAD render DOSBox check failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
