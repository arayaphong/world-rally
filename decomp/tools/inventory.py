#!/usr/bin/env python3
"""Inventory the DOS EXEs from a prepared game and associate reference events."""

import argparse
from collections import defaultdict
from hashlib import file_digest, sha256
import json
from pathlib import Path
import re
import struct
from zipfile import ZipFile


FILE_TOKEN = re.compile(
    rb"(?<![A-Za-z0-9_\\])(?:[A-Za-z0-9_]+\\)*[A-Za-z0-9_]+"
    rb"\.(?:raw|dat|mod|cfg|wav|dir|map|cod|pos|obj|maw|chr|lng|sfx|off)\b",
    re.IGNORECASE,
)
ROLE = {
    "RALLY.EXE": "parent program, launched by wrf-runner",
    "SETUP/SETUP.EXE": "startup configuration, RALLY stage 2",
    "LOGO/FADE.EXE": "MicroProse and Team17 logos, RALLY stages 9 and 10",
    "LOGO/SPLIT.EXE": "SPLIT logo, RALLY stage 8",
    "BIGI/BIGI.EXE": "animated opening, RALLY stage 5",
    "START/START.EXE": "main menu, RALLY stage 1",
    "GO/INTRO2.EXE": "cup, driver and name selection, RALLY stage 3",
    "GO/BOINK.EXE": "circuit introduction, RALLY stage 4",
    "ROAD.EXE": "race, RALLY stage 0",
    "GO/GOV.EXE": "post-race results, RALLY stage 6",
    "CREDITS/CREDITS.EXE": "credits, RALLY stage 7",
    "HISCORE/HISORT.EXE": "score sorting, RALLY stage 11",
    "HISCORE/HISCORE.EXE": "score table, RALLY stage 12",
    "ROLLING.EXE": "automatic demo, RALLY stage 13",
    "LOGO/POST.EXE": "additional logo program, startup diagnostic names LOADER.EXE",
}
PRIOR_RESOURCE_EVIDENCE = {
    "HISCORE/HISCORE.EXE": ["WorldRal/HISCORE/HISCORE.DAT"],
    "HISCORE/HISORT.EXE": ["WorldRal/HISCORE/HISCORE.DAT (output)"],
    "ROLLING.EXE": ["wrf/MUSIC/TRACK03.WAV"],
}


def digest(path):
    with path.open("rb") as source:
        return file_digest(source, "sha256").hexdigest()


def word(data, offset):
    return struct.unpack_from("<H", data, offset)[0]


def executable_header(data):
    if len(data) < 64 or data[:2] != b"MZ":
        raise ValueError("expected a DOS MZ executable")
    header_bytes = word(data, 8) * 16
    ip, cs = struct.unpack_from("<HH", data, 0x14)
    entry = header_bytes + cs * 16 + ip
    if not 0x1c <= header_bytes <= entry < len(data):
        raise ValueError("invalid DOS MZ header or entry")
    result = {
        "format": "DOS MZ", "cpu_mode": "x86 real mode, 16 bit",
        "mz_header_bytes": header_bytes, "mz_relocations": word(data, 6),
        "mz_entry": {"cs": cs, "ip": ip, "file_offset": entry},
    }
    extension = struct.unpack_from("<I", data, 0x3c)[0]
    if data[extension:extension + 2] == b"LE":
        owner, offset = struct.unpack_from("<II", data, extension + 0x18)
        result.update(format="DOS MZ + LE", cpu_mode="16-bit x86 stub, 32-bit protected mode",
                      le_entry={"header_file_offset": extension, "object": owner, "offset": offset})
    return result


def lookup_dos_path(value, paths, directories=("WorldRal", "wrf")):
    normal = value.replace("\\", "/").removeprefix("C:").removeprefix("c:").lstrip("/")
    full = paths.get(normal.casefold())
    if full:
        return [full]
    return [paths[key] for root in directories if (key := f"{root}/{normal}".casefold()) in paths]


def trace_resources(trace, paths):
    observed = defaultdict(set)
    current = "WorldRal/RALLY.EXE"
    for line in trace.splitlines():
        if line.startswith("exec_path="):
            current, = lookup_dos_path(line.removeprefix("exec_path="), paths)
        elif match := re.search(r"^\w*(?:read|open)=.*?\bpath=(\S+)", line):
            observed[current].update(path for path in lookup_dos_path(match[1], paths)
                                     if not path.lower().endswith(".exe"))
        elif match := re.match(r"^cfg_event=(?:read|open) .*?\bpath=(\S+)", line):
            observed[current].update(lookup_dos_path(match[1], paths))
    return {key: sorted(value) for key, value in observed.items()}


def string_candidates(data, paths):
    candidates = {}
    for match in FILE_TOKEN.finditer(data):
        name = match[0].decode("ascii")
        for path in lookup_dos_path(name, paths):
            if path not in candidates:
                candidates[path] = {"path": path, "file_offset": match.start(), "literal": name}
    return [candidates[key] for key in sorted(candidates)]


def collect(game, bundle, trace):
    with ZipFile(bundle) as archive:
        manifest = json.loads(archive.read("manifest.json"))
    paths = {p.relative_to(game).as_posix().casefold(): p.relative_to(game).as_posix()
             for p in game.rglob("*") if p.is_file()}
    exes = sorted(path for path in paths.values() if path.lower().endswith(".exe")
                  and path.startswith(("WorldRal/", "wrf/")))
    installed = {p for p in exes if p.startswith("WorldRal/")}
    if installed != {p for p in manifest["installed"] if p.lower().endswith(".exe")}:
        raise ValueError("installed WorldRal EXEs differ from the preparation manifest")
    for relative, expected in manifest["runtime"]["sha256"].items():
        if digest(game / relative) != expected:
            raise ValueError(f"installed runtime does not match the manifest: {relative}")

    # Read the observed contiguous string table, not an inferred stage-to-name mapping.
    rally = (game / "WorldRal/RALLY.EXE").read_bytes()
    names = rally[0x713:].split(b"\0", 16)[:16]
    if len(names) != 16 or any(not name.endswith(b".exe") for name in names):
        raise ValueError("RALLY executable-name table did not match the documented layout")
    dispatch = {name.decode("ascii").replace("\\", "/").upper() for name in names}
    resources = trace_resources(trace, paths)

    patched = {name: patch["patched_sha256"] for name, patch in manifest["patches"].items()}
    patched["LOGO/FADE.EXE"] = manifest["fade"]["unpacked_sha256"]
    groups = {}
    for path in exes:
        logical = path.split("/", 1)[1].upper()
        data = (game / path).read_bytes()
        checksum = sha256(data).hexdigest()
        if logical in patched and checksum != patched[logical]:
            raise ValueError(f"prepared executable does not match the patched digest: {path}")
        if checksum not in groups:
            groups[checksum] = {
                "paths": [], "sha256": checksum, "bytes": len(data), **executable_header(data),
                "role": ROLE.get(logical, "undetermined"),
                "caller": "wrf-runner launcher" if logical == "RALLY.EXE" else (
                    "RALLY.EXE" if logical in dispatch else "undetermined in the prepared game"),
                "reference_run_observed_resources": resources.get(path, []),
                "resources_documented_in_prior_runs": PRIOR_RESOURCE_EVIDENCE.get(logical, []),
                "resource_string_candidates": string_candidates(data, paths) if path not in resources else [],
                "preparation": "LZEXE unpacked" if logical == "LOGO/FADE.EXE" else (
                    "WAV patched" if logical in patched else "no EXE transformation in the manifest"),
            }
        groups[checksum]["paths"].append(path)

    return {
        "bundle_sha256": digest(bundle), "bundle_manifest_format": manifest["format"],
        "source_zip_sha256_declared_by_bundle": manifest["original_zip_sha256"],
        "executable_path_count": len(exes), "distinct_executable_count": len(groups),
        "runtime": {"wrf-runner": "installed Linux launcher target and DOS compatibility host",
                    "libx86emu.so.3": "installed guest CPU engine for DOS children",
                    "X11": "host window and test input", "ALSA": "host audio playback",
                    "DOSBox": "external DOS reference tool, outside the prepared kit"},
        "runtime_sha256": manifest["runtime"]["sha256"],
        "rally_dispatch_names_file_offset": 0x713,
        "rally_dispatch_names": [name.decode("ascii") for name in names],
        "executables": sorted(groups.values(), key=lambda group: group["paths"][0]),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="prepared game root")
    parser.add_argument("bundle", type=Path, help="original preparation zipapp")
    parser.add_argument("trace", type=Path, help="boot-to-Scotland reference trace")
    parser.add_argument("output", type=Path, help="JSON report path")
    args = parser.parse_args()
    report = collect(args.game, args.bundle, args.trace.read_text())
    with args.output.open("x") as output:
        json.dump(report, output, indent=2)
        output.write("\n")
    print(f"Found {report['executable_path_count']} EXE paths and "
          f"{report['distinct_executable_count']} distinct binaries")


if __name__ == "__main__":
    main()
