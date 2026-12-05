#!/usr/bin/env python3
"""Install the C shared-state copy in a locally prepared DOS BIGI MZ+LE."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, compile_dos_leaf
from le_image import load_le

BIGI = Path("WorldRal/BIGI/BIGI.EXE")
REFERENCE_SHA256 = "6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb"
COPIES = (0x6b85e, 0x6b884)
ORIGINAL_COPY = bytes.fromhex("b9 18 00 00 00 c1 e1 03 83 c1 1b f3 a4")
C_COPY = bytes.fromhex("b9 db 00 00 00 c1 e1 00 83 c1 00 f3 a4")


def build(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError(f"expected the prepared {BIGI}")
    le = load_le(reference)
    with TemporaryDirectory(prefix="wrf-bigi-") as directory:
        leaf = compile_dos_leaf(Path(directory), SOURCE / "bigi.c")
    # Inline only the four instructions. The original caller restores registers and returns.
    if leaf != C_COPY + b"\xc3":
        raise ValueError("compiled BIGI copy must keep its original register and instruction-count contract")
    result = bytearray(reference)
    offsets = []
    for position in COPIES:
        offset = le.data_file_offset + position
        end = offset + len(ORIGINAL_COPY)
        if (reference[offset:end] != ORIGINAL_COPY
                or any(position - 3 <= fixup.source_offset < position + len(ORIGINAL_COPY)
                       for fixup in le.fixups)):
            raise ValueError(f"unexpected copy instructions or fixup at {offset:#x}")
        result[offset:end] = leaf[:-1]
        offsets.append(offset)
    return bytes(result), offsets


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
