"""Run the whole START to GOV route under a single DOS RALLY parent."""
from pathlib import Path
import argparse, os, struct, subprocess, sys, time

HERE=Path(__file__).resolve().parent
TESTS=HERE.parents[2]/"tools/decomp/tests"
sys.path.insert(0,str(HERE.parent/"2026-12-15-road-lap-finish"))
import run as race
from run import require, digest, grid
from check_boink_dosbox_handoff import watch_assets

INTRO="GO/INTRO2.EXE"
START="START/START.EXE"
BOINK="GO/BOINK.EXE"
REF={**race.HASHES,START:"3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a",
     INTRO:"e69f7423bbf3c7fd56b0b49f57318ec12c67985db303c466792afd34cd9e518c",
     BOINK:"7025b024e38280c7ef7a44c66a5098c34e8b65b85ca62455c7ddb75b38a43a25"}
ASSETS=["WorldRal/"+k for k in REF]+["wrf/MAP/LEVEL00.MAP","wrf/MUSIC/TRACK05.WAV","wrf/MUSIC/TRACK12.WAV"]
EVENT=struct.Struct("<BBHI64s219s")
BATCH=(b"@cd \\WorldRal\r\n"+b"autotype -w 5 -p 1.25 "+(" ".join(["enter",",",","]*12)).encode()
       +b"\r\n"+race.status_batch("RALLY.EXE"))

def rally(src,out):
    body=(TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    call write_event\n    pop es","    call write_event\n    call capture_boink\n    pop es")
    body=body.replace("    mov [status], ax", "    mov dl,[stage]\n    push dx\n    mov [status], ax")
    body=body.replace("    mov byte ptr [path], 0", """    pop dx
    cmp dl,6
    jne 1f
    mov ax,0x4c00
    int 0x21
1:  mov byte ptr [path], 0""")
    f=out/"dispatch.S"
    f.write_text(body+(HERE/"extra.S").read_text())
    at=len(src)-512
    code,labels=race.assemble(f,"dispatch",out,at,dict(resume_exec=0xa19,original_status=0xaa2,readback=0x8fd))
    require(at+len(code)+256<=0x282*16,"retained paragraphs")
    data=bytearray(src+code)
    edits=[]
    def change(pos,old,new):
        require(data[pos:pos+len(old)]==old and len(new)==len(old),pos)
        data[pos:pos+len(old)]=new
        edits.append(dict(file=hex(pos),before=old.hex(),after=new.hex()))
    change(0x11e2,bytes.fromhex("c606f10402"),bytes.fromhex("c606f10401"))
    for pos,old,label in [(0xa14,"b8004bcd21","observe_exec"),(0x1009,"e896fa","observe_return"),
                          (0xc99,"e861fc","read_result"),(0xeee,"e80cfa","read_result")]:
        opcode=b"\xe9" if pos==0xa14 else b"\xe8"
        change(512+pos,bytes.fromhex(old),opcode+struct.pack("<h",at+labels[label]-pos-3)+b"\x90"*(len(old)//2-3))
    change(2,src[2:6],struct.pack("<HH",len(data)%512,(len(data)+511)//512))
    return bytes(data),dict(edits=edits,append=digest(code))

def menu(src,out,name,intro_source=None):
    layout=race.load_le(src)
    f=out/(name+".S")
    if name=="START":
        body=(HERE.parent/"2026-12-15-road-pause-resume-quit/start.S").read_text()
        body=body.replace("    mov ax,0x4c00\n    int 0x21","")
        lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
        body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+body+
              lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155","0x85d")+
              lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
              "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
        pos,old,label,symbols=0x4fe70,"e9c34dfdff","shown",dict(original_frame=0x24c38)
    else:
        body=intro_source or (TESTS/"intro2_checkpoints.S").read_text()
        pos,old,label,symbols=0x2f080,"e802fdffff","observe_present",dict(present=0x2ed87)
    f.write_text(body)
    code,labels=race.assemble(f,name,out,layout.file_backed_bytes,symbols,defines=("INTRO2_CAPTURE_LIMIT=12",))
    off=layout.data_file_offset+pos
    new=race.branch(bytes.fromhex(old[:2]),off,len(src)+labels[label])
    data,edits=race.patch_road(src,layout,[(off,old,new)])
    binary,extra=race.append_payload(data,code)
    edits[0]["output_file_offset"]=hex(race.load_le(binary).data_file_offset+pos)
    return binary,dict(hooks=edits,append=extra)

def grid_photos(src,out):
    # Reuse the standard unscripted race trace and instrument its presentation site.
    source=out/"ROAD.S"
    body=source.read_text()
    require(body.count(".Lcheck_end:\n")==1,"ROAD presentation")
    body=body.replace(".Lcheck_end:\n",".Lcheck_end:\n"+(HERE/"grid.S").read_text())
    source.write_text(body)
    le=race.load_le(src)
    code,labels=race.assemble(source,"ROAD",out,le.file_backed_bytes,race.TARGETS["ROAD"],
                              defines=("LANE=0","WAIT_UNTIL=0"))
    edits=[]
    for pos,old,label in race.HOOKS["ROAD"]:
        off=le.data_file_offset+pos
        new=race.branch(b"\xe8",off,len(src)+labels[label])+"90"*(len(old)//2-5)
        edits.append((off,old,new))
    data,hooks=race.patch_road(src,le,edits)
    binary,extra=race.append_payload(data,code)
    shift=race.load_le(binary).data_file_offset-le.data_file_offset
    for edit in hooks:
        edit["output_file_offset"]=hex(int(edit["file_offset"],16)+shift)
    return binary,dict(fixes=[],hooks=hooks,append=extra)

def build(game,out,grid_shots=True,intro_source=None):
    binaries,patch={},{}
    for key,sha in REF.items():
        src=(game/"WorldRal"/key).read_bytes()
        require(digest(src)==sha,key)
        name=Path(key).stem
        if key=="RALLY.EXE":
            binary,info=rally(src,out)
        elif key==BOINK:
            binary,info=src,{}
        elif key in (INTRO,START):
            binary,info=menu(src,out,name,intro_source)
        else:
            binary,info=race.le_binary(src,out,name,0,0,screen=True,windows=True)
            if name=="ROAD" and grid_shots:
                binary,info=grid_photos(src,out)
        binaries[key]=binary
        patch[key]=dict(reference=sha,experiment=digest(binary),patch=info)
    grid.track.write_json(out/"patch.json",patch)
    return binaries

def run(game,dosbox,out,cycles,timeout,grid_shots=True,*,intro_source=None,config=None,assets=ASSETS):
    require(digest((game/"WorldRal/SETUP/SETUP.CFG").read_bytes())==
            "a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076","SETUP.CFG")
    out.mkdir(parents=True)
    bins=build(game,out,grid_shots,intro_source)
    work=out/"work"
    work.mkdir()
    subprocess.run(["cp","-a","--reflink=auto",game/"WorldRal",game/"wrf",work],check=True)
    if config is not None:
        (work/"WorldRal/SETUP/SETUP.CFG").write_bytes(config)
    for name,data in bins.items():
        path=work/"WorldRal"/name
        path.unlink()
        path.write_bytes(data)
    (work/"PLAY.BAT").write_bytes(BATCH)
    settings=[{"cpu_cycles_protected":f"cpu_cycles_protected={cycles}","memsize":"memsize=32"}.get(
        s.split("=")[0],s) for s in race.SOUND_CONFIG]
    cmd=[dosbox,"--noprimaryconf","--nolocalconf"]
    for s in settings:
        cmd+=["--set",s]
    cmd+=["-c","mount c .","-c","c:","-c","call play.bat","-c","exit"]
    events=[]
    seen=set()
    with watch_assets(work,assets) as pending,(work/"dosbox.log").open("w") as log:
        then=time.monotonic()
        proc=subprocess.Popen(cmd,cwd=work,stdout=log,stderr=subprocess.STDOUT,
             env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy"))
        try:
            while True:
                status=proc.poll()
                for name,kind in pending():
                    if (name,kind) not in seen:
                        seen.add((name,kind))
                        events.append([name,kind,round(time.monotonic()-then,3)])
                        print(events[-1],flush=True)
                if status is not None: break
                if time.monotonic()-then>timeout: break
                if b"Illegal " in (work/"dosbox.log").read_bytes():
                    print("Rejected DOSBox access error",flush=True)
                    break
                time.sleep(.1)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()
    grid.track.write_json(out/"runtime.json",dict(status=status,cycles=cycles,settings=settings,assets=events,
        files={k:digest((work/k).read_bytes()) for k in assets},dosbox=digest(dosbox.read_bytes())))
    print(status,sorted(f.name for f in work.iterdir() if f.is_file()),flush=True)
    if status!=0 or not (work/"STATUS.TXT").exists() or (work/"STATUS.TXT").read_bytes().strip()!=b"0":
        raise SystemExit("incomplete DOS run")
    if b"Illegal " in (work/"dosbox.log").read_bytes():
        raise SystemExit("invalid DOSBox access")

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    for arg in ("game","dosbox","output"):
        parser.add_argument(arg,type=lambda s:Path(s).resolve())
    parser.add_argument("--cycles",type=int,default=22500)
    parser.add_argument("--timeout",type=int,default=540)
    parser.add_argument("--no-grid-photos",action="store_true")
    args=parser.parse_args()
    run(args.game,args.dosbox,args.output,args.cycles,args.timeout,not args.no_grid_photos)
