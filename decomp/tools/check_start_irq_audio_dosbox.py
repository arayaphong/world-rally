#!/usr/bin/env python3
"""Observe START's IRQ0, GrIP events, tracker notes and handoff in DOSBox."""
import argparse
from array import array
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess

from build_rally import build
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_start import REFERENCE_SHA256
from check_bigi_irq_dosbox import CASES as IRQ_CASES, call_site, code, install_controller, unique_match
from check_boink_audio_modes import CARDS, config
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from check_start_media_dosbox import FILES, START, CFG
from le_image import load_le

CASES = dict(IRQ_CASES, **{card: (0, 0) for card in ("none", "sb2", "sb16", "ultrasound")})


def instrument(binary, work, link, service, count):
    layout = load_le(binary)
    calls = [(0x4fe70, "active_frame", "original_frame")]
    if link:
        calls.extend([(call_site(link, "start_run_scene", "hiscore_timer_start"), "before_start", "original_start"),
                      (call_site(link, "start_exit_abi", "hiscore_exit_runtime"), "before_exit", "original_exit"),
                      (call_site(link, "start_scene_tick", "start_play_menu_effect"), "observe_effect", "original_effect")])
    else:
        calls.extend([(0x23165, "before_start", "original_start"), (0x23284, "before_exit", "original_exit"),
                      *((site, "observe_effect", "original_effect") for site in (0x24d0a, 0x24d9e, 0x24e36))])
    targets = {}
    for site, _, name in calls:
        op, delta = struct.unpack_from("<Bi", layout.image, site)
        if op not in (0xe8, 0xe9):
            raise ValueError(f"Bad branch {site:#x}")
        addr = site + 5 + delta
        if name in targets and targets[name] != addr:
            raise ValueError(f"Inconsistent destination {name}")
        targets[name] = addr
    obj = work / "irq.o"
    defines = ["START_RUNTIME=1", f"REJECT_SERVICE={service}", f"REJECT_COUNT={count}"]
    if link:
        defines.append("C_EFFECT=1")
    subprocess.run(["as", "--32", "-I", TESTS, *(a for d in defines for a in ("--defsym", d)),
                    TESTS / "bigi_runtime_irq_probe.S", "-o", obj], check=True)
    payload, symbols = link_payload(work, [obj], layout.file_backed_bytes, "before_start", targets)
    edits = [(layout.data_file_offset + at, layout.image[at:at+5].hex(), branch(layout.image[at:at+1], at, symbols[n]))
             for at, n, _ in calls]
    if service:
        at = unique_match(code(link, "irq0_vector"), r"^\s*([\da-f]+):[^\n]*\bint\s+0x31$")
        edits.append((layout.data_file_offset + at, "cd310f93c0", branch(b"\xe8", at, symbols["reject_vector"])))
    patched, _ = patch_road(binary, layout, edits)
    program, _ = append_payload(patched, payload)
    return program


def observe(game, dosbox, work, name, binary, link, launcher):
    work.mkdir(parents=True)
    service, count = CASES[name]
    for fname in FILES:
        dest = work / fname
        dest.parent.mkdir(exist_ok=True, parents=True)
        shutil.copyfile(game / fname, dest)
    card = name if name in CARDS else "sbpro"
    (work / CFG).write_bytes(config(game, card, 0, None))
    if name.startswith(("grip-", "gameport-")):
        install_controller(work, name)
    program = instrument(binary, work, link, service, count)
    exe = work / START
    exe.parent.mkdir(exist_ok=True, parents=True)
    exe.write_bytes(program)
    state = bytearray(((i * 29 + 7) & 255) for i in range(219))
    struct.pack_into("<II", state, 0xcb, 1, 0xffffffff)
    (work / "STATE.BIN").write_bytes(state)
    (work / "CHECK.EXE").write_bytes(launcher)
    (work / "RUN.BAT").write_bytes(b"@echo off\r\nCHECK.EXE > C:\\CONSOLE.TXT\r\n")
    options = [f"sbtype={CARDS[card][1]}", "sbbase=220", "irq=7", "dma=1", "hdma=5",
               "gus=" + ("true" if card == "ultrasound" else "false"), "gusbase=240", "gusirq=7", "gusdma=3",
               "cpu_cycles=30000", "cpu_cycles_protected=60000"]
    captures_audio = name in ("keyboard", "none", "sb2", "sb16", "ultrasound")
    audio_path = work / "audio.f32"
    env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="disk" if captures_audio else "dummy",
               SDL_DISKAUDIOFILE=str(audio_path))
    with (work / "dosbox.log").open("w") as log:
        subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf", *(a for value in options for a in ("--set", value)),
                        "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"],
                       cwd=work, env=env,
                       stdout=log, stderr=subprocess.STDOUT, timeout=35, check=True)
    raw = (work / "IRQ.OUT").read_bytes()
    if len(raw) != 347:
        raise ValueError(f"{work}: incomplete observer record {len(raw)}")
    status, = struct.unpack("<H", (work / "RETURN.BIN").read_bytes())
    log = (work / "dosbox.log").read_text(errors="replace")
    if "Illegal read" in log or "Illegal write" in log:
        raise ValueError(f"{work}: illegal memory access")
    previous, active, restored = (raw[i:i+6].hex() for i in (0, 6, 12))
    entry, period, elapsed, frames, grip, buttons, bits, attempts, rejected = struct.unpack_from("<IH7I", raw, 18)
    events, = struct.unpack_from("<I", raw, 271)
    notes = [struct.unpack_from("<9I", raw, 275+i*36) for i in range(events)]
    expected = (3 if service == 0x205 and count == 1 else 2) if service else 0
    if previous != restored or rejected != count or attempts != expected:
        raise ValueError(f"{work}: vector restoration or fallback count invalid")
    transfer = raw[52:271]
    if count == 2:
        if status != 10 or frames or transfer != state:
            raise ValueError(f"{work}: could not preserve RALLY transfer on IRQ failure")
    else:
        expected_entry = int(json.loads((link / "patch.json").read_text())["symbols"]["start_timer_irq"], 16) if link and not count else 0x232eb
        if status != 0 or entry != expected_entry or active == previous or not frames or not elapsed:
            raise ValueError(f"{work}: timer entry/ticks/status error ({entry:#x},{frames},{elapsed},{status})")
        if name == "grip-controller":
            if (grip, buttons, bits) != (1, 0xa5, 0x4a5):
                raise ValueError(f"{work}: wrong GrIP data")
        elif name != "gameport-no-device":
            if [r[0] for r in notes] != [0x210154, 0x220154]:
                raise ValueError(f"{work}: expected two period-154h menu events, observed {notes}")
    pcm = None
    if captures_audio:
        samples = array("f")
        samples.frombytes(audio_path.read_bytes())
        mono = samples[::2]
        audible_frames = [i for i, sample in enumerate(mono) if abs(sample) > 0.001]
        pcm = {"sample_rate": 48000, "peak": max(map(abs, mono), default=0),
               "active_frames": len(audible_frames), "span": audible_frames[-1] - audible_frames[0] + 1 if audible_frames else 0}
        if bool(audible_frames) != (card != "none"):
            raise ValueError(f"{work}: unexpected output for {card}: {pcm}")
    return {"status": status, "pcm": pcm, "vectors": [previous, active, restored], "entry": hex(entry), "period": period,
            "frames": frames, "elapsed": elapsed, "grip": [grip, buttons, bits], "attempts": attempts,
            "rejected": rejected, "handoff": sha256(transfer).hexdigest(), "notes": notes,
            "probe_sha256": sha256(program).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "link_dir", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--cases", nargs="+", choices=CASES, default=list(CASES))
    args = parser.parse_args()
    game, dosbox, link, work = (p.resolve() for p in (args.game, args.dosbox, args.link_dir, args.output))
    ref, rebuilt = (game / START).read_bytes(), args.candidate.read_bytes()
    release = sha256(rebuilt).hexdigest()
    if sha256(ref).hexdigest() != REFERENCE_SHA256 or json.loads((link / "patch.json").read_text())["start_sha256"] != release:
        raise ValueError("Reference or candidate/link mismatch")
    launcher, _ = build([TESTS / "start_media_error_probe.c"])
    report = {"reference_sha256": REFERENCE_SHA256, "candidate_sha256": release, "cases": {}}
    with ThreadPoolExecutor(3) as pool:
        pending = {}
        for name in args.cases:
            roles = {"candidate": (rebuilt, link)}
            if not CASES[name][0]:
                roles["reference"] = (ref, None)
            for role, (binary, directory) in roles.items():
                pending[name, role] = pool.submit(observe, game, dosbox, work/name/role, name, binary, directory, launcher)
        for (name, role), task in pending.items():
            report["cases"].setdefault(name, {})[role] = task.result()
    for name, runs in report["cases"].items():
        if "reference" in runs:
            for field in ("status", "handoff", "notes"):
                if runs["reference"][field] != runs["candidate"][field]:
                    raise ValueError(f"{name}: reference and candidate differ in {field}: {runs}")
    (work/"report.json").write_text(json.dumps(report, indent=2) + "\n")
    print(f"PASS {len(report['cases'])} START IRQ/audio scenarios")


if __name__ == "__main__":
    main()
