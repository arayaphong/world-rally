"""Audit the three logo transitions using raw VGA, DAC samples and RALLY events."""
import argparse,itertools,tempfile
from logos import (HERE,CASES,INJECT,CONTROL,BUTTONS,REF,FADE,SPLIT,BIGI,START,LOGO,RAW,CFG,prof,
                   raw,read,events,require,digest,schedule,Path,struct)
from check import check_files,check_image,write
F=struct.Struct("<4H768s")
S=struct.Struct("<11i768s")
B=struct.Struct("<36i")
FIELDS={
 "summary":"case source input fade_ticks split_ticks bigi_ticks split_trigger first_press exit_trigger split_updates bigi_scan bigi_updates outcome result_cb menu native",
 "events":"case ordinal op stage rc tick exe cb cf shared_sha256",
 "fade":"case update logo direction step port60 bios_low palette_sum",
 "split":"case update raw effective elapsed timer flag exiting state fade_mode active darkness palette_sum",
 "keys":"case scene first_update last_update raw effective",
 "frames":"case file scene update palette_sum indexed_sha256 rgb_sha256",
}
ASSETS=("INTROP1.PAR INTROP2.PAR INTROP3.RAW INTROBCK.RAW BI_BG1.RAW TITLE.RAW "
        "ASIZ1.PAR ASIZ2.PAR ASIZ3.PAR ASIZ4.PAR ASIZ5.PAR ASIZ6.PAR ASIZ7.PAR "
        "ASIZ9.RAW KOSHF.PAR MATF.PAR SMILSZ1.PAR SMILSZ2.PAR").split()
MENU="fc981f9c9545e50edf57956116abc554ef2300d718f2428d9141eab76e866e17"
TITLE="4fcaaa6088a7e684b50e137e4f06cfc3745efee256ada58c5e6e1e2f7b8aed69"
INDEX=["7cbeae3eee1b26167b63ec150737cef1a96feb0f2eddf27a226940ebceac57d9",
       "19d204dd889716422f2ceb3eeaa392f7778909308e5c5e9551fd9bec6a461334",
       "ccd50ade92d85b3bf88f29b76f9dc67949970e8cd313fd2c275961af69d9f482"]
FADES="97293bd84c47c8c0e10fca4607540e01f34ff1b5dd8dc871bbc26a91e78f5947"
PALETTE=raw(HERE/"recorded/prime","S070.VGA")[64000:]
DARK=[bytes(max(0,c-d) for c in PALETTE) for d in range(64)]
def result(k):
    return int(k.removeprefix("control-") in ("cold","after","both"))

def dispatch(k,ch,t):
    require(len(ch)==10,k)
    ticks=[]
    for i,(stage,exe) in enumerate(zip([2,10,8,5,1],[*prof.BOOT,START])):
        a,b=ch[2*i:2*i+2]
        to=[10,8,5,1,13 if k in CONTROL else result(k)][i]
        require(a[:3]==(0,stage,65535) and b[:3]==(1,to,0) and a[4]==b[4]==exe,(k,exe))
        ticks.append((b[3]-a[3])%0x1800b0)
    state=[r[5] for r in ch]
    require(len(state[2])==219 and state[2][203:211]==bytes([1])+bytes(7),k)
    expected=state[2][:203]+bytes(4)+state[2][207:]
    require(state[3]==state[4]==state[5]==expected,(k,"FADE to SPLIT"))
    expected=expected[:207]+bytes([255])*4+expected[211:]
    require(state[6]==expected,(k,"RALLY to BIGI"))
    expected=expected[:203]+struct.pack("<i",result(k))+expected[207:]
    require(state[7]==state[8]==expected,(k,"BIGI to START"))
    if k in CONTROL:require(struct.unpack_from("<ii",state[-1],203)==(5,-2),k)
    for i,(op,stage,rc,bios,name,st) in enumerate(ch):
        t["events"].append((k,i,"return" if op else "exec",stage,rc,bios,name,
                            *struct.unpack_from("<ii",st,203),digest(st)))
    name=k.removeprefix("control-")
    require(145<=ticks[1]<=195,(k,ticks))
    if name=="cold":require(4<=ticks[2]<=9 and 25<=ticks[3]<=31,(k,ticks))
    elif result(k):require(31<ticks[3]<155,(k,ticks))
    else:require(475<=ticks[3]<=495,(k,ticks))
    if name in ("prime","micro","team","after"):require(72<=ticks[2]<=80,(k,ticks))
    if name.startswith("split-") or name=="both":require(8<ticks[2]<74,(k,ticks))
    return ticks[1:4]

def keys(t,k,scene,rows,get):
    for pair,group in itertools.groupby(rows,get):
        g=list(group)
        t["keys"].append((k,scene,g[0][0],g[-1][0],*(f"{c:02X}" for c in pair)))

def fade(k,rows,t):
    require(len(rows)==400 and digest(b"".join(x[-1] for x in rows))==FADES,(k,"FADE palettes"))
    for i,(n,step,scan,tick,pal) in enumerate(rows,1):
        require(n==i and step==(i-1)%100+1,(k,i))
        t["fade"].append((k,n,"MicroProse" if n<=200 else "Team17",
                          "in" if (n-1)%200<100 else "out",step,f"{scan:02X}",tick,sum(pal)))
    entry=0 if k=="cold" else 129 if k=="team" else 156
    require(rows[0][2]==0 and rows[-1][2]==entry,(k,"FADE key"))
    if k=="cold":require(all(x[2]==0 for x in rows),k)
    else:
        change=next(x[0] for x in rows if x[2])
        require(change>200 if k=="team" else change<=200,(k,change))
    keys(t,k,"FADE",rows,lambda r:(r[2],r[2]))
    return entry

def split(k,rows,entry,t):
    at,code=INJECT.get(k,(0,0))
    button=BUTTONS[k[6:]] if k.startswith("split-") else 1 if k=="both" else None
    pressed=next((r[0] for r in rows if r[2]<128),None)
    if button is not None:
        require(pressed and 1<pressed<210 and rows[pressed-1][1]==button,(k,"AUTOTYPE",pressed))
    else:
        require(pressed==(1 if k=="cold" else at if code==28 else None),(k,"scan"))
    trigger=min(pressed or 210,210)
    cause=("zero" if k=="cold" else "key" if trigger<210 else "key+timeout" if pressed==210
           else "timeout-before-key" if pressed else "timeout")
    require(len(rows)==trigger+min(trigger,63)+2,(k,"length",trigger,len(rows)))
    for i,row in enumerate(rows,1):
        n,scan,eff,elapsed,timer,flag,exiting,state,mode,active,dark,pal=row
        require(n==i and elapsed==1 and timer==max(0,211-i),(k,i,"timer"))
        if not button:require(scan==entry,(k,i,"input"))
        require(eff==(code if i==at else scan),(k,i,"override"))
        require(flag==exiting==int(i>trigger) and state==int(i>trigger)+int(i==len(rows)),(k,i,"exit"))
        level=max(63-i,0) if i<=trigger else min(63,max(63-trigger,0)+i-trigger)
        expected=int(i<=63) if i<=trigger else 2*int(i<=len(rows)-2)
        require(mode==expected and active==int(mode!=0) and level==dark and pal==DARK[dark],(k,i,"DAC"))
        t["split"].append((k,*row[:-1],sum(pal)))
    if at:require(rows[at-1][2]==code,k)
    keys(t,k,"SPLIT",rows,lambda r:r[1:3])
    released=button|128 if button else entry
    require(rows[-1][1]==released,(k,"release"))
    return cause,pressed or "-",trigger,len(rows),released

def bigi(k,rows,scan,t):
    require(rows[0][3]==scan and rows[0][1]==0 and rows[-1][8]==result(k),(k,"BIGI scan"))
    for i,r in enumerate(rows,1):
        expected=57 if i==len(rows) and k in ("after","both") else scan
        require(r[0]==i and r[3]==r[4]==expected and r[13]==int(i==len(rows)),(k,i,"BIGI"))
    if k=="cold":require(len(rows)==1,k)
    elif result(k):require(len(rows)>1 and rows[-1][1]==0,k)
    else:require([x for x,_ in itertools.groupby(r[1] for r in rows)]==list(range(7)),k)
    keys(t,k,"BIGI",rows,lambda r:r[3:5])

def pictures(k,d,r,f,s,b,t):
    names=set()
    if f:
        names={f"f{n:03d}" for n in [1,101,301,*range(50,401,50)]}
        names.update(f"s{x[0]:03d}" for x in s if x[0] in (1,12,70,200) or x[7]==2 or (not x[6] and x[2]<128))
        names.update(("final","next"))
        if result(k):names.add("before")
    require(names==set(r["frames"])=={x.stem for x in d.glob("*.png")},(k,"VGA set"))
    for name in sorted(names):
        m=r["frames"][name]
        check_image(d,name,m)
        v=raw(d,name.upper()+".VGA")
        if name in ("next","before","final"):
            scene,n=("START",80) if name=="next" else ("BIGI-"+name,len(b))
            if name=="next":require(digest(v)==MENU,(k,"menu"))
            if name=="final":require(v==bytes(64768) if result(k) else digest(v)==TITLE,(k,"title"))
        else:
            n=int(name[1:])
            idx=2 if name.startswith("s") else int(n>200)
            scene=("MicroProse","Team17","SPLIT")[idx]
            row=(s if idx==2 else f)[n-1]
            require(digest(v[:64000])==INDEX[idx] and v[64000:]==row[-1],(k,name))
        t["frames"].append((k,m["file"],scene,n,sum(v[64000:]),m["indexed_sha256"],m["rgb_sha256"]))

def audit(root,k,t):
    d=root/"recorded"/k
    patch=read((d if root==HERE else root/"builds"/k)/"patch.json")
    require(patch==read(HERE/"recorded"/k/"patch.json"),(k,"patch"))
    for exe,sha in REF.items():
        require(patch[exe]["reference"]==sha,(k,exe))
        if exe in (FADE,SPLIT,BIGI,START):
            require((patch[exe]["experiment"]==sha)==(k in CONTROL),(k,exe))
    r=read(d/"report.json")
    require(r["status"]==0 and not r["illegal"] and r["dosbox"]==prof.DOS and r["mode"]==k,k)
    require(r["settings"]==read(HERE/"recorded/prime/report.json")["settings"] and r["cycles"]==41000,k)
    check_files(d,r)
    require(raw(d,"PLAY.BAT")==schedule(k) and raw(d,"STATUS.TXT").strip()==b"0",k)
    require(all(digest(raw(d,n))==prof.BASE for n in ("BEFORE.CFG","AFTER.CFG")),k)
    require(CFG in r["reads"] and r["reads"].count(LOGO)==2 and
            [x for x in r["reads"] if x.startswith("wrf/")]==
            [RAW]+["wrf/BIGI/"+n for n in ASSETS]+["wrf/MUSIC/TRACK19.WAV"],(k,"assets"))
    times=dispatch(k,events(raw(d,"HANDOFF.BIN")),t)
    require(all((name in r["sha256"])==(k not in CONTROL) for name in ("FADE.OUT","SPLIT.OUT","SCENE.OUT")),k)
    f=s=b=[]
    details=["-"]*6
    cmd=schedule(k).split(b"\r\n")[0].decode()
    if not cmd.startswith("autotype"):cmd="none"
    if k not in CONTROL:
        f=list(F.iter_unpack(raw(d,"FADE.OUT")))
        s=list(S.iter_unpack(raw(d,"SPLIT.OUT")))
        b=list(B.iter_unpack(raw(d,"SCENE.OUT")))
        entry=fade(k,f,t)
        cause,first,trigger,count,released=split(k,s,entry,t)
        bigi(k,b,released,t)
        details=[cause,first,trigger,count,f"{released:02X}",len(b)]
        if k in INJECT:
            at,code=INJECT[k]
            cmd+=f" / SPLIT update {at} code {code:02X}"
    pictures(k,d,r,f,s,b,t)
    t["summary"].append((k,"control" if k in CONTROL else "injected" if k in INJECT else "trace",
                         cmd,*times,*details,"skip" if result(k) else "complete",result(k),
                         "START-timeout" if k in CONTROL else "START@80","not-run"))
    return times

def whole(root,out):
    t={k:[] for k in FIELDS}
    times={k:audit(root,k,t) for k in CASES}
    for k in CONTROL:
        for i,limit in enumerate((35,32,35)):
            require(abs(times[k][i]-times[k[8:]][i])<=limit,(k,"control",i))
    out.mkdir(exist_ok=True)
    for k,rows in t.items():write(out,k,FIELDS[k].split(),rows)
    print(len(CASES),"cases,",len(t["fade"]),"FADE,",len(t["split"]),"SPLIT,",len(t["frames"]),"VGA")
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
