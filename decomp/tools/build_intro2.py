#!/usr/bin/env python3
"""Replace the INTRO2 lineup procedure with C in a locally prepared DOS MZ+LE."""

import argparse
from hashlib import sha256
from pathlib import Path
import struct
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, compile_dos_leaf
from le_image import load_le

REFERENCE_SHA256 = "e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c"
LINEUP = 0x2ee68
END = 0x2eec5
STATE = 0x2ec60


def build(reference):
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("expected the prepared WorldRal/GO/INTRO2.EXE")
    le = load_le(reference)
    offset = le.data_file_offset + LINEUP
    length = END - LINEUP
    fixups = {(record.source_offset, record.target_offset) for record in le.fixups
              if LINEUP - 3 <= record.source_offset < END}
    if fixups != {(LINEUP + 2, STATE)} or reference[offset:offset + 2] != b"\x60\xbe":
        raise ValueError("unexpected original lineup procedure or its pointer relocation")

    with TemporaryDirectory(prefix="wrf-intro2-") as directory:
        code = compile_dos_leaf(Path(directory), SOURCE / "intro2.c")
    # Keep PUSHAD and the existing relocated dword. MOV EDX supplies the second
    # regparm argument. CALL skips the POPAD and RET of the assembly wrapper.
    wrapper = b"\x60\xba" + reference[offset + 2:offset + 6] + b"\xe8" + struct.pack("<i", 2) + b"\x61\xc3"
    patch = wrapper + code
    if not code or len(patch) > length:
        raise ValueError(f"lineup needs {len(patch)} bytes in its {length}-byte procedure")
    payload = patch.ljust(length, b"\x90")
    binary = reference[:offset] + payload + reference[offset + length:]
    return binary, offset, length


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help="prepared WorldRal/GO/INTRO2.EXE")
    parser.add_argument("output", type=Path, help="new locally patched INTRO2.EXE")
    args = parser.parse_args()
    binary, offset, length = build(args.reference.read_bytes())
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"INTRO2 sha256={sha256(binary).hexdigest()} patch={offset:#x}+{length:#x}")


if __name__ == "__main__":
    main()
