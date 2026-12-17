"""Observe the real RALLY exit with a DOS shell before and after the unforced menu choice."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse,gzip,os,struct,subprocess,sys,tempfile
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-rolling"))
import record as roll
from record import (prof,CFG,race,play,grid,drive,START,RALLY,events,raw,read,require,digest,watch_assets)
REF={name:play.REF[name] for name in (RALLY,START)}
DOS=struct.Struct("<6B6HI66s8I4096s4000s")
def monitor(w,assets):
    return watch_assets(w,assets+["wrf/START/BG_LOGO.RAW","wrf/SPL/EXTRA.MOD","wrf/MUSIC/TRACK19.WAV"])

def shell(root,mode):
    out=root/"builds"/str(mode)
    out.mkdir(parents=True,exist_ok=True)
    code,_=race.assemble(HERE/"shell.S","shell",out,0x100,{},defines=[f"MODE={mode}"])
    return code
def launch(root,db,key,bins,cfg,batch,timeout,ram,shellcode):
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
        (w/"CHECK.COM").write_bytes(shellcode)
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

def parent(src,out):
    body=(drive.TESTS/"rally_integration_observer.S").read_text()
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

def observe(src,out,key):
    seg,hooks=play.HOOKS[START]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/"menu.S").read_text()+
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

def build(root):
    out=root/"builds"/"trace"
    out.mkdir(parents=True)
    bins,manifest={},{}
    for name in REF:
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=parent(src,out)
        else:binary,patch=observe(src,out,name)
        bins[name]=binary
        manifest[name]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    return bins

MENU=struct.Struct("<17i")
CASES={
    "up-enter":"up enter","up-space":"up space",
    "down-enter":"down down down enter","down-space":"down down down space",
    "esc-start":"esc","esc-setup":"down esc","esc-row2":"down down esc","esc-quit":"up esc",
    "wrap-down":"up down up enter","wrap-up":"down up up space",
    "ignore":"up a enter","pause":"up , , , , , , , , , , enter",
    "late-down":"up enter down","late-enter":"esc enter",
    "setup":"down enter , , , , esc , , , , , up enter",
    "setup-esc":"down enter , , , , esc , , , , , esc",
    "again":"up enter","mode1":"up enter","mode2":"up enter","mode3":"up enter",
    "stock-enter":"up enter","stock-space":"down down down space","stock-esc":"esc",
    "stock-mode1":"up enter","stock-setup":"down enter , , , , esc , , , , , up enter",
    "stock-again":"up enter"
}
def mode(k):
    return int(k[-1]) if "mode" in k else 0

def batch(k):
    result=b"@echo off\r\ncd \\WorldRal\r\nC:\\CHECK.COM B\r\n"
    for visit in range(1+int(k.endswith("again"))):
        cmd="autotype -w 15 -p 0.25 "+CASES[k] if not visit else "autotype -w 18 -p 0.25 esc , , , , , up enter"
        chunk=race.status_batch("RALLY.EXE").replace(b"RALLY.EXE > C:\\GUEST.LOG",b"RALLY.EXE")
        after=b"C:\\CHECK.COM A\r\necho DOS-READY\r\nC:\\CHECK.COM R\r\ncd > C:\\PATH.TXT\r\n"
        if visit:
            chunk=chunk.replace(b"result",b"again").replace(b"done",b"end2").replace(b"STATUS.",b"STATUS2.")
            after=after.replace(b"COM A",b"COM Z").replace(b"COM R",b"COM Q").replace(b"PATH.",b"PATH2.")
        result+=(cmd+"\r\n").encode()+chunk+after
    return result+b"echo OK > C:\\DONE.TXT\r\n"

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda x:Path(x).resolve())
    parser.add_argument("dosbox",type=lambda x:Path(x).resolve())
    parser.add_argument("cases",nargs="+")
    parser.add_argument("--jobs",type=int,default=4)
    parser.add_argument("--timeout",type=int,default=62)
    a=parser.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    if a.cases==["all"]:a.cases=list(CASES)
    require(set(a.cases)<=set(CASES),"case list")
    bins=build(a.root)
    codes={m:shell(a.root,m) for m in range(4)}
    cfg=prof.profile(a.root,"0")
    def run(k):
        selected={} if k.startswith("stock-") else bins
        ok,_=launch(a.root,a.dosbox,k,selected,cfg,batch(k),a.timeout,64,codes[mode(k)])
        return ok
    with ThreadPoolExecutor(a.jobs) as pool:
        results=list(pool.map(run,a.cases))
    require(all(results),[k for k,ok in zip(a.cases,results) if not ok])

if __name__=="__main__":main()
