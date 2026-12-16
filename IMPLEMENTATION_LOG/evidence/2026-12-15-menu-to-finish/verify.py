"""Verify evidence from one or more uninterrupted RALLY sessions without running any EXE."""
from pathlib import Path
from dataclasses import dataclass
import argparse, struct, tempfile
from drive import HERE,REF,START,INTRO,BOINK,BATCH,digest,require,race
from collect import FILES,MENUS,events,stage_bytes,menu_frame
import check as lap
from check import read,raw,write,check_image,verify_scores

EXES=[START,INTRO,BOINK,"ROAD.EXE","HISCORE/HISORT.EXE","GO/GOV.EXE"]
STAGES=[1,3,3,4,4,0,0,11,11,6,6]
ASSET_ORDER=["WorldRal/RALLY.EXE", "WorldRal/"+START,"WorldRal/"+INTRO,"wrf/MUSIC/TRACK12.WAV",
             "WorldRal/"+BOINK,"WorldRal/ROAD.EXE","wrf/MAP/LEVEL00.MAP","wrf/MUSIC/TRACK05.WAV",
             "WorldRal/HISCORE/HISORT.EXE","WorldRal/GO/GOV.EXE"]
DOS="95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24"
COLUMNS={
    "route":"id sequence event exe stage status bios_tick bytes name cup course transition option sha256",
    "summary":"id course name driver cycles frames green start lap2 lap3 lap4 finish last_photo finished place total best hisort dosbox native",
    "splits":"id lap from_frame to_frame ticks time best_ticks",
    "order":"id place player slot start_frame finish_frame ticks clock display faster_than_previous",
    "inputs":"id first last mask acceleration left right use",
    "crossings":" ".join(lap.EVENTS),"results":" ".join(lap.RESULTS),"transfer":" ".join(lap.TRANSFER),
    "scores":"id place player ticks best expected visible dosbox",
    "images":"id step name point frame file rgb_sha256",
    "assets":"id sequence file open_s read_s sha256"
}

@dataclass(frozen=True)
class Course:
    level: str = "00"
    credits: int = 1
    length: int = 18944
    laps: int = 4
    grid_sha: str = "1b4f9352c2c3dff1e33fd8d5ed23ea5624c89455f36c0d381d65124d63d0fe2a"
    map_sha: str = "5b666cf200dc4b2c89fc1e16f39d25059db59ea920de02aeb7a0bae9ec398857"
    boink_rgb: str = "940ac9afb543b6fbaf7875e5336675fcd07cd4c8c739250dfbefbb575b11e6ff"
    asset_order: tuple = tuple(ASSET_ORDER)

SCOTLAND = Course()

def validate_chain(f,chain,table,course=SCOTLAND):
    key=f.name
    require(len(chain)==12,(key,"child count"))
    # GOV stops at the first readable scoreboard. Its final control value
    # is whatever HISORT sent, not a player decision at the results screen.
    code=struct.unpack_from("<I",chain[10][-1],203)[0]
    stages=STAGES+[{0:4,1:1,2:7}.get(code,255)]
    blocks=[]
    for i,(k,stage,status,tick,path,block) in enumerate(chain):
        require(k==i%2 and path==EXES[i//2] and stage==stages[i] and status==(0 if k else 65535),
                (key,"dispatch",i,path,stage,status))
        if i:
            require((tick-chain[i-1][3])%0x1800b0<18000,(key,"clock",i))
        if not k and i:
            require(block==blocks[-1],(key,"changed between children",i))
        blocks.append(block)
        name=block[192:195].decode("ascii",errors="replace")
        cup,track,code,option=struct.unpack_from("<4i",block,195)
        table.append([key,i,"return" if k else "exec",path,stage,status if k else "",tick,len(block),
                      name if name.isalpha() else "",cup,track,code,option,digest(block)])
    require(struct.unpack_from("<i",blocks[1],203)[0]==3,(key,"START selection"))
    state=blocks[3]
    selector=int(course.level[0])*256+int(course.level[1])
    require(state==blocks[4]==blocks[5]==blocks[6] and state[192:195]==b"aaa" and
            struct.unpack_from("<4iI",state,195)==(~course.credits,~selector,0,-2,0x12345678),(key,"selection"))
    require(list(lap.CAR.iter_unpack(state[:192]))==[(n,0,0,0,0,0) for n in range(1,8)]+[(0,3,0,0,0,0)],
            (key,"driver grid"))
    require(digest(state)==course.grid_sha
            and state==raw(f,"STATE.BIN"),(key,"ROAD input"))
    require(blocks[7]==blocks[8]==raw(f,"ROAD.OUT") and blocks[9]==blocks[10]==raw(f,"GOV.IN"),
            (key,"results in transit"))
    require(blocks[11]==blocks[10],(key,"GOV cutoff"))
    require(stage_bytes(chain)==raw(f,"STAGES.OUT"),(key,"child status"))

def validate_runtime(f,r,table,course=SCOTLAND):
    key=f.name
    require(r["status"]==0 and r["dosbox"]==DOS and raw(f,"STATUS.TXT").strip()==b"0",key)
    require(raw(f,"PLAY.BAT")==BATCH,(key,"menu inputs"))
    require(r["settings"]==[{"memsize":"memsize=32","cpu_cycles_protected":f"cpu_cycles_protected={r['cycles']}"}
           .get(s.split("=")[0],s) for s in race.SOUND_CONFIG],(key,"settings"))
    patch=read(f/"patch.json")
    require({k:v["reference"] for k,v in patch.items()}==REF,(key,"game version"))
    for k,v in patch.items():
        require(v["experiment"]==r["files"]["WorldRal/"+k],(key,k))
    require(r["files"][f"wrf/MAP/LEVEL{course.level}.MAP"]==course.map_sha,(key,"map hash"))
    require([a for a,k,t in r["assets"] if k=="read"]==list(course.asset_order),(key,"asset order"))
    hits={(a,k):t for a,k,t in r["assets"]}
    for i,name in enumerate(course.asset_order):
        a,b=hits[name,"open"],hits[name,"read"]
        require(0<=a<=b,(key,name))
        table.append([key,i,name,a,b,r["files"][name]])

def label(ticks):
    return "%02d:%02d.%02d"%(ticks//4200,ticks//70%60,ticks%70*100//70)

def verify_case(f,tables,course=SCOTLAND):
    key=f.name
    report=read(f/"report.json")
    r=report["runtime"]
    require(set(FILES)<=report["sha256"].keys(),key)
    lap.check_files(f,report)
    validate_runtime(f,r,tables["assets"],course)
    validate_chain(f,events(raw(f,"HANDOFF.BIN")),tables["route"],course)
    trace=raw(f,"RACE.OUT")
    base,end,count=struct.unpack_from("<3I",trace)
    rows=list(lap.RACE.iter_unpack(trace[12:]))
    require(len(rows)==count and 0<end<count and rows[0][2]==210,(key,"trace length"))
    green=next(row[0] for row in rows if row[2]<=0)
    crosses=lap.motion(rows,course.length,course.laps,0,green,key,tables["crossings"])
    start=0
    for i,row in enumerate(rows):
        mask=row[3]
        require(mask in ((0,) if row[2]>0 else (1,5,9,33,37,41)),(key,i,"drive"))
        if i+1==count or rows[i+1][3]!=mask:
            tables["inputs"].append([key,start,i,mask,*[int(bool(mask&b)) for b in (1,4,8,32)]])
            start=i+1
    human=lap.transfer(f,key,base,rows,tables["results"],tables["transfer"])
    finished=sum(lap.fields(rows[-1],s)[9] for s in range(8))
    require(finished>=3 and rows[-1][6]==1 and human[0]!="DNF" and green<crosses[1]<crosses[course.laps+1]<=end,
            (key,"finish"))
    splits=[]
    for i in range(1,course.laps+1):
        a,b=crosses[i],crosses[i+1]
        ticks=rows[b-1][17]
        splits.append(ticks)
        tables["splits"].append([key,i,a,b,ticks,label(ticks),rows[b][18]])
    require(sum(splits)==human[1] and min(splits)==human[2],(key,"split totals"))
    verify_scores(f,key,lap.CAR.iter_unpack(raw(f,"GOV.IN")[:192]),tables["scores"])
    points_by_car={(slot,event):frame for case,slot,event,frame,*rest in tables["crossings"] if case==key}
    previous=0
    for rec,score in zip(tables["results"][-8:],tables["scores"][-8:],strict=True):
        _,place,slot,_,_,_,total,_,_,writes,player=rec
        a=points_by_car[slot,"start"]
        b=points_by_car.get((slot,"finish"))
        require((b is not None)==bool(writes),(key,slot,"finish record"))
        if b is not None:
            require(a<b and b>=previous,(key,slot,"finish order"))
            previous=b
        above=tables["order"][-1][6] if place>1 else 0
        tables["order"].append([key,place,player,slot,a,b,total,label(total) if total else "",
                                score[6],int(0<total<above)])
    tables["summary"].append([key,course.level,"AAA",0,r["cycles"],count,green,*crosses.values(),end,
                              finished,*human,"PASS","UNTESTED"])
    points={"start":("START flip",80)}
    for name in MENUS:
        series=raw(f,name+".SER")
        require(menu_frame(series)==raw(f,name+".VGA") and len(series)==64768*report["samples"][name],(key,name))
        points[name.lower()]=("INTRO2 sample",report["samples"][name])
    points.update(boink=("before ROAD EXEC",""),lap0=("ROAD",0),grid=("ROAD",65),green=("ROAD",green))
    for lap_no,i in crosses.items():
        for prefix,delta in (("pre",-1),("lap",0),("post",1)):
            points[prefix+str(lap_no)]=("ROAD",i+delta)
        dt=0
        for later in rows[i+1:]:
            dt+=later[1]
            if dt>=36:
                points["hud"+str(lap_no)]=("ROAD",later[0])
                break
    points.update(end=("ROAD",end),gov=("GOV flip",80))
    images=report["frames"]
    require(points.keys()==images.keys(),(key,"images",points.keys()^images.keys()))
    for j,(name,(scene,i)) in enumerate(points.items()):
        meta=images[name]
        check_image(f,name,meta)
        tables["images"].append([key,j,name,scene,i,meta["file"],meta["rgb_sha256"]])
    require(images["start"]["rgb_sha256"]=="7e668872a9118bd8bca42cdd1c5c130a3862b6ca2cf68f7d47fcfe7478076808"
        and images["boink"]["rgb_sha256"]==course.boink_rgb,
        (key,"menu or BOINK screen"))
    print(key,"PASS",count,"frames",len(points),"images",human[0],label(human[1]),label(human[2]))

def verify(root,target,fresh=False):
    tables={k:[] for k in COLUMNS}
    runs=sorted((root/"recorded").glob("*/report.json"))
    require(runs,"no recordings")
    manifest=read(HERE/"recorded/grid/patch.json")
    for run in runs:
        verify_case(run.parent,tables)
        require(read(run.parent/"patch.json")==manifest,"patch manifest")
    target.mkdir(exist_ok=True,parents=True)
    for name,cols in COLUMNS.items():
        write(target,name,cols.split(),tables[name])
        if not fresh:
            require((target/(name+".csv")).read_bytes()==(root/"catalog"/(name+".csv")).read_bytes(),name)
    print("PASS",len(runs),"runs",len(tables["scores"]),"GOV rows",len(tables["route"]),"handoff events")

if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fresh",type=Path)
    parser.add_argument("--write",action="store_true")
    args=parser.parse_args()
    require(__debug__,"do not disable image checks")
    if args.fresh or args.write:
        base=args.fresh or HERE
        verify(base,base/"catalog",True)
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE,Path(tmp))
