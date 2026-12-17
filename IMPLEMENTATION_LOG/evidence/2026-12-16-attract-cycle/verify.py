"""Validate the uninterrupted rotation from DOS EXEC events, assets, samples and VGA bytes."""
import argparse,itertools,tempfile,struct
from cycle import (Path,HERE,REF,CASES,ROW,START,RALLY,ROLL,HIGH,BIGI,CFG,prof,
                   digest,raw,read,events,require,schedule)
from check import check_files,check_image,write
ALL=[*CASES,*("control-"+k for k in CASES)]
LEVELS=["02","03","13","02"]
TRACK={"02":"03","03":"04","13":"06"}
ROTATION=[13,12,5]
CHILD={**dict(zip((2,10,8,5),prof.BOOT)),1:START,12:HIGH,13:ROLL}
TAGS={1:"M",12:"H",13:"D",5:"B"}
COLUMNS={
 "paired":"case event stage child changed_offsets count same_routing_tail",
 "summary":"case source command menus interludes levels last_pending seconds vga_count config native",
 "events":"case index op stage child status tick circuit cb cf marker shared_sha256",
 "timeline":"case ordinal tag stage exe level ticks seconds scene_cb_in scene_cb_out next_stage",
 "menus":"case tag row moved timeout stored cb_in fade_in pending_stage",
 "demo":"case tag level scan_in stop_scan final_scan outcome frame elapsed frames start_x stop_x",
 "score":"case tag scan_in scan_out action at_update last_top pages updates started_exit returned",
 "intro":"case tag scan_in scan_out outcome phases updates cb_out",
 "keys":"case tag first_update last_update scan",
 "frames":"case tag update file indexed_sha256 rgb_sha256",
}
MENU="fc981f9c9545e50edf57956116abc554ef2300d718f2428d9141eab76e866e17"
def fields(state):
    return struct.unpack_from("<4i",state,199)

def choice(state,cb):
    return state[:203]+struct.pack("<i",cb)+state[207:]

def route(n):
    chain=[2,10,8,5,1]
    for i in range(n-1):chain.extend([ROTATION[i%3],1])
    return chain+[ROTATION[(n-1)%3]]

def audit_events(k,ch,reads,t):
    label=k.removeprefix("control-")
    count=CASES[label][0]
    order=route(count)
    require(len(ch)==2*(len(order)-1),(k,"chain length"))
    assets=[]
    visits={s:0 for s in CHILD}
    previous=None
    for i,(stage,to) in enumerate(zip(order,order[1:])):
        a,b=ch[2*i:2*i+2]
        require(a[:3]==(0,stage,65535) and b[:3]==(1,to,0) and a[4]==b[4]==CHILD[stage],(k,i,"child"))
        require(len(a[5])==len(b[5])==219,(k,i,"size"))
        ticks=(b[3]-a[3])%0x1800b0
        level="-"
        tag=TAGS.get(stage,"-")+format(visits[stage],"X") if stage in TAGS else "-"
        if stage==1:
            assets.append("wrf/START/BG_LOGO.RAW")
            require(previous==a[5] and b[5]==a[5][:203]+struct.pack("<ii",5,-2)+a[5][211:],(k,i,"START"))
        if stage==13:
            level=LEVELS[visits[stage]]
            code=~(int(level[0])*256+int(level[1]))
            want=previous[:199]+struct.pack("<4i",code,5,-2,0x12345678)+previous[215:]
            require(a[5]==want and fields(b[5])==(code,1,-2,0x12345678),(k,i,"ROLLING"))
            assets.extend(["wrf/MAP/LEVEL"+level+".MAP","wrf/MUSIC/TRACK"+TRACK[level]+".WAV"])
        if stage==12:
            require(a[5]==choice(previous,0)==b[5],(k,i,"HISCORE"))
            assets.extend(["wrf/HISCORE/FLG_TILE.RAW","wrf/HISCORE/PORT16.RAW","wrf/MUSIC/TRACK16.WAV"])
        if stage==5:
            if i>3:require(a[5]==previous,(k,i,"BIGI entry"))
            skipped=i==3 or label in ("cold","skip-chain","advance")
            require(b[5]==choice(a[5],int(skipped)),(k,i,"BIGI outcome"))
            assets.append("wrf/MUSIC/TRACK19.WAV")
        for num,(op,s,rc,tick,name,state) in enumerate((a,b)):
            t["events"].append((k,2*i+num,"return" if op else "exec",s,name,rc,tick,*fields(state),digest(state)))
        t["timeline"].append((k,i,tag,stage,a[4],level,ticks,round(ticks/18.2065,2),fields(a[5])[1],fields(b[5])[1],to))
        previous=choice(b[5],1) if stage==12 else b[5]
        visits[stage]+=1
    require(assets==[x for x in reads if x.endswith((".RAW",".WAV",".MAP"))],(k,"assets"))
    return order[-1]

def menu(k,tag,rows,cb,to,t):
    sel=3 if (k,tag)==("wake","M1") else int(tag=="M0" and k not in ("cold","wake"))
    moved=next((r[0] for r in rows if r[3]),0)
    require(bool(moved)==bool(sel) and len(rows)==moved+726,(k,tag,"timer"))
    end=moved+700
    for i,r in enumerate(rows,1):
        offset=i-end
        remaining=700-(i-(moved if i>=moved else 0))%700
        fade=1 if cb and i<=15 else 2 if 9<=offset<=24 else 0
        dark=max(63-i*4,0) if i<=15 and cb else min(63,4*max(offset-9,0))
        leaving=int(offset>=0)
        delay=max(0,min(10,9-offset))
        phase=0 if offset<9 else 1 if offset<=24 else 2
        cf=-1 if tag=="M0" and offset<26 else -2
        require(r==(i,remaining,1,sel if i>=moved else 0,fade,leaving,5*leaving,delay,phase,
                    5 if offset==26 else cb,cf,dark),(k,tag,i,r))
    t["menus"].append((k,tag,sel,moved,end,len(rows),cb,rows[0][4],to))
    return end

def demo(k,tag,rows,level,t):
    auto=k=="cold" or (k=="wake" and tag=="D0")
    scan=0 if auto else 0xc8 if k=="wake" else 0xd0
    require(rows[0][9]==scan and all(r[1]==i for i,r in enumerate(rows)),(k,tag,"demo entry"))
    stop=next(i for i,r in enumerate(rows) if r[10])
    r=rows[stop]
    require(r[10]==2 and rows[-1][10]==1 and rows[-1][6]>=100,(k,tag,"exit"))
    if auto:
        outcome="immediate"
        require(stop==0 and r[9]==0,k)
    elif k in ("live","wake"):
        outcome="timeout"
        require(3500<=r[3]<=3504 and rows[stop-2][3]<3500 and all(z[9]==scan for z in rows),k)
    else:
        outcome="space" if k=="advance" else "esc"
        key=57 if k=="advance" else 1
        require(key in (rows[stop-1][9],r[9]) and r[3]<3500 and rows[-1][9]==128+key,k)
    require(auto or (r[4]<0 and rows[0][11]!=r[11]),(k,tag,"motion"))
    t["demo"].append((k,tag,level,hex(scan),hex(r[9]),hex(rows[-1][9]),outcome,r[1],r[3],len(rows),rows[0][11],r[11]))
    return stop+1

def score(k,tag,rows,t):
    scans={"cold":0,"live":208,"wake":200,"skip-chain":129,"advance":185}
    require(rows[0][9]==scans[k] and all(r[2]==210 and r[7]==0 for r in rows),(k,tag,"hold"))
    stop=next(i for i,r in enumerate(rows) if r[4])
    require(stop==len(rows)-17 and rows[-1][11]==1 and all(r[4:6]==(1,1) for r in rows[stop:]),(k,tag,"end"))
    pages=list(dict.fromkeys(r[1]//200 for r in rows if r[1]%200==0))
    require(all(b[1]-a[1] in (0,4) for a,b in zip(rows,rows[1:])),(k,"scroll"))
    action="auto"
    at="-"
    if k=="skip-chain":
        action="esc"
        at=stop+1
        require(rows[stop][9:11]==(1,128) and pages==[0,1] and rows[-1][9]==129,(k,tag,"escape"))
    else:
        require(pages==[0,1,2,3] and rows[-1][1]==600,(k,tag,"pages"))
        if k=="advance":
            action="enter"
            i=next(i for i,r in enumerate(rows) if r[9]==28)
            at=i+1
            require(rows[i][1]==200 and rows[i-1][3]>1 and rows[i][3]==0 and rows[i+1][1]==204
                    and not rows[i][4] and rows[-1][9]==156,(k,"advance"))
        elif k=="cold":
            require(rows[0][3]==0 and len(rows)==168 and all(r[9]==0 for r in rows),k)
        else:
            require(rows[0][3]==209 and all(r[9]==scans[k] for r in rows) and len(rows)>950,(k,"full"))
    t["score"].append((k,tag,hex(rows[0][9]),hex(rows[-1][9]),action,at,rows[-1][1],
                       "-".join(map(str,pages)),len(rows),stop+1,rows[-1][11]))
    return stop+1

def intro(k,tag,rows,cb,t):
    phases=[v for v,_ in itertools.groupby(r[1] for r in rows)]
    require(rows[-1][11]==1 and not any(r[11] for r in rows[:-1]),(k,tag,"done"))
    if tag=="B0" or k=="cold":
        outcome="immediate"
        require(len(rows)==1 and rows[0][10]==0 and cb==1,k)
    elif k in ("live","wake"):
        outcome="complete"
        require(phases==list(range(7)) and cb==0 and all(r[10]==(208 if k=="live" else 200) for r in rows),k)
    else:
        outcome="space" if k=="advance" else "esc"
        require(rows[0][10]==(156 if k=="advance" else 129) and rows[-1][10]==(57 if k=="advance" else 1)
                and cb==1 and len(rows)>80,(k,"skip"))
    t["intro"].append((k,tag,hex(rows[0][10]),hex(rows[-1][10]),outcome,"-".join(map(str,phases)),len(rows),cb))
    return len(rows)

def snapshots(k,folder,frames,tag,n,trigger,t):
    kind=tag[0]
    candidates={"M":[11,80],"H":[11,25,80,140,320,600,860],"D":[11,80,721],"B":[11,80,600,1100]}
    expected=set()
    for update in sorted(set(candidates[kind]+[trigger])):
        if update>n:continue
        key=f"{tag}{update:04d}".lower()
        expected.add(key)
        meta=frames[key]
        check_image(folder,key,meta)
        if kind=="M" and update==80:
            require(digest(raw(folder,key.upper()+".VGA"))==MENU,(k,tag,"start row"))
        t["frames"].append((k,tag,update,meta["file"],meta["indexed_sha256"],meta["rgb_sha256"]))
    return expected

def audit(root,k,t):
    folder=root/"recorded"/k
    report=read(folder/"report.json")
    check_files(folder,report)
    label=k.removeprefix("control-")
    control=k!=label
    limit,keys=CASES[label]
    require(report["mode"]==k and report["status"]==report["illegal"]==0 and report["dosbox"]==prof.DOS,k)
    require("memsize=64" in report["settings"] and report["cycles"]==41000 and CFG in report["reads"],k)
    require(raw(folder,"PLAY.BAT")==schedule(keys) and raw(folder,"STATUS.TXT").strip()==b"0",k)
    require(all(report["sha256"][f+".CFG"]==prof.BASE for f in ("BEFORE","AFTER")),k)
    patch=read(root/"builds"/k/"patch.json")
    for exe,sha in REF.items():
        item=patch[exe]
        require(item["reference"]==sha and (item["experiment"]==sha)==(control and exe!=RALLY),(k,exe))
        if exe==RALLY:
            require([v["file"] for v in item["patch"]["edits"]]==["0xc14","0x1209","0x2"],k)
    if (HERE/"builds"/k/"patch.json").exists():
        require(patch==read(HERE/"builds"/k/"patch.json"),(k,"manifest"))
    ch=events(raw(folder,"HANDOFF.BIN"))
    first=len(t["timeline"])
    pending=audit_events(k,ch,report["reads"],t)
    expected=set()
    traces=set()
    levels=[]
    for _,_,tag,stage,_,lv,_,_,cb,cb_out,to in t["timeline"][first:]:
        if stage==13:levels.append(lv)
        if control or stage not in TAGS:continue
        traces.add(tag+".OUT")
        rows=list(ROW.iter_unpack(raw(folder,tag+".OUT")))
        require(rows and all(r[0]==i for i,r in enumerate(rows,1)),(k,tag,"updates"))
        if stage==1:trigger=menu(k,tag,rows,cb,to,t)
        if stage==13:trigger=demo(k,tag,rows,lv,t)
        if stage==12:trigger=score(k,tag,rows,t)
        if stage==5:trigger=intro(k,tag,rows,cb_out,t)
        if stage!=1:
            for scan,g in itertools.groupby(rows,lambda r:r[10 if stage==5 else 9]):
                run=list(g)
                t["keys"].append((k,tag,run[0][0],run[-1][0],hex(scan)))
        expected.update(snapshots(k,folder,report["frames"],tag,len(rows),trigger,t))
    require(traces=={f for f in report["sha256"] if f.endswith(".OUT")},(k,"traces"))
    require(expected==set(report["frames"])=={f.stem for f in folder.glob("*.png")},(k,"photos"))
    seconds=round(((ch[-1][3]-ch[0][3])%0x1800b0)/18.2065,2)
    cmd=schedule(keys).splitlines()[0].decode() if keys else "none"
    t["summary"].append((k,"control" if control else "trace",cmd,limit,limit-1,"-".join(levels),
                         pending,seconds,len(expected),"unchanged","not-run"))

def whole(root,out,cases=ALL):
    t={name:[] for name in COLUMNS}
    for k in cases:audit(root,k,t)
    for label in CASES:
        if "control-"+label not in cases:continue
        a,b=[events(raw(root/"recorded"/k,"HANDOFF.BIN")) for k in (label,"control-"+label)]
        for i,(x,y) in enumerate(zip(a,b,strict=True)):
            require(x[:3]==y[:3] and x[4]==y[4] and x[5][192:]==y[5][192:],(label,i,"paired dispatch"))
            diff=[j for j,(v,w) in enumerate(zip(x[5],y[5])) if v!=w]
            t["paired"].append((label,i,x[1],x[4]," ".join(map(str,diff)) or "-",len(diff),"yes"))
    out.mkdir(exist_ok=True)
    for name,rows in t.items():write(out,name,COLUMNS[name].split(),rows)
    print(len(cases),"runs,",len(t["timeline"]),"EXECs,",len(t["frames"]),"VGA checkpoints")
    return t

def compare(out,target):
    for name in COLUMNS:
        f=name+".csv"
        require((out/f).read_bytes()==(target/f).read_bytes(),(target,f))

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
            compare(Path(tmp),HERE/"catalog")
