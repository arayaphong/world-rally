"""Run a private WAV copy, using the same guest and host observers as items 11-12."""
from pathlib import Path
import sys,struct,argparse
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/"2026-12-16-rolling-status32"
sys.path.insert(0,str(OLD))
import record
from record import cycle,race,prof,grid,REF,ROLL,RALLY,START,digest,require,read,raw,events,CFG
record.HERE=HERE  # Select this experiment's GDB script for record.launch.
OLD_CASES=["trace3","cli-trace2","cli-trace3","test0-100","test0-50-6"]
def regs(d):
    return struct.unpack("<10I",raw(d,"REGS.BIN"))
def options(key):
    kind,number=key.split("-")
    if kind=="watch":return 0,0
    require(kind in ("carry","reload","inject","reset"),key)
    return regs(OLD/"recorded"/OLD_CASES[int(number)-1])[5],int(kind in ("reload","reset"))

def probe(src,out,key):
    le=race.load_le(src)
    at=le.file_backed_bytes
    require(at==0x19a2b4,key)
    seed,fix=options(key)
    force=int(key.startswith(("inject-","reset-")))
    code,labels=race.assemble(HERE/"wrap.S","wrap",out,at,
        dict(loop_start=0x9018b,volume=0x9024a,post=0x93426,subtract_done=0x89c7e),
        defines=[f"SEED={seed}",f"FIX={fix}",f"FORCE={force}"])
    edits=[(le.data_file_offset+0x88e1d,"fb","fa")]
    hooks=[(0x8cf24,"0f8461320000","0f84","zero"),
            (0x90244,"5d5a66c1e008","e9","restore"),(0x93420,"665b0fb64b02","e9","finish")]
    if force:hooks.append((0x89c78,"8b43082b4304","e9","edge"))
    for pos,old,op,label in hooks:
        patch=bytes.fromhex(op)
        patch+=struct.pack("<i",at+labels[label]-pos-len(patch)-4)
        edits.append((le.data_file_offset+pos,old,patch.ljust(6,b"\x90").hex()))
    updated,changes=race.patch_road(src,le,edits)
    result,extra=race.append_payload(updated,code)
    for c in changes:
        c["output_file_offset"]=hex(race.load_le(result).data_file_offset+int(c["object_offset"],16))
    return result,dict(seed=seed,fix=fix,hooks=changes,append=extra)

def build(game,out,key):
    bins,meta={},{}
    out.mkdir(parents=True,exist_ok=True)
    for name in [RALLY,START,ROLL]:
        data=(game/"WorldRal"/name).read_bytes()
        require(digest(data)==REF[name],name)
        if name==RALLY:binary,patch=cycle.parent(data,out,2)
        else:binary,patch=cycle.observe(data,out,name)
        if name==ROLL:
            binary,patch["probe"]=probe(binary,out,key)
        bins[name]=binary
        meta[name]=dict(original=digest(data),patched=digest(binary),patch=patch)
    return bins,meta

def run(key):
    out=args.root/"builds"/key
    bins,manifest=build(args.root/"game",out,key)
    grid.track.write_json(out/"patch.json",manifest)
    record.launch(args.root,args.db,key,bins,prof.profile(args.root,"0"),cycle.schedule("down"),150,64)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda s:Path(s).resolve())
    parser.add_argument("db",type=lambda s:Path(s).resolve())
    parser.add_argument("keys",nargs="+")
    args=parser.parse_args()
    require(digest(args.db.read_bytes())==prof.DOS,"DOSBox")
    with ThreadPoolExecutor(6) as pool:list(pool.map(run,args.keys))
