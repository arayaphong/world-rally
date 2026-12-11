#!/usr/bin/env python3
"""Map BIGI's indexed LE entries, IRQs, generated rows and WAV hooks to the rebuilt image."""

import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import re
import struct
import subprocess

import bigi_audio_patch
import bigi_runtime_patch
import bigi_scene_patch
from build_bigi import COPIES, HOOKS, REFERENCE_SHA256
from le_image import load_le
from patch_scene_copy import C_COPY

INVENTORY = Path(__file__).resolve().parents[2] / "IMPLEMENTATION_LOG/evidence/2026-12-05-modern-os-port-1-3-le"

# Object 1 offsets. These are functions or entry points in the reference,
# including runtime paths Ghidra's initial reachability pass did not find.
GROUPS = {
    "PMODE/W entry, segment setup and setup-version/error check": (0x343, 0x22b75),
    "hiscore_start_runtime / hiscore_exit_runtime (BIGI layout)": (0x360, 0x4ce, 0x5f7, 0x5fb, 0x668),
    "bigi_load_file via DOS open, size/seek, read and close shims": (0x4fd, 0x55c, 0x56e, 0x5af),
    "hiscore_read_setup, hiscore_directory / DOS path and file services": (
        0x8e5, 0x2336c, 0x234f8, 0x23547, 0x23597),
    "hiscore_load_fonts / COD path table and glyph map": (0x14618, 0x14814),
    "bigi_run_scene, mode query, clear key-down array, mask restore": (0x602, 0x654),
    "hiscore_timer_start, hiscore_timer_irq, hiscore_timer_stop, DPMI/PIT": (
        0x5d3, 0x5e5, 0x6db, 0x727, 0x752),
    "hiscore_measure_display / hiscore_configure_split": (0x233fa, 0x237c2),
    "hiscore_timer_wait or original IRQ wait/calibration service": (0x888,),
    "bigi_keyboard_irq / C key event; PIC ACK and IRET": (0x7ab, 0x819),
    "DPMI keyboard vector install/restore from legacy timer path": (0x821, 0x865),
    "bigi_timer_irq or chained IRQ0 and joystick phase table": (0x22dad, 0x22f02),
    "DOS game-port input/calibration and IRQ0 sampling shim": (
        0x213d1, 0x21583, 0x21611, 0x21787, 0x21836, 0x2188a, 0x218de, 0x21971),
    "hiscore_grip_start/stop/poll with DPMI 16-bit driver link/unlink shims": (
        0x21a06, 0x21c33, 0x21d04, 0x21e39, 0x21e54),
    "GrIP far pointer storage, filled by the linked driver": (0x21cab,),
    "DOS text output via C error handler / retained DOS open-failure shim": (0x8c6,),
    "legacy font/diagnostic drawing, bypassed by C preparation and normal frame dispatch": (0x14645,),
    "normal VGA retrace service for the C shutdown fade": (0x692,),
    "bigi_blank_display or palette output": (0x6b4, 0x270a3),
    "tools/wav-patch/hooks.S and C music engine": (0x22071, 0x2208e, 0x221cf, 0x22233, 0x222f5),
    "prepared CD setup/teardown returns immediately in the WAV game": (0x22094, 0x220f4),
    "bigi_audio_fade": (0x22d83,),
    "encode_row, scale_sprite, make_runs, build_sprite_row (including generated scanline)": (
        0x23fe0, 0x244e5, 0x24603, 0x24704, 0x24844),
    "bigi_draw_sprite": (0x248b7,),
    "zoom_row_code / bigi_draw_zoom and generated horizontal sampler": (0x25c30, 0x26b31, 0x26bc0),
    "palette / bigi_scene_open / bigi_scene_fades": (0x270c1, 0x270dc, 0x27118, 0x2723a, 0x27354, 0x2749c),
    "bigi_draw_layers (PAR composition)": (0x68a4c, 0x68ba7),
    "index_rows, load_art, bigi_prepare_zoom, bigi_prepare_masks": (0x68ac0, 0x6916c, 0x697e2, 0x6ae9f, 0x6b24c),
    "bigi_scene_open / opening": (0x69923, 0x69a02),
    "enter_actor / moving_actor": (0x69b75, 0x69f90),
    "enter_zoom / zoom_actor": (0x6a0d1, 0x6a16c),
    "enter_recede / receding_actor": (0x6a42c, 0x6a4cd),
    "enter_pair / moving_pair": (0x6a67a, 0x6a739),
    "enter_smile / moving_smile": (0x6a902, 0x6a9ad),
    "enter_logo / title_logo": (0x6ab7b, 0x6ac33),
    "scene_state_copy.c inside LE register adapters": (0x6b847, 0x6b86d),
    "empty RET entries in the prepared LE": (0x6b893, 0x6b973),
    "present / clear_screen": (0x6b894, 0x6b8b3),
    "bigi_prepare / bigi_scene_tick": (0x6b974, 0x6baa0),
}
WAV_FUNCTIONS = """
6c620 hook_play 6c650 hook_volume 6c676 hook_scene 6c689 hook_stop 6c698 hook_pause
6c6a7 hook_resume 6c6b6 report 6c732 read_bytes 6c773 close_file 6c7ad fill_ring
6c88b mix 6c9db wav_stop 6ca30 wav_start 6ccac wav_poll 6ccda wav_pause
6ccef wav_resume 6cd02 wav_volume 6cd35 wav_mix8 6cd4c wav_mix
6cd83 get_pc_thunk.ax 6cd87 get_pc_thunk.cx 6cd8b get_pc_thunk.bx
6cd8f get_pc_thunk.si 6cd93 get_pc_thunk.di 6cd97 dsp 6cdbe set_dac_volume
6ce2b reset_dsp 6ce64 fill_chunk 6cec9 solo_set_volume 6cf1c solo_stop
6cfba solo_start 6d162 solo_poll
"""
GRIP_CALLS = (0x21c0d, 0x21c47, 0x21d69, 0x21d7d, 0x21ddc, 0x21e47,
              0x21e78, 0x21e8e, 0x21eac, 0x21eca)


def rows(name):
    with (INVENTORY / f"BIGI-{name}.csv").open() as f:
        return list(csv.DictReader(f))


def linked_indirects(elf, binary):
    # Check the ELF used for the symbol names is the text actually installed.
    with TemporaryDirectory() as tmp:
        raw = Path(tmp) / "payload.bin"
        subprocess.run(["objcopy", "-O", "binary", "-j", ".text", elf, raw], check=True)
        if raw.read_bytes() != binary:
            raise ValueError("Linked disassembly differs from the installed BIGI code")
    expected = {
        "bigi_prepare_zoom": "ASIZ row copy/skip program emitted into object 0x23fe0",
        "bigi_draw_zoom": "clipped rectangle row emitted into object 0x25c30",
        "hiscore_grip_call": "16-bit driver entry read from the GrIP descriptor",
    }
    owner = None
    transfers = {}
    for line in subprocess.check_output(["objdump", "-d", "-Mintel", elf], text=True).splitlines():
        label = re.match(r"^[0-9a-f]+ <([^>]+)>:", line)
        if label:
            owner = label[1]
        match = re.match(r"^\s*([0-9a-f]+):.*\t(?:call|jmp)\s+(.+)$", line)
        if match and not re.match(r"^[0-9a-f]+(?: |$)", match[2]):
            if owner not in expected:
                raise ValueError(f"Unmapped linked transfer in {owner}: {line}")
            transfers[hex(int(match[1], 16))] = expected[owner]
    if set(transfers.values()) != set(expected.values()):
        raise ValueError(f"Expected both generated scanline programs and the GrIP adapter: {transfers}")
    return transfers


def audit(source, candidate, patch, elf):
    if sha256(source).hexdigest() != REFERENCE_SHA256 or sha256(candidate).hexdigest() != patch["bigi_sha256"]:
        raise ValueError("Unexpected BIGI image or patch report")
    original, rebuilt = load_le(source), load_le(candidate)
    if original.fixups != rebuilt.fixups:
        raise ValueError("LE fixups differ")
    symbols = patch["symbols"]
    covered = {site: desc for desc, sites in GROUPS.items() for site in sites}
    wav = iter(WAV_FUNCTIONS.split())
    for position, name in zip(wav, wav):
        covered[int(position, 16)] = "source-linked WAV: " + name
    inventory = {int(row["object_offset"], 16) for row in rows("procedures")}
    if inventory - covered.keys():
        raise ValueError(f"Missing procedure mappings: {inventory - covered.keys()}")
    for module in (bigi_audio_patch, bigi_runtime_patch, bigi_scene_patch):
        for site, before, opcode, symbol in module.HOOKS:
            check_hook(original, rebuilt, site, before, opcode, int(symbols[symbol], 16))
    for site, before, opcode, symbol in HOOKS:
        check_hook(original, rebuilt, site, before, opcode, int(symbols[symbol], 16))
    for site in COPIES:
        if rebuilt.image[site:site + len(C_COPY)] != C_COPY:
            raise ValueError(f"Shared-state copy differs at {site:#x}")

    sites = {int(row["instruction_object_offset"], 16) for row in rows("indirect")}
    sites.update((*GRIP_CALLS, 0x22dc7, 0x22f02, 0x826, 0x861, 0x86a, 0x884))
    targets = {}
    for site in sorted(sites):
        operand = original.image[site:site + 7]
        if operand[0] == 0xcd and operand[1] in (0x10, 0x21, 0x31):
            label = f"INT {operand[1]:02X}h"
        elif site == 0x1468f and operand.startswith(b"\xff\xd3"):
            label = "COD glyph program in EBX, reached from legacy diagnostic text"
        elif site in GRIP_CALLS and operand.startswith(bytes.fromhex("ff1dab1c0300")):
            label = "16-bit GrIP driver via the linked m16:32 pointer at 0x21cab"
        elif site == 0x22dc7 and operand == bytes.fromhex("ff2485a9130300"):
            entries = struct.unpack_from("<5I", original.image, 0x213a9)
            label = "IRQ0 joystick phase: " + ", ".join(hex(addr - original.image_base) for addr in entries)
        elif site == 0x22f02 and operand.startswith(bytes.fromhex("ff2d06450200")):
            label = "previous IRQ0 m16:32 vector saved at 0x14506"
        else:
            raise ValueError(f"Unmapped control transfer at {site:#x}: {operand.hex()}")
        targets[hex(site)] = label
    payload = rebuilt.image[original.file_backed_bytes:rebuilt.file_backed_bytes]
    return {"reference_sha256": REFERENCE_SHA256, "linked_indirect": linked_indirects(elf, payload), "candidate_sha256": patch["bigi_sha256"],
            "original_indexed_entries": len(inventory), "total_mapped_entries": len(covered),
            "original_fixups": len(original.fixups), "indirect": targets,
            "procedures": {hex(k): covered[k] for k in sorted(covered)}}


def check_hook(original, rebuilt, at, before, opcode, target):
    size = len(bytes.fromhex(before))
    if original.image[at:at + size].hex() != before or rebuilt.image[at] != opcode:
        raise ValueError(f"Unexpected original or output opcode at {at:#x}")
    actual = at + 5 + struct.unpack_from("<i", rebuilt.image, at + 1)[0]
    if target != actual or not original.file_backed_bytes <= target < rebuilt.file_backed_bytes:
        raise ValueError(f"Unexpected linked target at {at:#x}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "candidate", "patch", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    report = audit(args.reference.read_bytes(), args.candidate.read_bytes(), json.loads(args.patch.read_text()),
                   args.patch.with_name("payload.elf"))
    with args.output.open("x") as stream:
        json.dump(report, stream, indent=2)
        stream.write("\n")
    print(f"Mapped {report['total_mapped_entries']} BIGI entries and {len(report['indirect'])} indirect sites")


if __name__ == "__main__":
    main()
