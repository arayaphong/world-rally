"""Observe START -> ROLLING -> START under a real DOS RALLY dispatcher."""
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
CASES=("bootdown02","bootstock02","down02","up02","bootesc02","cycle02",
       "live02","live03","live13","type02","type03","type13","again02",
       "esc02","esc03","esc13","typeesc02","enter02","space02","a02","right02",
       "idle02","idle03","idle13","stock02","stock03","stock13","boot02")

def monitor(w,assets):
    return watch_assets(w,assets+["WorldRal/"+ROLL]+[str(p.relative_to(w)) for ext in ("MAP/*.MAP","MUSIC/*.WAV")
                                                    for p in sorted((w/"wrf").glob(ext))])

def parent(src,out,slot,key):
    body=(drive.TESTS/"rally_integration_observer.S").read_text().split(".section .note")[0]
    body=body.replace("    mov [status], ax","    mov dl,[stage]\n    push dx\n    mov [status], ax")
    body=body.replace("    mov byte ptr [path], 0","""    pop dx
    cmp dl,1
    jne 1f
    dec byte ptr [remaining]
    jnz 1f
    mov ax,0x4c00
    int 0x21
1:  mov byte ptr [path], 0""")+"\nremaining: .byte 2\n"
    if key=="cycle02":
        body=body.replace("remaining: .byte 2","remaining: .byte 5")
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
    if not key.startswith("boot"):change(0x11e2,bytes.fromhex("c606f10402"),bytes.fromhex("c606f10401"))
    if key=="cycle02":change(0xdcc,bytes.fromhex("0d0c05"),bytes.fromhex("0d0d0d"))
    if slot:change(0xddd,b"\xd1\x0b",struct.pack("<H",0xbd1+slot*4))
    for pos,old,label in [(0xa14,"b8004bcd21","observe_exec"),(0x1009,"e896fa","observe_return")]:
        op=b"\xe9" if pos==0xa14 else b"\xe8"
        change(512+pos,bytes.fromhex(old),op+struct.pack("<h",at+labels[label]-pos-3)+b"\x90"*(len(old)//2-3))
    change(2,src[2:6],struct.pack("<HH",len(data)%512,(len(data)+511)//512))
    return bytes(data),dict(edits=edits,append=digest(code))

DEMO=struct.Struct("<144i")
MENU=struct.Struct("<12i")
def observe(src,out,key):
    if key==START:
        seg,hooks=play.HOOKS[START]
    else:
        seg="0x155"
        hooks=[(0x6461a,"e805bafeff","before",0x50024,"cars"),
               (0x646af,"e887f0fbff","shown",0x2373b,"flip")]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/("menu.S" if key==START else "demo.S")).read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155",seg)+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    name=Path(key).stem
    f=out/(name+".S")
    f.write_text(body)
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
    slot=LEVELS.index(key[-2:])
    for name in REF:
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=parent(src,out,slot,key)
        elif key.startswith(("stock","type","cycle","bootstock")):binary,patch=src,{}
        else:binary,patch=observe(src,out,name)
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

def schedule(key):
    mode=key[:-2]
    batch=play.BATCH
    if mode in ("type","live","again"):
        return b"autotype -w 12 enter\r\n"+batch
    if mode in ("bootdown","bootstock"):
        return b"autotype -w 15 down\r\n"+batch
    if mode=="bootesc":
        return b"autotype -w 15 -p 1 down , , , , , , , , , , , , , , , , , esc\r\n"+batch
    if mode in ("up","down"):
        return f"autotype -w 4 {mode}\r\n".encode()+batch
    if mode in ("esc","enter","space","right","a","typeesc"):
        keyname="esc" if mode=="typeesc" else mode
        return f"autotype -w 12 -p 0.5 enter , , , , , , , , , , , , , {keyname}\r\n".encode()+batch
    return batch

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
    require(ok and route[-3:]==[START,ROLL,START],key)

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
    require(set(a.cases)<=set(CASES),"case list")
    with ThreadPoolExecutor(a.jobs) as pool:
        results=[pool.submit(run,a,k) for k in a.cases]
        for r in results:r.result()

if __name__=="__main__":main()
