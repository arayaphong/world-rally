"""Drive from the DOS grid and trace the original ROAD -> RALLY -> HISORT -> GOV transfer."""
import argparse
import gzip
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/"2026-12-15-road-contact-matrix"))
from capture import grid, inputs
from check_road_finish_dosbox import assemble, append_payload, branch, patch_road, load_le
from check_road_le_checkpoints import SOUND_CONFIG, status_batch

HASHES = {
    "RALLY.EXE":"e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b",
    "ROAD.EXE":grid.live.ROAD_SHA256,
    "HISCORE/HISORT.EXE":"cdabc16d200fcd9650fc507ae98296151c43de67c7b7e4d5eb08130e75137e53",
    "GO/GOV.EXE":"02afe34090944bc49358f0ff0342570ed6b0c39738de940d7fa2d9f8a65e7e77"}
HOOKS = {
    "ROAD":[(0x64696,"e83dbafeff","drive"), (0x51ad8,"6bc040394624","before_wrap"),
            (0x51bc3,"8986e4000000","rank_written"), (0x646c3,"e8a67bfeff","sample"),
            (0x6472b,"e80bf0fbff","present"), (0x59583,"e895b1fcff","result")],
    "HISORT":[(0x14831,"e885fdffff","received"),(0x14a8d,"e84ffbffff","returned")],
    "GOV":[(0x50822,"e8492bfdff","received")]}
TARGETS = {"ROAD":dict(cars=0x500d8,contacts=0x4c26e,flip=0x2373b,writer=0x2471d),
           "HISORT":dict(reader=0x145bb,send=0x145e1),"GOV":dict(reader=0x23370,send=0x23396)}
FILES = "STATE.BIN RACE.OUT CARS.OUT ROAD.OUT RALLY.OUT HISORT.IN HISORT.OUT AFTER.OUT GOV.IN STAGES.OUT GUEST.LOG STATUS.TXT dosbox.log".split()


def digest(data):
    return sha256(data).hexdigest()


def require(ok, context):
    if not ok:
        raise ValueError(context)


def rally(src, folder, only=False):
    start = len(src)-0x200
    code, labels = assemble(HERE/"rally.S","rally",folder,start,dict(readback=0x8fd,child_status=0xaa2),
                            defines=("GOV_ONLY=1",) if only else ())
    require(start+len(code)+0x100 <= 0x282*16, "retained paragraphs")
    data = bytearray(src+code)
    edits = []
    for pos, old, label in [(0xfe2,"c606f10402","begin"),(0xc99,"e861fc","observe"),
                            (0xeee,"e80cfa","observe"),(0x1009,"e896fa","follow")]:
        before = bytes.fromhex(old)
        after = b"\xe8"+struct.pack("<h",start+labels[label]-pos-3)+b"\x90"*(len(before)-3)
        at = 0x200+pos
        require(data[at:at+len(before)]==before, pos)
        data[at:at+len(before)] = after
        edits.append(dict(file=hex(at),before=old,after=after.hex()))
    struct.pack_into("<HH",data,2,len(data)%512,(len(data)+511)//512)
    edits.append(dict(file="0x2",before=src[2:6].hex(),after=data[2:6].hex()))
    return bytes(data),dict(edits=edits,append=digest(code))


def le_binary(src, folder, name, lane, wait, screen=False, mode=0, windows=False, timeout_probe=None, ai_probe=None):
    live = (grid.live.HERE/"live_bonus_probe.S").read_text()
    macro = live[live.index(".macro base"):live.index(".macro emit")]
    io = live[live.index(".Lopen_output:"):live.index(".balign 4\nmode:")]
    picture = live[live.index(".Lpicture:"):live.index(".Lread_options:")]
    fixes = []
    if name=="ROAD":
        driver = (HERE.parent/"2026-12-15-road-grid-reachability/grid_drive.S").read_text()
        steer = driver[driver.index(".Lgrid_steer:"):driver.index(".Lgrid_speed:")]
        steer += ".Lgrid_speed:\n"+driver[driver.index(".Lgrid_setpoint:"):driver.index(".Lgrid_should_stop:")]
        text = (HERE/"road.S").read_text().replace("/* STEER */",steer)+picture
        defines = (f"LANE={lane}",f"WAIT_UNTIL={wait}")
    else:
        text = macro+(HERE/"child.S").read_text()
        defines = ("BUFFER=0x23295","GOV=1") if name=="GOV" else ("BUFFER=0x144e0",)
    hooks, targets = HOOKS[name], TARGETS[name]
    if name=="ROAD" and ai_probe is not None:
        require(not (mode or windows or timeout_probe), "AI probe needs ordinary grid")
        text = text.replace(".equ LIMIT, 22000", ".equ LIMIT, 16000")
        text = text.replace("    inc dword ptr [ebx+count]", "    call .Lai_row\n    inc dword ptr [ebx+count]")
        text = text.replace(".Lcheck_end:\n", ".Lcheck_end:\n    call .Lai_photo\n")
        text = text.replace(".Ldump:\n", ".Ldump:\n    call .Lai_save\n")
        text += ai_probe.read_text()
    if name=="ROAD" and windows:
        text = text.replace("    inc dword ptr [ebx+count]", "    call .Lbefore_frame\n    inc dword ptr [ebx+count]")
        text = text.replace(".Lcheck_end:\n",".Lcheck_end:\n    call .Lafter_frame\n")
        text += (HERE/"window.S").read_text()
    if name=="ROAD" and timeout_probe is not None:
        require(not mode and not windows, "timeout probe needs ordinary grid")
        source, coast = timeout_probe
        text = text.replace("    mov dword ptr [ebx+pressed], 1",
                            f"    cmp word ptr [esi+0xa2], {coast}\n    jae .Lkeys\n    mov dword ptr [ebx+pressed], 1")
        text = text.replace(".Ldump:\n", ".Ldump:\n    call .Lsave_gate\n")
        text = text.replace(".Lcheck_end:\n", ".Lcheck_end:\n    call .Lshots\n")
        text += source.read_text()
        hooks = hooks+[(0x646e6,"e89958ffff","decision")]
        targets = dict(targets,original_decision=0x59f84)
    if name=="ROAD" and mode:
        text = text.replace("    jg .Lkeys\n    cmp dword", "    jg .Lkeys\n    call .Lseed\n    cmp dword")
        text = text.replace(".Ldump:\n", ".Ldump:\n    call .Lsave_gate\n")
        text += (HERE/"prepared.S").read_text()
        defines += (f"MODE={mode}",)
        hooks = hooks+[(0x646e6,"e89958ffff","decision")]
        targets = dict(targets,original_decision=0x59f84)
    if name=="GOV" and screen:
        text += picture.replace("0x155","0x4be")
        hooks = hooks+[(0x50c0c,"e8ebfaffff","shown")]
        targets = dict(targets,show=0x506fc)
        defines += ("SHOW_GOV=1",)
    source = folder/(name+".S")
    source.write_text(text+io+"\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    layout = load_le(src)
    # HISORT has 31 implicit zero bytes at the end of LE object 1.
    gap = len(layout.image)-layout.file_backed_bytes
    if gap:
        require(name=="HISORT" and gap==31, gap)
        at = src.index(b"LE\0\0")+0x2c
        data = bytearray(src+bytes(gap))
        struct.pack_into("<I",data,at,len(layout.image)%4096)
        fixes.append(dict(file=hex(at),before=src[at:at+4].hex(),after=data[at:at+4].hex(),zero_fill=gap))
        src = bytes(data)
        layout = load_le(src)
    code, labels = assemble(source,name,folder,layout.file_backed_bytes,targets,defines=defines)
    edits = []
    for pos, old, label in hooks:
        at = layout.data_file_offset + pos
        new = branch(b"\xe8",at,len(src)+labels[label])+"90"*(len(old)//2-5)
        edits.append((at,old,new))
    patched, changes = patch_road(src,layout,edits)
    result, extension = append_payload(patched,code)
    shift = load_le(result).data_file_offset-layout.data_file_offset
    for edit in changes:
        edit["output_file_offset"]=hex(int(edit["file_offset"],16)+shift)
    return result,dict(fixes=fixes,hooks=changes,append=extension)


def build(args):
    binaries, manifest = {},{}
    for key, expected in HASHES.items():
        src = (args.game/"WorldRal"/key).read_bytes()
        require(digest(src)==expected,key)
        if key=="RALLY.EXE":
            binary, patch = rally(src,args.output,bool(args.gov_input))
        else:
            binary, patch = le_binary(src,args.output,Path(key).stem,args.lane,args.wait,args.screen,args.prepared,args.windows)
        binaries[key]=binary
        manifest[key]=dict(reference=expected,experiment=digest(binary),patch=patch)
    return binaries,manifest


def run(args, binaries, archive, n, state):
    work = args.output/n
    work.mkdir()
    subprocess.run(["cp","-a","--reflink=auto",args.game/"WorldRal",args.game/"wrf",work],check=True)
    for name,binary in binaries.items():
        path = work/"WorldRal"/name
        path.unlink()
        path.write_bytes(binary)
    state = bytearray(state)
    for at, value in [(0xc7,int(n[0])*256+int(n[1])),(0xcf,args.option)]:
        struct.pack_into("<I",state,at,~value & 0xffffffff)
    if args.gov_input:
        state = args.gov_input.read_bytes()
        require(len(state)==219,"bad GOV input")
    (work/"STATE.BIN").write_bytes(state)
    (work/"CHECK.BAT").write_bytes(b"@cd \\WorldRal\r\n"+status_batch("RALLY.EXE"))
    command = [args.dosbox,"--noprimaryconf","--nolocalconf"]
    for setting in SOUND_CONFIG:
        setting = {"memsize":"memsize=32","cpu_cycles_protected":f"cpu_cycles_protected={args.cycles}"}.get(
            setting.split("=")[0],setting)
        command += ["--set",setting]
    command += ["-c","mount c .","-c","c:","-c","call check.bat","-c","exit"]
    with (work/"dosbox.log").open("w") as log:
        try:
            status = subprocess.run(command,cwd=work,stdout=log,stderr=subprocess.STDOUT,timeout=args.timeout,
                   env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy")).returncode
        except subprocess.TimeoutExpired:
            status = None
    required = set(FILES)
    if args.gov_input:
        required = set("STATE.BIN GOV.IN STAGES.OUT GUEST.LOG STATUS.TXT dosbox.log".split())
    if args.prepared:
        required.add("GATE.OUT")
    if args.screen:
        required.add("GOV.VGA")
    out = archive/n
    out.mkdir()
    snapshots = sorted(work.glob("*.VGA"))
    frames = grid.live.save_frames(work,out,[f.stem for f in snapshots])
    hashes = {}
    for key in [*FILES,"GATE.OUT"]+[f.name for f in snapshots]:
        if (work/key).exists():
            raw = (work/key).read_bytes()
            hashes[key]=digest(raw)
            (out/(key+".gz")).write_bytes(gzip.compress(raw,mtime=0))
    log = (work/"dosbox.log").read_text(errors="replace")
    illegal = "Illegal read" in log or "Illegal write" in log
    ok = status==0 and not illegal and required<=hashes.keys() and (work/"STATUS.TXT").read_text().strip()=="0"
    grid.track.write_json(out/"report.json",dict(course=n,prepared=args.prepared,lane=args.lane,option=args.option,wait=args.wait,
           cycles=args.cycles,status=status,illegal=illegal,frames=frames,sha256=hashes,complete=ok))
    print(n, status, illegal, sorted(required-hashes.keys()), list(frames), flush=True)
    return ok


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ("game","dosbox","output"):
        parser.add_argument(name,type=lambda s:Path(s).resolve())
    parser.add_argument("--courses",nargs="+",default=["00"])
    parser.add_argument("--lane",type=int,default=0)
    parser.add_argument("--option",type=int,default=1)
    parser.add_argument("--wait",type=int,default=0)
    parser.add_argument("--cycles",type=int,default=24000)
    parser.add_argument("--jobs",type=int,default=6)
    parser.add_argument("--timeout",type=int,default=420)
    parser.add_argument("--prepared",type=int,choices=range(9),default=0)
    parser.add_argument("--windows",action="store_true")
    parser.add_argument("--screen",action="store_true")
    parser.add_argument("--gov-input",type=Path)
    args=parser.parse_args()
    if args.gov_input:
        args.screen=True
    tracks,_,state = inputs()
    require(set(args.courses)<=tracks.keys(),args.courses)
    args.output.mkdir(parents=True)
    binaries,manifest=build(args)
    archive=args.output/"recorded"
    archive.mkdir()
    grid.track.write_json(archive/"patch.json",manifest)
    with ThreadPoolExecutor(args.jobs) as pool:
        results=list(pool.map(lambda n:run(args,binaries,archive,n,state),args.courses))
    if not all(results):
        raise SystemExit("check incomplete captures")


if __name__=="__main__":
    main()
