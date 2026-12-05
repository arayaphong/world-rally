#!/usr/bin/env python3
"""Patch the prepared SETUP and provide the shared freestanding DOS LE build helpers."""

import argparse
from hashlib import sha256
from pathlib import Path
import struct
import subprocess
from tempfile import TemporaryDirectory

SOURCE = Path(__file__).resolve().parents[1] / "src/dos"
PAGE = 4096
STUB_SHA256 = "553c9f390ddec2c879ea0031562ab06c471fad9002b70e87ee4f678b3a80c647"

SETUP_REFERENCE_SHA256 = "58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8"
SETUP_WRITE = 0x10217
SETUP_HANDLE = 0x10110
SETUP_ORIGINAL_WRITE = bytes.fromhex("50 53 b8 00 40 00 00 8b 1d 10 01 01 00 cd 21 5b 58 c3")
SETUP_C_LEAF = bytes.fromhex("b8 00 40 00 00 53 8b 1d 10 01 01 00 cd 21 5b c3")


def extender(path):
    # The SHA-256 covers exactly the shared DOS extender, ending at the LE header.
    with path.open("rb") as f:
        header = f.read(64)
        if len(header) != 64 or header[:2] != b"MZ":
            raise ValueError("expected a prepared DOS MZ with the PMODE/W extender")
        offset, = struct.unpack_from("<I", header, 0x3c)
        if offset != 0x2728:
            raise ValueError("unrecognized PMODE/W extender length")
        f.seek(0)
        stub = f.read(offset)
        if sha256(stub).hexdigest() != STUB_SHA256 or f.read(4) != b"LE\0\0":
            raise ValueError("unrecognized PMODE/W extender or missing LE signature")
    return stub


def compile_dos_leaf(work, source):
    """Extract a relocation-free i386 leaf routine for an in-place patch."""
    obj = work / "leaf.o"
    code = work / "leaf.bin"
    subprocess.run(["gcc", "-m32", "-march=i386", "-Os", "-ffreestanding",
                    "-fomit-frame-pointer", "-fno-pic", "-fno-pie", "-fno-stack-protector",
                    "-fno-asynchronous-unwind-tables", "-fno-unwind-tables",
                    "-Wall", "-Wextra", "-Werror", "-c", source, "-o", obj], check=True)
    relocations = subprocess.check_output(["objdump", "-r", "-j", ".text", obj], text=True)
    if "R_386_" in relocations:
        raise ValueError("patch leaf must not need address relocations")
    subprocess.run(["objcopy", "-O", "binary", "--only-section=.text", obj, code], check=True)
    return code.read_bytes()


def compile_program(directory, sources, entry_point="setup_main", *, source_flags=None):
    source_flags = source_flags or {}
    objects = []
    for index, source in enumerate([SOURCE / "setup_entry.S", *sources]):
        obj = directory / f"{index}.o"
        subprocess.run(["gcc", "-m32", "-march=i386", "-Os", "-ffreestanding",
                        "-fno-pie", "-fno-stack-protector", "-fno-asynchronous-unwind-tables",
                        "-Wall", "-Wextra", "-Werror", f"-DLE_MAIN={entry_point}",
                        *source_flags.get(source, ()),
                        "-c", source, "-o", obj], check=True)
        objects.append(obj)
    elf = directory / "program.elf"
    out = directory / "image.bin"
    subprocess.run(["ld", "-m", "elf_i386", "--emit-relocs", "--build-id=none",
                    "--no-warn-rwx-segments", "-T", SOURCE / "setup.ld", "-o", elf, *objects], check=True)
    subprocess.run(["objcopy", "-O", "binary", "--only-section=.image", elf, out], check=True)
    image = out.read_bytes()
    listing = subprocess.check_output(["objdump", "-r", "-j", ".image", elf], text=True)
    fixups = []
    for line in listing.splitlines():
        parts = line.split()
        if len(parts) < 2 or not parts[1].startswith("R_386_"):
            continue
        if parts[1] in {"R_386_PC32", "R_386_PLT32", "R_386_GOTPC", "R_386_GOTOFF"}:
            continue  # Relative references stay within the same LE object.
        if parts[1] != "R_386_32":
            raise ValueError(f"unsupported i386 relocation: {line}")
        at = int(parts[0], 16)
        target, = struct.unpack_from("<I", image, at)
        if target >= len(image):
            raise ValueError(f"absolute relocation outside object 1: {line}")
        fixups.append((at, target))
    if not fixups or image[0] != 0xe9:
        raise ValueError("missing entry jump or relocatable C entry address")
    return image, sorted(fixups)


def make_le(stub, image, fixups, module="setup"):
    page_count = (len(image) + PAGE - 1) // PAGE
    records_by_page = [bytearray() for _ in range(page_count)]
    for at, target in fixups:
        target_format = "I" if target > 0xffff else "H"
        flags = 0x10 if target > 0xffff else 0
        # A dword crossing a boundary has a fixup record on both pages.
        for page in range(at // PAGE, (at + 3) // PAGE + 1):
            records_by_page[page] += struct.pack("<BBhB" + target_format, 7, flags,
                                                 at - page * PAGE, 1, target)
    records = bytearray()
    fixup_page_table = bytearray()
    for page in records_by_page:
        fixup_page_table += struct.pack("<I", len(records))
        records += page
    fixup_page_table += struct.pack("<I", len(records))

    # One code/data object and a zero-filled stack in a second object.
    header = bytearray(0xc4)
    header[:4] = b"LE\0\0"
    stack_size = 0x1000
    objects = struct.pack("<12I", len(image), 0x10000, 0x2045, 1, page_count, 0,
                          stack_size, 0x10000 + page_count * PAGE, 0x2043, page_count + 1, 0, 0)
    pages = b"".join(i.to_bytes(3, "big") + b"\0" for i in range(1, page_count + 1))
    module_name = module.encode("ascii")
    names = bytes([len(module_name)]) + module_name + b"\0\0\0"
    names_at = len(header) + len(objects) + len(pages)
    entries_at = names_at + len(names)
    pages_at = entries_at + 1
    records_at = pages_at + len(fixup_page_table)
    imports_at = records_at + len(records)
    tables_end = imports_at + 1
    data_at = (len(stub) + tables_end + 511) & ~511
    # Relative offsets address tables from the LE header. The page data offset
    # at 80h is absolute from the start of the bound MZ file.
    words = {
        0x08: 0x10002, 0x10: 0x200, 0x14: page_count, 0x18: 1, 0x20: 2,
        0x24: stack_size, 0x28: PAGE, 0x2c: len(image) - (page_count - 1) * PAGE,
        0x30: tables_end - pages_at, 0x38: tables_end - len(header),
        0x40: len(header), 0x44: 2, 0x48: len(header) + len(objects),
        0x50: names_at, 0x58: names_at, 0x5c: entries_at, 0x68: pages_at,
        0x6c: records_at, 0x70: imports_at, 0x78: imports_at, 0x80: data_at,
    }
    for offset, value in words.items():
        struct.pack_into("<I", header, offset, value)
    bound = stub + header + objects + pages + names + b"\0" + fixup_page_table + records + b"\0"
    return bound.ljust(data_at, b"\0") + image


def build(stub_source, sources, *, entry_point="setup_main", module="setup"):
    with TemporaryDirectory(prefix="wrf-le-build-") as directory:
        image, fixups = compile_program(Path(directory), sources, entry_point)
    return make_le(extender(stub_source), image, fixups, module)


def build_setup_patch(reference):
    from le_image import load_le

    if sha256(reference).hexdigest() != SETUP_REFERENCE_SHA256:
        raise ValueError("expected the prepared WorldRal/SETUP/SETUP.EXE")
    le = load_le(reference)
    offset = le.data_file_offset + SETUP_WRITE
    end = offset + len(SETUP_ORIGINAL_WRITE)
    fixups = {(fixup.source_offset, fixup.target_offset) for fixup in le.fixups
              if SETUP_WRITE - 3 <= fixup.source_offset < SETUP_WRITE + len(SETUP_ORIGINAL_WRITE)}
    if fixups != {(SETUP_WRITE + 9, SETUP_HANDLE)} or reference[offset:end] != SETUP_ORIGINAL_WRITE:
        raise ValueError("unexpected SETUP DOS write routine or handle fixup")

    with TemporaryDirectory(prefix="wrf-setup-patch-") as directory:
        leaf = compile_dos_leaf(Path(directory), SOURCE / "setup.c")
    if leaf != SETUP_C_LEAF:
        raise ValueError("compiled SETUP write must keep the DOS register and LE fixup contract")
    # Save EAX around the C leaf. The absolute operand stays at the original fixup.
    patch = b"\x50" + leaf[:-1] + b"\x58\xc3"
    return reference[:offset] + patch + reference[end:], offset


def main():
    parser = argparse.ArgumentParser(description="Patch the config writer in the prepared DOS SETUP.EXE")
    parser.add_argument("reference", type=Path, help="prepared WorldRal/SETUP/SETUP.EXE")
    parser.add_argument("output", type=Path, help="new locally patched SETUP.EXE")
    args = parser.parse_args()
    binary, offset = build_setup_patch(args.reference.read_bytes())
    with args.output.open("xb") as output:
        output.write(binary)
    print(f"SETUP sha256={sha256(binary).hexdigest()} patch={offset:#x}+{len(SETUP_ORIGINAL_WRITE):#x}")

if __name__ == "__main__":
    main()
