#!/usr/bin/env python3
"""Verify the START idle route under DOSBox with a ROLLING handoff fixture."""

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
from check_start_game import REFERENCE_SHA256, START, start_fixture
from build_rally import build
from check_rally_dosbox import batch_file

SUCCESS = "fixture ROLLING verified START demo handoff"
SOURCE = r'''
#include "rally_runtime.h"
#include <stdint.h>

int rally_main(void)
{
    uint8_t state[RALLY_SHARED_SIZE];
    rally_far_read(0xa000, 0xfa00, state, RALLY_SHARED_SIZE);
    if (rally_get_video_mode() != 0x13)
        return 41;
    if (state[0xcb] != 5 || state[0xcc] || state[0xcd] || state[0xce])
        return 42;
    if (state[0xcf] != 0xfe || state[0xd0] != 0xff ||
        state[0xd1] != 0xff || state[0xd2] != 0xff)
        return 44;
    if (state[0xd3] != 0x78 || state[0xd4] != 0x56 ||
        state[0xd5] != 0x34 || state[0xd6] != 0x12)
        return 43;
    rally_dos_print("fixture ROLLING verified START demo handoff\r\n$");
    return 9;
}
'''


def run_case(work, dosbox, root, start, rolling):
    work.mkdir()
    program, _ = start_fixture(root, work)
    (work / START).write_bytes(start)
    (program / "ROLLING.EXE").write_bytes(rolling)
    (work / "RUN.BAT").write_bytes(batch_file())
    config = work / "sound.conf"
    config.write_text("[sblaster]\nsbtype = sbpro2\nsbbase = 220\nirq = 7\ndma = 1\n")
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-conf", config,
               "--set", "cpu_cycles=30000", "-c", "mount c .", "-c", "c:", "-c", "call run.bat",
               "-c", "exit"]
    log = work / "dosbox.log"
    with log.open("w") as output:
        subprocess.run(command, cwd=work, env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                       "SDL_VIDEODRIVER": "offscreen"}, stdout=output, stderr=subprocess.STDOUT,
                       timeout=100, check=True)
    status = int((work / "STATUS.TXT").read_text())
    console = (work / "OUTPUT.TXT").read_bytes().decode("cp437").splitlines()
    if status != 20 or SUCCESS not in console:
        raise ValueError(f"{work.name}: RALLY status {status}, console {console!r}")
    return {"start_sha256": sha256(start).hexdigest(), "rally_status": status, "handoff": SUCCESS}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared reference game")
    parser.add_argument("candidate", type=Path, help="patched START.EXE")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging executable")
    parser.add_argument("output", type=Path, help="new JSON report")
    args = parser.parse_args()
    root, candidate, dosbox = (path.resolve() for path in (args.game_root, args.candidate, args.dosbox))
    variants = {"reference": (root / START).read_bytes(), "candidate": candidate.read_bytes()}
    if sha256(variants["reference"]).hexdigest() != REFERENCE_SHA256:
        parser.error("expected the prepared reference START.EXE")
    with TemporaryDirectory(prefix="wrf-start-dosbox-") as scratch, ThreadPoolExecutor(2) as pool:
        work = Path(scratch)
        source = work / "rolling.c"
        source.write_text(SOURCE)
        rolling, _ = build([source])
        jobs = {variant: pool.submit(run_case, work / variant, dosbox, root, start, rolling)
                for variant, start in variants.items()}
        report = {variant: job.result() for variant, job in jobs.items()}
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print("PASS: START's idle timeout returned through RALLY to ROLLING on DOSBox")


if __name__ == "__main__":
    main()
