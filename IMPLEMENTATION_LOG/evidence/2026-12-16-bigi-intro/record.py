"""Collect original DOS BIGI and START trajectories in a fresh RALLY process."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse,gzip,os,struct,subprocess,sys,tempfile
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-cup-restart"))
import profiles as prof
from profiles import CFG,race,play,grid,drive,START,RALLY,events,raw,read,require,digest,watch_assets
BIGI="BIGI/BIGI.EXE"
REF={BIGI:prof.BOOT[BIGI],RALLY:play.REF[RALLY],START:play.REF[START]}
def monitor(w,assets):
    extra=[str(f.relative_to(w)) for f in sorted((w/"wrf/BIGI").iterdir()) if f.suffix in (".PAR",".RAW")]
    return watch_assets(w,list(dict.fromkeys(assets+extra+["wrf/MUSIC/TRACK19.WAV"])))

def parent(src,out):
    body=(drive.TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    mov [status], ax","    mov dl,[stage]\n    push dx\n    mov [status], ax")
    body=body.replace("    mov byte ptr [path], 0","""    pop dx
    cmp dl,1
    jne 1f
    dec byte ptr [remaining]
    jnz 1f
    mov ax,0x4c00
    int 0x21
1:  mov byte ptr [path], 0""")+"\nremaining: .byte 1\n"
    f=out/"dispatch.S"
    f.write_text(body)
    at=len(src)-512
    code,labels=race.assemble(f,"dispatch",out,at,dict(resume_exec=0xa19,original_status=0xaa2))
    require(at+len(code)+256<=0x282*16,"RALLY memory")
    data=bytearray(src+code)
    edits=[]
    def change(pos,old,new):
        require(data[pos:pos+len(old)]==old and len(new)==len(old),pos)
        data[pos:pos+len(old)]=new
        edits.append(dict(file=hex(pos),before=old.hex(),after=new.hex()))
    for pos,old,label in [(0xa14,"b8004bcd21","observe_exec"),(0x1009,"e896fa","observe_return")]:
        op=b"\xe9" if pos==0xa14 else b"\xe8"
        change(512+pos,bytes.fromhex(old),op+struct.pack("<h",at+labels[label]-pos-3)+b"\x90"*(len(old)//2-3))
    change(2,src[2:6],struct.pack("<HH",len(data)%512,(len(data)+511)//512))
    return bytes(data),dict(edits=edits,append=digest(code))


def schedule(key):
    name=key.removeprefix("control-")
    pre=b"autotype -w 4 enter\r\n"
    if name=="cold":pre=b""
    if name.startswith("key-") or name=="late":
        pauses,button=(65,"esc") if name=="late" else (26,name[4:])
        pre=("autotype -w 4 -p 0.25 enter "+", "*pauses+button+"\r\n").encode()
    return pre+play.BATCH

BUTTON={"key-enter":28,"key-esc":1,"key-space":57,"key-right":77,"key-a":30,"late":1}
INJECT={f"phase{x}":(x,n,28) for x,n in enumerate([230,150,40,70,90,90,200])}
INJECT.update({f"first{x}":(x,1,28) for x in range(7)})
INJECT.update(release=(3,70,0x81),title=(6,305,28))
CONTROLS=["control-"+s for s in ("full","cold","key-enter","key-esc")]
CASES=["full","cold",*BUTTON,*INJECT,*CONTROLS]

def observe(src,out,case):
    target,age,scan=INJECT.get(case,(0,0,0))
    key=BIGI
    seg="0x498"
    hooks=[(0x6c684,"e917f4ffff","shown",0x6baa0,"scene")]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/"scene.S").read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155",seg)+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    name=Path(key).stem
    f=out/(name+".S")
    f.write_text(f".equ SCAN,{scan}\n.equ TARGET,{target}\n.equ AT,{age}\n.equ DETAIL,{int(case=='full')}\n"+body)
    layout=race.load_le(src)
    require(layout.file_backed_bytes==len(layout.image),key)
    code,labels=race.assemble(f,name,out,layout.file_backed_bytes,{v:k for _,_,_,k,v in hooks})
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

def build(root,key):
    out=root/"builds"/key
    out.mkdir(parents=True)
    bins,manifest={},{}
    for name in REF:
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=parent(src,out)
        elif key.startswith("control-"):binary,patch=src,{}
        elif name==START:binary,patch=play.le(src,out,START,0)
        else:binary,patch=observe(src,out,key)
        bins[name]=binary
        manifest[name]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    return bins

# A single private DOS mount per test, based on cup-restart/profiles.py.
def launch(root,db,key,bins,cfg,batch,timeout,ram):
    cycles=41000
    meta=dict(mode=key)
    dest=root/"recorded"/key
    dest.mkdir(parents=True)
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        w=Path(tmp)
        game=root/"game"
        subprocess.run(["cp","-a","--reflink=auto",game/"WorldRal",game/"wrf",w],check=True)
        for name,data in bins.items():
            (w/"WorldRal"/name).write_bytes(data)
        (w/"BEFORE.CFG").write_bytes(cfg)
        (w/"PLAY.BAT").write_bytes(batch)
        settings=[{"memsize":f"memsize={ram}","cpu_cycles_protected":f"cpu_cycles_protected={cycles}"}.get(
                 s.split("=")[0],s) for s in race.SOUND_CONFIG]
        cmd=[db,"--noprimaryconf","--nolocalconf"]
        for s in settings:cmd+=["--set",s]
        cmd+=["-c","mount c .","-c","c:","-c","call play.bat","-c","exit"]
        assets=[CFG]+["WorldRal/"+n for n in [*REF,*prof.BOOT]]
        with monitor(w,assets) as pending,(w/"dosbox.log").open("w") as log:
            proc=subprocess.Popen(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,
                env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy"))
            try:
                status=proc.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
                status=None
            reads=[path for path,op in pending() if op=="read"]
        (w/"AFTER.CFG").write_bytes((w/CFG).read_bytes())
        files={f.name:f.read_bytes() for f in sorted(w.iterdir()) if f.is_file()}
        for n,data in files.items():
            (dest/(n+".gz")).write_bytes(gzip.compress(data,mtime=0))
        photos=[f.stem for f in sorted(w.glob("*.VGA")) if f.stat().st_size==64768]
        frames=grid.live.save_frames(w,dest,photos)
    chain=events(files.get("HANDOFF.BIN",b""))
    illegal=files["dosbox.log"].count(b"Illegal ")
    report=dict(**meta,status=status,pid=proc.pid,illegal=illegal,settings=settings,cycles=cycles,
                reads=reads,dosbox=digest(db.read_bytes()),frames=frames,sha256={n:digest(x) for n,x in files.items()})
    grid.track.write_json(dest/"report.json",report)
    print(key,status,illegal,[s for k,s,*_ in chain if not k],cfg[57],files["AFTER.CFG"][57],photos,flush=True)
    return (status==0 and not illegal and files.get("STATUS.TXT",b"").strip()==b"0" and CFG in reads),chain

def run(a,key):
    bins=build(a.root,key)
    batch=schedule(key)
    for attempt in range(3):
        ok,chain=launch(a.root,a.dosbox,key,bins,prof.profile(a.root,"0"),batch,a.timeout,a.ram)
        if ok or attempt==2:break
        folder=a.root/"recorded"/key
        if not read(folder/"report.json")["illegal"]:break
        keep=a.root/"diagnostics"/(key+"-"+str(attempt+1))
        keep.parent.mkdir(exist_ok=True)
        folder.rename(keep)
        print("Retained memory warning at",keep,flush=True)
    print(key,[x[:4] for x in chain],flush=True)
    route=[x[4] for x in chain if not x[0]]
    require(ok and route==[*prof.BOOT,START],key)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda x:Path(x).resolve())
    parser.add_argument("dosbox",type=lambda x:Path(x).resolve())
    parser.add_argument("cases",nargs="+")
    parser.add_argument("--jobs",type=int,default=4)
    parser.add_argument("--timeout",type=int,default=280)
    parser.add_argument("--ram",type=int,default=64)
    a=parser.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    if a.cases==["all"]:a.cases=CASES
    with ThreadPoolExecutor(a.jobs) as pool:
        results=[pool.submit(run,a,k) for k in a.cases]
        for r in results:r.result()

if __name__=="__main__":main()
