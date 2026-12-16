"""Verify observed dispatch, menu timer, demo inputs, positions and exit conditions."""
from record import (HERE,CASES,LEVELS,REF,ROLL,START,CFG,RALLY,prof,DEMO,MENU,raw,read,events,
                    require,digest,schedule,Path,struct)
from check import check_files,check_image,write
import argparse,itertools,tempfile

MAP_BYTES={"02":4062,"03":3698,"13":3670}
TRACK={"02":"03","03":"04","13":"06"}
BUTTON={"esc":1,"bootesc":1,"enter":28,"right":77,"space":57,"a":30}
FULL=[(2,"SETUP/SETUP.EXE"),(10,"LOGO/FADE.EXE"),(8,"LOGO/SPLIT.EXE"),(5,"BIGI/BIGI.EXE")]
FIELDS={
    "summary":"case levels entry input evidence outcome demo_ticks_bios demo_seconds menu_updates demo_frames moving_from exit_frame exit_elapsed fade_ticks menu_after native",
    "menu":"case visit updates selected moved_at timeout_at fade_at fade_done result next_idle",
    "events":"case ordinal op stage rc tick exe circuit result marker state_sha256",
    "routes":"case pass level entry_index encoded map wav ticks_bios seconds demo_result returned_to_menu",
    "cars":"case level slot grid_x grid_y first_speed first_dx first_wrap max_lap peak_speed min_y max_y x_at_exit x_before_result",
    "motion":"case level frame elapsed delta slot x y speed lap flags lights event",
    "keys":"case first_frame last_frame first_elapsed last_elapsed raw_scan",
    "frames":"case png scene frame palette_sum indexed_sha256 rgb_sha256",
}
def fields(state):
    return struct.unpack_from("<4i",state,199)

def dispatch(key,ch,reads,t):
    levels=("02","03","13","02") if key=="cycle02" else (key[-2:],)
    seq=FULL[:] if key.startswith("boot") else []
    seq+=[(1,START),(13,ROLL)]*len(levels)+[(1,START)]
    require(len(ch)==len(seq)*2,(key,len(ch)))
    duration=0
    count=0
    for i,(stage,name) in enumerate(seq):
        start,end=ch[2*i:2*i+2]
        next_stage=seq[i+1][0] if i+1<len(seq) else 13 if key=="cycle02" else 12
        require(start[:3]==(0,stage,65535) and end[:3]==(1,next_stage,0) and
                start[4]==end[4]==name,(key,i,start[:5],end[:5]))
        if name==START:
            require(fields(end[5])[1:3]==(5,-2),(key,"menu choice"))
        if name==ROLL:
            lv=levels[count]
            code=(int(lv[0])<<8)+int(lv[1])
            for ev,result in ((start,5),(end,1)):
                require(fields(ev[5])==(~code,result,-2,0x12345678),(key,fields(ev[5])))
            require(end[5]==ch[2*i+2][5],(key,"returned state"))
            ticks=(end[3]-start[3])%0x1800b0
            duration+=ticks
            t["routes"].append((key,count+1,lv,LEVELS.index(lv),~code,"LEVEL"+lv+".MAP",
                                "TRACK"+TRACK[lv]+".WAV",ticks,round(ticks/18.2065,2),1,"yes"))
            count+=1
    assets=[f for f in reads if f.endswith(".MAP") or f.endswith(".WAV")]
    expect=["wrf/MUSIC/TRACK19.WAV"] if key.startswith("boot") else []
    for lv in levels:expect.extend([f"wrf/MAP/LEVEL{lv}.MAP",f"wrf/MUSIC/TRACK{TRACK[lv]}.WAV"])
    require(assets==expect,(key,assets))
    for i,(op,stage,rc,tick,name,state) in enumerate(ch):
        circuit,result,_,marker=fields(state)
        t["events"].append((key,i+1,"return" if op else "exec",stage,rc,tick,name,circuit,result,hex(marker),digest(state)))
    return "+".join(levels),duration

def menu(key,visit,rows,t):
    sel={"up":3,"down":1,"bootdown":1,"bootesc":1}.get(key[:-2],0) if visit==1 else 0
    moved=next((r[0]for r in rows if r[3]),0)
    require(bool(sel)==bool(moved),(key,"movement",moved))
    timeout=moved+700
    require(len(rows)==timeout+26,(key,visit,len(rows),timeout))
    for tick,r in enumerate(rows,1):
        offset=tick-timeout
        remaining=700-(tick-(moved if tick>=moved else 0))%700
        selection=sel if tick>=moved else 0
        fade=1 if tick<=15 else 2 if 9<=offset<=24 else 0
        leaving=int(offset>=0)
        delay=max(0,min(10,9-offset))
        step=0 if offset<9 else 1 if offset<=24 else 2
        expected=(tick,remaining,1,selection,fade,leaving,5*leaving,delay,step)
        require(r[:9]==expected,(key,visit,tick,r[:9],expected))
        require(r[9]==(5 if offset==26 else 1),(key,tick,r[9]))
    require(rows[-1][9:11]==(5,-2),key)
    t["menu"].append((key,visit,len(rows),sel,moved or "-",timeout,timeout+9,timeout+25,5,rows[-1][1]))

def motion(key,rows,t):
    lv=key[-2:];mode=key[:-2]
    length=((MAP_BYTES[lv]-2)//14)*64
    cold=mode in ("boot","idle")
    initial=0 if cold else 0xc8 if mode=="up" else 0xd0 if mode in ("bootesc","bootdown","down") else 0x9c
    require(rows and rows[0][5]==initial,(key,"initial scan",rows[0][5]))
    stop=next((i for i,r in enumerate(rows) if r[13]),None)
    require(stop is not None and stop<len(rows)-1,(key,"exit flag"))
    require(stop==next((i for i,r in enumerate(rows) if r[5]<128 or r[2]>=3500),None),(key,"exit gate"))
    if cold:require(stop==0,key)
    elif mode in BUTTON:
        require(rows[stop][5]==BUTTON[mode] and rows[stop][2]<3500 and
                rows[-1][5]==BUTTON[mode]+128,(key,"keypress"))
    else:require(3500<=rows[stop][2]<=3505,(key,"timer",rows[stop][:6]))
    elapsed=0
    for i,r in enumerate(rows):
        elapsed+=r[1]
        require(r[0]==i and 1<=r[1]<=6 and r[4]==r[5] and r[6]==r[8]==r[10]==0,(key,i,"input"))
        require((r[2]==0 if not i else abs(r[2]-elapsed)<=1) and (not i or r[2]>rows[i-1][2]),(key,i,"clock"))
        require(r[13]==(1 if i==len(rows)-1 else 2 if i>=stop else 0) and r[14]==int(i>=stop),(key,i,"state"))
        require(r[7]==(rows[i-1][7]+r[1] if i>stop else 0),(key,i,"fade"))
    require(rows[-2][7]<100<=rows[-1][7],key)
    for scan,group in itertools.groupby(rows,lambda r:r[5]):
        x=list(group)
        t["keys"].append((key,x[0][0],x[-1][0],x[0][2],x[-1][2],hex(scan)))
    # Result preparation reuses the position and lap fields on the last flip.
    active=rows[:-1]
    first_motion=None
    for slot,j in enumerate(range(16,144,16)):
        car=[r[j:j+16] for r in active]
        x0=length-1000+slot*64
        require((car[0][0],car[0][2],car[0][3],car[0][15])==(x0,0,128 if slot%2==0 else -129,0),
                (key,slot,"grid",car[0][:4]))
        first=next((i for i,r in enumerate(car) if r[2]>0),None)
        move=next((i for i,r in enumerate(car) if r[0]!=x0),None)
        if slot==0:first_motion=first
        if cold:require(first is None and move is None,(key,slot,"stationary"))
        else:
            require(first and first<=move<=stop and rows[first][3]<=0,(key,slot,"start",first,move))
            if not slot:require(rows[first-1][3]>0,(key,"lights",first))
        wrap=[]
        for i,(prev,now) in enumerate(zip(car,car[1:]),1):
            jump=now[15]-prev[15]
            require(jump in (0,1) and 0<=now[0]<length and 0<=now[0]-prev[0]+jump*length<128,
                    (key,slot,i,"distance",prev[0],now[0],jump))
            if jump:wrap.append(i)
        if not cold:require(wrap,(key,slot,"wrap"))
        require(rows[-1][j+15]==0,(key,"result reset"))
        t["cars"].append((key,lv,slot,x0,car[0][3],first or "-",move or "-",wrap[0] if wrap else "-",
                          car[-1][15],max(r[2] for r in car),min(r[3] for r in car),max(r[3] for r in car),
                          car[stop][0],car[-1][0]))
        for i,r in enumerate(car):
            labels=[]
            for value,name in [(0,"grid"),(first,"speed"),(move,"advance"),(stop,"exit"),(len(car)-1,"last")]:
                if i==value:labels.append(name)
            if i in wrap:labels.append("wrap")
            if i%120==0 or labels:
                t["motion"].append((key,lv,i,rows[i][2],rows[i][1],slot,r[0],r[3],r[2],r[15],
                                    hex(r[9]&0xffffffff),rows[i][3],"+".join(labels) or "sample"))
    return first_motion,stop

def pictures(key,d,r,rows,stop,t):
    names=set()
    if rows:
        names={"m0","m1","n0","n1"}
        recorded_exit=False
        for i in range(len(rows)):
            if i in (0,1,10,32,80,120,200):pass
            elif i>=stop and not recorded_exit:recorded_exit=True
            elif i%240:continue
            names.add(f"d{i:05d}")
    require(names==set(r["frames"])=={f.stem for f in d.glob("*.png")},(key,"pictures"))
    for tag in sorted(names):
        meta=r["frames"][tag]
        check_image(d,tag,meta)
        vga=raw(d,tag.upper()+".VGA")
        if tag[0]=="d":scene,frame="ROLLING",int(tag[1:])
        else:scene,frame=("START" if tag[0]=="m" else "RETURN"),(80 if tag[1]=="0" else 680)
        if tag=="n0":require(vga==raw(HERE/"recorded/idle02","N0.VGA"),(key,"menu VGA"))
        t["frames"].append((key,meta["file"],scene,frame,sum(vga[64000:]),meta["indexed_sha256"],meta["rgb_sha256"]))

def audit(root,key,t):
    d=root/"recorded"/key
    patch=read((d if root==HERE else root/"builds"/key)/"patch.json")
    require(patch==read(HERE/"recorded"/key/"patch.json"),(key,"patch"))
    for exe,sha in REF.items():require(patch[exe]["reference"]==sha,(key,exe))
    r=read(d/"report.json")
    require(r["status"]==0 and not r["illegal"] and r["dosbox"]==prof.DOS and r["mode"]==key,key)
    require(r["settings"]==read(HERE/"recorded/idle02/report.json")["settings"] and r["cycles"]==41000,key)
    check_files(d,r)
    require(raw(d,"PLAY.BAT")==schedule(key) and raw(d,"STATUS.TXT").strip()==b"0",key)
    require(all(digest(raw(d,n))==prof.BASE for n in ("BEFORE.CFG","AFTER.CFG")),key)
    require(CFG in r["reads"] and "WorldRal/"+ROLL in r["reads"],(key,"reads"))
    ch=events(raw(d,"HANDOFF.BIN"))
    levels,ticks=dispatch(key,ch,r["reads"],t)
    measured=not key.startswith(("stock","type","bootstock","cycle"))
    for exe in (START,ROLL):
        require((patch[exe]["experiment"]!=REF[exe])==measured,(key,exe))
    mode=key[:-2]
    title="boot" if key.startswith("boot") else "menu"
    cmd=schedule(key).split(b"\r\n")[0].decode()
    cmd=cmd if cmd.startswith("autotype") else "none"
    kind="zero-scan" if mode in ("boot","idle","stock","cycle") else "key" if mode in BUTTON or mode=="typeesc" else "timer"
    rows=[]
    stop=None
    metrics=["-"]*7
    require(all((n in r["sha256"])==measured for n in ("DEMO.OUT","NEXT.OUT","MENU.OUT")),key)
    if not measured:
        require(all(60<=(b[3]-a[3])%0x1800b0<=66 for a,b in zip(ch[::2],ch[1::2]) if a[4]==ROLL) if kind=="zero-scan" else
                (965<=ticks<=980 if kind=="timer" else 235<=ticks<=275),(key,"control duration",ticks))
    if measured:
        before=list(MENU.iter_unpack(raw(d,"MENU.OUT")))
        after=list(MENU.iter_unpack(raw(d,"NEXT.OUT")))
        menu(key,1,before,t)
        menu(key,2,after,t)
        rows=list(DEMO.iter_unpack(raw(d,"DEMO.OUT")))
        first,stop=motion(key,rows,t)
        metrics=[len(before),len(rows),first or "-",stop,rows[stop][2],rows[-1][7],len(after)]
    pictures(key,d,r,rows,stop,t)
    t["summary"].append((key,levels,title,cmd,"trace" if measured else "control",kind,ticks,round(ticks/18.2065,2),*metrics,"not-run"))
    return ticks

def whole(root,out):
    t={k:[] for k in FIELDS}
    times={k:audit(root,k,t) for k in CASES}
    for lv in LEVELS:
        for base,measured in (("type","live"),("stock","idle")):
            require(abs(times[base+lv]-times[measured+lv])<=5,(base,lv,"control"))
    require(abs(times["bootstock02"]-times["bootdown02"])<=5,"boot control")
    require(abs(times["typeesc02"]-times["esc02"])<=18,"timed key")
    out.mkdir(exist_ok=True)
    for k,rows in t.items():write(out,k,FIELDS[k].split(),rows)
    print(len(CASES),"cases,",len(t["routes"]),"demo returns,",len(t["menu"])//2,"instrumented,",
          sum(r[9] for r in t["summary"] if r[9]!="-"),"demo frames,",len(t["frames"]),"VGA snapshots")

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
