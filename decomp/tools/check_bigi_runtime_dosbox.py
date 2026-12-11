#!/usr/bin/env python3
"""Exercise BIGI's DPMI allocation, startup, GrIP and exit paths in DOSBox."""

import argparse
from hashlib import sha256
from pathlib import Path

from build_bigi import BIGI, REFERENCE_SHA256
from check_hiscore_runtime_dosbox import CASES, startup_matrix, runtime_probe_sites


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "link_dir", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = (args.game / BIGI).read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared BIGI reference")
    rebuilt = args.candidate.read_bytes()
    linked_image = args.link_dir.resolve() / args.candidate.name
    sites = runtime_probe_sites(linked_image, rebuilt, "bigi_sha256")
    builds = {"reference": (reference, (0x3a6, 0x3b9, 0x3cc), None, 0x8ec, 0x22d50),
              "candidate": (rebuilt, *sites)}
    cases = CASES | {
        "roots-incomplete": (0, "incomplete-roots", 0, ""),
        "roots-full-without-delimiter": (0, "unterminated-roots", 0, ""),
    }
    startup_matrix(args.game.resolve(), args.dosbox.resolve(), builds, args.output.resolve(),
                   cases=cases, no_setup_snapshot={"missing-roots"}, module=BIGI, setup_site=0x22b95, poll_site=0x22ea8,
                   probe_defines=("--defsym", "SCENE_LATE_SHIFT=4", "--defsym", "SCENE_EARLY_SHIFT=5"))


if __name__ == "__main__":
    main()
