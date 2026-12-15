"""Check recorded DOSBox observations against the post-race rules and visible VGA results."""
import argparse,struct,tempfile,itertools
from pathlib import Path
from PIL import Image
from play import HERE,CASES,CAR,ROW,START,GOV,CRED,BOINK,BATCH,digest,events,require,seed
from check import raw,read,write,check_image,verify_scores,check_files

DOS="95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24"
CFG="a4bed94be4759af62bb37078b74b90e6ace8c5b58961d48009daee80a8df5076"
ROAD="ROAD.EXE"
SORT="HISCORE/HISORT.EXE"
PHASE="RCGWF"
STAGE={GOV:6,START:1,BOINK:4,CRED:7,ROAD:0,SORT:11}
HEAD={
    "summary":"id source input_kind cycles course place ticks qualify credits_before option screens updates points_in points_rank points_out credits_after course_out code destination cfg57 dosbox native",
    "screens":"id phase updates keys countdown_first countdown_last state_sha256 png",
    "awards":"id place type player ticks before at_rank visible_stars returned",
    "final":"id rank type player points visible_stars portrait_source_place",
    "scores":"id place player ticks best expected visible dosbox",
    "route":"id index kind stage rc tick path credits course code state_sha256",
}

def fields(state):
    credit,course,code,option=struct.unpack_from("<4i",state,195)
    return ~credit,~course,code,~option

def put(state,offset,value):
    return state[:offset]+struct.pack("<i",value)+state[offset+4:]

def cars(state):
    return list(CAR.iter_unpack(state[:192]))

def points(state):
    return {r[0]:r[2] for r in cars(state)}

def predict(state,action):
    credit,course,code,option=fields(state)
    rows=cars(state)
    player,=[i for i,r in enumerate(rows) if r[1]&1]
    qualify=player<3 and rows[player][4]!=0
    cont=not qualify and credit>0
    final=qualify and course&255==3
    rank=state
    for i,(_,_,score,_,ticks,_) in enumerate(rows[:3]):
        if ticks:
            rank=put(rank,24*i+8,score+3-i)
    if qualify:
        rank=put(rank,203,0)
        if not final:
            rank=put(rank,199,~(course+1))
    elif not cont:
        rank=put(rank,203,1)
    order=sorted(cars(rank),key=lambda row:(-row[2],-(row[1]&1)))
    win=final and option==1 and bool(order[0][1]&1)
    accepted=cont and action in (0,5)
    show={"R":rank}
    result=rank
    if cont:
        show["C"]=state
        result=put(put(state,195,~(credit-1)),203,0) if accepted else put(state,203,1)
    if final:
        show["F"]=rank
        result=put(rank,203,1)
        if win:
            show["W"]=result
            if course==0x303:
                result=put(rank,203,2)
    if fields(result)[2]==1:
        show["G"]=result
    flags=(cont,not qualify or final,1,final,final and option==1)
    return player,qualify,flags,show,order,result,(1<<(course>>8) if win else 0)

def keycode(phase,age,action):
    if phase=="G" or action==4:
        return 0
    if phase=="C":
        if action==1:return 0
        if action==2:return int(age==100)
        if action==3:
            # The picture routine leaves ECX divisible by 8 at update 80.
            return 77 if age==80 or (age>=100 and age%8==0) else 0
    return (57 if action==5 else 28) if age==100 else 0

def check_screen(key,phase,rows,action,flags,state,code,order):
    count={"R":498 if action==4 else 108,"G":358,"F":108,"W":164,
           "C":185 if action in (0,5) else 176 if action==3 else 751}[phase]
    require(len(rows)==count,(key,phase,"duration",len(rows)))
    keys=[]
    for age,r in enumerate(rows,1):
        context=(key,phase,age)
        require(r[1]==age and r[2]==keycode(phase,age,action),(context,"input"))
        if r[2]:keys.append(f"{age}={r[2]}")
        require(r[3:8]==flags and r[8]==(flags[3] and phase!="R") and
                r[9]==(0 if phase=="F" else PHASE.index(phase)) and r[11]==code,(context,"flags"))
        require(r[13]==state,(context,"state"))
        if phase=="F":
            require(cars(r[14])==order,(context,"final order"))
    if phase=="C":
        spans=[70,73]+[74]*8+[16]
        if action in (0,5):spans=[70,115]
        if action==3:spans=[70,10,24]+[8]*7+[16]
        require([r[12] for r in rows]==[9-i for i,n in enumerate(spans) for _ in range(n)],(key,"timer"))
    return " ".join(keys)

def stars(image,place):
    # Six gold stars per line, two lines per driver. Match the solid gold horizontal band.
    x=81+160*(place//4)
    y=34+40*(place%4)
    return sum(all(image.getpixel((x+10*(j%6)+dx,y+10*(j//6)))[0]>190 for dx in range(7))
               for j in range(12))

def portrait(image,i):
    x,y=44+160*(i//4),35+40*(i%4)
    return image.crop((x,y,x+24,y+20)).tobytes()

def result(f,key,suffix,action,cycles,source,chain,tables):
    incoming=raw(f,"GOV"+suffix+".IN")
    outgoing=raw(f,"GOV"+suffix+".OUT")
    require(len(incoming)==219 and incoming==chain[0][-1],(key,"incoming"))
    credit,course,code,opt=fields(incoming)
    player,qualify,flags,show,order,expected,mask=predict(incoming,action)
    require(expected==outgoing==chain[1][-1],(key,"GOV return"))
    updated,new_course,rc,_=fields(expected)
    if suffix:
        require(course==int(suffix) and player==0 and cars(expected)[0][2]==3*(course+1),(key,"series"))
    data=raw(f,"POST"+suffix+".OUT")
    groups=[(PHASE[i],list(rows)) for i,rows in itertools.groupby(ROW.iter_unpack(data),lambda r:r[0])]
    require([k for k,_ in groups]==list(show),(key,"scene order"))
    for phase,rows in groups:
        keys=check_screen(key,phase,rows,action,flags,show[phase],code,order)
        photo=phase.lower()+suffix+".png"
        require((f/photo).is_file(),(key,photo))
        tables["screens"].append([key,phase,len(rows),keys,rows[0][12],rows[-1][12],digest(show[phase]),photo])
    with tempfile.TemporaryDirectory() as tmp:
        (Path(tmp)/"gov.png").symlink_to(f.resolve()/("r"+suffix+".png"))
        verify_scores(Path(tmp),key,cars(incoming),tables["scores"])
    before,rank,after=map(cars,[incoming,show["R"],expected])
    with Image.open(f/("r"+suffix+".png")) as png:
        rank_image=png.convert("RGB")
    if "F" in show:
        with Image.open(f/("f"+suffix+".png")) as png:
            image=png.convert("RGB")
        for i,row in enumerate(order):
            visible=stars(image,i)
            require(visible==row[2],(key,"stars",i,row[2],visible))
            source_place=rank.index(row)
            require(portrait(image,i)==portrait(rank_image,source_place),(key,"portrait",i))
            tables["final"].append([key,i+1,row[0],row[1]&1,row[2],visible,source_place+1])
    for i,r in enumerate(before):
        visible=stars(rank_image,i)
        require(visible==rank[i][2],(key,"stars at RANK",i))
        tables["awards"].append([key,i+1,r[0],r[1]&1,r[4],r[2],rank[i][2],visible,after[i][2]])
    dest=[BOINK,START,CRED][rc]
    require(chain[2][4]==dest,(key,"destination"))
    if suffix:
        input_kind="series-road" if int(suffix) else "series-seed"
    elif CASES[key].keys()-{"source","action"}:
        input_kind="edited-block"
    else:
        input_kind="menu-race" if source in {"grid","c26500","c60000"} else "prepared-race"
    tables["summary"].append([key,source,input_kind,cycles,hex(course),player+1,before[player][4],int(qualify),credit,opt,
        "".join(show),len(data)//ROW.size,before[player][2],rank[player][2],after[player][2],
        updated,hex(new_course),rc,dest,mask,"PASS","NOT_RUN"])
    return mask,([GOV,BOINK,ROAD] if not rc else [GOV,dest]),new_course

def verify_chain(name,chain,paths,table):
    require(len(chain)==2*len(paths),(name,"events"))
    for i,(kind,stage,rc,tick,path,block) in enumerate(chain):
        j=i//2
        next_stage=STAGE[paths[j+1]] if j+1<len(paths) else (0 if paths[-1]==ROAD else 1)
        require((kind,stage,rc,path)==(i%2,next_stage if i%2 else STAGE[paths[j]],0 if i%2 else 65535,paths[j]),(name,i,"route"))
        if i:
            require((tick-chain[i-1][3])%0x1800b0<18000,(name,i,"clock"))
        if i and not kind:
            require(block==chain[i-1][-1],(name,i,"transfer"))
        if kind and path==BOINK:
            require(block==chain[i-1][-1],(name,i,"BOINK"))
        if kind and path==SORT:
            require(fields(chain[i-1][-1])[2]==6 and block==put(chain[i-1][-1],203,3),(name,i,"HISORT"))
        if kind and path==ROAD and name=="series":
            prev=chain[i-1][-1]
            require(points(block)==points(prev) and fields(block)[:2]==fields(prev)[:2],(name,i,"carry"))
        credits,course,code,_=fields(block)
        stop=i==len(chain)-1
        table.append([name,i,"probe-stop" if stop else "return" if kind else "exec",stage,rc,tick,path,
                      "" if stop else credits,"" if stop else hex(course),"" if stop else code,digest(block)])

def verify_run(f,tables):
    name=f.name
    series=name=="series"
    case=CASES["first" if series else name]
    report=read(f/"report.json")
    require(report["complete"] and report["case"]==case and report["dosbox"]==DOS and
            report["status"]==report["illegal"]==0 and raw(f,"STATUS.TXT").strip()==b"0",name)
    check_files(f,report)
    require(set(report["frames"])=={n[:-4].lower() for n in report["sha256"] if n.endswith(".VGA")},name)
    for tag,meta in report["frames"].items():
        check_image(f,tag,meta)
    chain=events(raw(f,"HANDOFF.BIN"))
    require(seed(case)==raw(f,"STATE.BIN")==chain[0][-1] and raw(f,"PLAY.BAT")==BATCH,(name,"seed"))
    cfg=bytearray(raw(f,"BEFORE.CFG"))
    require(digest(cfg)==CFG,(name,"config"))
    paths=[]
    maps=[]
    for i in range(4 if series else 1):
        suffix=str(i) if series else ""
        mask,route,course=result(f,name+suffix,suffix,case["action"],report["cycles"],
             "ROAD" if i else case["source"],chain[8*i:],tables)
        cfg[57]|=mask
        paths.extend(route)
        if ROAD in route:
            maps.append(f"wrf/MAP/LEVEL{course:02X}.MAP")
            if series:paths.append(SORT)
    require(raw(f,"AFTER.CFG")==cfg,(name,"config flags"))
    verify_chain(name,chain,paths,tables["route"])
    last_gov=next(row for row in reversed(chain) if row[0] and row[4]==GOV)
    require(raw(f,"RALLY.OUT")==last_gov[-1],(name,"readback"))
    reads=report["reads"]
    require([x for x in reads if x.endswith(".MAP")]==maps and
            [x for x in reads if x.endswith(".EXE")]==["WorldRal/"+x for x in dict.fromkeys(["RALLY.EXE"]+paths)],(name,reads))
    require("next" in report["frames"] and (("boink" in report["frames"])==bool(maps)),name)

def verify(root,out):
    tables={k:[] for k in HEAD}
    for name in [*CASES,"series"]:
        verify_run(root/"recorded"/name,tables)
    out.mkdir(exist_ok=True)
    for name,rows in tables.items():
        write(out,name,HEAD[name].split(),rows)
    print("PASS",len(CASES),"standalone + 1 cup,",sum(r[2] for r in tables["screens"]),"GOV updates",
          {k:len(v) for k,v in tables.items()})

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    group=parser.add_mutually_exclusive_group()
    group.add_argument("--write",action="store_true")
    group.add_argument("--fresh",type=Path)
    args=parser.parse_args()
    if args.write or args.fresh:
        root=args.fresh or HERE
        verify(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE,Path(tmp))
            for name in HEAD:
                path=Path(tmp)/(name+".csv")
                require(path.read_bytes()==(HERE/"catalog"/path.name).read_bytes(),path.name)
