"""Check the captured DOS bytes, rebuild the catalog, or check an independent replay."""
import argparse
import struct
import tempfile
from pathlib import Path
from collections import Counter, defaultdict

from grid_runs import HERE, race, digest, require
from queue_runs import MODES, PHOTOS, program, obs
from pool_runs import power, GROUPS, make
import check as lap
from verify import ROW, Frame, car, check_frame, handoff, check_image, START_SHA, raw, read

GATE=struct.Struct("<44i")
COLUMNS={
    "grids":"route frames place ai_samples ai_items human_items ai_positive_cd max_prefix queues images dosbox native",
    "natural":"route queued gap slot prior_delay prior_pending reset_delay index item issued old_timer timer used prefix_before prefix_after shield_before shield_after photo",
    "live":"case frames step0_frame requests first_end second_start air_vehicles shield_step5 shield_step101 images dosbox native",
    "steps":"case step frame delta slot request item cooldown air_bits boost reverse shield owner ticks photo",
    "capacity":"case group row input_objects selector cooldown added_types active terminators canary held boost shield owner ticks bursts dosbox native",
    "excluded":"route guest_status illegal_reads illegal_writes missing_trace"
}


def fmt(values):
    return " ".join(map(str,values)) or "-"


def grid_case(folder,state,tables,out):
    name=folder.name
    report=lap.load_run(folder)
    expected=bytearray(state)
    for off,val in [(199,int(name[0])*256+int(name[1])),(207,1)]:
        struct.pack_into("<I",expected,off,~val&0xffffffff)
    require(raw(folder,"STATE.BIN")==expected and not report["prepared"] and
            report["cycles"]==int(name.split("-")[1]) and report["option"]==1,name)
    data=raw(folder,"RACE.OUT")
    base,end,count=struct.unpack_from("<3I",data)
    rows=list(lap.RACE.iter_unpack(data[12:]))
    gates=list(GATE.iter_unpack(raw(folder,"GATE.OUT")))
    require(0<end<count==len(rows)==len(gates) and rows[-1][6]==1,name)
    human=lap.transfer(folder,name,base,rows,[],[])
    require(human[0]==rows[-1][7]+1,(name,"place"))
    requests=set()
    seen=set()
    queued=0
    items=Counter()
    human=set()
    positive=0
    for i,(r,g) in enumerate(zip(rows,gates)):
        require(i==r[0]==g[0] and 0<=g[8]<=256,(name,i))
        items.update(g[17::4])
        human.add(g[13])
        positive+=sum(v>0 for v in g[16::4])
        requests.update((i,k) for k in range(1,8) if r[20+10*k]&65536)
        if g[4]!=35:
            continue
        queued+=1
        slot,rem=divmod(g[5],328)
        require(i and not rem and 1<=slot<=7 and g[1]>0 and g[2]==0,(name,i,"target"))
        prev=rows[i-1]
        gap=(prev[15+slot*10]-prev[15])*prev[4]+prev[13+slot*10]-prev[13]
        idx,item=g[3],g[6]
        require(128<=gap<=640 and 0<=idx<19 and tables["near" if gap<256 else "far"][idx]==item,
                (name,i,gap,idx,item))
        j=i
        while gates[j][4]>=0:
            require(gates[j][5:7]==g[5:7] and not rows[j][20+10*slot]&65536,(name,j))
            j+=1
            require(gates[j][4]==gates[j-1][4]-rows[j][1],(name,j,"timer"))
        seen.add((j,slot))
        a,b=gates[j:j+2]
        require(a[13+4*slot]==item and b[13+4*slot]==-1 and not rows[j+1][20+10*slot]&65536,(name,j))
        sh1,sh2=(struct.unpack("<h",struct.pack("<H",x[15+4*slot]&65535))[0] for x in (a,b))
        if item==5:
            require(sh2==sh1+700-rows[j+1][1],(name,j,"shield"))
        else:
            require(item in (0,3) and b[8]==a[8]+1,(name,j,"spawn"))
        photo=f"cue{queued}" if queued<=9 else ""
        require(not photo or photo in report["frames"],name)
        out["natural"].append([name,i,gap,slot,*gates[i-1][1:3],g[1],idx,item,j,gates[j-1][4],a[4],j+1,a[8],b[8],sh1,sh2,photo])
    require(requests==seen,(name,"unmatched requests"))
    out["grids"].append([name,count,rows[-1][7]+1,count*7,fmt(sorted(set(items)-{-1})),fmt(sorted(human-{-1})),
                        positive,max(x[8] for x in gates),queued,len(report["frames"]),"PASS","UNTESTED"])


def pool_cases(folder,state,out):
    patch=read(folder/"patch.json")
    require(patch["reference"]==power.ROAD_SHA256,folder)
    for group,cases in GROUPS.items():
        f=folder/group
        report=read(f/"report.json")
        lap.check_files(f,report)
        require(report["dosbox_exit"]==report["dos_child_exit"]==0 and not report["illegal_access"]
                and report["road_sha256"]==patch["road"] and raw(f,"STATE.BIN")==state
                and raw(f,"STATUS.TXT").strip()==b"0",f)
        data=raw(f,"POWERUP.OUT")
        size=power.RECORD_SIZE
        require(len(data)==size*len(cases) and raw(f,"POWERUP.IN")==b"".join(
            power.fixture(*make(*c)[1:4]) for c in cases),f)
        for i,(sel,n,cd) in enumerate(cases):
            key,_,_,pool,_=make(sel,n,cd)
            row=data[i*size:(i+1)*size]
            a=power.snapshot(row,1,pool)
            types=[] if cd else {0:[3],1:[4],3:[5],6:[3]*min(7,256-n)}.get(sel,[])
            active=n+len(types)
            ends=list(range(active,min(256,active+2)))
            require(a["canary"]==0xd00dfeed and a["terminators"]==ends and a["spawned"]==types and
                    a["unchanged"]==(not types) and a["burst_count"]==int(sel==6 and not cd),key)
            require(row[-8192:][:32*n]==b"".join(pool[:n]),(key,"retained objects"))
            require(a["selector"]==(sel if cd else -1) and a["flags"]==(0 if cd else 65536) and
                    a["boost"]==(450 if sel==2 and not cd else 0) and
                    a["protection"]==(700 if sel==5 and not cd else 0) and
                    (a["scheduled"],a["timer"])==((1,120) if sel==4 and not cd else (65535,0)),key)
            out["capacity"].append([key,group,i,n,sel,cd,fmt(types),active,fmt(ends),hex(a["canary"]),
                 a["selector"],a["boost"],a["protection"],a["scheduled"],a["timer"],a["burst_count"],"PASS","UNTESTED"])


def queue_case(folder,case,state,out):
    key=folder.name
    report=read(folder/"report.json")
    lap.check_files(folder,report)
    script=program(case)
    require(report["case"]==case and report["complete"] and not report["illegal"] and report["status"]==0
            and raw(folder,"STATUS.TXT").strip()==b"0" and script==raw(folder,"PLAN.BIN")
            and raw(folder,"STATE.BIN")==state,key)
    rows=[Frame(*r) for r in ROW.iter_unpack(raw(folder,"PAUSE.OUT"))]
    steps={}
    for i,r in enumerate(rows):
        require(i==r.frame,key)
        if i:
            check_frame(key,rows[i-1],r)
        if r.step>=0:
            require(r.step==len(steps) and r.command==struct.unpack_from("<H",script,8+2*r.step)[0],key)
            steps[r.step]=r
    require(handoff(folder,key,case,state,out,rows[-1])=="START" and steps[145].pause,key)
    photos=report["frames"]
    require(set(photos)=={k.lower() for k in PHOTOS.values()}|{"start"} and
            photos["start"]["rgb_sha256"]==START_SHA,key)
    for label,meta in photos.items():
        check_image(folder,label,meta)

    def c(t,k=1):
        return car(steps[t],k)

    def owner(t):
        return steps[t].effect&65535

    def flight(t,k):
        return c(t,k).flags>>25&3

    cd=case.startswith("cd")
    jump=not cd and case!="control"
    expected={}
    if jump:
        expected[1]=(1,4)
        if case!="single4":
            expected[2]=(1 if case=="owner4" else 2,7 if case=="busy7" else 4)
        if case in ("retry4","owner4"):
            expected[100]=expected[2]
    if cd:
        expected={1:(1,3),4:(1,5),100:(1,5)}
    events=[]
    for t in range(145):
        r=steps[t]
        targets=[k for k in range(1,8) if c(t,k).flags&65536]
        if t in expected:
            k,item=expected[t]
            origin=min(a for a,b in struct.iter_unpack("<2I",r.data[2624:2688]))
            require(targets==[k] and c(t,k).item==r.action==item and r.target==origin+328*k and
                    r.queue==-r.dt<0,(key,t,"delivery"))
            events.append(f"{t}/{k}/{item}")
        else:
            require(not targets,(key,t,targets))
        for k in (1,2):
            x=c(t,k)
            out["steps"].append([case,t,r.frame,r.dt,k,int(k in targets),x.item,x.cooldown,flight(t,k),
                     x.boost,x.reverse,x.shield,owner(t),r.effect>>16,PHOTOS.get(t,"").lower()])
    start=[t for t in range(1,145) if owner(t)!=65535 and owner(t-1)==65535]
    stop=[t for t in range(1,145) if owner(t)==65535 and owner(t-1)!=65535]
    airborne=[k for k in range(8) if flight(20,k)]
    require(start==([2,101] if case=="owner4" else [2] if jump else []) and
            airborne==([0,2,3,4,5,6,7] if jump else []),(key,start,airborne))
    if jump:
        require(stop and stop[0]<100 and all(owner(t)==65535 for t in range(stop[0],101)),key)
        for t0 in start:
            ticks=120
            for t in range(t0,145):
                ticks-=steps[t].dt
                require(steps[t].effect>>16==ticks and owner(t)==(1 if ticks>0 else 65535),(key,t,ticks))
                if ticks<=0:
                    break
        slot=1 if case=="owner4" else 2
        held=4 if case in ("busy4","retry4","owner4") else -1
        require(all(c(t,slot).item==held for t in range(3,100)),key)
        require(c(101,slot).item==(-1 if case=="owner4" else held),key)
        if case=="busy7":
            require(c(3,2).item==-1 and c(3,2).boost==c(3,2).shield==c(3,2).reverse==-1,key)
        if case=="owner4":
            require(not flight(3,1) and not flight(101,1),key)
        if case=="retry4":
            require(flight(100,2) and flight(101,2),key)
    if cd:
        # cd0 uses the unmodified AI default (-1). cd1 and cd48 are explicitly cleared to 0.
        blocked=case!="cd0"
        initial=int(case[2:]) if blocked else -1
        require(all(c(t).cooldown==(initial if t<8 or not blocked else 0) for t in range(1,102)),key)
        require(all(c(t).item==(3 if blocked else -1) for t in (2,3)) and
                all(c(t).item==(5 if blocked else -1) for t in range(5,100)) and c(101).item==-1,key)
        for t in range(5,102):
            shield=c(t-1).shield
            if t==101 or (t==5 and not blocked):
                shield+=700
            if shield>0:
                shield-=steps[t].dt
            require(c(t).shield==shield,(key,t,"shield",shield,c(t).shield))
    out["live"].append([case,len(rows),steps[0].frame,fmt(events),stop[0] if stop else "",
        start[1] if len(start)>1 else "",len(airborne),c(5).shield,c(101).shield,len(photos),"PASS","UNTESTED"])


def check_pilot(root):
    # Only the input, log, status, full vehicle trace and original manifest are archived for the pilot.
    for case in MODES[:-1]:
        f=root/"pilot"/("00-"+case)
        r=read(f/"report.json")
        for key in ("PAUSE.OUT","PLAN.BIN","STATUS.TXT","dosbox.log"):
            require(digest(raw(f,key))==r["sha256"][key],(case,key))
        require(r["complete"] and raw(f,"PLAN.BIN")==program(case),case)
        def signature(folder):
            steps={r.step:r for r in (Frame(*t) for t in ROW.iter_unpack(raw(folder,"PAUSE.OUT")))}
            return [(steps[t].effect&65535,x.item,x.cooldown,bool(x.flags&65536),x.shield>0)
                    for t in (1,2,3,4,5,8,100,101) for x in [car(steps[t],1),car(steps[t],2)]]
        require(signature(f)==signature(root/"recorded"/f.name),(case,"pilot vs repeat"))


def validate(root,fresh):
    state=race.inputs()[2]
    tables=read(HERE.parent/"2026-12-15-road-ai-coverage/origin/tables.json")
    require(tables["sha256"]==power.ROAD_SHA256 and set(tables["bonus"])=={0,1,2,5,6} and
            set(tables["near"])=={0,3,5} and set(tables["far"])=={0,3},"source tables")
    out=defaultdict(list)
    for f in sorted(root.glob("grids/??-*")):
        grid_case(f,state,tables,out)
    require(out["grids"],"no completed races")
    for f in sorted(root.glob("diagnostics/??-*")):
        report=read(f/"report.json")
        require(not report["complete"] and report["illegal"],f)
        for name,sha in report["sha256"].items():
            require(digest(raw(f,name))==sha,(f,name))
        log=raw(f,"dosbox.log")
        out["excluded"].append([f.name,raw(f,"STATUS.TXT").strip().decode(),log.count(b"Illegal read"),
                                  log.count(b"Illegal write"),int("RACE.OUT" not in report["sha256"])])
    manifest=read(root/"recorded/patch.json")
    require({k:manifest[k]["reference"] for k in obs.HASHES}==obs.HASHES,"queue version")
    for case in MODES:
        queue_case(root/"recorded"/("00-"+case),case,state,out)
    pool_cases(root/"pool",state,out)
    if not fresh or (root/"pilot").is_dir():
        check_pilot(root)
    if not fresh:
        require(len(out["grids"])==11 and len(out["natural"])==2 and len(out["excluded"])==3,"archive counts")
        require(sum(r[1] for r in out["grids"])==83488 and all(r[6]==0 and r[7]<256 for r in out["grids"]),
                "observed limits")
    with tempfile.TemporaryDirectory() as tmp:
        dest=root if fresh else Path(tmp)
        for name,columns in COLUMNS.items():
            lap.write(dest,name,columns.split(),out[name])
            if not fresh:
                require((dest/(name+".csv")).read_bytes()==(root/(name+".csv")).read_bytes(),name)
    print("PASS", {k:len(out[k]) for k in COLUMNS},"race frames",sum(r[1] for r in out["grids"]),
          "live frames",sum(r[1] for r in out["live"]),"images",sum(r[-3] for k in ("grids","live") for r in out[k]))


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fresh",type=Path,help="verify replay and write new tables here")
    args=parser.parse_args()
    validate(args.fresh or HERE,bool(args.fresh))
