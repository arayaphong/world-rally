#!/usr/bin/env python3
"""Build the game's DOS WAV engine and install it into supported WRF LE modules."""
import argparse
from difflib import unified_diff
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess
from tempfile import NamedTemporaryFile, TemporaryDirectory
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "tools/wav-patch"
MODULES = {
    "BIGI/BIGI.EXE": "dab5ed6ec8317f066e1e6132ac75240db9a9af0fd0977518bd00a549d9241419",
    "GO/BOINK.EXE": "2792b9d94e8d749597e448387f82f5b8d62462ba578b1fddf79256d47cd44353",
    "GO/GOV.EXE": "6a6b3bcd4c803da474288f10f377aea20022ca24195dfeacea6f1a136bb536d5",
    "GO/INTRO2.EXE": "b5f73a3d59a35b6025c2de5683575c80fbd0a3f207587774507442866436a0b9",
    "HISCORE/HISCORE.EXE": "50c3a6a2d200a84f17fbda9962dccd26d16253ade3f20f5048727cae1fd2f418",
    "LOGO/SPLIT.EXE": "4407d9bb78148f44428ef8c4b59b32f2702a412e7d33b53d40d1925604ef83cc",
    "ROAD.EXE": "90e8e41b25f4b8643e1e3e0443d45b1833c797c3ec599b49c9bd7f76e6dfbcf3",
    "ROLLING.EXE": "e1204f92bc6868ec5c6b075e81bf45be657f93a3c3eb13f8c422effbcb73bc5b",
    "START/START.EXE": "6d6a66284ddd1d38ccb5d3308979f3a2cbfc347c2d158f052bb88adce1b1f64d",
}
FLAGS = ["-m32", "-march=i386", "-Os", "-ffreestanding", "-fPIE", "-fno-builtin",
         "-fno-stack-protector", "-mno-sse", "-mno-mmx", "-mpreferred-stack-boundary=2",
         "-fno-asynchronous-unwind-tables", "-fno-unwind-tables", "-Wall", "-Wextra"]
MAGIC = b"WRF-WAV-LE-1\0"


def u32(data, pos):
    return struct.unpack_from("<I", data, pos)[0]


def align(value, size):
    return (value + size - 1) // size * size


def target(data, pos):
    assert data[pos] == 0xe8
    return pos + 5 + struct.unpack_from("<i", data, pos+1)[0]


def analyze(d):
    """Find per-module addresses using the shared engine, before relocation."""
    marker = bytes.fromhex("e4210c02e621e4a10c10e6a1")
    setup = d.index(marker)
    play = target(d, setup + 40)
    assert target(d, setup + 26) == play + 0x23
    scene = d.index(bytes.fromhex("740e803d"), setup + 80) - 12
    track = u32(d, setup+19)
    assert d[setup+17:setup+19] == b"\x83\x3d"
    assert d[play+0x296:play+0x297] == b"\xa0"
    volume = u32(d, play+0x297)
    values = dict(GAME_TRACK=track, GAME_VOLUME=volume, GAME_SCENE=target(d, scene))
    funcs = {play:"hook_play",play+0x1d:"hook_stop",play+0x15e:"hook_pause",
             play+0x1c2:"hook_resume",play+0x284:"hook_volume"}
    calls = {scene:"hook_scene"}
    # init/close also run during resource directory changes with no music active.
    simple = {play+0x23:(b"\xe8",b"\xc3","skip MSCDEX init"),
              play+0x83:(b"\xe8",b"\xc3","skip CD close")}
    check = setup + 0x4b
    if d[check:check+2] == b"\x80\x3d":
        assert d[check+6:check+9] == bytes.fromhex("13740c")
        simple[check+7] = (b"\x74", b"\xeb", "skip CD last-track check")
    clear = d.find(bytes.fromhex("d1e9f3ab8b0d"), setup)
    if clear != -1:
        mixer = clear-17
        irq = mixer-0xd50
        assert d[mixer:mixer+2]==b"\x60\xbf" and target(d,irq)==mixer
        assert d[irq-5]==0xa3 and d[irq-0x83:irq-0x80]==b"\x0f\xb7\x05"
        assert d[irq-0x54:irq-0x52]==b"\x80\x3d"
        values.update(GAME_MIXER=mixer,GAME_DMA=u32(d,irq-4),GAME_RATE=u32(d,irq-0x80),
                      GAME_CARD=u32(d,irq-0x52),GAME_FRAMES=u32(d,mixer+13))
        calls[irq]="hook_mixer"
    return funcs, calls, simple, values


def compile_c(work):
    for name in ("wav", "solo"):
        subprocess.run(["gcc",*FLAGS,"-c",SRC/(name+".c"),"-o",work/(name+".o")],check=True)


def link(work, start, data_start, values):
    lds = work/"hooks.ld"
    lds.write_text(f"""SECTIONS {{
      . = {start}; .wav : {{
        *(.text*) *(.rodata*) *(.data*) *(.got*) *(.bss*) *(COMMON)
        BYTE(0)
      }}
      /DISCARD/ : {{ *(.note*) *(.comment) *(.eh_frame*) }}
    }}
    """)
    args = ["gcc",*FLAGS,"-c",SRC/"hooks.S","-o",work/"hooks.o",
            "-DHAVE_MIXER="+str(int("GAME_MIXER" in values))]
    for name, value in values.items():
        if name in ("GAME_SCENE", "GAME_MIXER"):
            value -= data_start
        args.append(f"-D{name}={value}")
    subprocess.run(args,check=True)
    elf = work/"hooks.elf"
    subprocess.run(["ld","-m","elf_i386","--no-warn-rwx-segments","--build-id=none",
                    "-T",lds,"-o",elf,work/"hooks.o",work/"wav.o",work/"solo.o"],check=True)
    symbols = {}
    for line in subprocess.check_output(["nm","--defined-only",elf], text=True).splitlines():
        addr, typ, name = line.split()
        if name.startswith("hook_"):
            symbols[name] = int(addr,16)
    binary = work/"hooks.bin"
    subprocess.run(["objcopy","-O","binary","-j",".wav",elf,binary],check=True)
    return binary.read_bytes(), symbols


def extend_le(d, image):
    """Retain all original fixups; append sequential mapped pages with no fixups."""
    h = d.index(b"LE\0\0")
    val = lambda off: u32(d, h+off)
    pages, page, obj, page_map, fixups, dp = map(val,(0x14,0x28,0x40,0x48,0x68,0x80))
    assert val(0x44)==2 and page==4096 and u32(d,h+obj)==len(d)-dp
    assert u32(d,h+obj+16)==pages and u32(d,h+obj+24+16)==0
    for i in range(pages):
        assert d[h+page_map+4*i:h+page_map+4*i+4]==(i+1).to_bytes(3,"big")+b"\0"
    total = (len(image)+page-1)//page
    extra = total-pages
    map_end = h+page_map+4*pages
    fix_end = h+fixups+4*(pages+1)
    last_fix = d[fix_end-4:fix_end]
    more_pages = b"".join(i.to_bytes(3,"big")+b"\0" for i in range(pages+1,total+1))
    header = bytearray(d[:map_end] + more_pages + d[map_end:fix_end] + last_fix*extra + d[fix_end:dp])
    new_dp = align(len(header),512)
    header.extend(bytes(new_dp-len(header)))
    def write(off, value):
        struct.pack_into("<I",header,h+off,value)
    write(0x14,total)
    write(0x2c,len(image)%page or page)
    write(0x30,val(0x30)+4*extra)
    write(0x38,val(0x38)+8*extra)
    write(0x80,new_dp)
    write(obj,len(image))
    write(obj+16,total)
    write(obj+24+4,max(u32(d,h+obj+24+4),align(u32(d,h+obj+4)+len(image),65536)))
    write(obj+24+12,total+1)
    for off in (0x4c,0x50,0x58,0x5c,0x60,0x68,0x6c,0x70,0x78,0x7c):
        loc = val(off)
        if loc:
            write(off,loc+4*extra*(int(h+loc>=map_end)+int(h+loc>=fix_end)))
    return bytes(header) + image


def link_patch(d, work):
    le = d.index(b"LE\0\0")
    dp = u32(d,le+0x80)
    start = align(len(d)-dp,32)
    funcs, calls, simple, values = analyze(d)
    payload, symbols = link(work,start,dp,values)
    patches = []
    for pos, name in sorted({**funcs,**calls}.items()):
        opcode = b"\xe8" if pos in calls else b"\xe9"
        if pos in funcs:
            assert d[pos:pos+5]==bytes.fromhex("5053515257") or d[pos]==0xe8
        new = opcode+struct.pack("<i", symbols[name]-(pos-dp+5))
        simple[pos]=(bytes(d[pos:pos+5]),new,name)
    for pos,(old,new,label) in sorted(simple.items()):
        patches.append(dict(offset=hex(pos),before=old.hex(),after=new.hex(),meaning=label))
    return payload, patches


def apply_linked_patch(d, payload, patches):
    le = d.index(b"LE\0\0")
    dp = u32(d,le+0x80)
    image = bytearray(d[dp:])
    start = align(len(image),32)
    for patch in patches:
        pos = int(patch["offset"], 16)
        old = bytes.fromhex(patch["before"])
        new = bytes.fromhex(patch["after"])
        if (len(old) != len(new) or pos < dp or pos + len(old) > len(d)
                or d[pos:pos+len(old)] != old):
            raise ValueError(f"Unexpected EXE bytes at {pos:#x} for {patch['meaning']}")
        image[pos-dp:pos-dp+len(new)] = new
    image.extend(bytes(start-len(image))+payload+MAGIC)
    result = extend_le(d,image)
    return result, dict(hooks=patches,payload_object_offset=hex(start),
                        original_sha256=sha256(d).hexdigest(),patched_sha256=sha256(result).hexdigest(),
                        new_data_pages_offset=hex(u32(result,le+0x80)),payload_bytes=len(payload))


def build(d, work):
    return apply_linked_patch(d, *link_patch(d, work))


def remove_image_mount(content):
    """Remove only the original launcher's CD mount inside [autoexec]."""
    autoexec = False
    lines = []
    for line in content.splitlines(keepends=True):
        key = line.strip().lower()
        if key.startswith(b"[") and key.endswith(b"]"):
            autoexec = key == b"[autoexec]"
        if autoexec and key in (b"mount d wrf.cue", b'mount d "wrf.cue"'):
            if lines and lines[-1].strip().lower() == b"# keep the cd image available for cd audio playback.":
                lines.pop()
            continue
        lines.append(line)
    return b"".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root",type=Path,default=ROOT / "game")
    parser.add_argument("--originals",type=Path,help="Original game ZIP for rebuild after patch")
    parser.add_argument("--report",type=Path)
    args = parser.parse_args()
    jobs = {}
    report = {}
    default_zip = next((ROOT / "game").glob("World_Rally_Fever*.zip"), None)
    if default_zip is None:
        default_zip = next(ROOT.glob("World_Rally_Fever*.zip"), None)
    with TemporaryDirectory(prefix="wrf-wave-build-") as temp:
        work = Path(temp)
        compile_c(work)
        for name, expected in MODULES.items():
            paths = [args.root/folder/name for folder in ("WorldRal","wrf")]
            if not paths[0].exists():
                raise ValueError(f"Missing installed module: {paths[0]}")
            pristine = None
            for path in paths:
                if not path.exists():
                    continue
                data = path.read_bytes()
                if sha256(data).hexdigest()==expected:
                    pristine = data
                elif not data.endswith(MAGIC):
                    raise ValueError(f"Unknown module version: {path}")
            if pristine is None:
                archive = args.originals or default_zip
                if archive is None:
                    raise ValueError("Rebuilding installed modules needs --originals GAME.zip")
                with ZipFile(archive) as z:
                    pristine = z.read("WorldRal/"+name)
            if sha256(pristine).hexdigest()!=expected:
                raise ValueError(f"Unknown original for {name}")
            result, report[name] = build(pristine,work)
            for path in paths:
                if path.exists() and path.read_bytes()!=result:
                    jobs[path]=result
    config = args.root / "dosbox-world-rally.conf"
    if not config.is_file() and args.root.resolve() == ROOT / "game":
        config = ROOT / "tools/dosbox" / config.name
    old_config = config.read_bytes()
    new_config = remove_image_mount(old_config)
    if old_config != new_config:
        jobs[config] = new_config
    report["dosbox-world-rally.conf"] = {
        "diff": "".join(unified_diff(old_config.decode().splitlines(keepends=True),
                                     new_config.decode().splitlines(keepends=True),
                                     fromfile="before/dosbox-world-rally.conf",
                                     tofile="after/dosbox-world-rally.conf")),
    }
    for path, data in jobs.items():
        # Never expose a partially-written executable to DOSBox.
        with NamedTemporaryFile(dir=path.parent,delete=False) as f:
            f.write(data)
            tmp = Path(f.name)
        try:
            tmp.chmod(path.stat().st_mode & 0o777)
            os.replace(tmp,path)
        finally:
            tmp.unlink(missing_ok=True)
    if args.report:
        args.report.write_text(json.dumps(report,indent=2)+"\n")
    print(f"Verified {len(MODULES)} game modules; installed {len(jobs)} files.")


if __name__=="__main__":
    main()
