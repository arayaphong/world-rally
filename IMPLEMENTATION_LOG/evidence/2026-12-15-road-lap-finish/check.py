"""Verify recorded DOS race traces and generate the boundary, result and handoff tables."""
from run import HERE, HASHES, FILES, inputs, require, digest, grid
import edges
import csv
import gzip
import json
import struct
import tempfile
from pathlib import Path
from verify_grid import check_image
from scoreboard import verify_scores

RACE = struct.Struct("<92i")
CAR = struct.Struct("<6I")
GATE = struct.Struct("<7i")
EVENTS = "id slot event frame old_lap lap length prev_x raw_x x next_x delta prev_total total next_total prev_ticks ticks next_ticks prev_best best next_best rank0 next_rank0 writes final_notice best_notice status".split()
SUMMARY = "id course prepared option cycles frames length limit green start final_lap finish end_photo status finished player_place total best hisort_code gov_photo dosbox native".split()
TRANSFER = "id block_size road_sha256 hisort_sha256 road_transition hisort_code stages gov_entry changed_bytes dosbox native".split()
RESULTS = "id place slot type flags aux total best rank0 writes player".split()


def read(path):
    return json.loads(path.read_text())


def raw(folder, name):
    return gzip.decompress((folder/(name+".gz")).read_bytes())


def write(out, name, columns, rows):
    with (out/(name+".csv")).open("w") as stream:
        writer=csv.writer(stream,lineterminator="\n")
        writer.writerow(columns)
        for row in rows:
            require(len(columns)==len(row),(name,row))
            writer.writerow(row)


def check_files(folder, report):
    for name,sha in report["sha256"].items():
        require(digest(raw(folder,name))==sha,(folder,name))
    log=raw(folder,"dosbox.log")
    require(b"Illegal read" not in log and b"Illegal write" not in log,folder)


def check_fixtures(state, out):
    for kind, key in [("lap","LAPTEST"),("writer","RESULT")]:
        f=HERE/"fixtures"/kind
        r=read(f/"report.json")
        run=r["run"]
        require(run["dosbox_exit"]==run["dos_child_exit"]==0 and not run["illegal_access"] and
                r["reference"]==HASHES["ROAD.EXE"] and r["binary"]==run["road_sha256"],f)
        check_files(f,r)
        cases, data=edges.pack(kind)
        require(data==raw(f,key+".IN") and state==raw(f,"STATE.BIN") and r["count"]==len(cases),f)
        rows=edges.compare(kind,cases,raw(f,key+".OUT"))
        table=out/(kind+".csv")
        edges.table(kind,rows,table)
        require(table.read_bytes()==(f/"cases.csv").read_bytes(),f)
        table.unlink()
        print(kind,len(cases),"PASS")


def fields(row, slot):
    i=12+slot*10
    return row[i:i+10]


def gate_trace(folder, rows, mode, events, key):
    data=raw(folder,"GATE.OUT")
    seed,adjusted,count=struct.unpack_from("<iII",data)
    require(seed==next(r[0] for r in rows if r[2]<=0) and count==len(rows),key)
    gates=list(GATE.iter_unpack(data[12:]))
    require(len(gates)==count and adjusted=={4:2,5:1,6:1}.get(mode,0),key)
    for i,(frame,done,old,clock,before,player,status) in enumerate(gates):
        r=rows[i]
        require(i==frame and r[6]==before and done==sum(fields(r,s)[7]>=0 for s in range(8)),(key,i))
        expected=before
        if done>=3:
            if clock>=42000:
                expected=2
            if player:
                expected=1
        require(player==int(r[19]>=0) and expected==status,(key,i,"decision"))
        if i+1<count:
            require(rows[i+1][6]==status,(key,i,"next"))
        if old!=clock or before!=status or (i and done!=gates[i-1][1]):
            events.append([key,frame,done,old,clock,before,player,status])
    if mode==4:
        require(any(g[3]==41999 and g[1]==3 and g[6]==0 for g in gates) and
                any(g[3]==42000 and g[6]==2 for g in gates),key)
    if mode==6:
        require(any(g[3]==42000 and g[1]==2 and g[6]==0 for g in gates) and
                any(g[3]>42000 and g[1]==3 and g[6]==2 for g in gates),key)
    if mode==5:
        require(any(g[3]==42000 and g[5]==g[6]==1 and not g[4] for g in gates),key)
    return seed


def motion(rows, length, limit, mode, seed, key, events, *, crossings_expected=None):
    crosses=[]
    for i,r in enumerate(rows):
        require(r[0]==i and r[4:6]==(length,limit) and r[10]==255,(key,i,"course"))
        require(r[2]<=0 or not r[3],(key,i,"red light"))
        for slot in range(8):
            raw_x,x,speed,lap,total,ticks,best,place,flags,writes=fields(r,slot)
            if i==0:
                require((speed,lap,total,ticks,best,place,writes)==(0,0,0,0,0,-1,0),(key,slot,"grid"))
                continue
            prev=fields(rows[i-1],slot)
            old_lap=prev[3]
            if i==seed and (mode in (1,5) or mode in (2,3,7) and slot<3
                              or mode==8 and slot<4 or mode in (4,6) and 1<=slot<=3):
                old_lap=limit
            crossing=raw_x>=length
            require(lap==old_lap+crossing and x==raw_x-length*crossing,(key,i,slot,"wrap"))
            dt=r[1] if lap and (lap<=limit or r[6]==2) else 0
            require(total==prev[4]+dt and ticks==(0 if crossing else prev[5])+dt,(key,i,slot,"time"))
            best_after=prev[5] if crossing and lap!=1 and (not prev[6] or prev[5]<prev[6]) else prev[6]
            require(best==best_after,(key,i,slot,"best"))
            should_latch=lap>limit and r[6]!=2 and prev[7]==-1
            require(writes==prev[9]+should_latch and writes<=1 and
                    (0<=place<8 if should_latch else place==prev[7]),(key,i,slot,"rank"))
            if not crossing:
                continue
            event="start" if lap==1 else "final-lap" if lap==limit else "finish" if lap==limit+1 else "after-finish" if lap>limit+1 else "lap"
            later=fields(rows[i+1],slot) if i+1<len(rows) else [""]*10
            events.append([key,slot,event,i,old_lap,lap,length,prev[1],raw_x,x,later[1],r[1],
                           prev[4],total,later[4],prev[5],ticks,later[5],prev[6],best,later[6],
                           place,later[7],writes,r[9],r[8],r[6]])
            if slot==0:
                if lap==limit:
                    require(r[9]==140,(key,i,"final lap cue"))
                if best!=prev[6]:
                    require(r[8]==350,(key,i,"best lap cue"))
                crosses.append((lap,i))
    if not mode:
        expected = limit+1 if crossings_expected is None else crossings_expected
        require([k for k,i in crosses]==list(range(1,expected+1)),(key,crosses))
    return dict(crosses)


def transfer(folder, key, base, rows, results, transfers):
    road=raw(folder,"ROAD.OUT")
    hisort=raw(folder,"HISORT.OUT")
    require(len(road)==len(hisort)==219 and road==raw(folder,"RALLY.OUT")==raw(folder,"HISORT.IN")
            and hisort==raw(folder,"AFTER.OUT")==raw(folder,"GOV.IN"),(key,"handoff"))
    state=raw(folder,"STATE.BIN")
    require(road[192:203]==state[192:203] and road[207:]==state[207:] and
            all(road[j:j+4]==state[j:j+4] for j in range(12,192,24)) and
            struct.unpack_from("<I",road,203)[0]==6,(key,"control"))
    diff=[i for i,(a,b) in enumerate(zip(road,hisort)) if a!=b]
    require(diff==[203] and hisort[203] in range(4),(key,diff))
    stages=raw(folder,"STAGES.OUT")
    require(len(stages)==9 and stages[:8]==bytes((0,0,11,0,0,6,0,0)),(key,stages))
    transfers.append([key,219,digest(road),digest(hisort),6,hisort[203],"0>11>6","PASS","0xCB","PASS","UNTESTED"])
    cars=raw(folder,"CARS.OUT")
    require(len(cars)==2816,key)
    aux={addr:value for addr,value,_,_ in struct.iter_unpack("<4I",cars[2688:])}
    ranks=list(struct.iter_unpack("<2I",cars[2624:2688]))
    require(len(aux)==8 and set(aux)=={base+0x4f698+328*i for i in range(8)},(key,"aux"))
    require(set(aux)=={a for a,b in ranks},key)
    for pos,(addr,score) in enumerate(ranks):
        slot=(addr-base-0x4f698)//328
        at=slot*328
        car_type=struct.unpack_from("<H",cars,at+0xb6)[0]
        flags=struct.unpack_from("<I",cars,at+0xcc)[0]
        total=struct.unpack_from("<I",cars,at+0xd4)[0]
        best,rank=struct.unpack_from("<Ii",cars,at+0xe0)
        writes=fields(rows[-1],slot)[9]
        record=CAR.unpack_from(road,pos*24)
        require((record[0],record[1],record[2],record[4],record[5])==(car_type,flags,aux[addr],total,best),
                (key,slot,record))
        require(score==100-10*pos and rank==fields(rows[-1],slot)[7] and
                (rank==pos if writes else rank==-1 and total==0),(key,pos,slot,"order"))
        require(bool(flags&1)==(slot==0),(key,slot,"player"))
        results.append([key,pos+1,slot,car_type,hex(flags),aux[addr],total,best,rank,writes,int(slot==0)])
        if slot==0:
            human=(pos+1 if rank>=0 else "DNF",total,best,hisort[203])
            require(total==(rows[-1][16] if rank>=0 else 0) and best==rows[-1][18],(key,"time"))
    return human


def load_run(folder):
    r=read(folder/"report.json")
    patch=read(folder.parent/"patch.json")
    require({k:v["reference"] for k,v in patch.items()}==HASHES,folder)
    require(r["complete"] and not r["illegal"] and r["status"]==0 and r["course"]==folder.name,folder)
    check_files(folder,r)
    require(raw(folder,"STATUS.TXT").strip()==b"0",folder)
    for name,meta in r["frames"].items():
        check_image(folder,name,meta)
    return r


def run_tables(folders, out, fresh=False):
    tracks,_,state=inputs()
    summary,events,gates,results,transfers,photos,scores=[],[],[],[],[],[],[]
    for f in folders:
        n=f.name
        key=f.parent.name+"/"+n
        r=load_run(f)
        mode=r.get("prepared",0)
        option=r["option"]
        start=bytearray(state)
        struct.pack_into("<I",start,199,~(int(n[0])*256+int(n[1]))&0xffffffff)
        struct.pack_into("<I",start,207,~option&0xffffffff)
        require(raw(f,"STATE.BIN")==start and set(FILES)<=r["sha256"].keys(),key)
        trace=raw(f,"RACE.OUT")
        base,end,count=struct.unpack_from("<3I",trace)
        rows=list(RACE.iter_unpack(trace[12:]))
        require(len(rows)==count and 0<end<count,key)
        green=next(row[0] for row in rows if row[2]<=0)
        if mode:
            gate_trace(f,rows,mode,gates,key)
        length=len(tracks[n])*64
        limit=edges.limit(n,option)
        crosses=motion(rows,length,limit,mode,green,key,events)
        human=transfer(f,key,base,rows,results,transfers)
        finished=sum(fields(rows[-1],s)[9] for s in range(8))
        require(finished>=3 and rows[-1][6]==(2 if mode in (4,6) else 1) and
                (human[0]=="DNF")==(mode in (4,6)),key)
        if mode==2:
            require(human[0]==1 and any(g[0]==key and g[2]==1 and g[6]==1 and g[7]==0 for g in gates),key)
        if mode in (3,7,8):
            require(human[0]=={3:3,7:2,8:4}[mode],key)
        images=r["frames"]
        points={"lap0":0,"end":end}
        for i,row in enumerate(rows[1:],1):
            lap=row[15]
            if lap==rows[i-1][15]:
                continue
            points["lap"+str(lap)]=i
            if "pre1" in images:
                points["pre"+str(lap)]=i-1
                points["post"+str(lap)]=i+1
                dt=0
                for later in rows[i+1:]:
                    dt+=later[1]
                    if dt>=36:
                        points["hud"+str(lap)]=later[0]
                        break
        if "gov" in images:
            points["gov"]=80
            verify_scores(f,key,CAR.iter_unpack(raw(f,"GOV.IN")[:192]),scores)
        elif not fresh:
            replay=HERE/"gov"/("score"+n)/n
            load_run(replay)
            require(raw(replay,"STATE.BIN")==raw(replay,"GOV.IN")==raw(f,"GOV.IN")
                    and raw(replay,"STAGES.OUT")[:2]==b"\0\0",key)
            verify_scores(replay,key,CAR.iter_unpack(raw(f,"GOV.IN")[:192]),scores)
            photos.append([key,"gov","GOV replay flip",80,str((replay/"gov.png").relative_to(HERE)),
                           read(replay/"report.json")["frames"]["gov"]["rgb_sha256"]])
        require(points.keys()==images.keys(),(key,points,images.keys()))
        for name,frame in points.items():
            photos.append([key,name,"GOV flip" if name=="gov" else "ROAD frame",frame,
                           images[name]["file"],images[name]["rgb_sha256"]])
        summary.append([key,n,mode,option,r["cycles"],count,length,limit,green,crosses.get(1,""),
                        crosses.get(limit,""),crosses.get(limit+1,""),end,rows[-1][6],finished,*human,
                        int("gov" in images),"PASS","UNTESTED"])
    require(summary,"no runs")
    write(out,"summary",SUMMARY,summary)
    write(out,"crossings",EVENTS,events)
    write(out,"results",RESULTS,results)
    write(out,"scores","id place player ticks best expected visible dosbox".split(),scores)
    write(out,"handoffs",TRANSFER,transfers)
    write(out,"gate","id frame done old_elapsed decision_elapsed before player after".split(),gates)
    write(out,"images","id name counter index file rgb_sha256".split(),photos)
    print("runs",len(summary),"frames",sum(r[5] for r in summary),"crossings",len(events),
          "images",len(photos),"results",len(results),"PASS")
    if fresh:
        return
    require(len(scores)==len(results),"GOV count")
    for mode in (0,1):
        seen={r[1] for r in summary if r[2]==mode and r[3]==1}
        require(tracks.keys()==seen,(mode,"missing",tracks.keys()-seen))
        print("grid" if mode==0 else "prepared",len(seen),"courses PASS")
    require(set(range(9))=={r[2] for r in summary},"missing variant")


def main():
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument("--write",action="store_true")
    parser.add_argument("--fresh",type=Path,help="run.py output directory to verify instead of the archive")
    args=parser.parse_args()
    require(__debug__,"enable asserts to verify PNGs")
    with tempfile.TemporaryDirectory() as tmp:
        out=Path(tmp)
        if args.fresh:
            run_tables(sorted((args.fresh/"recorded").glob("??")),out,fresh=True)
            print((out/"summary.csv").read_text())
            return
        _,_,state=inputs()
        check_fixtures(state,out)
        root=HERE/"recorded"
        run_tables(sorted(root.glob("*/??")),out)
        target=HERE/"catalog"
        if args.write:
            target.mkdir(exist_ok=True)
        for table in sorted(out.iterdir()):
            dest=target/table.name
            if args.write:
                dest.write_bytes(table.read_bytes())
            require(dest.read_bytes()==table.read_bytes(),dest)
        print("catalog PASS")


if __name__=="__main__":
    main()
