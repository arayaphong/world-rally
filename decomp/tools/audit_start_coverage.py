#!/usr/bin/env python3
"""Resolve the START entry inventory, indirect branches, loaded CODs and linked LE hooks."""
import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
import re
import struct
import subprocess
from tempfile import TemporaryDirectory

from audit_bigi_coverage import check_hook, INVENTORY
from build_start import REFERENCE_SHA256, MODULE_HOOKS, MIX_HOOKS, COPIES, HANDOFF, C_STORES
from le_image import load_le
from patch_scene_copy import C_COPY
import start_scene_patch
import start_runtime_patch

GROUPS = {
    "Empty engine callback (RET)": (0x40,0xa2d,0x24a13),
    "PMODE/W entry and root directory, version or error dispatch": (0x708,0x22f79),
    "hiscore_start_runtime / hiscore_exit_runtime, DPMI arena and exit": (0x725,0x893,0x9c0),
    "start_read_background and DOS open, close, seek, read / console failure shims": (
        0x8c2,0x921,0x933,0x974,0xc8b,0xcaa),
    "start_run_scene and display mode, IRQ vectors or key clearing": (0x9c7,0xa19,0xa57,0xaa0,0xaec,0xb17,0xc4d),
    "DPMI PIT vector access": (0x998,0x9aa),
    "DAC component output / hiscore_palette_write": (0xa79,0x24147),
    "hiscore_load_fonts, glyph map and five COD resources": (0x149dc,0x14bd8),
    "hiscore_draw_text / bounded COD interpreter (8x8 text)": (0x14a09,),
    "DOS gameport calibration, timed analog sampling / IRQ0": (0x21795,0x21947,0x219d5,0x21b4b),
    "hiscore_grip_start/poll/stop and real-mode GrIP link": (0x21e0a,0x22037,0x22108,0x2223d,0x22258),
    "GrIP far pointer storage populated at driver link": (0x220af,),
    "WAV play/stop/volume adapters or prepared MSCDEX no-op": (0x22475,0x22492,0x22498,0x224f8,0x226f9),
    "bigi_audio_fade with START volume and display retrace adapters": (0x232c1,),
    "hiscore_read_setup and DOS directory, config and drive services": (0x238c8,0x23a54,0x23aa3,0x23af3),
    "hiscore_measure_display and hiscore_configure_split": (0x23956,0x23dc5),
    "start_palette_init / hiscore_palette_tick": (0x24165,0x24180,0x241bc),
    "219-byte shared-state copies (C) and VGA 64000-byte transfer": (0x248e8,0x2490e,0x24934),
    "start_scene_open / start_scene_tick": (0x24a14,0x24c38),
    "Sound Blaster / GF1 hardware backend: open, reset, start, stop": (0x3fa61,0x3faaa,0x3faf3,0x3fb8f),
    "C load_module / start_decode_module and sample buffer registration": (0x3fbf6,0x3fc55,0x3fd76),
    "Shared card backend: pad SB loops / upload GF1 samples / reset GF1 voices": (0x3fe71,0x3ff81,0x3ffd3),
    "Card backend: IRQ0/IRQ sample scheduling, DMA completion, module clocks and voice register writes": (
        0x40025,0x400c4,0x401a8,0x401b8,0x40201,0x40240,0x402e2,0x40cc5),
    "start_play_menu_effect: slot and pitch setup of move/confirm": (0x40381,),
    "Shared MOD sequencer and effect callbacks: START clears song channels; menu requests command zero": (
        0x40517,0x4057a,0x406b0,0x406da,0x40715,0x40755),
    "Shared SB DMA voice setup; six computed sample loops replaced by C start_mix_*": (0x40e08,),
    "Shared GF1/Sound Blaster DOS hardware services: DSP, DMA, PIC, port, interrupt setup/cleanup": (
        0x4f634,0x4f6f7,0x4f730,0x4f762,0x4f795,0x4f837,0x4f852,0x4f88d,0x4f8db,0x4f917,
        0x4f933,0x4f94a,0x4f978,0x4f992,0x4f9cf,0x4f9e7,0x4f9ef,0x4f9f7,0x4fa13,0x4fa2f,
        0x4fa4b,0x4fa70,0x4fa9f,0x4fab2,0x4fac6,0x4faf5,0x4fb28,0x4fb99,0x4fc26,0x4fc33,
        0x4fc56,0x4fcb1,0x4fd2d,0x4fd7e,0x4fda3),
    "IRQ, keyboard and joystick dispatch: C and DPMI chain": (0xb70,0xbde,0x232eb,0x2345e),
    "Small menu font/debug HUD number rendering, optional retrace timing display": (0x14981,0x24969),
}
WAV = """
4fe00 hook_play 4fe3c hook_volume 4fe62 hook_scene 4fe75 hook_mixer 4feb4 hook_stop
4fec3 hook_pause 4fed2 hook_resume 4fee1 report 4ff5d read_bytes 4ff9e close_file
4ffd8 fill_ring 500b6 mix 50206 wav_stop 5025b wav_start 504d7 wav_poll 50505 wav_pause
5051a wav_resume 5052d wav_volume 50560 wav_mix8 50577 wav_mix 505ae pc_thunk_ax
505b2 pc_thunk_cx 505b6 pc_thunk_bx 505ba pc_thunk_si 505be pc_thunk_di
505c2 dsp 505e9 set_dac_volume 50656 reset_dsp 5068f fill_chunk 506f4 solo_set_volume
50747 solo_stop 507e5 solo_start 5098d solo_poll
"""
GRIP = (0x22011,0x2204b,0x2216d,0x22181,0x221e0,0x2224b,0x2227c,0x22292,0x222b0,0x222ce)
MIXERS = {0x40ef3:"full gain row",0x44179:"tail of sample",0x47453:"loop continuation",
          0x4a6e8:"pad remainder of voice",0x4bcb9:"write unsigned 8-bit PCM",0x4ced9:"write signed 16-bit PCM"}


def indexed(field, column):
    with (INVENTORY/f"START-{field}.csv").open() as stream:
        return {int(r[column],16) for r in csv.DictReader(stream)}


def table(image, at, size):
    addresses=struct.unpack_from(f"<{size}I",image.image,at)
    targets=[a-image.image_base for a in addresses]
    if not all(0 < a < image.file_backed_bytes for a in targets):
        raise ValueError(f"Unmapped pointer in table {at:#x}")
    return [hex(a) for a in targets]


def audit(source, binary, link):
    before, after=load_le(source),load_le(binary)
    meta=json.loads((link/"patch.json").read_text())
    if sha256(source).hexdigest()!=REFERENCE_SHA256 or sha256(binary).hexdigest()!=meta["start_sha256"]:
        raise ValueError("Wrong START or patch report")
    if before.fixups!=after.fixups:
        raise ValueError("Changed LE fixups")
    compiled=after.image[before.file_backed_bytes:after.file_backed_bytes]
    with TemporaryDirectory() as tmp:
        raw=Path(tmp)/"actual.bin"
        subprocess.run(["objcopy","-O","binary","-j",".text",link/"payload.elf",raw],check=True)
        if raw.read_bytes()!=compiled:
            raise ValueError("ELF code differs from installed START payload")
    symbols=meta["symbols"]
    for hook in (*start_scene_patch.HOOKS,*start_runtime_patch.HOOKS,*MODULE_HOOKS,*MIX_HOOKS):
        site, original, opcode, target=hook
        check_hook(before,after,site,original,opcode,int(symbols[target],16))
    if any(after.image[p:p+len(C_COPY)]!=C_COPY for p in COPIES) or after.image[HANDOFF:HANDOFF+12]!=C_STORES+b"\xc3\x90":
        raise ValueError("Shared state and C ABI")
    if after.image[0x4a6e8:0x4a6ea]!=b"\xeb\x04" or start_runtime_patch.rebuild_wav(source)!=source:
        raise ValueError("Missing mixer pad redirect or WAV source mismatch")
    procedures={site:k for k,v in GROUPS.items() for site in v}
    wav=iter(WAV.split())
    procedures.update({int(site,16):"Source-rebuilt WAV: "+name for site,name in zip(wav,wav)})
    original=indexed("procedures","object_offset")
    if original-procedures.keys():
        raise ValueError(f"Missing START functions {sorted(original-procedures.keys())}")
    sites=indexed("indirect","instruction_object_offset") | set(GRIP) | {0x23305,0x2345e,0xbeb,0xc26,0xc2f,0xc49}
    edges={}
    for site in sorted(sites):
        op=before.image[site:site+7]
        if op[0]==0xcd and op[1] in (0x10,0x21,0x31):
            edge=f"INT {op[1]:02x}h"
        elif site in GRIP and op[:6]==bytes.fromhex("ff1daf200300"):
            edge="GrIP m16:32 at +220af, provided by linked driver"
        elif site==0x14a53 and op[:2]==b"\xff\xd3":
            edge="8x8 COD glyph program; menu uses hiscore_draw_text"
        elif site in (0x4073c,0x4077c) and op[:2]==b"\xff\xd0":
            edge={"tracker_command_table":table(before,0x40795 if site==0x4073c else 0x40815,32),
                  "menu_command":0}
        elif site==0x23305 and op==bytes.fromhex("ff24856d170300"):
            edge={"joystick_timer_phases":table(before,0x2176d,5)}
        elif site==0x2345e and op[:6]==bytes.fromhex("ff2dca480200"):
            edge="saved DPMI IRQ0 vector at +148ca"
        elif site in MIXERS:
            edge="start_mixer.c: "+MIXERS[site]
        else:
            raise ValueError(f"Unknown indirect at {site:#x}, {op.hex()}")
        edges[hex(site)]=edge
    owner=None
    linked={}
    for line in (link/"payload.asm").read_text().splitlines():
        name=re.match(r"^[0-9a-f]+ <([^>]+)>:",line)
        if name:
            owner=name[1]
        jump=re.match(r"^\s*([0-9a-f]+):.*\t(?:call|jmp)\s+(.+)$",line)
        if jump and not re.match(r"^[0-9a-f]+(?: |$)",jump[2]):
            if owner!="hiscore_grip_call" or jump[2]!="FWORD PTR [esi]":
                raise ValueError(f"Unmapped linked transfer in {owner}: {line}")
            linked["0x"+jump[1]]="linked GrIP driver m16:32"
    if len(linked)!=1:
        raise ValueError("Expected one linked indirect driver call")
    return dict(reference_sha256=REFERENCE_SHA256,candidate_sha256=meta["start_sha256"],
                indexed_entries=len(original),indexed_indirects=len(indexed("indirect","instruction_object_offset")),
                procedures={hex(k):v for k,v in sorted(procedures.items())},indirects=edges,linked_indirects=linked)


def cod_programs(path):
    data = path.read_bytes()
    body = data[99 * 8:]
    table_entries = []
    for glyph in range(99):
        pixels, commands = struct.unpack_from("<II", data, 8 * glyph)
        pc = commands
        x = y = 0
        while pc < len(body):
            opcode = body[pc]
            pc += 1
            if opcode == 0xc3:
                break
            if opcode in (0xa4, 0xa5):
                run = 1 if opcode == 0xa4 else 4
                pixels += run
                x += run
            elif opcode == 0x47:
                x += 1
            elif opcode == 0x83 and body[pc] == 0xc7:
                x += body[pc + 1]
                pc += 2
            elif opcode == 0x03 and body[pc] == 0xfa and x == 8:
                y += 1
                x = 0
                pc += 1
            else:
                raise ValueError(f"Unsupported COD command at glyph {glyph}, offset {pc-1:#x}")
            if x > 8 or y > 8 or pixels > commands:
                raise ValueError(f"Invalid COD bounds for glyph {glyph}")
        if opcode != 0xc3 or y != 8 or pixels != commands:
            raise ValueError(f"Incomplete menu glyph {glyph}")
        table_entries.append({"glyph": glyph, "program": commands + 99*8, "end": pc + 99*8})
    return {"asset": path.name, "sha256": sha256(data).hexdigest(), "entries": table_entries}


def main():
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("reference","candidate","link","output"):
        p.add_argument(k,type=Path)
    a=p.parse_args()
    r=audit(a.reference.read_bytes(),a.candidate.read_bytes(),a.link)
    game = a.reference.resolve().parents[2]
    r["cod"] = cod_programs(game/"wrf/DATA/FONT8X82.COD")
    with a.output.open("x") as f:
        json.dump(r,f,indent=2)
        f.write("\n")
    print(f"PASS {len(r['procedures'])} START entries, {len(r['indirects'])} original indirects, one linked GrIP call")


if __name__=="__main__":
    main()
