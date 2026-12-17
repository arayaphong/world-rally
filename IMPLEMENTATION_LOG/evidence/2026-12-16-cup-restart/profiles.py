"""Collect isolated DOSBox runs. Only the previous run's SETUP.CFG crosses a restart."""
import argparse,gzip,json,os,shutil,struct,subprocess,sys,tempfile
from pathlib import Path
from contextlib import nullcontext
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-15-gov-post-race"))
import play
from play import drive,race,grid,require,digest,watch_assets,events,START,GOV,CRED,BOINK
from drive import INTRO
from check import raw,read
DOS="95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24"
BASE="a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076"
CFG="WorldRal/SETUP/SETUP.CFG"
RALLY="RALLY.EXE"
WINS=["cup-win","cup-amateur","cup-proam","cup-pro"]
# (parent profile, repeat a captured race outcome)
CHAIN={
    "1":("0",WINS[0]),"2":("0",WINS[1]),"4":("0",WINS[2]),"8":("0",WINS[3]),
    "3":("1",WINS[1]),"5":("4",WINS[0]),"6":("2",WINS[2]),"9":("8",WINS[0]),
    "a":("8",WINS[1]),"c":("8",WINS[2]),"7":("3",WINS[2]),"b":("9",WINS[1]),
    "d":("c",WINS[0]),"e":("a",WINS[2]),"f":("7",WINS[3]),
    "repeat1":("1",WINS[0]),"repeat7":("7",WINS[2]),"repeatf":("f",WINS[3]),
    "loss0":("0","cup-loss"),"loss3":("3","cup-behind"),"loss7":("7","cup-pro-loss"),
    "option":("6","cup-option0"),"tie":("6","cup-tie"),"reverse":("6",WINS[0]),
}
BOOT={
    "SETUP/SETUP.EXE":"58211dad0966c2a8c98db483a39f114a5057c591309867fb4772d0cc46cca3d8",
    "LOGO/FADE.EXE":"21812675bf6ccecc6265e24d53bb0f8924b09c2713cc1c28b6390a8e4f9c5abd",
    "LOGO/SPLIT.EXE":"1bbbe4123680306de2f30171a8ff6abffe86783fb08bd6a1a7be73169f3c7fac",
    "BIGI/BIGI.EXE":"6262fa138990b708cf5516a4b6679a0a4aba26414196025dbc4a049263397bcb",
}
def profile(root,key):
    if key=="0":
        cfg=(root/"game"/CFG).read_bytes()
        require(digest(cfg)==BASE,"initial profile")
        return cfg
    return raw(root/"recorded"/("save-"+key),"AFTER.CFG")

def stamp(path):
    stat=path.stat()
    return [stat.st_dev,stat.st_ino,stat.st_size,stat.st_mtime_ns]

def launch(root,db,key,bins,cfg,meta,batch,cycles,seed=None,timeout=65,installed=None,watch=watch_assets):
    dest=root/"recorded"/key
    dest.mkdir(parents=True)
    with (tempfile.TemporaryDirectory(dir=root) if installed is None else nullcontext(installed)) as tmp:
        w=Path(tmp)
        game=root/"game"
        if installed is None or not (w/CFG).exists():
            subprocess.run(["cp","-a","--reflink=auto",game/"WorldRal",game/"wrf",w],check=True)
        if installed is None:
            (w/CFG).write_bytes(cfg)
        else:
            require(w.parent==root and w.name=="installed","private session")
            for file in w.iterdir():
                if file.is_file():file.unlink()
            require((w/CFG).read_bytes()==cfg,key)
            meta["before_stat"]=stamp(w/CFG)
        for name,data in bins.items():
            (w/"WorldRal"/name).write_bytes(data)
        (w/"BEFORE.CFG").write_bytes(cfg)
        (w/"PLAY.BAT").write_bytes(batch)
        if seed is not None:
            (w/"STATE.BIN").write_bytes(seed)
        settings=[{"memsize":"memsize=32","cpu_cycles_protected":f"cpu_cycles_protected={cycles}"}.get(
                 s.split("=")[0],s) for s in race.SOUND_CONFIG]
        cmd=[db,"--noprimaryconf","--nolocalconf"]
        for s in settings:cmd+=["--set",s]
        cmd+=["-c","mount c .","-c","c:","-c","call play.bat","-c","exit"]
        assets=[CFG]+["WorldRal/"+n for n in [RALLY,*BOOT,START,INTRO,BOINK,GOV,CRED]]
        with watch(w,assets) as pending,(w/"dosbox.log").open("w") as log:
            proc=subprocess.Popen(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,
                env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy"))
            try:
                status=proc.wait(timeout=timeout)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
                status=None
            reads=[path for path,op in pending() if op=="read"]
        if installed is not None:meta["after_stat"]=stamp(w/CFG)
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

def saves(root,db,jobs):
    folder=root/"writes"
    folder.mkdir()
    binaries=play.build(root/"game",folder,{0})
    bins={name:data for (name,_),data in binaries.items()}
    def save(key):
        parent,src=CHAIN[key]
        cfg=profile(root,parent)
        state=raw(play.HERE/"recorded"/src,"GOV.IN")
        require(state==play.seed(play.CASES[src]),src)
        ok,chain=launch(root,db,"save-"+key,bins,cfg,dict(parent=parent,source=src),play.BATCH,41000,state)
        require(ok and len(chain)==4 and chain[0][4]==GOV and chain[2][4] in (START,CRED),key)
    todo=list(CHAIN)
    with ThreadPoolExecutor(jobs) as pool:
        while todo:
            keys=[k for k in todo if CHAIN[k][0] not in todo]
            require(keys,"cycle")
            list(pool.map(save,keys))
            todo=[k for k in todo if k not in keys]

def args():
    p=argparse.ArgumentParser()
    p.add_argument("root",type=lambda s:Path(s).resolve())
    p.add_argument("dosbox",type=lambda s:Path(s).resolve())
    p.add_argument("--jobs",type=int,default=5)
    p.add_argument("--pilot",action="store_true")
    a=p.parse_args()
    require(digest(a.dosbox.read_bytes())==DOS,"DOSBox")
    return a

if __name__=="__main__":
    a=args()
    saves(a.root,a.dosbox,a.jobs)
