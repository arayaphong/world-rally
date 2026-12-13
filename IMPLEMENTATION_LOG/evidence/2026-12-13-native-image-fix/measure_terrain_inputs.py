"""Read camera yaw and the original terrain span's address at the Scotland grid in DOSBox."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools/decomp/tools"))
import check_road_ground_render_dosbox as ground


def measure(game, dosbox):
    handoff = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-06-road-c-entry/comparison.json"
    state = bytes.fromhex(json.loads(handoff.read_text())["rebuilt"]["road_in_hex"])
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        cp = ground.build_hud(game / "WorldRal/ROAD.EXE", work / "build")
        binary, _ = ground.make_probe(cp, work, 1)
        # In the probe header only, substitute camera yaw and object 1's live base
        # for the two scratch-step values. EBX holds the base supplied by the probe.
        original = bytes.fromhex("8b830c430500ab8b8310430500ab")
        replacement = bytes.fromhex("8b83f00f0300ab89d890909090ab")
        assert binary.count(original) == 1
        probe = binary.replace(original, replacement)
        launcher, _ = ground.build([ground.TESTS / "road_replay_probe.c"])
        config = bytearray((game / ground.SETUP_CFG).read_bytes())
        config[59] = config[63] = 1
        files = [(str(ground.SETUP_CFG), config), ("GROUND.IN", ground.struct.pack("<7i", *ground.READY))]
        run = ground.run_case(game, dosbox, work / "ready", probe, launcher, state, False, fixture_files=files)
        assert run["dos_child_exit"] == run["dosbox_exit"] == 0 and not run["illegal_access"]
        headers, _, _, pixels, _ = ground.decode((work / "ready/GROUND.OUT").read_bytes())
    header = headers["rows"]
    return {"source_game_sha256": ground.digest(game / "WorldRal/ROAD.EXE"), "run": run,
            "camera_yaw_16_16": header["texture_step"], "object_1_base": hex(header["pixel_step"]),
            "road_after_sha256": ground.sha256(pixels["road_after"]).hexdigest()}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path)
    parser.add_argument("dosbox", type=Path)
    args = parser.parse_args()
    print(json.dumps(measure(args.game.resolve(), args.dosbox.resolve()), indent=2))
