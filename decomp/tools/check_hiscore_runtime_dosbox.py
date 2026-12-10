#!/usr/bin/env python3
"""Check HISCORE startup, DPMI allocation fallback, and DOS exit diagnostics."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
from shutil import copyfile
import subprocess

from build_hiscore import HISCORE, REFERENCE_SHA256
from build_road_surface import append_payload
from check_boink_dosbox_handoff import SOUND_CONFIG
from check_hiscore_dosbox import COD_ASSETS
from check_road_le_c_call import branch
from check_road_le_checkpoints import SETUP_CFG, patch_road, status_batch
from le_image import load_le


REFERENCE_ALLOCATIONS = (0x3ab, 0x3be, 0x3d1)
CASES = {
    "valid-config-text-mode": (0, None, 7, 'run "rally.exe"'),
    "bad-config-version": (0, "version", 1, "bad setup version"),
    "missing-config": (0, "missing", 1, "bad setup version"),
    "fallback": (1, None, 7, 'run "rally.exe"'),
    "minimum-fallback": (2, None, 7, 'run "rally.exe"'),
    "no-arena": (3, None, 12, "RAM not allocated"),
}


def candidate_allocations(candidate, source):
    patch = json.loads(candidate.with_name("patch.json").read_text())
    if sha256(source).hexdigest() != patch["hiscore_sha256"]:
        raise ValueError("HISCORE.EXE does not match patch.json")
    startup = subprocess.check_output(
        ["objdump", "-d", "-Mintel", "--disassemble=hiscore_start_runtime", candidate.with_name("payload.elf")],
        text=True)
    interrupts = re.findall(r"^\s*([0-9a-f]+):[^\n]*\tint\s+0x31\s*$", startup, re.MULTILINE)
    functions = re.findall(r"\bmov\s+eax,0x(500|501|6)\s*$", startup, re.MULTILINE)
    sites = tuple(int(address, 16) for address in interrupts)
    if len(sites) != 5 or functions != ["500", "501", "501", "501", "6"]:
        raise ValueError("Cannot locate the three DPMI allocation interrupts in the C startup")
    c_entry = int(patch["symbols"]["hiscore_start_runtime"], 16)
    if sites[0] < c_entry or sites[-1] >= load_le(source).file_backed_bytes:
        raise ValueError("DPMI interrupts are outside the C startup payload")
    return sites[1:4]


def run_case(game, dosbox, work, source, rejected, config, free_site):
    layout = load_le(source)
    # STC/NOP gives the allocation caller the usual DPMI failure flag.
    edits = [(layout.data_file_offset + at, "cd31", "f990") for at in rejected]
    if free_site is not None:
        free_call = branch(b"\xe8", free_site, layout.file_backed_bytes)
        edits.append((layout.data_file_offset + free_site, "b802050000cd31", free_call + "9090"))
    binary, patches = patch_road(source, layout, edits)
    if free_site is not None:
        # INT 31h/0502h, return on success, otherwise exit to DOS with marker 100.
        binary, _ = append_payload(binary, bytes.fromhex("b8 02 05 00 00 cd 31 73 07 b8 64 4c 00 00 cd 21 c3"))
    files = [Path("WorldRal/ROOTS.DIR"), *(Path("wrf/DATA") / asset for asset in COD_ASSETS)]
    if config != "missing":
        files.append(SETUP_CFG)
    for path in files:
        (work / path).parent.mkdir(parents=True, exist_ok=True)
        copyfile(game / path, work / path)
    if config == "version":
        path = work / SETUP_CFG
        prepared = path.read_bytes()
        if not prepared.startswith(b"\x0b"):
            raise ValueError("Expected the prepared SETUP.CFG version byte 0Bh")
        path.write_bytes(b"\0" + prepared[1:])
    (work / HISCORE).parent.mkdir()
    (work / HISCORE).write_bytes(binary)
    (work / "CHECK.BAT").write_bytes(status_batch(r"hiscore\hiscore.exe"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", r"cd \WorldRal", "-c", r"call C:\CHECK.BAT", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    with (work / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT, timeout=20, check=True)
    log = (work / "dosbox.log").read_text(errors="replace")
    if "Illegal read" in log or "Illegal write" in log:
        raise ValueError(f"Illegal memory access in {work}")
    status = int((work / "STATUS.TXT").read_bytes().strip())
    console = (work / "GUEST.LOG").read_bytes().decode("cp437").strip()
    return {"dos_exit": status, "console": console, "patches": patches}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game, dosbox, candidate, output = map(Path.resolve, (args.game, args.dosbox, args.candidate, args.output))
    reference, rebuilt = (game / HISCORE).read_bytes(), candidate.read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference HISCORE.EXE")
    allocations = candidate_allocations(candidate, rebuilt)
    patch = json.loads(candidate.with_name("patch.json").read_text())
    layout = load_le(rebuilt)
    free_instruction = bytes.fromhex("b802050000cd31")
    exit_entry = int(patch["symbols"]["hiscore_exit_runtime"], 16)
    free_site = layout.image.find(free_instruction, exit_entry, layout.file_backed_bytes)
    if free_site == -1 or layout.image.find(free_instruction, free_site + 1, layout.file_backed_bytes) != -1:
        raise ValueError("Cannot locate a unique DPMI 0502h instruction in the C exit")
    builds = {"reference": (reference, REFERENCE_ALLOCATIONS, None), "candidate": (rebuilt, allocations, free_site)}
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "builds": {name: sha256(source).hexdigest() for name, (source, _, _) in builds.items()}, "cases": {}}
    output.mkdir(parents=True)
    report_path = output / "report.json"
    for name, (failures, config, status, diagnostic) in CASES.items():
        results = {build: run_case(game, dosbox, output / name / build, source, sites[:failures], config, free)
                   for build, (source, sites, free) in builds.items()}
        report["cases"][name] = results
        report_path.write_text(json.dumps(report, indent=2) + "\n")
        reference_result, candidate_result = results["reference"], results["candidate"]
        if (reference_result["dos_exit"] != status or candidate_result["dos_exit"] != status
                or reference_result["console"] != candidate_result["console"]
                or diagnostic not in reference_result["console"]):
            raise ValueError(f"{name}: expected DOS {status} and {diagnostic!r}; see {report_path}")
        print(f"PASS {name}: DOS {status}", flush=True)


if __name__ == "__main__":
    main()
