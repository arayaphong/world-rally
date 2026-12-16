"""Reproduce return 32 on a private WAV installation. Only the game copies differ."""
import sys,os,tempfile,subprocess,gzip,struct,argparse,shutil
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-attract-cycle"))
import cycle
from cycle import (grid,prof,CFG,REF,ROLL,RALLY,START,race,events,digest,require,read,raw,monitor)

def stress(src,out,mode,frame,channel=0):
    le=race.load_le(src)
    at=le.file_backed_bytes
    require(at==0x199d20,"probe placement")
    code,labels=race.assemble(HERE/"probe.S","test",out,at,dict(worker=0x88e25,resume=0x89ce9),
                              defines=[f"MODE={mode}",f"FRAME={frame}",f"CHANNEL={channel}"])
    off=le.data_file_offset+0x89ce4
    edits=[(off,"8b6b108bd5",race.branch(bytes.fromhex("e9"),off,len(src)+labels["inject"]))]
    updated,changes=race.patch_road(src,le,edits)
    result,extra=race.append_payload(updated,code)
    return result,dict(mode=mode,frame=frame,hooks=changes,append=extra)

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
        cmd=["gdb","-nx","-batch","-x",HERE/("test.gdb" if key.startswith("test") else "read.gdb"),"--args",db,"--noprimaryconf","--nolocalconf"]
        for s in settings:cmd+=["--set",s]
        cmd+=["-c","mount c .","-c","c:","-c","call play.bat","-c","exit"]
        assets=[CFG]+["WorldRal/"+n for n in [*REF,*prof.BOOT]]
        with monitor(w,assets) as pending,(w/"dosbox.log").open("w") as log:
            proc=subprocess.Popen(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,
                env=dict(os.environ,DEBUGINFOD_URLS="",SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy"))
            try:
                status=proc.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
                status=None
            reads=[path for path,op in pending() if op=="read"]
        (w/"AFTER.CFG").write_bytes((w/CFG).read_bytes())
        if (w/"RAM.TMP").exists():
            (w/"RAM.TMP").rename(root/(key+".ram"))
        files={f.name:f.read_bytes() for f in sorted(w.iterdir()) if f.is_file()}
        for n,data in files.items():
            (dest/(n+".gz")).write_bytes(gzip.compress(data,mtime=0))
        photos=[f.stem for f in sorted(w.glob("*.VGA")) if f.stat().st_size==64768]
        frames=grid.live.save_frames(w,dest,photos)
    chain=events(files.get("HANDOFF.BIN",b""))
    illegal=files["dosbox.log"].count(b"| Illegal read")
    report=dict(**meta,status=status,pid=proc.pid,illegal=illegal,settings=settings,cycles=cycles,
                reads=reads,dosbox=digest(db.read_bytes()),frames=frames,sha256={n:digest(x) for n,x in files.items()})
    grid.track.write_json(dest/"report.json",report)
    print(key,status,illegal,[s for k,s,*_ in chain if not k],files.get("STATUS.TXT",b"-").strip(),len(photos),flush=True)
    return (status==0 and not illegal and files.get("STATUS.TXT",b"").strip()==b"0" and CFG in reads),chain


def run(args,k):
    root=args.root
    out=root/"builds"/k
    out.mkdir(parents=True)
    bins={}
    meta={}
    for name in (RALLY,START,ROLL):
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=cycle.parent(src,out,2)
        elif k.removeprefix("cli-").startswith("trace"):binary,patch=cycle.observe(src,out,name)
        else:binary,patch=src,{}
        if name==ROLL and k.startswith("test"):
            params=map(int,k[4:].split("-"))
            binary,patch=stress(src,out,*params)
        if name==ROLL and k.startswith(("cli-","test")):
            off=race.load_le(binary).data_file_offset+0x88e1d
            require(binary[off:off+6]==bytes.fromhex("fbe802000000"),k)
            binary=binary[:off]+b"\xfa"+binary[off+1:]
            patch["irq"]=dict(file=hex(off),original="fb",test="fa")
        bins[name]=binary
        meta[name]=dict(original=digest(src),patched=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",meta)
    launch(root,args.db,k,bins,prof.profile(root,"0"),cycle.schedule("down"),150,64)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("root",type=lambda s:Path(s).resolve())
    p.add_argument("db",type=lambda s:Path(s).resolve())
    p.add_argument("keys",nargs="+")
    p.add_argument("--jobs",type=int,default=8)
    a=p.parse_args()
    require(digest(a.db.read_bytes())==prof.DOS,"DOSBox")
    with ThreadPoolExecutor(a.jobs) as pool:list(pool.map(lambda k:run(a,k),a.keys))
