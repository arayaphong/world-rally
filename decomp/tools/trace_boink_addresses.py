#!/usr/bin/env python3
"""Capture an isolated DOS BOINK run and summarize observed LE control flow."""

import argparse
from collections import Counter, defaultdict
import csv
from hashlib import sha256
import json
import mmap
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys

sys.dont_write_bytecode = True
from check_boink_c_dosbox import ASSETS, PREVIOUS_REFERENCE
from le_image import load_le
from scene_capture import VIDEO_HEADER, VIDEO_PLANE_SIZE

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-05-modern-os-port-1-3-le"
RECORD = struct.Struct("<QIIIHBB")
HEADER = b"WRFPC1\0\0"
PREFIXES = frozenset({0x26, 0x2e, 0x36, 0x3e, 0x64, 0x65, 0x66, 0x67, 0xf0, 0xf2, 0xf3})


def table(name):
    with (INVENTORY / f"BOINK-{name}.csv").open(newline="") as stream:
        return list(csv.DictReader(stream))


def edge_kind(prefix):
    code = prefix.to_bytes(4, "little")
    start = next((i for i, byte in enumerate(code) if byte not in PREFIXES), len(code))
    if start + 1 >= len(code):
        return None
    opcode, operand = code[start:start + 2]
    if opcode == 0xcd:
        return f"int {operand:02x}"
    if opcode == 0xff:
        subopcode = (operand >> 3) & 7
        return {2: "call", 3: "far call", 4: "jump", 5: "far jump"}.get(subopcode)
    return None


def summarize(raw, original_sites, executable, log):
    entry = re.search(r"^le_object=1 base=([0-9a-f]+) entry_offset=([0-9a-f]+)$", log, re.MULTILINE)
    image = load_le(executable.read_bytes())
    sites = {int(row["instruction_object_offset"], 16): row for row in original_sites}
    base = int(entry[1], 16) if entry else None
    visits = Counter()
    occurrences = Counter()
    interrupts = Counter()
    edges = defaultdict(Counter)
    affected = defaultdict(set)
    previous_branch = None
    size = 0
    all_records = 0
    tick_min = None
    tick_max = None

    partial_bytes = 0
    if raw.is_file():
        size = raw.stat().st_size
        if size < len(HEADER):
            raise ValueError(f"truncated address header in {raw}")
        partial_bytes = (size - len(HEADER)) % RECORD.size
        with raw.open("rb") as stream, mmap.mmap(stream.fileno(), 0, access=mmap.ACCESS_READ) as data:
            if data[:len(HEADER)] != HEADER:
                raise ValueError(f"unrecognized address trace {raw}")
            with memoryview(data)[len(HEADER):size - partial_bytes] as body:
                for tick, linear, ip, prefix, segment, mode, irq in RECORD.iter_unpack(body):
                    if tick_max is not None and tick < tick_max:
                        raise ValueError("CPU clock went backwards in one address trace")
                    if tick_min is None:
                        tick_min = tick
                    tick_max = tick
                    all_records += 1
                    in_image = base is not None and mode == 3 and base <= linear < base + len(image.image)
                    offset = linear - base if in_image else None
                    if previous_branch is not None:
                        destination = f"le+{offset:x}" if in_image else f"{segment:04x}:{ip:08x}"
                        edges[previous_branch][destination] += 1
                        previous_branch = None
                    if irq:
                        interrupts[irq] += 1
                        continue
                    if in_image:
                        visits[offset] += 1
                        byte = prefix & 0xff
                        if offset in sites or byte in PREFIXES or byte in (0xff, 0xcd):
                            kind = edge_kind(prefix)
                            if kind:
                                previous_branch = (offset, kind)
                                occurrences[previous_branch] += 1
                            if offset in sites:
                                affected[offset].add(prefix.to_bytes(4, "little").hex())

    reported = []
    for row in original_sites:
        offset = int(row["instruction_object_offset"], 16)
        observed = [{"kind": kind, "hits": count, "targets": dict(edges[offset, kind])}
                    for (site, kind), count in occurrences.items() if site == offset]
        reported.append({**row, "hits": visits[offset], "prefixes": sorted(affected[offset]), "observed": observed})

    extra = [{"offset": hex(site), "kind": kind, "hits": count, "targets": dict(edges[site, kind])}
             for (site, kind), count in sorted(occurrences.items())
             if site not in sites and (not original_sites or not kind.startswith("int "))]
    return {
        "image_sha256": sha256(executable.read_bytes()).hexdigest(),
        "load_base": hex(base) if base is not None else None,
        "object_size": len(image.image),
        "trace_format": "WRFPC1 little-endian QIIIHBB",
        "trace_bytes": size, "records": all_records, "partial_record_bytes": partial_bytes,
        "hardware_irqs": dict(interrupts),
        "first_tick": tick_min, "last_tick": tick_max,
        "le_instruction_executions": visits.total(), "le_unique_addresses": len(visits),
        "original_entries_seen": sum(int(row["object_offset"], 16) in visits for row in table("procedures"))
        if original_sites else None,
        "original_sites": reported, "additional_transfers": extra,
    }, visits


def run(game, runner, executable, state, output, original, card, dma, tracker, timeout, *, capture_addresses=True,
        fail_dma_allocation=False, bad_config_magic=False, missing_wav=False):
    output.mkdir()
    game_copy = output / "game"
    for name in ASSETS:
        if missing_wav and name == "wrf/MUSIC/TRACK15.WAV":
            continue
        target = game_copy / name
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(game / name, target)
    fixture = game_copy / "WorldRal/GO/BOINK.EXE"
    fixture.parent.mkdir()
    shutil.copyfile(executable, fixture)
    config_path = game_copy / "WorldRal/SETUP/SETUP.CFG"
    config = bytearray(config_path.read_bytes())
    if bad_config_magic:
        config[0] = 0
    if card is not None:
        config[1] = card
    if card == 0x10:
        config[2:4] = (0x240).to_bytes(2, "little")
        config[5] = 3
    if dma is not None:
        config[5] = dma
    if tracker:
        config[8] = 1
    config_path.write_bytes(config)
    seed = output / "state.bin"
    seed.write_bytes(state)
    raw = output / "addresses.pc"
    trace = output / "runner.log"
    with trace.open("w") as stream:
        env = dict(os.environ, WRF_BOINK_PCM=str(output / "dma.u8"), WRF_BOINK_FINAL_FRAME=str(output / "final.ppm"),
                   WRF_BOINK_BLITS=str(output / "blits.bin"))
        if capture_addresses:
            env["WRF_BOINK_ADDRESS_TRACE"] = str(raw)
        if fail_dma_allocation:
            env["WRF_BOINK_FAIL_DMA_ALLOC"] = "1"
        if config[1] == 0x10:
            env["WRF_BOINK_GUS_PROBE"] = "240"
        try:
            status = subprocess.run([runner, "--inspect-boink", fixture, seed], env=env, stdout=stream,
                                    stderr=subprocess.STDOUT, timeout=timeout).returncode
        except subprocess.TimeoutExpired:
            status = "timeout"
    log = trace.read_text(errors="replace")
    result, visits = summarize(raw, table("indirect") if original else [], executable, log)
    result.update(status=status, config_hex=config.hex(),
                  guest_exit=bool(re.search(r"^boink_exit_at=", log, re.MULTILINE)))
    returned = re.search(r"^boink_exit_at=.*? ah=4c al=([0-9a-f]+)$", log, re.MULTILINE)
    handoff = re.search(r"^boink_state_vga=([0-9a-f]{438})$", log, re.MULTILINE)
    result["dos_exit"] = int(returned[1], 16) if returned else None
    result["handoff_preserved"] = bool(handoff and bytes.fromhex(handoff[1]) == state)
    result["gravis_trace"] = [line for line in log.splitlines() if line.startswith("boink_gf1_")]
    result["injected_faults"] = [line for line in log.splitlines() if line.startswith("boink_injected_fault=")]
    for filename in ("dma.u8", "final.ppm", "blits.bin"):
        path = output / filename
        if path.is_file():
            result[filename] = {"bytes": path.stat().st_size, "sha256": sha256(path.read_bytes()).hexdigest()}
    with (output / "executed-le-addresses.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(("object_offset", "count"))
        writer.writerows((hex(offset), visits[offset]) for offset in sorted(visits))
    (output / "coverage.json").write_text(json.dumps(result, indent=2) + "\n")
    print(f"{output.name}: {status}, {result['le_unique_addresses']} LE addresses, {result['records']} records")
    return result


def compare(output, results):
    variants = ("reference", "candidate")

    def read(name, artifact):
        path = output / name / artifact
        return path.read_bytes() if path.is_file() else b""

    def frames(name):
        data = read(name, "blits.bin")
        length = VIDEO_HEADER.size + VIDEO_PLANE_SIZE
        if len(data) % length:
            raise ValueError(f"truncated VGA blit record in {output / name}")
        return [(VIDEO_HEADER.unpack_from(data, i), data[i + VIDEO_HEADER.size:i + length])
                for i in range(0, len(data), length)]

    original_pcm, rebuilt_pcm = (read(name, "dma.u8") for name in variants)
    first_pcm = next((i for i, (a, b) in enumerate(zip(original_pcm, rebuilt_pcm)) if a != b), None)
    original_frames, rebuilt_frames = (frames(name) for name in variants)
    paired_frames = list(zip(original_frames, rebuilt_frames))
    matches = [a[0][2:] == b[0][2:] and a[1] == b[1] for a, b in paired_frames]
    summary = {
        "runs": {name: {key: results[name][key] for key in
                        ("image_sha256", "status", "dos_exit", "handoff_preserved", "records", "le_unique_addresses")}
                 for name in variants},
        "pcm": {"reference_bytes": len(original_pcm), "candidate_bytes": len(rebuilt_pcm),
                "common_prefix_bytes": min(len(original_pcm), len(rebuilt_pcm)) if first_pcm is None else first_pcm,
                "first_difference_in_common_range": first_pcm},
        "vga": {"reference_blits": len(original_frames), "candidate_blits": len(rebuilt_frames),
                "matching_blits_in_order": sum(matches),
                "max_matching_blit_pcm_skew": max((abs(a[0][1] - b[0][1]) for (a, b), match in
                                                   zip(paired_frames, matches) if match), default=None),
                "final_ppm_equal": bool(read("reference", "final.ppm")) and
                read("reference", "final.ppm") == read("candidate", "final.ppm")},
    }
    (output / "comparison.json").write_text(json.dumps(summary, indent=2) + "\n")
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for argument in ("game_root", "runner", "candidate", "output"):
        parser.add_argument(argument, type=Path)
    parser.add_argument("--card", type=lambda value: int(value, 0), choices=(0, 0x10, 0x20, 0x21, 0x22))
    parser.add_argument("--dma", type=int, choices=(1, 5))
    parser.add_argument("--tracker", action="store_true")
    parser.add_argument("--without-addresses", action="store_true", help="capture only VGA, sound, and DOS return")
    parser.add_argument("--require-av-match", action="store_true", help="require identical VGA blits and PCM")
    parser.add_argument("--expect-dos-exit", type=int, default=0)
    parser.add_argument("--fail-dma-allocation", action="store_true", help="inject DPMI 0100h failure in BOINK")
    parser.add_argument("--bad-config-magic", action="store_true", help="clear the DOS setup version byte")
    parser.add_argument("--missing-wav", action="store_true", help="leave TRACK15.WAV out of the fixture")
    parser.add_argument("--timeout", type=float, default=30.0)
    args = parser.parse_args()
    game, runner, candidate, output = (path.resolve() for path in
                                        (args.game_root, args.runner, args.candidate, args.output))
    state = bytes.fromhex(json.loads(PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    output.mkdir()
    results = {name: run(game, runner, executable, state, output / name, name == "reference",
                         args.card, args.dma, args.tracker, args.timeout,
                         capture_addresses=not args.without_addresses,
                         fail_dma_allocation=args.fail_dma_allocation,
                         bad_config_magic=args.bad_config_magic, missing_wav=args.missing_wav)
               for name, executable in (("reference", game / "WorldRal/GO/BOINK.EXE"), ("candidate", candidate))}
    summary = compare(output, results)
    if args.fail_dma_allocation and any(len(item["injected_faults"]) != 1 for item in results.values()):
        raise SystemExit(f"BOINK did not reach the selected DMA fault in {output}")
    if any(item["status"] != args.expect_dos_exit or item["dos_exit"] != args.expect_dos_exit
           for item in results.values()):
        raise SystemExit(f"BOINK did not return expected DOS status {args.expect_dos_exit} in {output}")
    if args.require_av_match:
        pcm, vga = summary["pcm"], summary["vga"]
        if not (pcm["reference_bytes"] == pcm["candidate_bytes"] == pcm["common_prefix_bytes"] and
                vga["reference_blits"] == vga["candidate_blits"] == vga["matching_blits_in_order"] and
                vga["final_ppm_equal"]):
            raise SystemExit(f"BOINK audiovisual mismatch: {output / 'comparison.json'}")


if __name__ == "__main__":
    main()
