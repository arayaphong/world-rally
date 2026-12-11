#!/usr/bin/env python3
"""Compare the selected INTRO2 build with the reference at the BOINK handoff."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import shutil
import subprocess

from check_boink_dosbox_handoff import BOINK, RALLY, build_observed_rally, digest, run


INTRO2 = "WorldRal/GO/INTRO2.EXE"


def compare(game, dosbox, candidate, output):
    fixture = output / "selected-input"
    fixture.mkdir(parents=True)
    for directory in ("WorldRal", "wrf"):
        shutil.copytree(game / directory, fixture / directory)
    shutil.copyfile(candidate, fixture / INTRO2)
    rally = build_observed_rally(game / RALLY, output)

    def replay(name, root):
        work = output / name
        result = run(root, dosbox, game / BOINK, rally, work, 90, 0, 60000, road_assets=(INTRO2,))
        result["intro2_sha256"] = digest(work / INTRO2)
        return result

    with ThreadPoolExecutor(2) as pool:
        reference_run = pool.submit(replay, "reference", game)
        candidate_run = pool.submit(replay, "candidate", fixture)
        reference, selected = reference_run.result(), candidate_run.result()

    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference": reference, "candidate": selected}
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    if (reference["intro2_sha256"] != digest(game / INTRO2)
            or selected["intro2_sha256"] != digest(candidate)):
        raise ValueError("Mounted INTRO2 differs from the requested reference or candidate")
    for field in ("boink_in_hex", "road_in_hex", "boink_final_rgb_sha256", "asset_open_order"):
        if reference[field] != selected[field]:
            raise ValueError(f"INTRO2 handoff differs in {field}")
    if any(result["illegal_reads"] or result["illegal_writes"] for result in (reference, selected)):
        raise ValueError("DOSBox reported illegal memory access")
    print(f"PASS: {selected['handoff_bytes']} handoff bytes and final BOINK frame; Scotland loaded")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    compare(*(path.resolve() for path in (args.game, args.dosbox, args.candidate, args.output)))


if __name__ == "__main__":
    main()
