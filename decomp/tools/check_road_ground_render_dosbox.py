#!/usr/bin/env python3
"""Compare the ROAD projection, sky and road drawing directly in DOSBox."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from build_road_ground_render import build as build_ground
from build_road_hud_scene import build as build_hud
from build_road_surface import append_payload
from check_boink_dosbox_handoff import digest
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, SETUP_CFG, TESTS, patch_road, run_case
from check_road_render_dosbox import PALETTE_BYTES, PIXELS, difference, image_file
from le_image import load_le

ROWS, ROW_BYTES = 199, 14
FIELDS = ("stage", "frame", "graphics", "textured", "map_offset", "subrow", "camera_y",
          "camera_x", "slope", "overlay_x", "overlay_y", "background_x", "background_y",
          "edge_bytes", "texture_step", "pixel_step")
HEADER = struct.Struct("<6I7i3I")
ROW = struct.Struct("<5HhH")
EDGE = struct.Struct("<hH")
PIXEL_STAGES = ("sky_before", "sky_after", "road_before", "road_after")
SEED = bytes.fromhex("c33ca55a") * (PIXELS // 4)
READY = (-1, 0, 0, 0, 0, 0, 0)
# Section, distance into the section, camera height, lateral offset, slope,
# horizontal offsets of the compressed sky and backing image.
CURVE = (24, 29, 1000, 60, -1280, -117, -93)
CASES = {
    "ready": (1, READY),
    "curve": (1, CURVE),
    "curve_flat_color": (0, CURVE),
    "bridge_surfaces": (1, (188, 7, 100, -48, 512, -419, -318)),
    "finish_wrap": (1, (292, 49, 1310, 47, 0, -37, -5)),
}
PROBE_CALLS = ((0x646aa, "observe_camera", "camera_entry"),
               (0x646cd, "observe_rows", "rows_entry"),
               (0x646f5, "observe_sky", "sky_entry"),
               (0x64706, "observe_road", "road_entry"))


def make_probe(road, output, frame):
    source = road.read_bytes()
    layout = load_le(source)
    padding = -layout.file_backed_bytes % 4
    routes, targets = [], {}
    for site, label, routine in PROBE_CALLS:
        call = layout.image[site:site + 5]
        address = site + 5 + int.from_bytes(call[1:], "little", signed=True)
        if call[0] != 0xe8 or not 0 <= address < layout.file_backed_bytes:
            raise ValueError(f"Expected internal CALL at LE {site:#x}")
        if site == 0x646aa and call.hex() != "e801c3fcff":
            raise ValueError("Expected the LE camera curvature setup")
        targets[routine] = address
        routes.append((site, label, call.hex()))
    code, symbols = assemble("road_ground_render_probe.S", "ground-probe", output,
                             layout.file_backed_bytes + padding, targets, defines=(f"FRAME_TO_CAPTURE={frame}",))
    entries = []
    for site, label, before in routes:
        at = layout.data_file_offset + site
        dest = len(source) + padding + symbols[label]
        entries.append((at, before, branch(b"\xe8", at, dest)))
    patched, edits = patch_road(source, layout, entries)
    binary, extension = append_payload(patched, bytes(padding) + code)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in edits:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"append": extension, "edits": edits,
                    "targets": {key: hex(value) for key, value in targets.items()}}


def decode(raw):
    header = dict(zip(FIELDS, HEADER.unpack_from(raw)))
    row_end = HEADER.size + ROWS * ROW_BYTES
    edge_end = row_end + header["edge_bytes"]
    offset = edge_end
    data = {"rows": header}
    pixels = {}
    for stage in PIXEL_STAGES:
        data[stage] = dict(zip(FIELDS, HEADER.unpack_from(raw, offset)))
        offset += HEADER.size
        pixels[stage] = raw[offset:offset + PIXELS]
        offset += PIXELS
    palette = raw[offset:]
    if len(palette) != PALETTE_BYTES or max(palette) > 63:
        raise ValueError("Invalid trailing DAC palette")
    return data, raw[HEADER.size:row_end], raw[row_end:edge_end], pixels, palette


def check_capture(raw, output, frame, mode, fixture):
    metadata, rows, edges, pixels, palette = decode(raw)
    textured, (section, subrow, _, _, _, _, _) = fixture
    visible = [row for row in ROW.iter_unpack(rows) if row[0] != 0xffff]
    surfaces = Counter(surface for row in visible for surface in row[:3])
    clipping = tuple(EDGE.iter_unpack(edges))
    sky = difference(pixels["sky_before"], pixels["sky_after"])
    road = difference(pixels["road_before"], pixels["road_after"])
    checks = {
        "stages": [(data["stage"], data["frame"], data["graphics"], data["textured"])
                   for data in metadata.values()] == [(i, frame, mode, textured) for i in range(1, 6)],
        "camera_position": section < 0 or (metadata["rows"]["map_offset"], metadata["rows"]["subrow"])
        == (section * 14, subrow),
        "projection_table": len(visible) > 10 and all(row[4] > 0 for row in visible),
        "clipping_edges": bool(clipping) and all(near[0] >= far[0] for near, far in zip(clipping, clipping[1:])),
        "controlled_background": pixels["sky_before"] == pixels["road_before"] == SEED,
        "both_stages_draw": sky["pixels_changed"] > 1000 and road["pixels_changed"] > 1000,
        "palette_is_visible": len(set(palette)) > 4,
    }
    for name, picture in pixels.items():
        image_file(picture, palette, output / f"{name}.png")
    return checks, {
        "metadata": metadata, "visible_rows": len(visible), "surfaces": dict(surfaces),
        "sky_change": sky, "road_change": road, "sha256": sha256(raw).hexdigest(),
        "rows_sha256": sha256(rows).hexdigest(), "edges_sha256": sha256(edges).hexdigest(),
        "pixel_sha256": {name: sha256(image).hexdigest() for name, image in pixels.items()},
        "palette_sha256": sha256(palette).hexdigest(),
    }


def mismatch(le, c):
    a, rows_a, edges_a, im_a, palette_a = decode(le)
    b, rows_b, edges_b, im_b, palette_b = decode(c)
    rows = [[i, u, v] for i, (u, v) in enumerate(zip(ROW.iter_unpack(rows_a), ROW.iter_unpack(rows_b))) if u != v]
    return {"metadata": {name: {k: [v, b[name][k]] for k, v in fields.items() if v != b[name][k]}
                         for name, fields in a.items()},
            "mismatched_rows": len(rows), "first_rows": rows[:12], "edges_match": edges_a == edges_b,
            "pixels": {stage: difference(im_a[stage], im_b[stage]) for stage in PIXEL_STAGES},
            "palette_matches": palette_a == palette_b}


def run_pair(game, dosbox, output, state, config, mode, frame, fixture, launcher, variants):
    output.mkdir()
    runs, captures = {}, {}
    textured, values = fixture
    cfg = config[:59] + bytes([mode]) + config[60:63] + bytes([textured]) + config[64:]
    data = struct.pack("<7i", *values)
    for kind, binary in variants.items():
        target = output / kind
        run = run_case(game, dosbox, target, binary, launcher, state, False,
                       fixture_files=((str(SETUP_CFG), cfg), ("GROUND.IN", data)))
        capture = target / "GROUND.OUT"
        checks = {"exit": run["dosbox_exit"] == run["dos_child_exit"] == 0,
                  "expected_binary": run["road_sha256"] == sha256(binary).hexdigest(),
                  "no_illegal_access": not run["illegal_access"], "capture": capture.is_file()}
        details = {}
        if capture.is_file():
            raw = capture.read_bytes()
            try:
                observed, details = check_capture(raw, target, frame, mode, fixture)
                checks.update(observed)
                captures[kind] = raw
            except (ValueError, struct.error) as error:
                checks["valid_capture"] = False
                details["capture_error"] = str(error)
        runs[kind] = {**run, **details, "checks": checks, "passed": all(checks.values())}
    equal = len(captures) == 2 and captures["le"] == captures["c"]
    passed = equal and all(run["passed"] for run in runs.values())
    result = {"runs": runs, "equal": equal, "passed": passed}
    if len(captures) == 2 and not equal:
        result["mismatch"] = mismatch(captures["le"], captures["c"])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "handoff", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--case", choices=CASES, action="append", help="run the selected fixture(s)")
    parser.add_argument("--mode", type=int, choices=range(4), default=0)
    parser.add_argument("--frame", type=int, default=1)
    parser.add_argument("--course", default="00", choices=tuple(f"{a}{b}" for a in range(4) for b in range(4)))
    args = parser.parse_args()
    game, dosbox, handoff, output = map(Path.resolve, (args.game, args.dosbox, args.handoff, args.output))
    original = game / "WorldRal/ROAD.EXE"
    if digest(original) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE")
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    if len(state) != 219 or state[0xc7:0xcb] != b"\xff" * 4 or state[0xd3:0xd7] != bytes.fromhex("78563412"):
        raise ValueError("Expected the captured Scotland entry state")
    selector = ~(int(args.course[0]) * 256 + int(args.course[1])) & 0xffffffff
    state = state[:0xc7] + struct.pack("<I", selector) + state[0xcb:]
    track = game / "wrf/MAP" / f"LEVEL{args.course}.MAP"
    config = (game / SETUP_CFG).read_bytes()
    if len(config) != 68 or config[0] != 0x0b:
        raise ValueError("Expected prepared 68-byte SETUP.CFG")
    names = args.case or list(CASES)
    variants, hashes, patches = {}, {}, {}
    for kind, builder in (("le", build_hud), ("c", build_ground)):
        path = output / kind
        road = builder(original, path / "build")
        variants[kind], patches[kind] = make_probe(road, path, args.frame)
        hashes[kind] = digest(road)
    launcher, _ = build([TESTS / "road_replay_probe.c"])
    cases = {}
    for name in names:
        result = run_pair(game, dosbox, output / name, state, config, args.mode, args.frame,
                          CASES[name], launcher, variants)
        cases[name] = result
        print(f"{name}: {'pass' if result['passed'] else 'fail'}", flush=True)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "road_sha256": hashes, "input": {name: CASES[name] for name in names}, "frame": args.frame,
              "graphics": args.mode, "course": args.course, "map_sha256": digest(track),
              "patches": patches, "cases": cases,
              "passed": all(row["passed"] for row in cases.values())}
    path = output / "ground-render-report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise SystemExit(f"Road graphics comparison failed; see {path}")
    print(path)


if __name__ == "__main__":
    main()
