#!/usr/bin/env python3
"""Install the C shared-state copy in a locally prepared DOS BIGI MZ+LE."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from patch_scene_copy import C_COPY, patch_copy_sites

BIGI = Path("WorldRal/BIGI/BIGI.EXE")
REFERENCE_SHA256 = "6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb"
COPIES = (0x6b85e, 0x6b884)


def build(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError(f"expected the prepared {BIGI}")
    return patch_copy_sites(reference, COPIES)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help=f"prepared {BIGI}")
    parser.add_argument("output", type=Path, help="new locally patched BIGI.EXE")
    args = parser.parse_args()
    binary, offsets = build(args.reference.read_bytes())
    with args.output.open("xb") as output:
        output.write(binary)
    spans = ", ".join(f"{offset:#x}+{len(C_COPY):#x}" for offset in offsets)
    print(f"BIGI sha256={sha256(binary).hexdigest()} patches={spans}")


if __name__ == "__main__":
    main()
