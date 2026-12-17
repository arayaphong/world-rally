"""Verify the progress file, cold boots, menu graphics and actual RALLY destinations."""
import argparse,struct,tempfile
from pathlib import Path
from PIL import Image
from profiles import (HERE,BASE,DOS,CFG,RALLY,BOOT,CHAIN,WINS,INTRO,START,GOV,CRED,BOINK,
                      play,raw,read,digest,require,events)
from check import check_image,check_files,write
import restart,persist,file_events

CUPS=("Rookie","Amateur","Pro-Am","Pro")
HEAD={
 "saves":"id parent result cup winner before after changed_byte destination cfg_sha256 dosbox native",
 "boots":"id parent cup cfg loaded live label accepted first_confirm driver exit next_program credit selector updates block_sha256 dosbox native",
 "matrix":"mask rookie amateur pro_am pro accepted cups_won",
 "sequence":"id pid action before live after result device inode before_mtime_ns after_mtime_ns",
 "events":"id number operation stage status tick exe block_sha256",
 "frames":"id file checkpoint rgb_sha256",
 "io":"id event last_exe cfg_operation",
}
def mask(cfg):
    return int.from_bytes(cfg[57:59],"little")

def with_mask(cfg,bits):
    return cfg[:57]+struct.pack("<H",bits)+cfg[59:]

def label(bits,cup):
    if bits & (1<<cup):return "WINNER"
    if cup==3 and bits&7!=7:return "LOCKED"
    return "OPEN"

def region(f,tag):
    with Image.open(f/(tag+".png")) as image:
        return digest(image.convert("RGB").crop((226,10,315,84)).tobytes())

def templates():
    # Manually classified trophy area. Exclude the shortcut banner at y=0..8.
    refs={}
    for cup in range(4):
        for bits in (0,1<<cup,7) if cup==3 else (0,1<<cup):
            f=HERE/"recorded"/f"boot-{bits:x}-{cup}"
            refs[cup,label(bits,cup)]=region(f,"cup")
    require(len(set(refs.values()))==9,"trophy templates")
    return refs

def captions(f,tag,status,shortcut):
    # Trophy and background move. Read only the three white text masks.
    with Image.open(f/(tag+".png")) as image:
        rgb=image.convert("RGB")
    for box,active,example in [((232,26,304,54),status=="LOCKED","boot-0-3"),
                               ((254,58,302,64),status=="WINNER","boot-1-0"),
                               ((192,0,312,8),shortcut,"seq-01")]:
        def white(frame):
            return bytes(frame.getpixel((x,y))==(255,255,255)
                         for y in range(box[1],box[3]) for x in range(box[0],box[2]))
        pixels=white(rgb)
        if active:
            with Image.open(HERE/"recorded"/example/"cup.png") as template:
                require(any(pixels) and pixels==white(template.convert("RGB")),(f.name,tag,"caption",box))
        else:
            require(not any(pixels),(f.name,tag,"unexpected caption",box))

def trace(key,chain,paths,stages,table):
    require(len(chain)==len(stages),(key,"event count"))
    for i,(kind,stage,rc,tick,path,block) in enumerate(chain):
        require((kind,stage,rc,path)==(i%2,stages[i],0 if i%2 else 65535,paths[i//2]),(key,i,"dispatch"))
        if i and not kind:
            prev=chain[i-1][-1]
            if i==6:
                prev=prev[:207]+b"\xff"*4+prev[211:]
            require(block==prev,(key,i,"handoff"))
        if i:
            require((tick-chain[i-1][3])%0x1800b0<18000,(key,i,"tick"))
        op="return" if kind else "exec"
        if i==len(chain)-1:op="probe-stop" if kind else "pending-exec"
        table.append([key,i,op,stage,rc,tick,path,digest(block)])

def audit(folder,start,save,tables):
    key=folder.name
    r=read(folder/"report.json")
    require(r["dosbox"]==DOS and r["status"]==r["illegal"]==0 and
            raw(folder,"STATUS.TXT").strip()==b"0",(key,"process"))
    check_files(folder,r)
    require(start==raw(folder,"BEFORE.CFG") and len(start)==68,(key,"parent file"))
    require(raw(folder,"PLAY.BAT")== (play.BATCH if save else restart.BATCH),(key,"batch"))
    chain=events(raw(folder,"HANDOFF.BIN"))
    reads=r["reads"]
    require(CFG in reads,(key,"read cfg"))
    files=list(dict.fromkeys(f[9:] for f in reads if f.endswith(".EXE")))
    expected=[RALLY,GOV,chain[2][4]] if save else [RALLY,*BOOT,START,INTRO]
    require(files==expected,(key,"executables",files))
    require("WorldRal/"+(GOV if save else INTRO) in reads[:len(reads)-reads[::-1].index(CFG)],(key,"read order"))
    require(set(r["frames"])=={n[:-4].lower() for n in r["sha256"] if n.endswith(".VGA")},(key,"images"))
    for tag,meta in r["frames"].items():
        check_image(folder,tag,meta)
        point={"first":"cup-12","cup":"cup-98","late":"cup-160","driver":"driver-12"}.get(tag,tag+"-80")
        tables["frames"].append([key,meta["file"],point,meta["rgb_sha256"]])
    return r,chain,raw(folder,"AFTER.CFG")

def save_case(f,source,parent,before,tables):
    key=f.name
    r,chain,after=audit(f,before,True,tables)
    require(r.get("source",r.get("action"))==source and r.get("parent",parent)==parent,(key,"seed"))
    base=play.HERE/"recorded"/source
    state=play.seed(play.CASES[source])
    require(state==raw(base,"GOV.IN")==raw(f,"STATE.BIN")==raw(f,"GOV.IN")==chain[0][-1],(key,"GOV input"))
    course=~struct.unpack_from("<i",state,199)[0]
    cup=course>>8
    win=source in WINS or source=="cup-tie"
    expected=mask(before)|(1<<cup if win else 0)
    require(after==with_mask(before,expected),(key,"saved bits"))
    require(raw(f,"GOV.OUT")==raw(f,"RALLY.OUT")==chain[1][-1]==raw(base,"GOV.OUT"),(key,"GOV result"))
    require(raw(f,"POST.OUT")==raw(base,"POST.OUT"),(key,"post-race screens"))
    require(("w" in r["frames"])==win and set(r["frames"])==set(read(base/"report.json")["frames"]),(key,"winner"))
    dest=CRED if win and cup==3 else START
    stage=7 if dest==CRED else 1
    trace(key,chain,[GOV,dest],[6,stage,stage,1],tables["events"])
    tables["saves"].append([key,parent,source,CUPS[cup],int(win),mask(before),mask(after),
                            "0x39" if before!=after else "",dest,digest(after),"PASS","NOT_RUN"])
    return r,after,"win" if win else "no-award"

def menu_rows(key,rows,cup,bits,shortcut):
    live=7 if shortcut else bits
    allowed=label(live,cup)!="LOCKED"
    turns={0:{},1:{20:77},2:{20:77,58:77},3:{20:75}}[cup]
    buttons={**turns,100:28,136:57}
    if not allowed:buttons[180]=1
    require(len(rows)==(472 if allowed else 198),(key,"duration",len(rows)))
    for i,row in enumerate(rows,1):
        tick,age,elapsed,scan,scene,panel,selected,target,left,right,phase,clock=row[:12]
        require(tick==i and row[16]==(live if shortcut and i>=65 else bits),(key,i,"live mask"))
        require(scene==int(allowed and i>=185),(key,i,"driver"))
        expected_age=min(max(i-18,0),149 if allowed else 180)
        require(age==expected_age and elapsed==max(0,i-280),(key,i,"menu clock"))
        expected_scan=28 if elapsed and elapsed%32==0 else buttons.get(age,0)
        require(scan==expected_scan,(key,i,"key"))
        if age>=98:
            require((selected,target,left,right)==(cup,cup,0,0),(key,i,"cup"))
        expected_phase=0 if not allowed or i<=118 else 1 if i<168 else 2
        require(phase==expected_phase and clock==(168-i if phase==1 else 0),(key,i,"accept"))
        require(panel==(0 if i<19 else 1 if not allowed or i<168 else 2 if i<185 else 3),(key,i,"panel"))
    return live,allowed

def menu_output(key,incoming,block,cup,accepted):
    expected=bytearray(incoming)
    if accepted:
        for i in range(8):
            struct.pack_into("<II",expected,24*i,(i+1)%8,3 if i==7 else 0)
        struct.pack_into("<3siiiii",expected,192,b"aaa",~(1,2,3,3)[cup],~(cup<<8),0,~1,0x12345678)
    else:
        struct.pack_into("<i",expected,203,1)
    require(block==expected,(key,"selection block"))
    credit,course,rc=struct.unpack_from("<iii",block,195)
    return ~credit if accepted else "",hex(~course) if accepted else "",rc

def boot_case(f,cup,parent,before,tables,refs,shortcut=False):
    key=f.name
    r,chain,after=audit(f,before,False,tables)
    require(r.get("cup",cup)==cup and r.get("parent",parent)==parent,(key,"case"))
    loaded=raw(f,"LOADED.CFG")
    require(before==loaded==after,(key,"disk vs loaded"))
    rows=list(restart.ROW.iter_unpack(raw(f,"CUPS.OUT")))
    live,allowed=menu_rows(key,rows,cup,mask(loaded),shortcut)
    status=label(live,cup)
    require(region(f,"cup")==refs[cup,status],(key,"trophy",status))
    require(set(r["frames"])=={"cup","first","driver" if allowed else "late"},(key,"checkpoint"))
    captions(f,"cup",status,shortcut)
    if not allowed:
        captions(f,"late","LOCKED",False)
    dest,stage=(BOINK,4) if allowed else (START,1)
    trace(key,chain,[*BOOT,START,INTRO,dest],[2,10,10,8,8,5,5,1,1,3,3,stage,stage],tables["events"])
    credit,selector,rc=menu_output(key,chain[-3][-1],chain[-2][-1],cup,allowed)
    tables["boots"].append([key,parent,CUPS[cup],mask(before),mask(loaded),live,status,int(allowed),
         next((x[0] for x in rows if x[10]),""),next((x[0] for x in rows if x[4]),""),
         rc,dest,credit,selector,len(rows),digest(chain[-1][-1]),"PASS","NOT_RUN"])
    return r,after,status

def file_activity(r,action,tables):
    """Associate CFG operations with the last EXE opened in this DOSBox process."""
    loaded=None
    writes=set()
    for i,(path,op) in enumerate(r["io"]):
        if path.endswith(".EXE") and op=="open":
            loaded=path[9:]
        if path==CFG:
            tables["io"].append(["io-"+action,i,loaded,op])
            if op=="modify":writes.add(loaded)
    if action.startswith("cup-"):
        expected={GOV} if action in WINS else set()
    else:
        expected={"SETUP/SETUP.EXE"}
    require(writes==expected,(action,"write phase",writes))

def file_trials(rec,states,tables,refs):
    for action,k in file_events.TRIALS.items():
        f=rec/("io-"+action)
        if action.startswith("cup-"):
            r,_,_=save_case(f,action,k,states[k],tables)
        else:
            r,_,_=boot_case(f,3,k,states[k],tables,refs,action=="shortcut")
        file_activity(r,action,tables)

def verify_series(rec,initial,tables,refs):
    cfg=initial
    prev=None
    for i,action in enumerate(persist.STEPS):
        f=rec/f"seq-{i:02}"
        parent="initial" if not i else f"seq-{i-1:02}"
        save=action.startswith("cup-")
        if save:
            r,after,result=save_case(f,action,parent,cfg,tables)
        else:
            r,after,result=boot_case(f,3,parent,cfg,tables,refs,action=="shortcut")
        a,b=r["before_stat"],r["after_stat"]
        require((r["step"],r["action"])==(i,action) and a[:3]==b[:3] and a[2]==68,(f,"installation"))
        require(prev is None or prev==a,(f,"continuity"))
        # A normal cold boot can update mtime even when all 68 bytes are identical.
        live="" if save else tables["boots"][-1][5]
        tables["sequence"].append([f.name,r["pid"],action,mask(cfg),live,mask(after),result,*a[:2],a[3],b[3]])
        prev=b
        cfg=after
    require(mask(cfg)==15 and len({r[1] for r in tables["sequence"]})==len(persist.STEPS),"sequence")


def evaluate(root,out):
    rec=root/"recorded"
    tables={k:[] for k in HEAD}
    initial=raw(rec/"save-1","BEFORE.CFG")
    require(digest(initial)==BASE,"starting cfg")
    states={"0":initial}
    refs=templates()
    for k,(parent,source) in CHAIN.items():
        _,after,_=save_case(rec/("save-"+k),source,parent,states[parent],tables)
        if len(k)==1:require(mask(after)==int(k,16),k)
        states[k]=after
    matrix={}
    for k,cup in restart.CASES:
        f=rec/f"boot-{k}-{cup}"
        _,_,result=boot_case(f,cup,k,states[k],tables,refs)
        if len(k)==1:matrix[int(k,16),cup]=result
    for bits in range(16):
        cols=[matrix[bits,c] for c in range(4)]
        tables["matrix"].append([hex(bits),*cols,4-cols.count("LOCKED"),cols.count("WINNER")])
    file_trials(rec,states,tables,refs)
    verify_series(rec,initial,tables,refs)
    out.mkdir(exist_ok=True)
    for name,rows in tables.items():write(out,name,HEAD[name].split(),rows)
    print("PASS",{k:len(v) for k,v in tables.items()},"updates",sum(r[14] for r in tables["boots"]))

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    group=parser.add_mutually_exclusive_group()
    group.add_argument("--write",action="store_true")
    group.add_argument("--fresh",type=Path)
    a=parser.parse_args()
    if a.fresh or a.write:
        root=a.fresh or HERE
        evaluate(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            evaluate(HERE,Path(tmp))
            for name in HEAD:
                file=name+".csv"
                require((Path(tmp)/file).read_bytes()==(HERE/"catalog"/file).read_bytes(),file)
