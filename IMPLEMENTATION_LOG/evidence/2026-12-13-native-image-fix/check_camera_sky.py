"""Check the production camera, sky and first-lamp transition against archived Scotland frames."""
import argparse
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
NATIVE = ROOT / "src/native"
ROAD = NATIVE / "scenes/road"
COMMON = NATIVE / "scenes/common"
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
import check_road_ground_render_dosbox as ground


def verify(game):
    path = HERE.parent / "2026-12-13-native-image-diagnosis/sky_palette.py"
    spec = importlib.util.spec_from_file_location("captured_sky", path)
    original = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(original)
    samples = {}
    camera_input = []
    for case in ("curve", "bridge_surfaces", "finish_wrap"):
        raw = original.record(HERE.parent / "2026-12-08-road-ground-render-c", "ground-render-capture-index.json",
                              "ground-render-captures.bin.gz", "captures", suite="acceptance-1", case=case)
        meta, rows, _, layers, _ = ground.decode(raw)
        h = meta["sky_after"]
        visible = [y for y, r in enumerate(ground.ROW.iter_unpack(rows)) if r[0] == 65535]
        camera_input.append(f"{case} {h['camera_y']} {h['slope']} {h['overlay_x']} {h['background_x']}")
        samples[case] = (layers["sky_after"], visible)
    with tempfile.TemporaryDirectory() as directory:
        out = Path(directory)
        for source in (COMMON / "front_font.c", ROAD / "road_physics.c"):
            subprocess.run(["cc", "-O2", "-I", NATIVE / "abi", "-c", source,
                            "-o", out / (source.stem + ".o")], check=True)
        subprocess.run(["c++", "-std=c++17", "-O2", "-I", ROAD, "-I", COMMON,
                        "-I", NATIVE / "abi", "-I", NATIVE / "compat",
                        HERE / "camera_sky_fixture.cpp", ROAD / "road_assets.cpp", ROAD / "road.cpp",
                        ROAD / "road_ground.cpp", ROAD / "road_view.cpp", out / "front_font.o", out / "road_physics.o",
                        "-o", out / "probe"], check=True)
        lines = subprocess.check_output([out / "probe", game, out],
                                        input="\n".join(camera_input), text=True).splitlines()
        states = {int(row[0]): tuple(map(int, row[1:])) for row in map(str.split, lines)}
        assert states[1] == (64, 1507, 0, 0, 0, 0, 210)
        assert states[2] == (96, 1501, 68714496, 0, 71, 267, 210)
        assert states[128] == (127, 1317, 68714496, 0, -249, -53, 210)
        assert states[145][-1] == 210 and states[146][-1] == 209
        first_frame, visible_rows, _ = original.frame_one()
        checks = {}
        samples.update({2: (first_frame, visible_rows), 128: (original.frame_sixty_four(), range(105))})
        for tick, (reference, rows) in samples.items():
            native = (out / f"sky-{tick}.bin").read_bytes()
            pixels = [i for y in rows for i in range(y*320, (y+1)*320)]
            differences = sum(native[i] != reference[i] for i in pixels)
            assert differences == 0, (tick, differences)
            checks[tick] = {"pixels": len(pixels), "differences": differences}
        return {"states_x_y_yaw_pitch_frontx_backx_countdown": states,
                "isolated_sky_in_visible_rows": checks}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="Prepared game root with wrf/ and WorldRal/")
    print(json.dumps(verify(parser.parse_args().game_root.resolve()), indent=2))
