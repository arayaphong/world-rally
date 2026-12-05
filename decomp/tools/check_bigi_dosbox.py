#!/usr/bin/env python3
"""Run both BIGI executables through DOSBox and check the START handoff."""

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
from verify_runner import bigi_fixture, copy_bigi_wav
from build_rally import build
from check_rally_dosbox import batch_file


HANDOFF = "fixture START verified BIGI handoff"
CHILD_SOURCE = r'''
#include "rally_runtime.h"
#include <stdint.h>

int rally_main(void)
{
    uint8_t data[RALLY_SHARED_SIZE];
    if (rally_get_video_mode() != 0x13)
        return 41;
    rally_far_read(0xa000, 0xfa00, data, sizeof(data));
    for (unsigned i = 0xcf; i < 0xd3; ++i) {
        if (data[i] != 0xff)
            return 42;
    }
    if (data[0xcb] > 1 || data[0xcc] || data[0xcd] || data[0xce])
        return 43;
    if (data[0xcb])
        rally_dos_print("fixture START verified BIGI handoff (skipped)\r\n$");
    else
        rally_dos_print("fixture START verified BIGI handoff (completed)\r\n$");
    return 9;
}
'''


def run_case(work, dosbox, root, bigi, start):
    work.mkdir()
    program = bigi_fixture(root, work)
    copy_bigi_wav(root, work)
    (program / "BIGI/BIGI.EXE").write_bytes(bigi)
    (program / "START").mkdir()
    (program / "START/START.EXE").write_bytes(start)
    (work / "RUN.BAT").write_bytes(batch_file())
    config = work / "sound.conf"
    config.write_text("[sblaster]\nsbtype = sbpro2\nsbbase = 220\nirq = 7\ndma = 1\n")
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-conf", config,
               "--set", "cpu_cycles=30000", "-c", "mount c .", "-c", "c:", "-c", "call run.bat",
               "-c", "exit"]
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                       "SDL_VIDEODRIVER": "offscreen"}, stdout=log, stderr=subprocess.STDOUT,
                       timeout=115, check=True)
    status = int((work / "STATUS.TXT").read_text())
    console = (work / "OUTPUT.TXT").read_bytes().decode("cp437").splitlines()
    evidence = [line for line in console if line.startswith(HANDOFF)]
    if status != 20 or len(evidence) != 1:
        raise ValueError(f"{work.name}: RALLY status {status}, console {console!r}")
    return {"bigi_sha256": sha256(bigi).hexdigest(), "rally_status": status, "handoff": evidence[0]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared game root")
    parser.add_argument("candidate", type=Path, help="rebuilt BIGI.EXE")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging binary")
    parser.add_argument("output", type=Path, help="new JSON report")
    args = parser.parse_args()
    root = args.game_root.resolve()
    dosbox = args.dosbox.resolve()
    variants = {"reference": (root / "WorldRal/BIGI/BIGI.EXE").read_bytes(),
                "candidate": args.candidate.read_bytes()}

    with TemporaryDirectory(prefix="wrf-bigi-dosbox-") as directory, ThreadPoolExecutor(2) as pool:
        work = Path(directory)
        source = work / "start_fixture.c"
        source.write_text(CHILD_SOURCE)
        start, _ = build([source])
        jobs = {name: pool.submit(run_case, work / name, dosbox, root, bigi, start)
                for name, bigi in variants.items()}
        report = {name: job.result() for name, job in jobs.items()}

    if report["reference"]["handoff"] != report["candidate"]["handoff"]:
        raise ValueError(f"DOSBox input reached different BIGI branches: {report}")
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print("PASS: BIGI returned through RALLY to START on DOSBox")


if __name__ == "__main__":
    main()
