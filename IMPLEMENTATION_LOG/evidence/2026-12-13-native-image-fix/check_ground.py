"""Compare all Scotland mode 1 terrain fixtures to the production native row builder and span renderer."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
import check_road_ground_render_dosbox as ground


def check(game):
    folder = HERE.parent / "2026-12-08-road-ground-render-c"
    index = json.loads((folder / "ground-render-capture-index.json").read_text())
    archive = gzip.decompress((folder / "ground-render-captures.bin.gz").read_bytes())
    metadata = json.loads((HERE / "terrain-inputs.json").read_text())
    track = (game / "wrf/MAP/LEVEL00.MAP").read_bytes()
    results = {}
    native = ROOT / "src/native"
    road = native / "scenes/road"
    common = native / "scenes/common"
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp)
        font = work / "font.o"
        subprocess.run(["cc", "-std=c11", "-O2", "-c", common / "front_font.c", "-o", font], check=True)
        exe = work / "ground-check"
        subprocess.run(["c++", "-std=c++17", "-O2", "-I", road, "-I", common,
                        "-I", native / "abi", "-I", native / "compat",
                        HERE / "ground_fixture.cpp", road / "road_ground.cpp",
                        road / "road_assets.cpp", font, "-o", exe], check=True)
        for row in index["captures"]:
            if row["suite"] != "acceptance-1":
                continue
            blob = archive[row["offset"]:row["offset"] + row["bytes"]]
            assert hashlib.sha256(blob).hexdigest() == row["sha256"]
            heads, rows, edge_data, stages, _ = ground.decode(blob)
            h = heads["rows"]
            offset, case = h["map_offset"], row["case"]
            # The fixture sets 30ff0 to its row's integer angle except in the natural starting grid.
            yaw = metadata["camera_yaw_16_16"] if case == "ready" else -(struct.unpack_from("<h", track, offset + 10)[0] >> 3) * 65536
            args = [offset // 14 * 64 + h["subrow"], h["camera_x"], h["camera_y"], h["slope"], yaw, h["textured"]]
            subprocess.run([exe, game, work, *map(str, args)], check=True)
            original = {y: values for y, values in enumerate(ground.ROW.iter_unpack(rows)) if values[0] != 65535}
            native = {}
            for line in (work / "rows.txt").read_text().splitlines():
                y, *values = map(int, line.split())
                native[y] = tuple(values)
            all_rows = native.keys() | original.keys()
            wrong_rows = sorted(y for y in all_rows if native.get(y) != original.get(y))
            indices = (work / "pixels.bin").read_bytes()
            expected = stages["road_after"]
            boundaries = list(ground.EDGE.iter_unpack(edge_data))
            native_edges = list(map(int, (work / "edges.txt").read_text().splitlines()))
            wrong_edges = sum(native_edges[depth] != y for y, depth in boundaries)
            results[case] = {"visible_rows": len(original), "mismatching_rows": len(wrong_rows),
                             "mismatching_clipping_edges": wrong_edges,
                             "different_pixels": sum(a != b for a, b in zip(expected, indices, strict=True)),
                             "native_sha256": hashlib.sha256(indices).hexdigest(),
                             "dosbox_sha256": hashlib.sha256(expected).hexdigest()}
            if wrong_rows:
                results[case]["first_wrong_rows"] = [[y, native.get(y), original.get(y)] for y in wrong_rows[:4]]
        # The settled camera values also have an independent live Race::step check in check_camera_sky.py.
        render_dir = HERE.parent / "2026-12-08-road-render-inventory"
        frames = json.loads((render_dir / "render-capture-index.json").read_text())["frames"]
        frame = next(r for r in frames if r["mode"] == 1 and r["scene_frame"] == 64)
        raw = gzip.decompress((render_dir / "render-captures.bin.gz").read_bytes())
        raw = raw[frame["offset"]:frame["offset"] + frame["bytes"]]
        assert hashlib.sha256(raw).hexdigest() == frame["sha256"]
        subprocess.run([exe, game, work, "17944", "127", "1317", "0",
                        str(metadata["camera_yaw_16_16"]), "1"], check=True)
        native = (work / "pixels.bin").read_bytes()
        stage_header = struct.Struct("<4Ii8I8I")
        stride = stage_header.size + 64000
        before = bytearray(raw[stride + stage_header.size:2 * stride])
        expected = raw[2 * stride + stage_header.size:3 * stride]
        terrain_rows = [int(line.split()[0]) for line in (work / "rows.txt").read_text().splitlines()]
        for y in terrain_rows:
            before[y*320:(y+1)*320] = native[y*320:(y+1)*320]
        results["settled_terrain_over_original_first_sprites"] = {
            "camera_tick": 128, "dos_scene_frame": 64, "painted_rows": len(terrain_rows),
            "different_pixels": sum(a != b for a, b in zip(before, expected, strict=True)),
            "native_sha256": hashlib.sha256(before).hexdigest(),
            "dosbox_sha256": hashlib.sha256(expected).hexdigest()}
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("native_install", type=Path)
    result = check(parser.parse_args().native_install.resolve())
    print(json.dumps(result, indent=2))
    sys.exit(any(r["different_pixels"] or r.get("mismatching_rows", 0) or r.get("mismatching_clipping_edges", 0) for r in result.values()))
