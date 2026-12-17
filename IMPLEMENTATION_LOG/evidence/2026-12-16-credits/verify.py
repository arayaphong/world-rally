"""Audit the raw DOS captures, with independent expected phase lengths and state."""
import argparse,csv,itertools,tempfile
from pathlib import Path
from record import (batch_for,MAIN,LIMITED,CASES,ROW,HERE,SOURCE,prof,play,raw,read,events,digest,
                    require,RALLY,GOV,CRED,START,ART,MOD)
from check import write,check_files,check_image

FIELDS={
    "summary":"case outcome scroll transition end wait fade total_updates bios_ticks seconds config_after native",
    "phases":"case phase first last updates timer_in timer_last first_text last_text",
    "keys":"case first last phase first_age last_age source scan",
    "events":"case ordinal event stage rc bios_tick program state_sha256",
    "frames":"case png update phase age palette_sum indexed_sha256 rgb_sha256",
    "reads":"case ordinal path",
}
ROUTE=[(0,6,65535,GOV),(1,7,0,GOV),(0,7,65535,CRED),(1,1,0,CRED),
       (0,1,65535,START),(1,2,0,START)]
OFFSETS=[int(x["offset"],16) for x in csv.DictReader((HERE/"lines.csv").read_text().splitlines())]
def expected(key,rows):
    if key.startswith("keys-"):
        hits=[g[0] for val,group in itertools.groupby(rows,lambda r:r[11]) if val for g in [list(group)]]
        require(len(hits)==2 and all(r[11]==128 for r in hits),key)
        n=hits[0][0]
        if key=="keys-mid":
            require(1<n<62 and hits[1][1]==1 and len(rows)>1200,key)
            return [n,len(rows)-n,0,0,0]
        require(62<=n<300 and hits[1][1]==2 and 100<hits[1][2]<350,key)
        return [n,33,hits[1][2],0,64]
    if key in LIMITED:
        n=CASES[key][0][1]
        return [n,(16384 if key=="early" else 1200)-n,0,0,0]
    scroll=10657
    end=700
    for phase,first,last,scan in CASES[key]:
        if scan in (28,57):
            if phase==0:scroll=first
            if phase==2:end=first
    return [scroll,33,end,max(0,33-end),64]

def trace(key,rows,tables):
    counts=expected(key,rows)
    require(len(rows)==sum(counts),(key,len(rows),counts))
    blocked=key in LIMITED or key=="keys-mid"
    base=0
    for phase,size in enumerate(counts):
        if not size:continue
        span=rows[base:base+size]
        tables["phases"].append((key,phase,base+1,base+size,size,span[0][5],span[-1][5],
                                 hex(span[0][9]),hex(span[-1][9])))
        for age,r in enumerate(span,1):
            tick=base+age
            code=next((s for p,a,b,s in CASES[key] if p==phase and a<=age<=b),0)
            timer=700-max(0,min(tick-1-sum(counts[:2]),counts[2]))
            shift=min(tick-1,sum(counts[:2]))
            scroll=(shift%48)*16384
            pointer=OFFSETS[(shift//48)%len(OFFSETS)]
            fade1=int(phase==0 and age<=63 or phase==1 and blocked)
            if phase==4 and age<=63:fade1=2
            fade2=2 if phase==1 and (blocked or age<=32) else int(phase in (2,3) and tick-sum(counts[:2])<=32)
            speed=1 if phase in (0,4) else 2
            enter=r[11] if key.startswith("keys-") else 128*(code==28)
            value=(tick,phase,age,code,1,timer,scroll,fade1,fade2,pointer,speed,enter,
                   128*(code==57),128*(code==1),0,0)
            require(enter in (0,128) and r==value,(key,tick,r,value))
        base+=size
    for (phase,code),batch in itertools.groupby(rows,lambda r:(r[1],r[3] or (28 if r[11] else 0))):
        if code:
            z=list(batch)
            tables["keys"].append((key,z[0][0],z[-1][0],phase,z[0][2],z[-1][2],
                                   "autotype" if key.startswith("keys-") else "table",code))
    return counts

def handoff(key,chain,tables):
    path=ROUTE[:3] if key.endswith("-mid") else ROUTE
    if key in LIMITED:path=ROUTE[:3]+[(1,1,253,CRED)]
    require(len(chain)==len(path),(key,"handoffs"))
    for i,((op,stage,rc,tick,name,state),target) in enumerate(zip(chain,path)):
        require((op,stage,rc,name)==target and state==raw(SOURCE,"GOV.OUT" if i else "GOV.IN"),(key,i))
        kind="exec" if not op else "probe-stop" if i==5 or rc==253 else "return"
        tables["events"].append((key,i+1,kind,stage,rc,tick,name,digest(state)))
    if len(chain)==6:return (chain[3][3]-chain[2][3])%0x1800b0

def pictures(folder,key,report,rows,tables,complete):
    names={"f","r","w"}
    if complete:names.add("next")
    for r in rows:
        tick,p,age,code=r[:4]
        if (age in (1,2,12,80,100) or (p==2 and r[5]<=2) or (p==0 and (code or age%240==0))):
            names.add(f"f{tick:05d}")
    require(names==set(report["frames"])=={path.stem for path in folder.glob("*.png")},(key,"photos"))
    for name in sorted(names):
        meta=report["frames"][name]
        check_image(folder,name,meta)
        vga=raw(folder,name.upper()+".VGA")
        if name=="next":
            require(vga==raw(HERE/"recorded/stock","NEXT.VGA"),key)
            at=("-","START",80)
        elif name in ("r","f","w"):
            require(vga==raw(SOURCE,name.upper()+".VGA"),(key,name))
            at=("-","GOV",name)
        else:
            at=rows[int(name[1:])-1][:3]
        tables["frames"].append((key,meta["file"],*at,sum(vga[64000:]),meta["indexed_sha256"],meta["rgb_sha256"]))

def audit(root,key,tables):
    folder=root/"recorded"/key
    r=read(folder/"report.json")
    patch=read((root/"builds"/key if root!=HERE else folder)/"patch.json")
    require(patch==read(HERE/"recorded"/key/"patch.json"),key)
    for bin in (GOV,START,CRED,RALLY):
        require(patch[bin]["reference"]==play.REF[bin],bin)
    if key.startswith("stock"):
        require(patch[CRED]["experiment"]==play.REF[CRED],key)
    else:
        require(patch[CRED]["patch"]["inputs"]==[list(a) for a in CASES[key]],key)
    timed=key.endswith("-mid")
    complete=not timed and key not in LIMITED
    require(r["mode"]==key and r["status"]==(None if timed else 0) and r["dosbox"]==prof.DOS
            and r["cycles"]==41000 and not r["illegal"],key)
    require(r["settings"]==read(HERE/"recorded/stock/report.json")["settings"],key)
    require(raw(folder,"PLAY.BAT")==batch_for(key),(key,"keyboard schedule"))
    check_files(folder,r)
    if not timed:
        require(raw(folder,"STATUS.TXT").strip()==(b"0" if complete else b"8"),key)
    for name in ("BEFORE.CFG","GOV.IN","GOV.OUT","AFTER.CFG","RALLY.OUT","POST.OUT"):
        require(raw(folder,name)==raw(SOURCE,name),(key,name))
    require(raw(folder,"STATE.BIN")==raw(SOURCE,"GOV.IN"),key)
    io=r["reads"]
    start="WorldRal/"+START
    require((start in io)==complete,key)
    sub=io[io.index("WorldRal/"+CRED):io.index(start) if complete else len(io)]
    require(sub.index(prof.CFG)<sub.index(ART)<sub.index(MOD),key)
    tables["reads"].extend((key,i,p) for i,p in enumerate(io,1))
    ticks=handoff(key,events(raw(folder,"HANDOFF.BIN")),tables)
    has=key in CASES
    require(("ROLL.OUT" in r["sha256"])==has,key)
    rows=list(ROW.iter_unpack(raw(folder,"ROLL.OUT"))) if has else []
    counts=trace(key,rows,tables) if has else ["-"]*5
    if complete:
        reference=len(rows) if has else 11454 if key=="stock" else 474
        require(abs(ticks-reference*18.2065/70.086)<4,(key,ticks,reference))
    pictures(folder,key,r,rows,tables,complete)
    result="menu" if complete else "timeout-52s" if timed else "trace-limit"
    tables["summary"].append((key,result,*counts,len(rows) if has else "-",ticks or "-",
                              round(ticks/18.2065,2) if ticks else "-",raw(folder,"AFTER.CFG")[57],"not-run"))
    return ticks

def whole(root,out):
    tables={k:[] for k in FIELDS}
    times={k:audit(root,k,tables) for k in MAIN}
    def grab(k,f):
        return raw(root/"recorded"/k,f)
    require(raw(SOURCE,"BEFORE.CFG")[57]==7 and raw(SOURCE,"AFTER.CFG")[57]==15,"Pro")
    require(abs(times["stock"]-times["idle"])<=2,"stock duration")
    require(abs(times["stock-9s"]-times["keys-9s"])<=4,"keyboard duration")
    for k in ("idle","replay","escape","right"):
        if k=="replay":require(grab(k,"ROLL.OUT")==grab("idle","ROLL.OUT"),k)
        for f in (root/"recorded/idle").glob("F*.VGA.gz"):
            require(grab(k,f.stem)==grab("idle",f.stem),(k,f))
    before=grab("idle","F00100.VGA")[64000:64096]
    after=grab("idle","F11390.VGA")
    gray=bytes(x for j in range(0,96,3) for x in [sum(before[j:j+3])//3]*3)
    require(after[64000:64096]==gray and gray!=before,"grayscale")
    require(grab("idle","F10770.VGA")==after==grab("enter","F00213.VGA"),"THE END")
    for k in MAIN:
        if root!=HERE and not k.startswith("keys-"):
            for file in (HERE/"recorded"/k).glob("*.VGA.gz"):
                require(grab(k,file.stem)==raw(file.parent,file.stem),(k,file.stem))
            if k in CASES:
                require(grab(k,"ROLL.OUT")==raw(HERE/"recorded"/k,"ROLL.OUT"),k)
    out.mkdir(exist_ok=True)
    for name,items in tables.items():write(out,name,FIELDS[name].split(),items)
    print("DOSBox",len(MAIN),"cases,",sum(t is not None for t in times.values()),"menus,",
          sum(x[7] for x in tables["summary"] if x[7]!="-"),"updates,",len(tables["frames"]),"frames")

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--fresh",type=Path)
    parser.add_argument("--write",action="store_true")
    args=parser.parse_args()
    if args.fresh or args.write:
        root=args.fresh or HERE
        whole(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            whole(HERE,Path(tmp))
            for n in FIELDS:
                name=n+".csv"
                require((Path(tmp)/name).read_bytes()==(HERE/"catalog"/name).read_bytes(),name)
