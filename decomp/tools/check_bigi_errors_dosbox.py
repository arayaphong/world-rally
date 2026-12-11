#!/usr/bin/env python3
"""Check BIGI resource and startup failure paths against the DOSBox reference."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys

sys.dont_write_bytecode = True
from build_rally import build
from capture_phase_1_4 import CONFIG, digest, write_json
from check_bigi_dosbox import bigi_fixture, copy_bigi_wav
from check_boink_dosbox_errors import snapshot

TESTS = Path(__file__).resolve().parents[1] / "tests"
BIGI = "WorldRal/BIGI/BIGI.EXE"
ROOTS = "WorldRal/ROOTS.DIR"
SETUP = "WorldRal/SETUP/SETUP.CFG"
MUSIC = "wrf/MUSIC/TRACK19.WAV"


def cases(game, out):
    # bigi_fixture lists exactly the PAR/RAW assets expected in this scene.
    inventory = out / "inventory"
    inventory.mkdir()
    bigi_fixture(game, inventory)
    assets = sorted(p.relative_to(inventory).as_posix() for p in (inventory / "wrf/BIGI").iterdir())
    return {"baseline": (None, None), "text-mode": (None, None),
            "missing-config": (SETUP, None), "empty-config": (SETUP, b""),
            "short-config": (SETUP, (game / SETUP).read_bytes()[:1]),
            "config-with-trailing-data": (SETUP, (game / SETUP).read_bytes() + b"EXTRA"),
            "bad-config-signature": (SETUP, bytes(1) + (game / SETUP).read_bytes()[1:]),
            "missing-music": (MUSIC, None), "short-wav-header": (MUSIC, b"RIFF"),
            "missing-roots": (ROOTS, None), "empty-roots": (ROOTS, b""),
            "single-root": (ROOTS, b"C:\\WorldRal\r\n"), "one-byte-root": (ROOTS, b"C"),
            "missing-resource-root-newline": (ROOTS, (game / ROOTS).read_bytes().rstrip(b"\r\n")),
            **{f"missing-{p.stem.lower()}": (p.relative_to(inventory).as_posix(), None)
               for p in sorted((inventory / "wrf/DATA").glob("*.COD"))},
            "missing-media-root": (ROOTS, b"C:\\WorldRal\r\nC:\\missing\r\n"),
            **{f"missing-{Path(path).stem.lower()}": (path, None) for path in assets}}


def run_case(game, dosbox, binary, probe, name, inputs, work, *, prepare=None):
    work.mkdir(parents=True)
    bigi_fixture(game, work)
    copy_bigi_wav(game, work)
    shutil.copyfile(binary, work / BIGI)
    (work / "CHECK.EXE").write_bytes(probe)
    # Match the 219-byte pre-BIGI state in the reference RALLY trace.
    state = bytearray(219)
    state[0xcf:0xd3] = b"\xff" * 4
    (work / "STATE.BIN").write_bytes(state)
    if name == "text-mode":
        (work / "MODE.BIN").write_bytes(b"\1")
    rel, contents = inputs
    if rel:
        path = work / rel
        if contents is None:
            path.unlink()
        else:
            path.write_bytes(contents)
    if prepare is not None:
        prepare(work)
    (work / "RUN.BAT").write_bytes(b"@echo off\r\nCHECK.EXE > C:\\CONSOLE.TXT\r\n")
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for setting in CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"))
    env = dict(os.environ, SDL_AUDIODRIVER="dummy", SDL_VIDEODRIVER="offscreen")
    with (work / "dosbox.log").open("w") as log:
        try:
            completed = subprocess.run(command, cwd=work, env=env, stdout=log,
                                       stderr=subprocess.STDOUT, timeout=50)
        except subprocess.TimeoutExpired:
            return {"result": "timeout"}
    result = {"result": "returned" if (work / "RETURN.BIN").exists() else "missing-dos-status",
              "dosbox_exit": completed.returncode}
    for side in ("before", "after"):
        if (work / f"{side.upper()}.BIN").is_file():
            result[side] = snapshot(work, f"{side.upper()}.BIN")
    if (work / "RETURN.BIN").exists():
        result["status"], = struct.unpack("<H", (work / "RETURN.BIN").read_bytes())
    if (work / "CONSOLE.TXT").is_file():
        result["console"] = (work / "CONSOLE.TXT").read_bytes().decode("cp437").strip()
    if (work / "WAVERROR.TXT").is_file():
        result["wav_error"] = (work / "WAVERROR.TXT").read_bytes().decode("cp437").strip()
    diagnostic = (work / "dosbox.log").read_text(errors="replace")
    result["illegal_reads"] = diagnostic.count("Illegal read")
    result["illegal_writes"] = diagnostic.count("Illegal write")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--cases", nargs="+", metavar="NAME", help="limit to the listed cases")
    args = parser.parse_args()
    game, dosbox, candidate, work = (p.resolve() for p in (args.game, args.dosbox, args.candidate, args.output))
    work.mkdir(parents=True)
    probe, _ = build([TESTS / "bigi_dosbox_error_probe.c"])
    variants = {"reference": game / BIGI, "candidate": candidate}
    suite = cases(game, work)
    if args.cases:
        suite = {name: suite[name] for name in args.cases}
    report = {"binaries": {name: digest(path) for name, path in variants.items()},
              "dosbox_sha256": digest(dosbox), "config": CONFIG, "cases": {}, "differences": []}
    with ThreadPoolExecutor(max_workers=2) as pool:
        for name, inputs in suite.items():
            tasks = {role: pool.submit(run_case, game, dosbox, binary, probe, name, inputs, work / name / role)
                     for role, binary in variants.items()}
            observations = {role: task.result() for role, task in tasks.items()}
            a, b = observations.values()
            if a.get("result") != "returned" or a != b:
                report["differences"].append(name)
            report["cases"][name] = observations
            write_json(work / "comparison.json", report)
            print(f"{name}: {a.get('status', a['result'])} / {b.get('status', b['result'])}", flush=True)
    if report["differences"]:
        raise SystemExit(f"FAIL {report['differences']}")
    print(f"PASS: {len(suite)} direct DOSBox comparisons")


if __name__ == "__main__":
    main()
