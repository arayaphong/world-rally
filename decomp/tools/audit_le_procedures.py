#!/usr/bin/env python3
"""Index Ghidra procedures in analysis images derived from prepared DOS LE files."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess
from tempfile import TemporaryDirectory

from le_image import load_le


SCRIPT_DIR = Path(__file__).resolve().parent / "ghidra"
LE_STARTUP = re.compile(
    r"^le_object=1 base=([0-9a-f]+) entry_offset=([0-9a-f]+)\n"
    r"le_fixup=([0-9a-f]+) target=([0-9a-f]+) value=([0-9a-f]+)\n"
    r"le_entry=[0-9a-f]+:([0-9a-f]+) cs_base=0 cr0=1 code_bits=32\n"
    r"le_stack=[^\n]+\n"
    r"le_jump=opcode=e9 rel32=([0-9a-f]+)\n"
    r"le_next=[0-9a-f]+:[0-9a-f]+ object_offset=([0-9a-f]+)$",
    re.MULTILINE,
)


def write_analysis_elf(work, path, le):
    """Use ELF to describe the relocated image and its entry point to Ghidra."""
    (work / "image.bin").write_bytes(le.image)
    (work / "image.ld").write_text(
        f"""OUTPUT_FORMAT(elf32-i386)
ENTRY(wrf_entry)
PHDRS {{
    image PT_LOAD FLAGS(7);
    stack PT_LOAD FLAGS(6);
}}
SECTIONS {{
    .text {le.image_base:#x} : {{ *(.text) }} :image
    wrf_entry = {le.image_base + le.entry_offset:#x};
    .wrf_stack {le.stack_base:#x} (NOLOAD) : {{ . += {le.stack_size:#x}; }} :stack
    /DISCARD/ : {{ *(.note*) *(.comment*) }}
}}
""",
        encoding="ascii",
    )
    subprocess.run(["objcopy", "-I", "binary", "-O", "elf32-i386", "-B", "i386",
                    "--rename-section", ".data=.text,alloc,load,code,data,contents",
                    "image.bin", "image.o"], cwd=work, check=True)
    subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "--no-warn-rwx-segments",
                    "-T", "image.ld", "-o", path, "image.o"], cwd=work, check=True)
    with path.open("rb") as source:
        header = source.read(28)
    if header[:6] != b"\x7fELF\x01\x01" or struct.unpack_from("<I", header, 24)[0] != (
            le.image_base + le.entry_offset):
        raise ValueError(f"ELF analysis entry differs from LE: {path}")


def translate_functions(raw, output, le, backed_size):
    def offset(address):
        result = int(address, 16) - le.image_base
        if not 0 <= result < len(le.image):
            raise ValueError(f"{raw.name}: analysis address outside LE object 1: {address}")
        return result

    entries = set()
    thunks = 0
    with raw.open(encoding="ascii") as source, output.open("x", newline="", encoding="ascii") as stream:
        rows = csv.writer(stream, lineterminator="\n")
        rows.writerow(("analysis_address", "object_offset", "file_offset",
                       "kind", "thunk_analysis_target", "body_object_ranges_inclusive"))
        for address, thunk, target, ranges in csv.reader(source):
            relative = offset(address)
            if relative in entries:
                raise ValueError(f"{raw.name}: duplicate procedure offset: {relative:#x}")
            entries.add(relative)
            thunks += thunk == "true"
            body = []
            for interval in ranges.split():
                start, end = map(offset, interval.split("-"))
                body.append(f"{start:#x}-{end:#x}")
            file_offset = f"{le.data_file_offset + relative:#x}" if relative < backed_size else ""
            rows.writerow((f"0x{address}", f"{relative:#x}", file_offset,
                           "thunk" if thunk == "true" else "entry", f"0x{target}" if target else "",
                           " ".join(body)))

    if le.entry_offset not in entries:
        raise ValueError(f"{raw.name}: no procedure at the declared LE entry")
    return entries, thunks


def translate_indirect(raw, output, le, entries):
    count = 0
    with raw.open(encoding="ascii") as source, \
            output.open("x", newline="", encoding="ascii") as stream:
        rows = csv.writer(stream, lineterminator="\n")
        rows.writerow(("procedure_object_offset", "instruction_object_offset", "flow"))
        for entry, instruction, flow in csv.reader(source):
            procedure = int(entry, 16) - le.image_base
            site = int(instruction, 16) - le.image_base
            if procedure not in entries or not 0 <= site < len(le.image):
                raise ValueError(f"{raw.name}: invalid indirect instruction: {entry} at {instruction}")
            rows.writerow((f"{procedure:#x}", f"{site:#x}", flow))
            count += 1
    return count


def reference_entries(trace, inputs):
    entries = {}
    for execution in trace.split("\nexec_path=")[1:]:
        dos_path = execution.splitlines()[0]
        name = Path(dos_path.replace("\\", "/")).stem.upper()
        if name not in inputs:
            continue
        match = LE_STARTUP.search(execution)
        if match is None:
            raise ValueError(f"incomplete LE startup in reference trace: {dos_path}")
        base, entry, source, target, value, eip, rel32, destination = (
            int(part, 16) for part in match.groups()
        )
        le = inputs[name][2]
        first = le.first_fixup
        jump, delta = struct.unpack_from("<Bi", le.image, le.entry_offset)
        if (entry != le.entry_offset or eip != base + entry or jump != 0xe9
                or rel32 != (delta & 0xffffffff) or destination != entry + 5 + delta
                or first is None or source != first.source_offset or target != first.target_offset
                or value != base + target):
            raise ValueError(f"LE analysis mapping differs from reference trace: {dos_path}")
        entries[name] = {"object_base": base, "entry_offset": entry, "jump_target_offset": destination,
                         "first_fixup_source": source, "first_fixup_target": target,
                         "first_fixup_value": value}
    if not entries:
        raise ValueError("no selected LE module has a startup record in the reference trace")
    return entries


def collect(game, baseline, ghidra, output, only, trace):
    binaries = [entry for entry in json.loads(baseline.read_text())["executables"]
                if entry["format"] == "DOS MZ + LE"]
    if only:
        binaries = [entry for entry in binaries if Path(entry["paths"][0]).stem.upper() in only]
        if {Path(entry["paths"][0]).stem.upper() for entry in binaries} != only:
            raise ValueError("unknown name passed to --only")
    properties = ghidra / "Ghidra/application.properties"
    version, = (line.partition("=")[2] for line in properties.read_text().splitlines()
                if line.startswith("application.version="))
    output.mkdir()

    with TemporaryDirectory(prefix="wrf-le-audit-") as temporary:
        work = Path(temporary)
        programs = work / "programs"
        programs.mkdir()
        raw_output = work / "raw"
        raw_output.mkdir()
        inputs = {}
        for entry in binaries:
            relative = entry["paths"][0]
            source = (game / relative).read_bytes()
            checksum = sha256(source).hexdigest()
            if checksum != entry["sha256"] or len(source) != entry["bytes"]:
                raise ValueError(f"prepared executable differs from baseline: {relative}")
            le = load_le(source)
            if le.entry_offset != entry["le_entry"]["offset"]:
                raise ValueError(f"LE entry differs from baseline: {relative}")
            name = Path(relative).stem.upper()
            if name in inputs:
                raise ValueError(f"ambiguous executable name: {name}")
            inputs[name] = (relative, checksum, le)
            write_analysis_elf(work, programs / f"{name}.elf", le)

        runtime = reference_entries(trace.read_text(), inputs) if trace else {}
        with (output / "headless.log").open("x") as log:
            subprocess.run(
                [ghidra / "support/analyzeHeadless", work, "wrf-le", "-deleteProject",
                 "-max-cpu", "1", "-analysisTimeoutPerFile", "300", "-import",
                 *sorted(programs.glob("*.elf")),
                 "-scriptPath", SCRIPT_DIR, "-scriptlog", work / "script.log",
                 "-log", work / "application.log", "-postScript", "ExportLeProcedures.java", raw_output],
                stdout=log, stderr=subprocess.STDOUT, check=True,
            )

        modules = {}
        for name, (path, checksum, le) in inputs.items():
            procedures = f"{name}-procedures.csv"
            indirect = f"{name}-indirect.csv"
            entries, thunks = translate_functions(raw_output / f"{name}.elf.entries",
                                                  output / procedures, le, le.file_backed_bytes)
            unresolved = translate_indirect(raw_output / f"{name}.elf.indirect", output / indirect, le, entries)
            modules[name] = {
                "path": path, "sha256": checksum,
                "relocated_image_sha256": sha256(le.image).hexdigest(),
                "mapping": le.report(),
                "reference_startup": runtime.get(name),
                "procedures": {"file": procedures, "entries": len(entries), "thunks": thunks},
                "unresolved_indirect": {"file": indirect, "count": unresolved},
            }
            print(f"{name}: {len(entries)} procedure entries, {unresolved} unresolved indirect sites")
        report = {"ghidra_version": version, "discovery": "static Ghidra auto-analysis", "modules": modules}
        (output / "le-procedures.json").write_text(json.dumps(report, indent=2) + "\n", encoding="ascii")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("ghidra", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--only", metavar="NAME", action="append", help="analyze only this LE module")
    parser.add_argument("--reference-trace", type=Path, help="verify observed LE startup coordinates")
    args = parser.parse_args()
    collect(args.game.resolve(), args.baseline, args.ghidra.resolve(), args.output.resolve(),
            {name.upper() for name in args.only or ()}, args.reference_trace)


if __name__ == "__main__":
    main()
