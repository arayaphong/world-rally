"""Scotland grid -> ROAD -> RALLY. Stop on a successful ROAD return."""
import argparse,gzip,os,struct,sys,subprocess,tempfile
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
WR=HERE.parent/"2026-12-16-rolling-reads"
sys.path.insert(0,str(WR))
from measure import race,grid,OLD,prof,digest,require,read,raw,options
import drive
ROAD="ROAD.EXE"
PARENT="RALLY.EXE"
BASE=0x171000
STATE=raw(race.HERE/"recorded/first2/00","STATE.BIN")
require(len(STATE)==219 and digest(STATE)==grid.HANDOFF,"Scotland state")
BATCH=b"@cd \\WorldRal\r\n"+race.status_batch(PARENT)

def harness(game,out):
    src=(game/"WorldRal"/PARENT).read_bytes()
    require(digest(src)==race.HASHES[PARENT],PARENT)
    data,meta=race.rally(src,out)
    stop=data.index(bytes.fromhex("b8004ccd21"),len(src))
    at=0x1210
    require(data[at:at+4].hex()=="9090ebd3","dispatcher")
    go=b"\xe9"+struct.pack("<h",stop-at-3)+b"\x90"
    meta["edits"].append(dict(file=hex(at),before="9090ebd3",after=go.hex()))
    return data[:at]+go+data[at+4:],meta

def mixer(src,out,kind,number):
    le=race.load_le(src)
    at=le.file_backed_bytes
    edits=[]
    if kind not in ("live","wait"):edits.append((le.data_file_offset+0x88e1d,"fb","fa"))
    if kind in ("nested","guard","single","wait"):
        mode={"wait":3,"nested":1,"guard":2,"single":0}[kind]
        template=OLD/"probe.S"
        hooks=[(0x89ce4,"8b6b108bd5","e9","inject")]
        symbols=dict(worker=0x88e25,resume=0x89ce9)
        defines=[f"MODE={mode}","FRAME=340",f"CHANNEL={number}"]
    else:
        template=WR/"wrap.S"
        force=kind in ("edge","reset")
        seed=options("inject-"+str(number))[0] if force else 0
        hooks=[(0x8cf24,"0f8461320000","0f84","zero"),
               (0x90244,"5d5a66c1e008","e9","restore"),(0x93420,"665b0fb64b02","e9","finish")]
        if force:hooks.append((0x89c78,"8b43082b4304","e9","edge"))
        symbols=dict(loop_start=0x9018b,volume=0x9024a,post=0x93426,subtract_done=0x89c7e)
        defines=[f"SEED={seed}",f"FIX={int(kind=='reset')}",f"FORCE={int(force)}"]
    source=out/"sound.S"
    body=template.read_text().replace("0x646c0","0x6473c")
    if kind=="wait":
        # Allow IRQ7 to interrupt the first mix. No explicit worker call.
        body=body.replace("    call worker","""    mov ecx,2000000
spin:
    cmp eax,[ebp+0x89bd9]
    jne after
    loop spin""")
    source.write_text(body)
    code,labels=race.assemble(source,"sound",out,at,symbols,defines=defines)
    for pos,old,op,label in hooks:
        jump=bytes.fromhex(op)
        jump+=struct.pack("<i",at+labels[label]-pos-len(jump)-4)
        edits.append((le.data_file_offset+pos,old,jump.ljust(len(old)//2,b"\x90").hex()))
    data,changes=race.patch_road(src,le,edits)
    binary,extra=race.append_payload(data,code)
    final=race.load_le(binary).data_file_offset
    for c in changes:c["output_file_offset"]=hex(final+int(c["object_offset"],16))
    return binary,dict(source=template.name,defines=defines,at=hex(at),hooks=changes,append=extra),at

def build(game,out,key):
    out.mkdir(parents=True,exist_ok=True)
    kind,number=key.split("-")
    parent,pp=harness(game,out)
    src=(game/"WorldRal"/ROAD).read_bytes()
    require(digest(src)==race.HASHES[ROAD],ROAD)
    race.le_binary(src,out,"ROAD",0,0)
    source=out/"ROAD.S"
    body=source.read_text().replace(".Lcheck_end:\n",""".Lcheck_end:
    cmp dword ptr [ebx+FRAME],320
    jne 1f
    lea edx,[ebx+race_photo]
    call .Lpicture
1:
""")
    source.write_text(body+'\nrace_photo: .asciz "C:\\\\DRIVE.VGA"\n')
    data,rp=drive.grid_photos(src,out)
    binary,rp["mixer"],at=mixer(data,out,kind,int(number))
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
    cycles=int(key.split("-")[1]) if key.startswith(("live-","quiet-")) else 22500
    settings=[{"memsize":"memsize=64","cpu_cycles_protected":f"cpu_cycles_protected={cycles}"}.get(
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
        assets=[f"WorldRal/{k}" for k in bins]+["wrf/MAP/LEVEL00.MAP","wrf/MUSIC/TRACK05.WAV","wrf/SPL/ENGLAND.MOD"]
        with drive.watch_assets(w,assets) as pending,(w/"dosbox.log").open("w") as log:
            rc=subprocess.run(cmd,cwd=w,stdout=log,stderr=subprocess.STDOUT,timeout=450,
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
