#!/usr/bin/env python3
"""Compare BOINK failure cases through a DOS parent on DOSBox Staging."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile
import struct
import subprocess
from tempfile import TemporaryDirectory

from build_rally import build
from check_boink_c_dosbox import ASSETS, DECOMP, PREVIOUS_REFERENCE
from le_image import load_le


@dataclass(frozen=True)
class Case:
    name: str
    path: str = ""
    action: str = ""
    value: bytes | int = b""
    card: str = "sbpro2"
    mode: int = 0x13
    circuit: int = -1


CONFIG = "WorldRal/SETUP/SETUP.CFG"
ROOTS = "WorldRal/ROOTS.DIR"
BACKGROUND = "wrf/GO/INTENGL.RAW"
FONT = "wrf/DATA/FON16X16.COD"
MODULE = "wrf/SPL/EXTRA.MOD"
WAV = "wrf/MUSIC/TRACK15.WAV"
CASES = (
    Case("baseline"),
    Case("missing_config", CONFIG, "remove"),
    Case("empty_config", CONFIG, "truncate", 0),
    Case("short_config", CONFIG, "truncate", 1),
    Case("bad_config_magic", CONFIG, "replace", b"\0"),
    Case("read_only_config", CONFIG, "permissions", 0o444),
    Case("missing_roots", ROOTS, "remove"),
    Case("empty_roots", ROOTS, "truncate", 0),
    Case("short_roots", ROOTS, "truncate", 13),
    Case("wrong_resource_directory", ROOTS, "overwrite", b"C:\\WorldRal\r\nC:\\missing\r\n"),
    Case("wrong_video_mode", mode=3),
    Case("unsupported_circuit", circuit=-5),
    Case("missing_background", BACKGROUND, "remove"),
    Case("short_background", BACKGROUND, "truncate", 1000),
    Case("missing_car_sprite", "wrf/GO/INTCAR3.RAW", "remove"),
    Case("missing_smoke_sprite", "wrf/GO/INTSMK2.RAW", "remove"),
    Case("missing_font", FONT, "remove"),
    Case("missing_secondary_font", "wrf/DATA/FONT8X16.COD", "remove"),
    Case("missing_effect_module", MODULE, "remove"),
    Case("short_effect_module", MODULE, "truncate", 100),
    Case("effect_bank_exceeds_reference_heap", MODULE, "truncate", 64 * 1024 * 1024),
    Case("missing_music", WAV, "remove"),
    Case("short_music", WAV, "truncate", 100),
    Case("missing_sound_card", card="none"),
    Case("invalid_sound_card", CONFIG, "replace", b"\x0b\x7f"),
)
DMA_FAILURE = Case("dma_allocation_failure")
REFERENCE_SHA256 = "7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25"
REFERENCE_DMA_INTERRUPT = 0x68ed8 - 0x10000


def seed_case(source, executable, probe, state, case, output):
    output.mkdir(parents=True)
    for name in ASSETS:
        target = output / name
        target.parent.mkdir(parents=True, exist_ok=True)
        copyfile(source / name, target)
    child = output / "WorldRal/GO/BOINK.EXE"
    child.parent.mkdir(parents=True)
    copyfile(executable, child)
    (output / "CHECK.EXE").write_bytes(probe)
    (output / "RUN.BAT").write_bytes(b"@echo off\r\nCHECK.EXE > C:\\CONSOLE.TXT\r\n")
    state = bytearray(state)
    struct.pack_into("<i", state, 0xc7, case.circuit)
    (output / "STATE.BIN").write_bytes(state)
    if case.mode == 3:
        (output / "MODE.BIN").write_bytes(b"\x01")
    if case.action:
        destination = output / case.path
        if case.action == "remove":
            destination.unlink()
        elif case.action == "truncate":
            with destination.open("r+b") as file:
                file.truncate(case.value)
        elif case.action == "replace":
            with destination.open("r+b") as file:
                file.write(case.value)
        elif case.action == "overwrite":
            destination.write_bytes(case.value)
        elif case.action == "permissions":
            destination.chmod(case.value)


def snapshot(output, name):
    data = (output / name).read_bytes()
    if len(data) != 3 + 3 * 4 + 219:
        raise ValueError(f"Bad fixture snapshot length in {output / name}")
    return {
        "video_mode": data[0], "pic_master": data[1], "pic_slave": data[2],
        "timer_vector": data[3:7].hex(), "keyboard_vector": data[7:11].hex(), "irq7_vector": data[11:15].hex(),
        "handoff_sha256": sha256(data[15:]).hexdigest(),
    }


def run_case(dosbox, source, executable, probe, state, case, output, timeout):
    seed_case(source, executable, probe, state, case, output)
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", f"sbtype={case.card}",
               "--set", "sbbase=220", "--set", "irq=7", "--set", "dma=1",
               "--set", "mididevice=none", "--set", "cpu_cycles=30000",
               "--set", "cpu_cycles_protected=60000", "-c", "mount c .", "-c", "c:",
               "-c", "call run.bat", "-c", "exit"]
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
    log_path = output / "dosbox.log"
    timed_out = False
    with log_path.open("w") as log:
        try:
            process = subprocess.run(command, env=env, cwd=output, timeout=timeout,
                                     stdout=log, stderr=subprocess.STDOUT)
        except subprocess.TimeoutExpired:
            timed_out = True
    before = snapshot(output, "BEFORE.BIN") if (output / "BEFORE.BIN").exists() else None
    return_file = output / "RETURN.BIN"
    after_file = output / "AFTER.BIN"
    console_file = output / "CONSOLE.TXT"
    error_file = output / "WAVERROR.TXT"
    log = log_path.read_text()
    result = {
        "result": "timeout" if timed_out else "returned" if after_file.is_file() else "no_return_snapshot",
        "exit_code": None if timed_out else process.returncode,
        "dos_status": struct.unpack("<H", return_file.read_bytes())[0] if return_file.is_file() else None,
        "before": before,
        "after": snapshot(output, "AFTER.BIN") if after_file.is_file() else None,
        "illegal_reads": log.count("Illegal read"),
        "illegal_writes": log.count("Illegal write"),
        "console": console_file.read_bytes().decode("cp437").strip() if console_file.is_file() else None,
        "wav_error": error_file.read_bytes().decode("cp437") if error_file.is_file() else None,
    }
    (output / "result.json").write_text(json.dumps(result, indent=2) + "\n")
    return result


def run_variant(dosbox, source, executable, probe, state, case, output, timeout, variant):
    result = run_case(dosbox, source, executable, probe, state, case, output, timeout)
    if variant == "reference" and result["result"] != "returned":
        retry = run_case(dosbox, source, executable, probe, state, case,
                         output.with_name(f"{variant}-retry"), timeout)
        retry["initial_attempt"] = result
        return retry
    return result


def dma_failure_images(executables, link_image, output):
    reference = executables["reference"].read_bytes()
    rebuilt = executables["rebuilt"].read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("unexpected BOINK reference for the DMA allocation fixture")
    symbols = subprocess.check_output(["nm", "--defined-only", link_image], text=True)
    rebuilt_offset, = (int(fields[0], 16) for line in symbols.splitlines() if (fields := line.split())
                      and fields[-1] == "boink_dma_allocate_interrupt")
    with TemporaryDirectory(prefix="boink-dma-layout-") as directory:
        linked_body = Path(directory) / "boink.bin"
        subprocess.run(["objcopy", "-O", "binary", "--only-section=.image", link_image, linked_body], check=True)
        if linked_body.read_bytes() != rebuilt[load_le(rebuilt).data_file_offset:]:
            raise ValueError("BOINK linked ELF does not match the candidate LE object")

    output.mkdir()
    patched, patches = {}, {}
    for variant, data, offset in (("reference", reference, REFERENCE_DMA_INTERRUPT),
                                  ("rebuilt", rebuilt, rebuilt_offset)):
        pos = load_le(data).data_file_offset + offset
        if data[pos:pos + 2] != b"\xcd\x31":
            raise ValueError(f"unexpected DPMI opcode in {variant} at {pos:#x}")
        # Simulate carry on return only at the guest's DMA allocation call.
        # Keep the instruction length, caller registers, and surrounding code intact.
        fixture = data[:pos] + b"\xf9\x90" + data[pos + 2:]
        patched[variant] = output / f"{variant}.EXE"
        patched[variant].write_bytes(fixture)
        patches[variant] = {"file_offset": hex(pos), "le_offset": hex(offset), "previous_bytes": "cd31",
                            "fixture_bytes": "f990", "sha256": sha256(fixture).hexdigest()}
    return patched, patches


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game_root", "dosbox", "rebuilt", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--timeout", type=float, default=12)
    parser.add_argument("--jobs", type=int, default=2)
    parser.add_argument("--case", action="append", choices=[case.name for case in (*CASES, DMA_FAILURE)])
    parser.add_argument("--link-image", type=Path, help="matching ELF from build_boink_c.py for the DMA fault case")
    parser.add_argument("--observe-only", action="store_true",
                        help="save exploratory results even if the versions disagree")
    args = parser.parse_args()
    source, dosbox, rebuilt, output = (path.resolve() for path in
                                       (args.game_root, args.dosbox, args.rebuilt, args.output))
    reference = source / "WorldRal/GO/BOINK.EXE"
    executables = {"reference": reference, "rebuilt": rebuilt}
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    probe, _ = build([DECOMP / "tests/boink_dosbox_error_probe.c"])
    output.mkdir()
    selected = [case for case in CASES if not args.case or case.name in args.case]
    patches = None
    dma_exes = {}
    if DMA_FAILURE.name in (args.case or ()) and not args.link_image:
        parser.error("dma_allocation_failure requires --link-image")
    if args.link_image and (not args.case or DMA_FAILURE.name in args.case):
        dma_exes, patches = dma_failure_images(executables, args.link_image.resolve(), output / "dma-fixtures")
        selected.append(DMA_FAILURE)
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        jobs = {}
        for case in selected:
            (output / case.name).mkdir()
            jobs[case.name] = {
                variant: pool.submit(run_variant, dosbox, source, executable, probe, state, case,
                                     output / case.name / variant, args.timeout, variant)
                for variant, executable in (dma_exes if case == DMA_FAILURE else executables).items()
            }
        reports = {name: {variant: future.result() for variant, future in cases.items()}
                   for name, cases in jobs.items()}
    header = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "timeout_seconds": args.timeout,
              "sha256": {variant: sha256(path.read_bytes()).hexdigest()
                         for variant, path in executables.items()}, "cases": reports}
    if patches:
        header["dma_fixture_patches"] = patches
    differences = []
    for name, cases in reports.items():
        sides = [f"{variant}={result['result']} DOS {result['dos_status']}" for variant, result in cases.items()]
        print(f"{name}: {', '.join(sides)}")
        reference_case, rebuilt_case = cases["reference"], cases["rebuilt"]
        for field in ("result", "exit_code", "dos_status", "before", "after", "console", "wav_error"):
            if reference_case[field] != rebuilt_case[field]:
                differences.append(f"{name}/{field}")
        for variant, result in cases.items():
            if result["result"] != "returned" or result["exit_code"] != 0:
                differences.append(f"{name}/{variant} fixture did not finish")
            if variant == "rebuilt" and (result["illegal_reads"] or result["illegal_writes"]):
                differences.append(f"{name}/{variant} issued invalid memory access")
        if name == DMA_FAILURE.name and (rebuilt_case["dos_status"] != 0 or
                                         rebuilt_case["after"] != rebuilt_case["before"]):
            differences.append(f"{name}/cleanup or return status")
    header["differences"] = differences
    (output / "comparison.json").write_text(json.dumps(header, indent=2) + "\n")
    if differences and not args.observe_only:
        parser.exit(1, "BOINK comparison diverged: " + ", ".join(differences) + "\n")


if __name__ == "__main__":
    main()
