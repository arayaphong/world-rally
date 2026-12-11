#!/usr/bin/env python3
"""Compare prepared BIGI drawing data in DOSBox, before the first timed frame."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
from pathlib import Path
import struct
import subprocess
import sys

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from verify_runner import bigi_fixture, copy_bigi_wav

TESTS = SOURCE.parents[1] / "tests"


def instrument(source, work):
    le = load_le(source)
    code = work / "probe.o"
    abi = work / "entry.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-I", SOURCE, "-c", TESTS / "bigi_assets_probe.c",
                    "-o", code], check=True)
    site = 0x6b974
    before = source[le.data_file_offset + site:le.data_file_offset + site + 5]
    original = before == bytes.fromhex("b800000000")
    if not original and before[0] != 0xe9:
        raise ValueError("unexpected BIGI preparation entry")
    prepare = site if original else site + 5 + struct.unpack_from("<i", before, 1)[0]
    subprocess.run(["as", "--32", "--defsym", f"ORIGINAL={int(original)}",
                    TESTS / "bigi_assets_probe.S", "-o", abi], check=True)
    payload, symbols = link_payload(work, [abi, code], le.file_backed_bytes, "bigi_asset_probe",
                                    {"bigi_prepare_original": prepare, "bigi_prepare_tail": site + 5})
    edit = (le.data_file_offset + site, before.hex(), branch(b"\xe9", site, symbols["bigi_asset_probe"]))
    patched, _ = patch_road(source, le, [edit])
    return append_payload(patched, payload)[0]


def run(game, dosbox, work, binary):
    work.mkdir(parents=True)
    probe = instrument(binary.read_bytes(), work)
    program = bigi_fixture(game, work)
    copy_bigi_wav(game, work)
    (program / "BIGI/BIGI.EXE").write_bytes(probe)
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=30000",
                        "-c", "mount c .", "-c", "c:", "-c", "cd WorldRal", "-c", "rally.exe",
                        "-c", "exit"], cwd=work, stdout=log, stderr=subprocess.STDOUT, check=True,
                       timeout=120, env={**os.environ, "SDL_VIDEODRIVER": "offscreen", "SDL_AUDIODRIVER": "dummy"})
    data = (work / "ASSETS.BIN").read_bytes()
    blocks = {}
    offset = 0
    while offset < len(data):
        tag, length = struct.unpack_from("<II", data, offset)
        offset += 8
        if length > len(data) - offset or tag in blocks:
            raise ValueError(f"{work} has an invalid block at {offset}")
        blocks[tag] = {"bytes": length, "sha256": hashlib.sha256(data[offset:offset + length]).hexdigest()}
        offset += length
    expected = {1, 2, 3, 4, *range(100, 113), *range(200, 263), *range(300, 363),
                *range(400, 409), *range(500, 628)}
    if blocks.keys() != expected:
        raise ValueError(f"Missing or unexpected blocks: {sorted(blocks.keys() ^ expected)}")
    return {"sha256": hashlib.sha256(binary.read_bytes()).hexdigest(),
            "probe_sha256": hashlib.sha256(probe).hexdigest(), "blocks": blocks}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("game", "candidate", "dosbox", "output"):
        parser.add_argument(key, type=Path)
    args = parser.parse_args()
    out = args.output.resolve()
    game = args.game.resolve()
    with ThreadPoolExecutor(2) as pool:
        runs = {name: pool.submit(run, game, args.dosbox.resolve(), out / name, binary)
                for name, binary in (("reference", game / "WorldRal/BIGI/BIGI.EXE"),
                                     ("candidate", args.candidate.resolve()))}
        report = {name: future.result() for name, future in runs.items()}
    ref, candidate = (report[key]["blocks"] for key in ("reference", "candidate"))
    report["different_blocks"] = [tag for tag in ref if ref[tag] != candidate[tag]]
    (out / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    if report["different_blocks"]:
        raise ValueError(f"Different preparation blocks: {report['different_blocks']}")
    print(f"PASS: {len(ref)} BIGI preparation blocks match")


if __name__ == "__main__":
    main()
