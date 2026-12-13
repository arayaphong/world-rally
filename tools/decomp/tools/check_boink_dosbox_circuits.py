#!/usr/bin/env python3
"""Compare BOINK's final VGA and handoff in DOSBox for every cup and track."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess

from build_rally import build
from check_boink_c_dosbox import DECOMP, PREVIOUS_REFERENCE, run


BACKGROUNDS = tuple(f"wrf/GO/INT{name}.RAW" for name in
                    ("BRAZ", "FRAN", "NY", "TOKY", "UTAH", "HAWA", "KYOT", "ITAL", "HIMA"))
COURSES = {f"{cup + 1}.{track + 1}": (cup << 8 | track, None)
           for cup in range(4) for track in range(4)}
SHORT_IMAGES = {
    "short-background": (0, ("wrf/GO/INTENGL.RAW", 1000)),
    "short-car": (0, ("wrf/GO/INTCAR3.RAW", 900)),
    "short-smoke": (0, ("wrf/GO/INTSMK2.RAW", 900)),
}


def check_case(dosbox, game, variants, state, probe, output, truncated):
    output.mkdir()
    pairs, retried = {}, {}
    for variant, executable in variants.items():
        max_attempts = 2 if variant == "reference" else 1
        for attempt in range(max_attempts):
            target = output / (variant if attempt == 0 else f"{variant}-retry")
            try:
                pairs[variant] = run(dosbox, game, executable, state, probe, target,
                                     extra_assets=BACKGROUNDS, truncated_asset=truncated,
                                     require_memory_clean=variant == "rebuilt")
                break
            except (ValueError, subprocess.TimeoutExpired, subprocess.CalledProcessError) as error:
                retried.setdefault(variant, []).append(str(error))
                if attempt + 1 == max_attempts:
                    pairs[variant] = {"error": str(error)}
    return {"runs": pairs, "unsuccessful_attempts": retried, "truncated_asset": truncated}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game_root", "dosbox", "candidate", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--jobs", type=int, default=2)
    cases = {**COURSES, **SHORT_IMAGES}
    parser.add_argument("--case", action="append", choices=cases)
    args = parser.parse_args()
    game, dosbox, candidate, output = (getattr(args, name).resolve() for name in
                                      ("game_root", "dosbox", "candidate", "output"))
    output.mkdir()
    probe, _ = build([DECOMP / "tests/boink_dosbox_probe.c"])
    state = bytearray.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    variants = {"reference": game / "WorldRal/GO/BOINK.EXE", "rebuilt": candidate}
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = {}
        for name in args.case or cases:
            circuit, truncated = cases[name]
            struct.pack_into("<I", state, 0xc7, ~circuit & 0xffffffff)
            jobs[name] = pool.submit(check_case, dosbox, game, variants, bytes(state), probe, output / name, truncated)
        results = {name: job.result() for name, job in jobs.items()}

    differences = []
    for name, result in results.items():
        reference, rebuilt = result["runs"]["reference"], result["runs"]["rebuilt"]
        if ("error" in reference or "error" in rebuilt or
                reference["frame_rgb_sha256"] != rebuilt["frame_rgb_sha256"] or
                reference["handoff_bytes"] != rebuilt["handoff_bytes"]):
            differences.append(name)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "sha256": {name: sha256(path.read_bytes()).hexdigest() for name, path in variants.items()},
              "cases": results, "differences": differences}
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    if differences:
        parser.exit(1, f"BOINK VGA/handoff differs in {', '.join(differences)}\n")
    print(f"PASS: {len(results)} DOSBox cases match final VGA and the 219-byte handoff")


if __name__ == "__main__":
    main()
