"""Decode complete DOSBox frames and check keyboard decisions, frozen state and destination."""
from collections import namedtuple
from pathlib import Path
import argparse
import csv
import gzip
import json
import struct
import tempfile

from observe import HERE, HASHES, all_pairs, ESC, UP, DOWN, ENTER, USE, plan, require, digest, inputs
from verify_grid import check_image
from scoreboard import verify_scores

Frame=namedtuple("Frame","frame step command lights delta paused selected clock dt pause row latch waiting quit "
                 "suspended status fade elapsed countdown updated buttons queue target action delay pending index "
                 "effect moving random hud camera data")
ROW=struct.Struct("<32i2816s")
START_SHA="7e668872a9118bd8bca42cdd1c5c130a3862b6ca2cf68f7d47fcfe7478076808"
Car=namedtuple("Car","x speed lateral height lap flags total ticks rank cooldown item boost reverse shield")
COLUMNS={
    "cases":"id course case prepared cycles frames first_pause paused_frames releases exit_frame destination dosbox native",
    "events":"id frame step keys event pause row waiting quit status elapsed delta player_x time lap_time ai1_x item boost shield cooldown queue ai1_item ai1_boost",
    "cars":"id frame event slot "+" ".join(Car._fields),
    "handoff":"id destination bytes transition stages road_sha256 receiver_sha256 not_ranked dosbox native",
    "images":"id name scene frame expected rgb_sha256",
    "visual":"id kind old_frame frame old_photo photo changed_pixels palette_bytes x0 y0 x1 y1",
    "scores":"id place player ticks best expected visible dosbox"
}


def read(path):
    return json.loads(path.read_text())


def raw(path,key):
    return gzip.decompress((path/(key+".gz")).read_bytes())


def car(r,slot):
    def field(offset,fmt="i"):
        return struct.unpack_from("<"+fmt,r.data,slot*328+offset)[0]
    return Car(field(0x24),field(0x2c),field(0x44),field(0x60),field(0xa2,"H"),field(0xcc,"I"),
               field(0xd4),field(0xd8),field(0xe4),field(0x10c),field(0x114),
               field(0x118,"h"),field(0x11a,"h"),field(0x11c,"h"))


def check_frame(key,old,r):
    where=(key,r.frame)
    require(r.paused==old.pause and r.selected==old.row,(where,"menu input"))
    paused,selected,latch,waiting,quit_flag,muted,status=old[9:16]
    keys=r.command & 255
    if paused and waiting and not keys&ENTER:
        waiting=paused=0
    expected_delta=1 if muted!=paused else r.delta
    muted=paused
    if not paused:
        if keys&ESC and r.lights<=-70 and not status:
            paused=1
            selected=latch=0
    elif keys&ENTER and not quit_flag:
        if selected==2:
            quit_flag=1
            status=2
            require(r.fade==200,(where,"quit fade"))
        else:
            waiting=1
            if selected==1:
                status=2
    elif not keys&(UP|DOWN):
        latch=0
    elif not latch:
        selected=(selected+(-1 if keys&UP else 1))%3
        latch=1
    expected=(expected_delta,paused,selected,latch,waiting,quit_flag,muted,status)
    require(r[8:16]==expected,(where,"decision",r[8:16],expected))
    require(r.updated==1-paused,(where,"vehicle update"))
    if paused:
        require(old.data==r.data,(where,"car or ranking changed"))
        require(old[21:31]==r[21:31] and r.countdown==r.lights,(where,"timer or AI state changed"))
        if old.pause:
            require(old.elapsed==r.clock==r.elapsed,(where,"paused clock"))
    if old.pause and not paused:
        require(r.dt==1 and r.elapsed>=old.elapsed and car(r,0).total==car(old,0).total+1
                and car(r,0).ticks==car(old,0).ticks+1,(where,"resume clock"))
        require(all(car(r,s)!=car(old,s) for s in range(8)),(where,"cars did not restart"))
    if old.status:
        require(r.fade==old.fade+r.delta and r.fade<280,(where,"fade progression"))


def specific(key,case,steps,rows):
    def player(t):
        return car(steps[t],0)
    if case=="early":
        require(any(r.lights>0 and r.command==ESC and not r.pause for r in rows)
                and steps[0].lights<=-70 and steps[0].pause,key)
    if case.startswith("minus"):
        require(steps[0].lights==-int(case[5:]) and steps[0].pause==(case!="minus69"),key)
    if case=="long":
        require(all(steps[i].pause for i in range(4,305)) and not steps[305].pause,key)
    if case=="navigation":
        require([steps[i].row for i in (9,13,15,19,24,29,35,40,47)]==[2,2,0,1,2,0,2,0,0]
                and steps[47].pause,key)
    if case=="twice":
        require(steps[36].pause and not steps[36].waiting and not steps[49].pause,key)
    if case=="bounce":
        require(steps[14].waiting and steps[15].pause and not steps[15].waiting and not steps[29].pause,key)
    if case=="lose":
        require(steps[20].status==2 and not steps[20].quit and steps[20].waiting
                and not steps[30].pause and steps[30].updated,key)
    if case in ("boost","shield"):
        effect="boost" if case=="boost" else "shield"
        remaining=getattr(player(4),effect)
        require(remaining>0 and player(4).item==-1 and getattr(player(55),effect)==remaining-1,key)
    if case=="held":
        require(player(4).item==player(55).item==2 and player(64).item==-1 and player(64).boost>0,key)
    if case=="pickup":
        require(player(4).item>=0 and player(4).item==player(55).item
                and any(car(r,0).item==-1 for r in rows if r.step<0),key)
    if case=="queued":
        require(steps[4].queue>0 and player(4).cooldown>0 and steps[55].queue==steps[4].queue-1
                and player(55).cooldown==player(4).cooldown-1,key)
        sent=next(t for t in range(55,77) if steps[t].queue<0)
        require(car(steps[sent],1).item==2 and car(steps[sent+1],1).boost>0,key)


def handoff(f,key,case,state,tables,last):
    road=raw(f,"ROAD.OUT")
    stages=raw(f,"STAGES.OUT")
    prior=raw(f,"PRIOR.BIN")
    require(len(road)==len(prior)==219 and road==raw(f,"RALLY.OUT"),(key,"readback"))
    if case=="lose":
        dest="GOV"
        require(stages==bytes.fromhex("00000b000006000004"),key)
        require(road==raw(f,"HISORT.IN") and road[192:203]==state[192:203] and road[207:]==state[207:],key)
        control=bytearray(road)
        struct.pack_into("<I",control,203,0)
        received=raw(f,"GOV.IN")
        require(received==raw(f,"AFTER.OUT")==raw(f,"HISORT.OUT")==control,(key,"GOV"))
        records=list(struct.iter_unpack("<6I",received[:192]))
        require(all(c[4]==0 for c in records) and sum(c[1]&1 for c in records)==1,key)
        ranks=[addr for addr,_ in struct.iter_unpack("<II",last.data[2624:2688])]
        aux={addr:v for addr,v,_,_ in struct.iter_unpack("<4I",last.data[2688:])}
        base=min(ranks)
        require(set(aux)==set(ranks)=={base+328*s for s in range(8)},key)
        for pos,addr in enumerate(ranks):
            offset=addr-base
            c=car(last,offset//328)
            kind=struct.unpack_from("<H",last.data,offset+0xb6)[0]
            best=struct.unpack_from("<I",last.data,offset+0xe0)[0]
            keep=struct.unpack_from("<I",prior,pos*24+12)[0]
            require(c.rank==-1 and records[pos]==(kind,c.flags,aux[addr],keep,0,best),(key,pos,"lose order"))
        verify_scores(f,key,records,tables["scores"])
    else:
        dest="START"
        require(stages==bytes.fromhex("000001000001"),key)
        expected=bytearray(prior)
        struct.pack_into("<3I",expected,203,1,0xfffffffe,0x12345678)
        require(road==expected,(key,"quit block"))
        received=raw(f,"RALLY.OUT")
        if case=="quit":
            require(received==(HERE.parent/"2026-12-06-road-quit-dosbox/repeat-road.out").read_bytes(),key)
    transition=struct.unpack_from("<I",road,203)[0]
    require(transition==(6 if case=="lose" else 1),key)
    tables["handoff"].append([key,dest,219,transition,stages.hex(),digest(road),digest(received),
                              8 if case=="lose" else "","PASS","UNTESTED"])
    return dest


def images(f,key,report,photos,dest,tables):
    wanted={**photos,dest.lower():80}
    require(wanted.keys()==report["frames"].keys(),(key,"images"))
    for name,i in wanted.items():
        meta=report["frames"][name]
        check_image(f,name,meta)
        scene=dest if name==dest.lower() else "ROAD"
        label={"p":0,"h":0,"d":0,"s":0,"l":1,"u":2,"q":2}.get(name)
        if label is not None:
            pixels=raw(f,name.upper()+".VGA")
            y=96+16*label
            for dy,width in enumerate((2,4,6,6,4,2)):
                at=(y-3+dy)*320+124-width//2
                require(pixels[at:at+width]==bytes([244]+[245]*(width-2)+[244]),(key,name,"cursor"))
        if scene=="START":
            require(meta["rgb_sha256"]==START_SHA,(key,"START menu"))
        expected=["CONTINUE","LOSE","QUIT"][label] if label is not None else ""
        tables["images"].append([key,name,scene,i,expected,meta["rgb_sha256"]])
    if "h" in photos:
        def compare(kind,a,b):
            left,right=(raw(f,name.upper()+".VGA") for name in (a,b))
            changed=[j for j in range(64000) if left[j]!=right[j]]
            palette=sum(x!=y for x,y in zip(left[64000:],right[64000:],strict=True))
            bounds=[""]*4
            if changed:
                xs=[j%320 for j in changed]
                bounds=[min(xs),changed[0]//320,max(xs),changed[-1]//320]
            tables["visual"].append([key,kind,photos[a],photos[b],a,b,len(changed),palette,*bounds])
        compare("pair","p","h")
        if report["case"]=="visual":
            seq=[n for n in photos if photos["a"]<=photos[n]<=photos["h"]]
            require(len(seq)==22,key)
            for a,b in zip(seq,seq[1:]):
                compare("step",a,b)


def verify_case(f,state,tables):
    report=read(f/"report.json")
    case=report["case"]
    n=report["course"]
    key=f.name
    require(key==n+"-"+case and report["complete"] and not report["illegal"] and report["status"]==0,key)
    for name,sha in report["sha256"].items():
        require(digest(raw(f,name))==sha,(key,name))
    log=raw(f,"dosbox.log")
    require(b"Illegal read" not in log and b"Illegal write" not in log and raw(f,"STATUS.TXT").strip()==b"0",key)
    start=bytearray(state)
    struct.pack_into("<I",start,199,~(int(n[0])*256+int(n[1]))&0xffffffff)
    require(start==raw(f,"STATE.BIN"),key)
    script=plan(case)
    require(script==raw(f,"PLAN.BIN"),key)
    rows=[Frame(*values) for values in ROW.iter_unpack(raw(f,"PAUSE.OUT"))]
    require(rows and rows[0].step==-1 and rows[0].lights==210 and not rows[0].pause and
            all(car(rows[0],i).lap==0 and car(rows[0],i).speed==0 for i in range(8)),key)
    steps={}
    photos={}
    releases=[]
    for i,r in enumerate(rows):
        require(i==r.frame and r.step>=-1,(key,i))
        if r.step>=0:
            require(r.step==len(steps) and r.command==(struct.unpack_from("<H",script,8+2*r.step)[0] if r.step<512 else 0),(key,i,"input"))
            steps[r.step]=r
        else:
            require(r.command==(ESC if case=="early" and i and rows[i-1].camera<=0x20000 else 0),(key,i,"prelude"))
        if not i:
            continue
        old=rows[i-1]
        check_frame(key,old,r)
        event=[]
        if r.command>>8:
            name=chr(r.command>>8).lower()
            require(name not in photos,key)
            photos[name]=i
            event.append("photo-"+name)
        if r.pause and not old.pause:
            event.append("pause")
        if not r.pause and old.pause:
            event.append("lose-release" if r.status else "resume")
            releases.append(i)
        if r.row!=old.row:
            event.append("select")
        if r.waiting and not old.waiting:
            event.append("lose" if r.status else "confirm")
        if r.quit and not old.quit:
            event.append("quit")
        if r.step>=0 and (r.command&255)!=(old.command&255):
            event.append("keys")
        if r.step==-1 and r.command and (old.command==0 or rows[i+1].step==0):
            event.append("early-esc")
        if r.step>=0 and r.queue<0<=old.queue:
            event.append("ai-dispatch")
        if r.step>=0 and car(r,1).boost>0>=car(old,1).boost:
            event.append("ai-boost")
        if r.step>=0 and car(r,0).item!=car(old,0).item:
            event.append("item")
        if i==len(rows)-1:
            event.append("last")
        if event:
            p=car(r,0)
            ai=car(r,1)
            label="+".join(event)
            tables["events"].append([key,i,r.step,r.command&255,label,r.pause,r.row,r.waiting,r.quit,r.status,
                         r.elapsed,r.dt,p.x,p.total,p.ticks,ai.x,p.item,p.boost,p.shield,p.cooldown,r.queue,ai.item,ai.boost])
            if any(v in event for v in ("pause","resume","confirm","lose","lose-release","quit","ai-boost")):
                for slot in range(8):
                    tables["cars"].append([key,i,label,slot,*car(r,slot)])
    pauses=[r.frame for r in rows if not r.paused and r.pause]
    expected=0 if case in ("early","minus69","minus70","minus71","quit") else 2 if case=="twice" else 1
    require(len(releases)==expected and len(pauses)==expected+(case!="lose"),(key,"coverage"))
    require(rows[-1].status==2 and rows[-1].quit==(case!="lose") and 200<=rows[-1].fade<280,key)
    specific(key,case,steps,rows)
    dest=handoff(f,key,case,start,tables,rows[-1])
    images(f,key,report,photos,dest,tables)
    prepared=case in ("minus69","minus70","minus71","boost","shield","held","queued")
    tables["cases"].append([key,n,case,int(prepared),report["cycles"],len(rows),pauses[0],
                 sum(r.pause for r in rows),len(releases),next(r.frame for r in rows if r.status),dest,"PASS","UNTESTED"])


def verify(root,tables,full):
    manifest=read(root/"patch.json")
    require({k:manifest[k]["reference"] for k in HASHES}==HASHES,root)
    tracks,_,state=inputs()
    actual=set()
    for report in sorted(root.glob("*/report.json")):
        verify_case(report.parent,state,tables)
        actual.add(report.parent.name)
    require(actual,root)
    if full:
        expected={n+"-"+c for n,c in all_pairs(tracks)}
        require(actual==expected,expected^actual)
    print("PASS",len(actual),"cases",sum(c[5] for c in tables["cases"]),"frames",
          sum(c[7] for c in tables["cases"]),"paused",len(tables["images"]),"images",
          len(tables["scores"]),"GOV rows")


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--fresh",type=Path,help="observe.py output directory to verify")
    parser.add_argument("--all",action="store_true",help="require full coverage on a fresh replay")
    parser.add_argument("--write",action="store_true")
    args=parser.parse_args()
    require(__debug__,"enable assertions for PNG checks")
    tables={k:[] for k in COLUMNS}
    verify((args.fresh or HERE)/"recorded",tables,args.all or not args.fresh)
    if args.fresh:
        require(read(args.fresh/"recorded/patch.json")==read(HERE/"recorded/patch.json"),"patch manifest")
        return
    target=HERE/"catalog"
    if args.write:
        target.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for name,rows in tables.items():
            f=Path(tmp)/(name+".csv")
            cols=COLUMNS[name].split()
            with f.open("w") as stream:
                writer=csv.writer(stream,lineterminator="\n")
                writer.writerow(cols)
                for row in rows:
                    require(len(row)==len(cols),(name,row))
                    writer.writerow(row)
            if args.write:
                (target/f.name).write_bytes(f.read_bytes())
            require(f.read_bytes()==(target/f.name).read_bytes(),name)
    print("catalog PASS")


if __name__=="__main__":
    main()
