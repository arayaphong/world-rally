#!/usr/bin/env python3
"""Check the C RAW and PAR readers on Linux and in a DOS LE probe."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
from struct import pack, unpack_from
import subprocess
import sys
from tempfile import TemporaryDirectory

sys.dont_write_bytecode = True
from build_setup import SOURCE, build

PROBE = SOURCE.parents[1] / "tests/indexed_media_probe.c"
SOURCES = [PROBE, SOURCE.parents[3] / "src/shared/indexed_media.c"]
RAW_DIMENSIONS = {
    "ASIZ9": (260, 420), "BIZLOGO": (214, 162), "BI_BG0": (320, 200),
    "BI_BG1": (320, 200), "GIRL600": (320, 600), "INTROBCK": (640, 200),
    "INTROP3": (320, 460), "TITLE": (300, 112),
}
PAR_DIMENSIONS = {
    **{f"ASIZ{i}": (width, 200) for i, width in
       enumerate((128, 124, 100, 76, 114, 136, 138, 132), 1)},
    "INTROP1": (320, 460), "INTROP2": (320, 460), "KOSHF": (172, 200),
    "MATF": (158, 200), "SMILSZ1": (360, 380), "SMILSZ2": (360, 380),
}
INVALID = (0, 0, 0, 0, 0)


def fnv(data):
    value = 2166136261
    for byte in data:
        value = ((value ^ byte) * 16777619) & 0xffffffff
    return value


def expected_raw(data, width, height):
    if unpack_from(">HHH", data, 8) != (width, height, 256) or len(data) != 800 + width * height:
        raise ValueError("unexpected RAW dimensions")
    return width, height, width * height, fnv(data[32:800]), fnv(data[800:])


def expected_par(data, width, height):
    size = width * height
    on_zero = bytearray(size)
    on_white = bytearray(b"\xff" * size)
    row_offset = 0
    for y in range(height):
        link, = unpack_from("<I", data, row_offset)
        boundary = len(data) if link == 0xffffffff else link
        if (link == 0xffffffff) != (y == height - 1) or not row_offset < boundary <= len(data):
            raise ValueError(f"invalid PAR link at {row_offset:#x}")
        cursor = row_offset + 20
        x = -0x1ffe
        while cursor + 4 <= boundary:
            skip, = unpack_from("<H", data, cursor + 2)
            x += skip
            cursor += 4
            if cursor + 4 > boundary:
                break
            count, = unpack_from("<H", data, cursor + 2)
            cursor += 4
            if not 0 <= x <= width - count or cursor + count > boundary:
                raise ValueError(f"invalid PAR literal at {cursor:#x}")
            pixels = data[cursor:cursor + count]
            start = y * width + x
            on_zero[start:start + count] = pixels
            on_white[start:start + count] = pixels
            x += count
            cursor += count
        if x != width + 0x1fff:
            raise ValueError(f"unexpected PAR width at {row_offset:#x}")
        row_offset = boundary
    return width, height, size, fnv(on_zero), fnv(on_white)


def synthetic_cases():
    raw = b"mhwanh\0\x04" + pack(">HHH", 2, 1, 256) + bytes(18)
    palette = bytes(range(256)) * 3
    raw += palette + b"\x03\x05"
    # First row stays transparent. Second row has two pixels including palette index 0.
    blank = pack("<5IHH", 24, 0, 0x2003, 0, 0, 0, 0x4001)
    drawn = pack("<5IHHHH", 0xffffffff, 0, 1, 0, 0, 0, 0x1fff, 0x1fff, 2)
    drawn += b"\x00\xff" + pack("<HH", 2, 0x2000) + b"\xab\xcd"
    par = blank + drawn
    return {
        "SMALL.RAW": (raw, (2, 1, 2, fnv(palette), fnv(b"\x03\x05"))),
        "SMALL.PAR": (par, (4, 2, 8, fnv(b"\0\0\0\0\0\0\xff\0"),
                            fnv(b"\xff\xff\xff\xff\xff\0\xff\xff"))),
        "BADEXT.RAW": (b"bad" + raw[3:], INVALID),
        "CUT.RAW": (raw[:-1], INVALID),
        "WIDE.RAW": (raw[:8] + pack(">HH", 65535, 65535) + raw[12:], INVALID),
        "COLORS.RAW": (raw[:12] + pack(">H", 255) + raw[14:], INVALID),
        "CYCLE.PAR": (par[:24] + pack("<I", 24) + par[28:], INVALID),
        "PASTEND.PAR": (pack("<I", len(par) + 1) + par[4:], INVALID),
        "NOSENT.PAR": (pack("<I", len(par)) + par[4:], INVALID),
        "CUT.PAR": (par[:53], INVALID),
        "WIDTH.PAR": (par[:22] + pack("<H", 0x4003) + par[24:], INVALID),
        "GUARD.PAR": (par[:46] + pack("<H", 0x1ffd) + par[48:], INVALID),
    }


def verify(stub, assets, dosbox):
    cases = {}
    for suffix, dimensions, expected in (("RAW", RAW_DIMENSIONS, expected_raw),
                                         ("PAR", PAR_DIMENSIONS, expected_par)):
        for name, (width, height) in dimensions.items():
            filename = f"{name}.{suffix}"
            data = (assets / filename).read_bytes()
            cases[filename] = data, expected(data, width, height)
    synthetic = synthetic_cases()
    cases.update(synthetic)
    binary = build(stub, SOURCES, entry_point="main", module="media")
    with TemporaryDirectory(prefix="wrf-indexed-media-") as directory:
        work = Path(directory)
        records = bytearray()
        for name, (data, _) in cases.items():
            (work / name).write_bytes(data)
            records += name.split(".")[1][:1].encode("ascii") + name.encode("ascii").ljust(13, b"\0")
        (work / "LIST.BIN").write_bytes(records)
        subprocess.run(["gcc", "-std=c17", "-O2", "-Wall", "-Wextra", "-Werror",
                        "-fsanitize=undefined", "-fno-sanitize-recover=all", *SOURCES,
                        "-o", work / "media-probe"], check=True)
        subprocess.run([work / "media-probe"], cwd=work, timeout=20, check=True)
        output = work / "MEDIA.OUT"
        host = output.read_bytes()
        output.unlink()
        (work / "MEDIA.EXE").write_bytes(binary)
        (work / "PROBE.BAT").write_bytes(b"@echo off\r\nMEDIA.EXE\r\n"
                                         b"if errorlevel 1 goto done\r\necho PASS > RESULT.TXT\r\n:done\r\n")
        command = [dosbox, "--noprimaryconf", "--nolocalconf", "-c", "mount c .", "-c", "c:",
                   "-c", "call probe.bat", "-c", "exit"]
        run = subprocess.run(command, cwd=work, env={**os.environ, "SDL_AUDIODRIVER": "dummy",
                             "SDL_VIDEODRIVER": "offscreen"}, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, timeout=60, check=True)
        result = work / "RESULT.TXT"
        if not result.exists() or result.read_text().strip() != "PASS" or not output.exists():
            raise ValueError(f"DOS probe failed:\n{run.stdout}")
        dos = output.read_bytes()

    report = {"stub_input_sha256": sha256(stub.read_bytes()).hexdigest(),
              "dos_le_sha256": sha256(binary).hexdigest(), "host_and_dos_match": True,
              "raw_files": len(RAW_DIMENSIONS), "par_files": len(PAR_DIMENSIONS),
              "par_rows": sum(height for _, height in PAR_DIMENSIONS.values()),
              "synthetic_valid": sum(result != INVALID for _, result in synthetic.values()),
              "synthetic_invalid": sum(result == INVALID for _, result in synthetic.values()),
              "files": {}}
    if len(host) != 20 * len(cases) or len(dos) != len(host):
        raise ValueError(f"unexpected probe report size: host {len(host)} DOS {len(dos)}")
    for index, (name, (data, expected)) in enumerate(cases.items()):
        host_values = unpack_from("<5I", host, 20 * index)
        dos_values = unpack_from("<5I", dos, 20 * index)
        if host_values != expected or dos_values != expected:
            raise ValueError(f"{name}: expected {expected}, host {host_values}, DOS {dos_values}")
        width, height, size, first_hash, second_hash = expected
        entry = {"sha256": sha256(data).hexdigest(), "valid": expected != INVALID}
        if expected != INVALID:
            keys = ("palette_fnv1a32", "pixels_fnv1a32") if name.endswith(".RAW") else (
                "over_zero_fnv1a32", "over_255_fnv1a32")
            entry.update(width=width, height=height, pixel_count=size)
            entry.update(zip(keys, (f"{first_hash:08x}", f"{second_hash:08x}")))
        report["files"][name] = entry
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stub", type=Path, help="prepared SETUP.EXE providing the shared DOS extender")
    parser.add_argument("assets", type=Path, help="prepared wrf/BIGI asset directory")
    parser.add_argument("dosbox", type=Path, help="DOSBox Staging executable")
    parser.add_argument("output", type=Path, help="new JSON verification report")
    args = parser.parse_args()
    report = verify(args.stub.resolve(), args.assets.resolve(), args.dosbox.resolve())
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print(f"PASS: {report['raw_files']} RAW, {report['par_files']} PAR ({report['par_rows']} rows), "
          f"{report['synthetic_valid'] + report['synthetic_invalid']} synthetic cases")


if __name__ == "__main__":
    main()
