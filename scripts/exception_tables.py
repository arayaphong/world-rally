"""Find functions that lost their exception table when the program was linked.

GNU ld (seen with 2.42 and 2.46.1) shrinks .eh_frame. An entry holds the distance to the exception table of
its function. If that distance is 0 before the shrinking, ld takes it for "no table" and leaves it at 0. An
exception then passes the function without its catch blocks and destructors. Any change of the layout, such
as another order of the object files, avoids it. Example:

    python3 -B scripts/exception_tables.py build/native-game/rally build/native-game/modules/*.so
"""
from pathlib import Path
import re
import struct
import subprocess
import sys


def functions_without_table(path):
    """Return the names of the functions in an x86-64 ELF file that need a table and have none."""
    sections = subprocess.check_output(["readelf", "-SW", path], text=True)
    found = re.search(r"\] \.eh_frame\s+\S+\s+([0-9a-f]+) ([0-9a-f]+) ([0-9a-f]+)", sections)
    if not found:
        return []
    address, offset, size = (int(number, 16) for number in found.groups())
    frames = Path(path).read_bytes()[offset:offset + size]
    at, lost = 0, []
    while at < size:
        length, owner = struct.unpack_from("<Ii", frames, at) if size - at >= 8 else (0, 0)
        if length and owner:
            info = at + 4 - owner + 9
            if b"L" in frames[info:frames.index(b"\0", info)]:
                start, = struct.unpack_from("<i", frames, at + 8)
                table, = struct.unpack_from("<i", frames, at + 17)
                if not table:
                    lost.append(address + at + 8 + start)
        at += 4 + length
    if not lost:
        return []
    return subprocess.check_output(["addr2line", "-f", "-C", "-e", path, *map(hex, lost)], text=True).splitlines()[::2]


def require_tables(path):
    if lost := functions_without_table(path):
        raise ValueError(f"the linker lost the exception tables of {', '.join(lost)} in {path}; "
                         "change the order of the object files, see scripts/exception_tables.py")


if __name__ == "__main__":
    for name in sys.argv[1:]:
        require_tables(name)
    print(f"PASS: {len(sys.argv) - 1} files have all exception tables")
