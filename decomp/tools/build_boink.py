#!/usr/bin/env python3
"""Install the C shared-state copy in a locally prepared DOS BOINK MZ+LE."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys

sys.dont_write_bytecode = True
from patch_scene_copy import C_COPY, patch_copy_sites

BOINK = Path("WorldRal/GO/BOINK.EXE")
REFERENCE_SHA256 = "7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25"
COPIES = (0x238ee, 0x23914)


def build(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError(f"expected the prepared {BOINK}")
    return patch_copy_sites(reference, COPIES)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help=f"prepared {BOINK}")
    parser.add_argument("output", type=Path, help="new locally patched BOINK.EXE")
    args = parser.parse_args()
    binary, offsets = build(args.reference.read_bytes())
    with args.output.open("xb") as output:
        output.write(binary)
    spans = ", ".join(f"{offset:#x}+{len(C_COPY):#x}" for offset in offsets)
    print(f"BOINK sha256={sha256(binary).hexdigest()} patches={spans}")


if __name__ == "__main__":
    main()
