"""Replay captured post-race blocks in DOSBox and follow RALLY to the next scene."""
from pathlib import Path
import sys,struct,gzip,os,subprocess,argparse,json,shutil
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
MENU=HERE.parent/"2026-12-15-menu-to-finish"
sys.path.insert(0,str(MENU))
import drive
from drive import race,grid,require,digest,watch_assets,BOINK,START,TESTS
from collect import events
GOV="GO/GOV.EXE"
CRED="CREDITS/CREDITS.EXE"
REF={k:drive.REF[k] for k in ("RALLY.EXE",GOV,BOINK,"ROAD.EXE",START)}
REF[CRED]="022249c24093a52e9acf5ba41a6f23ec60fa81ca99ffe77d06f3123517eb32f0"
HOOKS={GOV:("0x4be",[(0x50822,"e8492bfdff","received",0x23370,"reader"),
                     (0x50c0c,"e8ebfaffff","shown",0x506fc,"flip"),
                     (0x50f65,"e82c24fdff","returned",0x23396,"writer")]),
       START:("0x85d",[(0x4fe70,"e9c34dfdff","shown",0x24c38,"flip")]),
       CRED:("0xd12",[(0x3065e,"e8dcfcffff","shown",0x3033f,"flip")]),
       "ROAD.EXE":("0x155",[(0x6472b,"e80bf0fbff","shown",0x2373b,"flip")])}
ROW=struct.Struct("<13i219sx192s")
CAR=struct.Struct("<6I")
BATCH=b"@cd \\WorldRal\r\n"+race.status_batch("RALLY.EXE")

def rally(src,out,series=False):
    body=(TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    call write_event\n    pop es","    call write_event\n    call capture_boink\n    pop es")
    body=body.replace("    mov [status], ax","    mov dl,[stage]\n    push dx\n    mov [status], ax")
    body=body.replace("    mov byte ptr [path], 0","""    pop dx
    cmp dl,6
    je 1f
    cmp dl,4
    je 1f
    mov ax,0x4c00
    int 0x21
1:  mov byte ptr [path], 0""")
    if series:
        body=body.replace("    cmp dl,4\n    je 1f","    cmp dl,4\n    je 1f\n    cmp dl,0\n    je 1f\n    cmp dl,11\n    je 1f")
    extra=(MENU/"extra.S").read_text()
    f=out/"dispatch.S"
    f.write_text(body+(HERE/"route.S").read_text()+extra[extra.index("capture_boink:"):])
    at=len(src)-512
    code,labels=race.assemble(f,"dispatch",out,at,dict(resume_exec=0xa19,original_status=0xaa2,readback=0x8fd))
    require(at+len(code)+256<=0x282*16,"RALLY memory")
    data=bytearray(src+code)
    changes=[]
    for pos,old,label in [(0xfe2,"c606f10402","begin"),(0xa14,"b8004bcd21","observe_exec"),
                          (0x1009,"e896fa","observe_return"),(0xdfc,"e8fefa","observe")]:
        op=b"\xe9" if pos==0xa14 else b"\xe8"
        new=op+struct.pack("<h",at+labels[label]-pos-3)+b"\x90"*(len(old)//2-3)
        require(data[pos+512:pos+512+len(new)].hex()==old,pos)
        data[pos+512:pos+512+len(new)]=new
        changes.append(dict(file=hex(pos+512),before=old,after=new.hex()))
    struct.pack_into("<HH",data,2,len(data)%512,(len(data)+511)//512)
    changes.append(dict(file="0x2",before=src[2:6].hex(),after=data[2:6].hex()))
    return bytes(data),dict(edits=changes,append=digest(code))

def le(src,out,key,action,series=False):
    seg,hooks=HOOKS[key]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/("post.S" if key==GOV else "dest.S")).read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155",seg)+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    if series and key==GOV:
        body=body.replace("    lea edx,[ebx+incoming]","""    mov al,[ebx+BLOCK+199]
    not al
    and eax,3
    add al,48
    mov [ebx+incoming+6],al
    mov [ebx+outgoing+6],al
    mov [ebx+trace+7],al
    mov [ebx+photo+4],al
    lea edx,[ebx+incoming]""").replace("GOV.IN","GOV0.IN").replace("GOV.OUT","GOV0.OUT").replace("POST.OUT","POST0.OUT").replace("R.VGA","R0.VGA")
    name=Path(key).stem+str(action)
    f=out/(name+".S")
    f.write_text(body)
    layout=race.load_le(src)
    require(layout.file_backed_bytes==len(layout.image),key)
    code,labels=race.assemble(f,name,out,layout.file_backed_bytes,{v:k for _,_,_,k,v in hooks},
                              defines=("ACTION="+str(action),))
    edits=[]
    for pos,old,label,_,_ in hooks:
        off=layout.data_file_offset+pos
        edits.append((off,old,race.branch(bytes.fromhex(old[:2]),off,len(src)+labels[label])))
    data,changes=race.patch_road(src,layout,edits)
    binary,extra=race.append_payload(data,code)
    shift=race.load_le(binary).data_file_offset-layout.data_file_offset
    for change in changes:
        change["output_file_offset"]=hex(int(change["file_offset"],16)+shift)
    return binary,dict(hooks=changes,append=extra)

def build(game,out,actions,series=False):
    bins,manifest={},{}
    for key,sha in REF.items():
        src=(game/"WorldRal"/key).read_bytes()
        require(digest(src)==sha,key)
        for action in sorted(actions) if key==GOV else [0]:
            if key=="RALLY.EXE":
                binary,patch=rally(src,out,series)
            elif series and key=="ROAD.EXE":
                binary,patch=race.le_binary(src,out,"ROAD",0,0,mode=2)
            elif key==BOINK:
                binary,patch=src,{}
            else:
                binary,patch=le(src,out,key,action,series)
            bins[key,action]=binary
            manifest[key+"#"+str(action)]=dict(reference=sha,experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    return bins

def spec(source,action=0,**changes):
    return dict(source=source,action=action,**changes)

CASES={
    "real-retry":spec("grid"),"real-expire":spec("grid",1),"real-escape":spec("grid",2),
    "real-no-credit":spec("grid",credits=0),"first":spec("test2"),"second":spec("test7"),
    "third":spec("test3"),"fourth":spec("retry8"),"dnf":spec("test4"),
    "cup-win":spec("test2",course=3),"cup-pro":spec("test2",course=0x303),
    "cup-loss":spec("test3",course=3),"cup-tie":spec("test3",course=3,points=[0,0,2,0,0,0,0,0]),
}
CASES.update({
    "real-space":spec("c26500",5),"real-right":spec("c60000",3),
    "real-idle":spec("grid",4),"retry-two":spec("retry8",credits=2,points=[1,2,3,2,0,0,0,0]),
    "retry-last":spec("retry8",course=3),"empty-first":spec("test2",zero=0),
    "empty-third":spec("test3",zero=2),"empty-ai":spec("test2",zero=1),
    "third-no-credit":spec("test3",credits=0),"fourth-no-credit":spec("retry8",credits=0),
    "advance-12":spec("test7",course=1,points=[2,3,1,0,0,0,0,0]),
    "advance-23":spec("test3",course=2,points=[5,1,6,0,0,0,0,0]),
    "cup-amateur":spec("test7",course=0x103,points=[1,5,1,0,0,0,0,0]),
    "cup-proam":spec("test3",course=0x203,points=[1,1,6,0,0,0,0,0]),
    "cup-behind":spec("test2",course=3,points=[2,4,0,0,0,0,0,0]),
    "cup-first-tie":spec("test2",course=3,points=[2,3,0,0,0,0,0,0]),
    "cup-option0":spec("test2",course=3,option=0),
    "cup-pro-loss":spec("test7",course=0x303),
})
def seed(case):
    src=case["source"]
    base=MENU/"recorded"/src if src in ("grid","c26500","c60000") else race.HERE/"recorded"/src/"00"
    state=bytearray(gzip.decompress((base/"GOV.IN.gz").read_bytes()))
    for field,off in [("credits",195),("course",199),("option",207)]:
        if field in case:
            struct.pack_into("<i",state,off,~case[field])
    if "points" in case:
        for i,n in enumerate(case["points"]):
            struct.pack_into("<I",state,24*i+8,n)
    if "zero" in case:
        struct.pack_into("<I",state,24*case["zero"]+16,0)
    return bytes(state)

def run(args,bins,name):
    case=CASES[name]
    w=args.out/name
    w.mkdir()
    subprocess.run(["cp","-a","--reflink=auto",args.game/"WorldRal",args.game/"wrf",w],check=True)
    for key in REF:
        path=w/"WorldRal"/key
        path.unlink()
        path.write_bytes(bins[key,case["action"] if key==GOV else 0])
    (w/"STATE.BIN").write_bytes(seed(case))
    (w/"PLAY.BAT").write_bytes(BATCH)
    cfg=w/"WorldRal/SETUP/SETUP.CFG"
    if args.audio!="default":
        data=bytearray(cfg.read_bytes())
        if args.audio=="none":data[1]=0
        if args.audio=="fx0":data[11]=0
        cfg.write_bytes(data)
    (w/"BEFORE.CFG").write_bytes(cfg.read_bytes())
    settings=[{"memsize":"memsize=32","cpu_cycles_protected":f"cpu_cycles_protected={args.cycles}"}.get(
        s.split("=")[0],s) for s in race.SOUND_CONFIG]
    cmd=[args.dosbox,"--noprimaryconf","--nolocalconf"]
    for s in settings:cmd+=["--set",s]
    cmd+=["-c","mount c .","-c","c:","-c","call play.bat","-c","exit"]
    assets=["WorldRal/"+k for k in REF]+["wrf/MAP/"+x.name for x in sorted((w/"wrf/MAP").glob("*.MAP"))]
    if args.series:
        assets.append("WorldRal/HISCORE/HISORT.EXE")
        require(digest((w/assets[-1]).read_bytes())==race.HASHES["HISCORE/HISORT.EXE"],"HISORT")
    with watch_assets(w,assets) as pending,(w/"dosbox.log").open("w") as log:
        try:
            status=subprocess.run(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,timeout=args.timeout,
                env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy")).returncode
        except subprocess.TimeoutExpired:
            status=None
        reads=list(dict.fromkeys(path for path,op in pending() if op=="read"))
    (w/"AFTER.CFG").write_bytes(cfg.read_bytes())
    chain=events((w/"HANDOFF.BIN").read_bytes()) if (w/"HANDOFF.BIN").exists() else []
    issues=(w/"dosbox.log").read_bytes().count(b"Illegal ")
    archive=args.out/"recorded"/name
    archive.mkdir(parents=True)
    photos=[f.stem for f in sorted(w.glob("*.VGA")) if f.stat().st_size==64768]
    images=grid.live.save_frames(w,archive,photos)
    hashes={}
    for file in sorted(w.iterdir()):
        if file.is_file():
            raw=file.read_bytes()
            hashes[file.name]=digest(raw)
            (archive/(file.name+".gz")).write_bytes(gzip.compress(raw,mtime=0))
    ok=status==0 and not issues and "STATUS.TXT" in hashes and (w/"STATUS.TXT").read_bytes().strip()==b"0" and (
        {"GOV.IN","GOV.OUT","POST.OUT","NEXT.VGA","RALLY.OUT"}<=hashes.keys())
    if args.series:
        ok=status==0 and not issues and (w/"STATUS.TXT").is_file() and (w/"STATUS.TXT").read_bytes().strip()==b"0" and len(chain)==28
    grid.track.write_json(archive/"report.json",dict(case=case,settings=settings,status=status,illegal=issues,
           sha256=hashes,frames=images,reads=reads,complete=ok,cycles=args.cycles,dosbox=digest(args.dosbox.read_bytes())))
    # Only the two disposable game trees in this run's newly created directory.
    for tree in ("WorldRal","wrf"):
        shutil.rmtree(w/tree)
    print(name,ok,status,issues,[(s,rc) for k,s,rc,*_ in chain if k],photos,reads[-1:] if reads else [],flush=True)
    return ok

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for arg in ("game","dosbox","out"):
        parser.add_argument(arg,type=lambda p:Path(p).resolve())
    parser.add_argument("--cases",nargs="+",choices=CASES,default=list(CASES))
    parser.add_argument("--cycles",type=int,default=41000)
    parser.add_argument("--jobs",type=int,default=5)
    parser.add_argument("--timeout",type=int,default=80)
    parser.add_argument("--audio",choices=("default","none","fx0"),default="default")
    parser.add_argument("--series",action="store_true",help="continue through a controlled four-race cup")
    args=parser.parse_args()
    if args.series:
        args.cases=["first"]
    args.out.mkdir(parents=True)
    bins=build(args.game,args.out,{CASES[n]["action"] for n in args.cases},args.series)
    with ThreadPoolExecutor(args.jobs) as pool:
        if not all(list(pool.map(lambda n:run(args,bins,n),args.cases))):
            raise SystemExit("incomplete attempts")

if __name__=="__main__":
    main()
