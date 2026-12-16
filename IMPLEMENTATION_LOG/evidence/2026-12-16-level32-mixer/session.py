"""Replay extra/32 in a private DOS installation. Monitor ROAD and stop at its return."""
from pathlib import Path
import sys
HERE=Path(__file__).resolve().parent
PREV=HERE.parent/"2026-12-16-road-mixer"
sys.path.insert(0,str(PREV))
from road import (race,grid,BASE,prof,ROAD,PARENT,BATCH,drive,digest,require,read,raw,harness,
    ThreadPoolExecutor,argparse,struct,os,subprocess,tempfile,gzip)
import json
STATE=raw(race.HERE/"recorded/again/32","STATE.BIN")
ARCHIVE=json.loads(gzip.decompress((race.HERE/"diagnostics/runs.json.gz").read_bytes()))
EXTRA=ARCHIVE["details"]["extra/32"]
require(digest(STATE)==EXTRA["report"]["sha256"]["STATE.BIN"],"LEVEL32")

def build(game,out,key):
    out.mkdir(parents=True,exist_ok=True)
    parent,pp=harness(game,out)
    src=(game/"WorldRal"/ROAD).read_bytes()
    require(digest(src)==race.HASHES[ROAD],ROAD)
    binary,rp=race.le_binary(src,out,"ROAD",0,0)
    require(digest(binary)==ARCHIVE["patches"]["extra"][ROAD]["experiment"],"matching old ROAD")
    at=0
    if key!="original":
        from variant import experiment
        binary,rp["sound"],at=experiment(src,out,key)
    bins={PARENT:parent,ROAD:binary}
    manifest={k:dict(reference=race.HASHES[k],experiment=digest(v),patch=pp if k==PARENT else rp)
              for k,v in bins.items()}
    script=(HERE/"observer.gdb").read_text().replace("PROBE_BASE",hex(BASE+at))
    (out/"observer.gdb").write_text(script)
    return bins,manifest

def run(key):
    root=args.root
    game=root/"game"
    out=root/"builds"/key
    bins,meta=build(game,out,key)
    grid.track.write_json(out/"patch.json",meta)
    dest=root/"recorded"/key
    dest.mkdir(parents=True)
    cycles=21500
    settings=[{"memsize":"memsize=32","cpu_cycles_protected":f"cpu_cycles_protected={cycles}"}.get(
            s.split("=")[0],s) for s in race.SOUND_CONFIG]
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        w=Path(tmp)
        subprocess.run(["cp","-a","--reflink=auto",game/"WorldRal",game/"wrf",w],check=True)
        for k,v in bins.items():(w/"WorldRal"/k).write_bytes(v)
        (w/"STATE.BIN").write_bytes(STATE)
        (w/"CHECK.BAT").write_bytes(BATCH)
        cmd=["gdb","-nx","-batch","-x",out/"observer.gdb","--args",args.db,"--noprimaryconf","--nolocalconf"]
        for s in settings:cmd+=["--set",s]
        cmd+=["-c","mount c .","-c","c:","-c","call check.bat","-c","exit"]
        assets=[f"WorldRal/{k}" for k in bins]+["wrf/MAP/LEVEL32.MAP"]
        assets.extend(str(f.relative_to(w)) for ext in ("MUSIC/*.WAV","SPL/*.MOD") for f in sorted((w/"wrf").glob(ext)))
        with drive.watch_assets(w,assets) as pending,(w/"dosbox.log").open("w") as log:
            rc=subprocess.run(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,timeout=800,
                env=dict(os.environ,DEBUGINFOD_URLS="",SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy")).returncode
            reads=[n for n,op in pending() if op=="read"]
        for f in w.glob("*.TMP"):f.rename(root/(key+"-"+f.name))
        files={f.name:f.read_bytes() for f in sorted(w.iterdir()) if f.is_file()}
        for n,data in files.items():(dest/(n+".gz")).write_bytes(gzip.compress(data,mtime=0))
        frames=grid.live.save_frames(w,dest,[f.stem for f in sorted(w.glob("*.VGA")) if f.stat().st_size==64768])
        r=dict(key=key,status=rc,settings=settings,dosbox=digest(args.db.read_bytes()),reads=reads,
            frames=frames,sha256={n:digest(data) for n,data in files.items()})
        grid.track.write_json(dest/"report.json",r)
        print(key,rc,files.get("STAGES.OUT"),files.get("STATUS.TXT"),files["dosbox.log"].count(b"| Illegal read"),
              len(frames),[n for n in files if n.endswith(".BIN")],flush=True)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("root",type=lambda s:Path(s).resolve())
    p.add_argument("db",type=lambda s:Path(s).resolve())
    p.add_argument("keys",nargs="+")
    args=p.parse_args()
    require(digest(args.db.read_bytes())==prof.DOS,"DOSBox")
    with ThreadPoolExecutor(9) as pool:list(pool.map(run,args.keys))
