"""Observe the unmodified idle rotation under a real DOS RALLY dispatcher."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse,gzip,os,struct,subprocess,sys,tempfile
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-cup-restart"))
import profiles as prof
from profiles import CFG,race,play,grid,drive,START,RALLY,events,raw,read,require,digest,watch_assets
ROLL="ROLLING.EXE"
REF={ROLL:"dc9641c0929ada856063ff0be34acb9777292b53fca4f941a3c07198a13748c1",
     RALLY:play.REF[RALLY],START:play.REF[START]}
LEVELS=("02","03","13")
BIGI="BIGI/BIGI.EXE"
HIGH="HISCORE/HISCORE.EXE"
REF.update({BIGI:prof.BOOT[BIGI],HIGH:"514f8130eb7bf63ee49fe9c77ada787f1989d23b5e4b9a6fe0f93beaf535175d"})
def monitor(w,assets):
    names=assets+["wrf/START/BG_LOGO.RAW","wrf/HISCORE/FLG_TILE.RAW","wrf/HISCORE/PORT16.RAW"]
    names.extend(str(f.relative_to(w)) for ext in ("MAP/*.MAP","MUSIC/*.WAV") for f in sorted((w/"wrf").glob(ext)))
    return watch_assets(w,list(dict.fromkeys(names)))

def parent(src,out,limit):
    body=(drive.TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    mov [status], ax","    mov dl,[stage]\n    push dx\n    mov [status], ax")
    body=body.replace("    mov byte ptr [path], 0","""    pop dx
    cmp dl,1
    jne 1f
    dec byte ptr [remaining]
    jnz 1f
    mov ax,0x4c00
    int 0x21
1:  mov byte ptr [path], 0""")+f"\nremaining: .byte {limit}\n"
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

ROW=struct.Struct("<12i")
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
    print(key,status,illegal,[s for k,s,*_ in chain if not k],cfg[57],files["AFTER.CFG"][57],len(photos),flush=True)
    return (status==0 and not illegal and files.get("STATUS.TXT",b"").strip()==b"0" and CFG in reads),chain


POINTS={
    START:("M","0x85d",0x4fe70,"e9c34dfdff",0x24c38),
    ROLL:("D","0x155",0x646af,"e887f0fbff",0x2373b),
    HIGH:("H","0x49d",0x22cd6,"e8bbba0200",0x4e796),
    BIGI:("B","0x498",0x6c684,"e917f4ffff",0x6baa0),
}
def observe(src,out,key):
    tag,seg,pos,old,dest=POINTS[key]
    hooks=[(pos,old,"shown",dest,"original")]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/"visit.S").read_text().replace("X0",tag+"0")+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155",seg)+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    name=Path(key).stem
    f=out/(name+".S")
    f.write_text(f".equ KIND,{ord(tag)}\n"+body)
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

CASES={"cold":(11,""),"live":(11,"down")}
def commands(*steps):
    return "down"+"".join(" "+", "*gap+key for gap,key in steps)
CASES.update({"demo-esc":(2,commands((17,"esc"))),
              "skip-chain":(4,commands((17,"esc"),(9,"esc"),(10,"esc"))),
              "advance":(4,commands((17,"space"),(9,"enter"),(16,"space")))})
CASES["wake"]=(5,"up")
def schedule(keys):
    if keys=="up":return b"autotype -w 30 -p 1 up\r\n"+play.BATCH
    return (("autotype -w 15 -p 1 "+keys+"\r\n").encode() if keys else b"")+play.BATCH

def run(a,k):
    limit,keys=CASES[k.removeprefix("control-")]
    out=a.root/"builds"/k
    out.mkdir(parents=True)
    bins={}
    manifest={}
    for name,sha in REF.items():
        src=(a.root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==sha,name)
        if name==RALLY:binary,patch=parent(src,out,limit)
        elif k.startswith("control-"):binary,patch=src,{}
        else:binary,patch=observe(src,out,name)
        bins[name]=binary
        manifest[name]=dict(reference=sha,experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    for attempt in range(3):
        ok,ch=launch(a.root,a.dosbox,k,bins,prof.profile(a.root,"0"),schedule(keys),a.timeout,64)
        capture=a.root/"recorded"/k
        if ok or attempt==2 or not read(capture/"report.json")["illegal"]:break
        diag=a.root/"diagnostics"/f"{k}-{attempt+1}"
        diag.parent.mkdir(exist_ok=True)
        capture.rename(diag)
        grid.track.write_json(diag/"patch.json",manifest)
        print("Illegal memory access retained in",diag,flush=True)
    require(ok and sum(x[0]==0 and x[1]==1 for x in ch)==limit,k)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda x:Path(x).resolve())
    parser.add_argument("dosbox",type=lambda x:Path(x).resolve())
    parser.add_argument("cases",nargs="+")
    parser.add_argument("--jobs",type=int,default=4)
    parser.add_argument("--timeout",type=int,default=900)

    a=parser.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    cases=[*CASES,*("control-"+k for k in CASES)]
    if a.cases==["all"]:a.cases=cases
    require(set(a.cases)<=set(cases),"case list")
    with ThreadPoolExecutor(a.jobs) as pool:
        results=[pool.submit(run,a,k) for k in a.cases]
        for r in results:r.result()

if __name__=="__main__":main()
