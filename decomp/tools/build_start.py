#!/usr/bin/env python3
"""Install the C handoff stores in a locally prepared DOS START MZ+LE."""

import argparse
from hashlib import sha256
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, compile_dos_leaf
from le_image import load_le

REFERENCE_SHA256 = "3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a"
HANDOFF = 0x24fd3
ORIGINAL_STORES = bytes.fromhex("89 43 0b c7 43 0f fe ff ff ff")
C_STORES = bytes.fromhex("c7 43 0f fe ff ff ff 89 43 0b")


def build(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("expected the prepared WorldRal/START/START.EXE")
    le = load_le(reference)
    offset = le.data_file_offset + HANDOFF
    end = offset + len(ORIGINAL_STORES)
    if (reference[offset:end] != ORIGINAL_STORES
            or any(HANDOFF - 3 <= fixup.source_offset < HANDOFF + len(ORIGINAL_STORES)
                   for fixup in le.fixups)):
        raise ValueError("unexpected START stores or relocation in the patch span")
    with TemporaryDirectory(prefix="wrf-start-") as directory:
        leaf = compile_dos_leaf(Path(directory), SOURCE / "start.c")
    # The inline code inherits EAX and EBX from the original caller and falls through
    # to its jump to the VGA state copy. Accept only the two minimum-size stores.
    if leaf != C_STORES + b"\xc3":
        raise ValueError("compiled START handoff must contain two direct stores and RET")
    return reference[:offset] + leaf[:-1] + reference[end:], offset


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help="prepared WorldRal/START/START.EXE")
    parser.add_argument("output", type=Path, help="new locally patched START.EXE")
    args = parser.parse_args()
    binary, offset = build(args.reference.read_bytes())
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"START sha256={sha256(binary).hexdigest()} patch={offset:#x}+{len(ORIGINAL_STORES):#x}")


if __name__ == "__main__":
    main()
