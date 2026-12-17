"""Regenerate tables from raw game records. Time and update count are measured separately."""
import argparse,itertools,tempfile
from record import (HERE,CASES,INJECT,CONTROLS,BUTTON,REF,BIGI,START,CFG,RALLY,prof,
                    raw,read,events,require,digest,schedule,Path,struct)
from check import check_files,check_image,write

REC=struct.Struct("<36i")
DATA=("update phase age raw_scan effective_scan elapsed after_phase elapsed_after skip grip buttons joy "
      "running exit step fader flash tint active fade_state fade_time tint_state scroll actor_x distance "
      "cel left_x right_x smile_x smile_y zoom logo_y title_state title_flash phase_state phase_time")
FIELDS={
    "summary":"case evidence input outcome result_cb bios_ticks seconds updates last_phase last_scan menu native",
    "phases":"case phase first last updates elapsed_sum next_phase terminal",
    "events":"case ordinal op stage rc bios_tick exe result_cb shared_sha256",
    "frames":"case png moment update phase palette_sum indexed_sha256 rgb_sha256",
    "timeline":"case "+DATA,
    "effects":"case update phase step fader flash tint active fade_state tint_state title_flash",
}
ASSETS=("INTROP1.PAR INTROP2.PAR INTROP3.RAW INTROBCK.RAW BI_BG1.RAW TITLE.RAW "
        "ASIZ1.PAR ASIZ2.PAR ASIZ3.PAR ASIZ4.PAR ASIZ5.PAR ASIZ6.PAR ASIZ7.PAR "
        "ASIZ9.RAW KOSHF.PAR MATF.PAR SMILSZ1.PAR SMILSZ2.PAR").split()
MENU="fc981f9c9545e50edf57956116abc554ef2300d718f2428d9141eab76e866e17"
TITLE="4fcaaa6088a7e684b50e137e4f06cfc3745efee256ada58c5e6e1e2f7b8aed69"

def result(key):
    return int(key.removeprefix("control-") not in ("full","release"))

def dispatch(key,ch,t):
    require(len(ch)==10,(key,"event count"))
    for i,(name,stage) in enumerate(zip([*prof.BOOT,START],[2,10,8,5,1])):
        a,b=ch[2*i:2*i+2]
        following=[10,8,5,1,13 if key in CONTROLS else result(key)][i]
        require(a[:3]==(0,stage,65535) and b[:3]==(1,following,0) and a[4]==b[4]==name,(key,name))
    before,after,menu=[ev[5] for ev in ch[6:9]]
    require(len(before)==219 and before[203:207]==bytes(4) and
            after==menu==before[:203]+struct.pack("<I",result(key))+before[207:],(key,"state"))
    if key in CONTROLS:
        require(struct.unpack_from("<ii",ch[-1][5],203)==(5,-2),(key,"menu timeout"))
    for i,(op,stage,rc,bios,name,state) in enumerate(ch):
        t["events"].append((key,i,"return" if op else "exec",stage,rc,bios,name,
                            struct.unpack_from("<i",state,203)[0],digest(state)))
    ticks=(ch[7][3]-ch[6][3])%0x1800b0
    base=key.removeprefix("control-")
    if base in ("full","release"):require(475<=ticks<=495,(key,ticks))
    if base=="cold":require(25<=ticks<=32,(key,ticks))
    if base.startswith("key-"):require(30<ticks<155,(key,ticks))
    return ticks

def trace(key,rows,t):
    phase=age=hits=0
    prev=None
    require(rows,(key,"empty"))
    for i,r in enumerate(rows,1):
        last=i==len(rows)
        age+=1
        require(r[:3]==(i,phase,age) and 0<=phase<=6 and r[6] in (phase,phase+1)
                and r[6]<=6 and 0<r[5]<=8,(key,i,"sequence"))
        expected=0 if key=="cold" else BUTTON[key] if last and key in BUTTON else 0x9c
        require(r[3]==expected and r[9:12]==(0,0,0),(key,i,"source"))
        if key in INJECT and (phase,age)==INJECT[key][:2]:
            hits+=1
            expected=INJECT[key][2]
        skip=last and result(key)
        require(r[4]==expected and (r[4]<128)==bool(skip) and r[8]==int(skip)
                and r[13]==int(last),(key,i,"action"))
        if last:require(r[6]==phase and r[12]==0,(key,"exit"))
        effects=(*r[14:20],r[21],r[33])
        if effects!=prev:
            t["effects"].append((key,i,phase,*effects))
            prev=effects
        t["timeline"].append((key,*r))
        if phase!=r[6]:phase,age=r[6],0
    require(hits==int(key in INJECT),(key,"injection"))
    if key=="cold":require(len(rows)==1,key)
    if key in BUTTON:require(phase in ((5,6) if key=="late" else (0,)),(key,phase))
    if not result(key):
        require(phase==6 and rows[-1][30]==128<<16 and rows[-1][33:]==(2,2,0),(key,"title"))
        for idx,expect in [(15,{0,1,2}),(16,{0,1,2}),(17,{0,2}),(33,{0,1,2})]:
            require({r[idx] for r in rows}==expect,(key,idx))
    for n,group in itertools.groupby(rows,lambda r:r[1]):
        g=list(group)
        total=sum(r[5] for r in g)
        if not g[-1][8]:
            require(abs(total-[532,320,77,139,186,184,324][n])<=5,(key,n,total))
        t["phases"].append((key,n,g[0][0],g[-1][0],len(g),total,g[-1][6],
                            "skip" if g[-1][8] else "end" if g[-1][13] else "advance"))

def pictures(key,d,r,rows,t):
    names=set()
    if rows:
        names={"final","next"}
        if result(key):names.add("before")
        if key=="full":
            names.update(f"b{x[0]:05d}" for x in rows[:-1] if x[1]!=x[6] or x[2] in (1,10,20) or x[2]%40==0)
    require(names==set(r["frames"])=={f.stem for f in d.glob("*.png")},(key,"pictures"))
    for tag in sorted(names):
        meta=r["frames"][tag]
        check_image(d,tag,meta)
        data=raw(d,tag.upper()+".VGA")
        count,phase=len(rows),rows[-1][1]
        moment=tag
        if tag=="next":
            require(digest(data)==MENU,(key,"START"))
            count,phase=80,"-"
        elif tag=="final":
            require(data==bytes(64768) if result(key) else digest(data)==TITLE,(key,"VGA exit"))
        elif tag=="before":
            if key.startswith("phase") or key in BUTTON:require(any(data[:64000]),(key,"blank"))
            if key=="title":require(digest(data)==TITLE,key)
        else:
            count=int(tag[1:])
            phase=rows[count-1][1]
            moment="present"
        t["frames"].append((key,meta["file"],moment,count,phase,sum(data[64000:]),
                            meta["indexed_sha256"],meta["rgb_sha256"]))
def audit(root,key,t):
    d=root/"recorded"/key
    patch=read((d if root==HERE else root/"builds"/key)/"patch.json")
    require(patch==read(HERE/"recorded"/key/"patch.json"),(key,"patch"))
    for exe,sha in REF.items():require(patch[exe]["reference"]==sha,(key,exe))
    r=read(d/"report.json")
    require(r["status"]==0 and not r["illegal"] and r["dosbox"]==prof.DOS and r["mode"]==key,key)
    require(r["settings"]==read(HERE/"recorded/full/report.json")["settings"] and r["cycles"]==41000,key)
    check_files(d,r)
    require(raw(d,"PLAY.BAT")==schedule(key) and raw(d,"STATUS.TXT").strip()==b"0",key)
    require(all(digest(raw(d,n))==prof.BASE for n in ("BEFORE.CFG","AFTER.CFG")),key)
    require(CFG in r["reads"] and "WorldRal/"+BIGI in r["reads"],(key,"reads"))
    ch=events(raw(d,"HANDOFF.BIN"))
    require([x for x in r["reads"] if x.startswith("wrf/")]==
            ["wrf/BIGI/"+a for a in ASSETS]+["wrf/MUSIC/TRACK19.WAV"],(key,"assets"))
    ticks=dispatch(key,ch,t)
    measured=key not in CONTROLS
    for exe in (START,BIGI):
        require((patch[exe]["experiment"]!=REF[exe])==measured,(key,exe))
    require(("SCENE.OUT" in r["sha256"])==measured,key)
    rows=[]
    if measured:
        rows=list(REC.iter_unpack(raw(d,"SCENE.OUT")))
        trace(key,rows,t)
    pictures(key,d,r,rows,t)
    cmd=schedule(key).split(b"\r\n")[0].decode()
    cmd=cmd if cmd.startswith("autotype") else "none"
    if key in INJECT:
        n,age,scan=INJECT[key]
        cmd+=f" / phase={n} age={age} scan={scan:02x}"
    t["summary"].append((key,"control" if not measured else "injected" if key in INJECT else "trace",
                         cmd,"skip" if result(key) else "complete",result(key),ticks,round(ticks/18.2065,2),
                         len(rows) or "-",rows[-1][1] if rows else "-",f"{rows[-1][4]:02x}" if rows else "-",
                         "START@80" if measured else "START-timeout","not-run"))
    return ticks

def whole(root,out):
    t={k:[] for k in FIELDS}
    times={k:audit(root,k,t) for k in CASES}
    for k in CONTROLS:
        require(abs(times[k]-times[k[8:]])<=(30 if "key-" in k else 5),(k,"control"))
    out.mkdir(exist_ok=True)
    for k,rows in t.items():write(out,k,FIELDS[k].split(),rows)
    print(len(CASES),"cases,",len(t["timeline"]),"updates,",len(t["frames"]),"VGA snapshots")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--fresh",type=Path)
    p.add_argument("--write",action="store_true")
    a=p.parse_args()
    if a.fresh or a.write:
        folder=a.fresh or HERE
        whole(folder,folder/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            whole(HERE,Path(tmp))
            for k in FIELDS:
                name=k+".csv"
                require((Path(tmp)/name).read_bytes()==(HERE/"catalog"/name).read_bytes(),name)
