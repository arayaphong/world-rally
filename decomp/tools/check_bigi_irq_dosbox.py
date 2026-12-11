#!/usr/bin/env python3
"""Observe BIGI IRQ0 installation, PMODE/W fallback, and simulated GrIP in DOSBox."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess

from build_bigi import BIGI, REFERENCE_SHA256
from build_rally import build
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_bigi_errors_dosbox import TESTS, run_case
from check_hiscore_runtime_dosbox import GRIP_KEYS, write_grip_fixture
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le

CASES = {"keyboard": (0, 0), "gameport-no-device": (0, 0), "grip-controller": (0, 0), "grip-no-device": (0, 0),
         "fallback-get": (0x204, 1), "fallback-set": (0x205, 1),
         "exhaust-get": (0x204, 2), "exhaust-set": (0x205, 2)}


def unique_match(text, expression):
    addresses = re.findall(expression, text, re.MULTILINE)
    if len(addresses) != 1:
        raise ValueError(f"Expected one instruction matching {expression}, found {addresses}")
    return int(addresses[0], 16)


def code(link, name):
    return subprocess.check_output(["objdump", "-d", "-Mintel", f"--disassemble={name}", link / "payload.elf"],
                                   text=True)


def call_site(link, routine, target):
    return unique_match(code(link, routine), rf"^\s*([\da-f]+):[^\n]*\bcall\s+[\da-f]+ <{target}>$")


def instrument(work, binary, link, service, count):
    layout = load_le(binary)
    start = call_site(link, "bigi_run_scene", "hiscore_timer_start") if link else 0x22c6b
    exit_site = call_site(link, "bigi_exit_abi", "hiscore_exit_runtime") if link else 0x22d46
    calls = ((start, "before_start", "original_start"), (0x6c684, "active_frame", "original_frame"),
             (exit_site, "before_exit", "original_exit"))
    definitions = {}
    for site, _, label in calls:
        opcode, distance = struct.unpack_from("<Bi", layout.image, site)
        if opcode not in (0xe8, 0xe9):
            raise ValueError(f"Unexpected branch at {site:#x}")
        definitions[label] = site + 5 + distance

    obj = work / "probe.o"
    subprocess.run(["as", "--32", "--defsym", f"REJECT_SERVICE={service}",
                    "--defsym", f"REJECT_COUNT={count}", TESTS / "bigi_runtime_irq_probe.S", "-o", obj], check=True)
    payload, symbols = link_payload(work, [obj], layout.file_backed_bytes, "before_start", definitions)
    edits = [(layout.data_file_offset + site, layout.image[site:site + 5].hex(),
              branch(layout.image[site:site + 1], site, symbols[name])) for site, name, _ in calls]
    if service:
        site = unique_match(code(link, "irq0_vector"), r"^\s*([\da-f]+):[^\n]*\bint\s+0x31$")
        edits.append((layout.data_file_offset + site, "cd310f93c0", branch(b"\xe8", site, symbols["reject_vector"])))
    edited, records = patch_road(binary, layout, edits)
    probe, appended = append_payload(edited, payload)
    (work / "BIGI.EXE").write_bytes(probe)
    return {"probe_sha256": sha256(probe).hexdigest(), "branches": records, "payload": appended}


def install_controller(game, name):
    config = game / "WorldRal/SETUP/SETUP.CFG"
    setup = bytearray(config.read_bytes())
    if name == "gameport-no-device":
        setup[0x13:0x15] = bytes((0, 1))
        struct.pack_into("<6H", setup, 0x21, 100, 120, 500, 550, 900, 950)
        config.write_bytes(setup)
        return
    setup[0x13:0x15] = bytes((1, 0))
    setup[0x15:0x21] = GRIP_KEYS
    config.write_bytes(setup)
    write_grip_fixture(game, name)


def observe(game, dosbox, child, role, link, parent, name, output):
    work = output / name / role
    work.mkdir(parents=True)
    service, count = CASES[name]
    report = instrument(work, child, link, service, count)
    install = (lambda mount: install_controller(mount, name)) if name.startswith(("grip-", "gameport-")) else None
    run = run_case(game, dosbox, work / "BIGI.EXE", parent, name, (None, None), work / "dos", prepare=install)
    if run.get("result") != "returned" or run.get("illegal_reads") or run.get("illegal_writes"):
        raise ValueError(f"{work}: unexpected execution {run}")
    raw = (work / "dos/IRQ.OUT").read_bytes()
    before, active, restored = (raw[i:i + 6].hex() for i in (0, 6, 12))
    fields = "active_offset period elapsed frames grip_active grip_buttons grip_state attempts rejected".split()
    state = dict(zip(fields, struct.unpack_from("<IH7I", raw, 18)))
    if len(raw) != 52 + 219:
        raise ValueError(f"{work}: truncated IRQ/transfer block record")
    transfer_hash = sha256(raw[52:]).hexdigest()
    report.update(observations=state, vectors=[before, active, restored],
                  handoff_before_text_mode_sha256=transfer_hash, run=run)
    expected_calls = 0 if not service else (3 if service == 0x205 and count == 1 else 2)
    if before != restored or state["attempts"] != expected_calls or state["rejected"] != count:
        raise ValueError(f"{work}: vector restoration or service counts differ {report}")
    if count == 2:
        if (state["frames"] or run["status"] != 10 or "BIGI: unable to install IRQ0" not in run["console"]
                or run["before"]["handoff_sha256"] != transfer_hash):
            raise ValueError(f"{work}: both vector attempts failed, expected DOS 10 and unchanged shared state")
    else:
        if active == before or run["status"] or not 15000 <= state["period"] <= 18000 or not state["frames"]:
            raise ValueError(f"{work}: no working timer {report}")
        if link and not count:
            patch = json.loads((link / "patch.json").read_text())
            expected_entry = int(patch["symbols"]["bigi_timer_irq"], 16)
        else:
            expected_entry = 0x22dad
        if state["active_offset"] != expected_entry or state["elapsed"] == 0:
            raise ValueError(f"{work}: unexpected active entry/ticks {state}")
        if name == "grip-controller" and (state["grip_active"], state["grip_buttons"],
                                          state["grip_state"]) != (1, 0xa5, 0x4a5):
            raise ValueError(f"{work}: game IRQ did not sample the simulated controller: {state}")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "link_dir", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--cases", nargs="+", choices=CASES, default=list(CASES))
    args = parser.parse_args()
    game, dosbox, link, work = (p.resolve() for p in (args.game, args.dosbox, args.link_dir, args.output))
    work.mkdir(parents=True)
    reference = (game / BIGI).read_bytes()
    candidate = args.candidate.read_bytes()
    release_hash = sha256(candidate).hexdigest()
    if sha256(reference).hexdigest() != REFERENCE_SHA256 or json.loads((link / "patch.json").read_text())[
            "bigi_sha256"] != release_hash:
        raise ValueError("BIGI reference or link directory does not match the binary")
    parent, _ = build([TESTS / "bigi_dosbox_error_probe.c"])
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": release_hash, "cases": {}}
    for name in args.cases:
        results = report["cases"][name] = {}
        if not CASES[name][0]:
            results["reference"] = observe(game, dosbox, reference, "reference", None, parent, name, work)
        results["candidate"] = observe(game, dosbox, candidate, "candidate", link, parent, name, work)
        if "reference" in results and results["reference"]["run"] != results["candidate"]["run"]:
            raise ValueError(f"{name}: reference and C child returned different DOS or VGA state")
        (work / "irq.json").write_text(json.dumps(report, indent=2) + "\n")
        print(f"PASS {name}", flush=True)


if __name__ == "__main__":
    main()
