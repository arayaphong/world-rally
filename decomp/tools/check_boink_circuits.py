#!/usr/bin/env python3
"""Compare BOINK's final frame and handoff for each of 16 cup/track selections."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import struct
import subprocess

from check_boink_c_dosbox import ASSETS, PREVIOUS_REFERENCE
from check_split_game import frame_pixels


def run_case(runner, game, executable, state, output, timeout):
    assets = (*ASSETS, *(f"wrf/GO/{path.name}" for path in sorted((game / "wrf/GO").glob("INT*.RAW"))))
    for name in dict.fromkeys(assets):
        target = output / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / name, target)
    child = output / "WorldRal/GO/BOINK.EXE"
    child.parent.mkdir(parents=True)
    copyfile(executable, child)
    seed = output / "state.bin"
    seed.write_bytes(state)
    frame = output / "frame.ppm"
    log = output / "runner.log"
    environment = {**os.environ, "WRF_BOINK_FINAL_FRAME": str(frame)}
    with log.open("w") as stream:
        status = subprocess.run([runner, "--inspect-boink", child, seed], env=environment, timeout=timeout,
                                stdout=stream, stderr=subprocess.STDOUT).returncode
    trace = log.read_text()
    state_match = re.search(r"^boink_state_vga=([0-9a-f]{438})$", trace, re.MULTILINE)
    mode = re.search(r"^boink_return_mode=([0-9a-f]+)$", trace, re.MULTILINE)
    return {
        "dos_status": status,
        "mode": int(mode[1], 16) if mode else None,
        "handoff_preserved": bool(state_match and bytes.fromhex(state_match[1]) == state),
        "frame_rgb_sha256": sha256(frame_pixels(frame)).hexdigest() if frame.is_file() else None,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--timeout", type=float, default=30)
    args = parser.parse_args()
    game, runner, candidate, output = (path.resolve() for path in (args.game_root, args.runner, args.candidate, args.output))
    variants = {"reference": game / "WorldRal/GO/BOINK.EXE", "rebuilt": candidate}
    state = bytearray.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    output.mkdir()
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = {}
        for cup in range(4):
            for track in range(4):
                name = f"{cup + 1}.{track + 1}"
                struct.pack_into("<I", state, 0xc7, ~(cup << 8 | track) & 0xffffffff)
                jobs[name] = {
                    variant: pool.submit(run_case, runner, game, executable, bytes(state),
                                         output / name / variant, args.timeout)
                    for variant, executable in variants.items()
                }
        cases = {name: {variant: future.result() for variant, future in results.items()}
                 for name, results in jobs.items()}
    report = {"sha256": {name: sha256(path.read_bytes()).hexdigest() for name, path in variants.items()},
              "courses": cases}
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    for name, results in cases.items():
        rebuilt = results["rebuilt"]
        if (results["reference"] != rebuilt or rebuilt["dos_status"] != 0 or rebuilt["mode"] != 0x13 or
                not rebuilt["handoff_preserved"] or not rebuilt["frame_rgb_sha256"]):
            parser.exit(1, f"BOINK course {name} diverged, see comparison.json\n")
    print("PASS: 16 BOINK selections matched VGA and handoff")


if __name__ == "__main__":
    main()
