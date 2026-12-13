"""Install the in-place C shared-state copy used by BIGI and BOINK."""

from pathlib import Path
from tempfile import TemporaryDirectory

from build_setup import SOURCE, compile_dos_leaf
from le_image import load_le

ORIGINAL_COPY = bytes.fromhex("b9 18 00 00 00 c1 e1 03 83 c1 1b f3 a4")
C_COPY = bytes.fromhex("b9 db 00 00 00 c1 e1 00 83 c1 00 f3 a4")


def patch_copy_sites(reference, sites):
    le = load_le(reference)
    with TemporaryDirectory(prefix="wrf-scene-copy-") as directory:
        leaf = compile_dos_leaf(Path(directory), SOURCE / "scene_state_copy.c")
    # Inline only the four instructions. The original caller restores registers and returns.
    if leaf != C_COPY + b"\xc3":
        raise ValueError("compiled scene copy must keep its original register and instruction-count contract")
    result = bytearray(reference)
    offsets = []
    for position in sites:
        offset = le.data_file_offset + position
        end = offset + len(ORIGINAL_COPY)
        if (reference[offset:end] != ORIGINAL_COPY
                or any(position - 3 <= fixup.source_offset < position + len(ORIGINAL_COPY)
                       for fixup in le.fixups)):
            raise ValueError(f"unexpected copy instructions or fixup at {offset:#x}")
        result[offset:end] = leaf[:-1]
        offsets.append(offset)
    return bytes(result), offsets
