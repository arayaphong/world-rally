#!/usr/bin/env python3
"""Compare SPLIT's DOSBox handoff to a synthetic BIGI program."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from verify_runner import split_fixture
from build_rally import build
from check_rally_dosbox import batch_file


REFERENCE_SHA256 = "1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac"
RAW_SHA256 = "08fe2346926343d1fc311e0433633e510dde8847787a5610a0a6220582c3f140"
HANDOFF = "fixture BIGI verified VGA mode, pixels, and split return state"
CHILD_SOURCE = r'''
#include "rally_runtime.h"
#include <stdint.h>

int rally_main(void)
{
    uint8_t data[256];
    uint32_t hash = UINT32_C(0x811c9dc5);
    if (rally_get_video_mode() != 0x13)
        return 41;
    for (unsigned offset = 0; offset < 64000; offset += sizeof(data)) {
        rally_far_read(0xa000, offset, data, sizeof(data));
        for (unsigned index = 0; index < sizeof(data); ++index)
            hash = (hash ^ data[index]) * UINT32_C(0x01000193);
    }
    if (hash != UINT32_C(0x396f4320))
        return 42;
    rally_far_read(0xa000, 0xfa00, data, RALLY_SHARED_SIZE);
    for (unsigned index = 0xcf; index < 0xd3; ++index) {
        if (data[index] != 0xff)
            return 43;
    }
    rally_dos_print("fixture BIGI verified VGA mode, pixels, and split return state\r\n$");
    return 9;
}
'''


def run_case(work, dosbox, game_root, split, child, missing):
    work.mkdir()
    game = split_fixture(game_root, work)
    (game / "LOGO/SPLIT.EXE").write_bytes(split)
    bigi = game / "BIGI/BIGI.EXE"
    bigi.parent.mkdir()
    bigi.write_bytes(child)
    if missing:
        (work / "wrf/LOGO/SPLIT.RAW").unlink()

    (work / "RUN.BAT").write_bytes(batch_file())
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=30000",
               "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"]
    environment = {**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"}
    log = work / "dosbox.log"
    with log.open("w") as output:
        subprocess.run(command, cwd=work, env=environment, stdout=output, stderr=subprocess.STDOUT,
                       timeout=50, check=True)
    if not (work / "STATUS.TXT").is_file():
        raise ValueError(f"DOSBox did not record an exit status in {work.name}\n{log.read_text()}")
    status = int((work / "STATUS.TXT").read_text())
    console = (work / "OUTPUT.TXT").read_bytes().decode("cp437").splitlines()
    return {"rally_status": status, "bigi_verified": HANDOFF in console, "console": console}


def verify(game_root, dosbox, reference, candidate):
    results = {}
    with TemporaryDirectory(prefix="wrf-split-dosbox-") as scratch:
        work = Path(scratch)
        source = work / "bigi_fixture.c"
        source.write_text(CHILD_SOURCE)
        child, _ = build([source])
        variants = (("reference", reference), ("rebuilt", candidate))
        with ThreadPoolExecutor(max_workers=2) as pool:
            for name, missing, expected in (("handoff", False, 20), ("missing_raw", True, 13)):
                jobs = {variant: pool.submit(run_case, work / f"{name}-{variant}", dosbox,
                                             game_root, executable, child, missing)
                        for variant, executable in variants}
                records = {variant: job.result() for variant, job in jobs.items()}
                for variant, record in records.items():
                    if record["rally_status"] != expected or record["bigi_verified"] == missing:
                        raise ValueError(f"{name} {variant}: unexpected DOSBox result {record!r}")
                if not missing and records["reference"]["console"] != records["rebuilt"]["console"]:
                    raise ValueError(f"{name}: different DOSBox console results {records!r}")
                results[name] = records
                print(f"PASS {name}: reference and rebuilt both returned DOS status {expected}",
                      flush=True)
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared game root containing WorldRal/ and wrf/")
    parser.add_argument("candidate", type=Path, help="rebuilt SPLIT.EXE")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging binary")
    parser.add_argument("output", type=Path, help="new result JSON path")
    args = parser.parse_args()

    game_root = args.game_root.resolve()
    reference = (game_root / "WorldRal/LOGO/SPLIT.EXE").read_bytes()
    raw = (game_root / "wrf/LOGO/SPLIT.RAW").read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256 or sha256(raw).hexdigest() != RAW_SHA256:
        parser.error("expected the reference SPLIT executable and RAW from the prepared game")
    if args.output.exists():
        parser.error("output already exists")

    candidate = args.candidate.read_bytes()
    cases = verify(game_root, args.dosbox.resolve(), reference, candidate)
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": sha256(candidate).hexdigest(),
              "raw_sha256": RAW_SHA256, "cases": cases}
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")


if __name__ == "__main__":
    main()
