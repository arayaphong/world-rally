"""Reconstruct the result tables and test persistence independently of each DOSBox process."""
import tempfile,argparse
from options import (HERE,Path,roll,prof,CFG,SETUP,START,REF,CASES,U,raw,read,digest,
                     events,require,schedule,revisit,struct)
from check import check_files,check_image,write

G={59:2,60:1,61:3,62:0,63:0,64:0}
A={11:4,12:80}
K={13:46,21:46}
L={66:1}
T={67:1}
SAVED={"language":L,"layout":T,"graphics":G,"audio":A,"keyboard":K,
       "combined":{**G,**L,**T},"mixed":L}
TEMP={"language-esc":L,"language-quit":L,"graphics-esc":G,"graphics-back":G,"audio-back":A,
      "keyboard-back":{13:46},"controls-back":{13:46}}
QUIT={"language-esc","language-quit","graphics-esc","exit"}
SCAN=dict(u=72,d=80,e=28,x=1,c=46,s=57)
MENU="fc981f9c9545e50edf57956116abc554ef2300d718f2428d9141eab76e866e17"
FIELDS={
 "summary":"case source exit_action changed_bytes after_sha256 restart_sha256 restart_language restart_keyboard menu_return native",
 "visits":"case visit pid setup_ticks setup_updates start_updates save_call opening_cfg closing_cfg keys captured_presses",
 "changes":"case visit update menu selection offset before after",
 "keys":"case visit update menu selection scan snapshot",
 "events":"case visit ordinal op stage rc bios_tick exe cb cf state_sha256",
 "frames":"case visit png update indexed_sha256 rgb_sha256",
 "restart":"case visit observation cfg_sha256 diff_from_original",
}
def patch(before,values):
    b=bytearray(before)
    for i,v in values.items():b[i]=v
    return bytes(b)

def delta(a,b):
    return " ".join(f"{i:02X}={v:02X}" for i,(x,v) in enumerate(zip(a,b)) if x!=v) or "-"

def dispatch(k,visit,ch,t):
    require(len(ch)==14,(k,visit,"route"))
    for i,(stage,exe) in enumerate(zip([2,10,8,5,1,2,1],[*prof.BOOT,START,SETUP,START])):
        a,b=ch[i*2:i*2+2]
        to=[10,8,5,1,2,1,13 if k.startswith("stock-") else 1][i]
        require(a[:3]==(0,stage,65535) and b[:3]==(1,to,0) and a[4]==b[4]==exe,(k,i,"EXEC"))
    require(ch[7][5]==ch[8][5] and len(ch[8][5])==219,k)
    for i,(op,stage,rc,tick,name,state) in enumerate(ch):
        cb,cf=struct.unpack_from("<ii",state,203)
        t["events"].append((k,visit,i,op,stage,rc,tick,name,cb,cf,digest(state)))
        if i>=8:
            want=[(1,-1),(2,-2),(0,-2),(0,-2),(1,-2),(5 if k.startswith("stock-") else 1,-2)][i-8]
            require((cb,cf)==want,(k,visit,i,cb,cf))
    require(ch[10][5]==ch[11][5],(k,"shared"))
    return (ch[11][3]-ch[10][3])%0x1800b0

def actions(k,visit,rows,before,after,t):
    if k in QUIT:require(after==before,(k,"unsaved edit on disk"))
    require(rows and rows[0][1:3]==(0x88,1) and rows[0][-1]==before,(k,"opening"))
    require(rows[-1][1]==0x88,(k,"return"))
    if visit==1 and k not in QUIT:require(rows[-1][2]==6,(k,"save selection"))
    if visit==1 and k=="language-quit":require(rows[-1][2]==7,k)
    target=TEMP.get(k) if visit==1 else None
    if target:require(any(r[-1]==patch(before,target) for r in rows),(k,"temporary edit"))
    final=patch(before,target) if target and k in QUIT else after
    require(rows[-1][-1]==final,(k,"closing",delta(before,rows[-1][-1])))
    if visit==2:require(all(x[-1]==before for x in rows),(k,"reopened"))
    if k=="warning" and visit==1:
        require(any(r[1]==0x2ac and r[6]==57 and r[-1][2:4]!=before[2:4] for r in rows),"warning")
    if k=="no-joystick" and visit==1:
        require(any(r[1:3]==(0x9f0,3) for r in rows) and all(r[-1][20]==0 for r in rows),k)
    pics={"u00050","m0","n0"}
    keys=[]
    for i,row in enumerate(rows):
        n,menu,sel,leaving,elapsed,fade,scan,cfg=row
        require(n==i+1,(k,n))
        prev=rows[i-1] if i else row
        if scan<128 and scan!=prev[6]:
            keys.append(scan)
            tag=f"u{n:05d}"
            pics.add(tag)
            t["keys"].append((k,visit,n,hex(menu),sel,f"{scan:02X}",tag+".png"))
        for j,(a,b) in enumerate(zip(prev[-1],cfg)):
            if a!=b:t["changes"].append((k,visit,n,hex(menu),sel,f"{j:02X}",f"{a:02X}",f"{b:02X}"))
    expected=[SCAN[c] for c in (CASES[k] if visit==1 else revisit(k))]
    # The game may consume a press while inside a blocking callback before the next VGA update.
    if k=="no-joystick" and visit==1 and keys==expected[:3]+expected[4:]:
        require(any(r[1:3]==(0x9f0,3) and r[6]==0x9c for r in rows),(k,"missing release"))
    else:
        require(keys==expected,(k,visit,"keys",keys))
    return pics,len(keys)

def audit(root,k,visit,base,target,t):
    d=root/"recorded"/(k+str(visit))
    r=read(d/"report.json")
    check_files(d,r)
    require(r["status"]==r["illegal"]==0 and r["dosbox"]==prof.DOS and
            r["settings"]==read(HERE/"recorded/language1/report.json")["settings"],(k,visit,"DOSBox"))
    cmd=CASES[k] if visit==1 else revisit(k)
    require(r["keys"]==cmd and r["case"]==k and r["visit"]==visit and raw(d,"PLAY.BAT")==schedule(cmd)
            and raw(d,"STATUS.TXT").strip()==b"0",(k,visit,"input"))
    before=base if visit==1 else target
    require(raw(d,"BEFORE.CFG")==before and raw(d,"AFTER.CFG")==target,(k,visit,"disk"))
    ticks=dispatch(k,visit,events(raw(d,"HANDOFF.BIN")),t)
    assets=[x.split("/")[-1] for x in r["reads"] if x.endswith((".LNG",".KB"))]
    require(CFG in r["reads"] and assets[:2]==[("ENGLISH.LNG","FRENCH.LNG")[before[66]],
            ("UK.KB","BE.KB")[before[67]]],(k,visit,assets))
    source="control" if k.startswith("stock-") else "trace"
    names=set()
    metrics=["-","-","-","-"]
    samples=[("BEFORE.CFG",before)]
    if source=="trace":
        samples.extend((n+".OUT",before) for n in ("BOOT","AUTO","OPEN"))
        save=visit==1 and k not in QUIT
        require(("SAVE.OUT" in r["sha256"])==save,(k,"manual save"))
        if save:samples.append(("SAVE.OUT",target))
        start=list(roll.MENU.iter_unpack(raw(d,"MENU.OUT")))
        end=list(roll.MENU.iter_unpack(raw(d,"NEXT.OUT")))
        require(start[-1][3]==1 and start[-1][9:11]==(2,-2) and len(end)==80 and end[-1][3]==0,(k,"START"))
        rows=list(U.iter_unpack(raw(d,"OPTIONS.OUT")))
        names,presses=actions(k,visit,rows,before,target,t)
        metrics=[len(rows),len(start),int(save),presses]
    samples.append(("AFTER.CFG",target))
    for name,value in samples:
        data=raw(d,name)
        require(len(data)==68 and data==value,(k,visit,name,delta(value,data)))
        t["restart"].append((k,visit,name,digest(data),delta(base,data)))
    require(set(r["frames"])==names=={f.stem for f in d.glob("*.png")},(k,visit,"frames"))
    for tag in sorted(names):
        m=r["frames"][tag]
        check_image(d,tag,m)
        if tag in ("m0","n0"):require(digest(raw(d,tag.upper()+".VGA"))==MENU,(k,tag))
        t["frames"].append((k,visit,m["file"],int(tag[1:]) if tag[0]=="u" else 80,
                            m["indexed_sha256"],m["rgb_sha256"]))
    t["visits"].append((k,visit,r["pid"],ticks,*metrics[:3],digest(before),digest(target),cmd,metrics[3]))
    return r,assets

def whole(root,out):
    t={key:[] for key in FIELDS}
    for src in ("trace","control"):
        name=Path("builds")/src/"patch.json"
        p=read(root/name)
        require(p==read(HERE/name),src)
        for exe,sha in REF.items():
            require(p[exe]["reference"]==sha,(src,exe))
            if exe in (START,SETUP):require((p[exe]["experiment"]==sha)==(src=="control"),exe)
    base=raw(root/"recorded/save1","BEFORE.CFG")
    require(digest(base)==prof.BASE,"seed")
    for k in CASES:
        label=k.removeprefix("stock-")
        target=patch(base,SAVED.get(label,{}))
        a,_=audit(root,k,1,base,target,t)
        b,assets=audit(root,k,2,base,target,t)
        require(a["pid"]!=b["pid"] and a["after_stat"]==b["before_stat"],(k,"persistence"))
        action="quit" if label=="language-quit" else "esc" if label in QUIT else "save"
        t["summary"].append((k,"control" if k!=label else "trace",action,delta(base,target),
            a["sha256"]["AFTER.CFG"],b["sha256"]["BEFORE.CFG"],*assets[:2],"START","not-run"))
    out.mkdir(exist_ok=True)
    for k,rows in t.items():write(out,k,FIELDS[k].split(),rows)
    print(len(CASES),"restart pairs,",len(t["visits"]),"sessions,",len(t["frames"]),"VGA snapshots,",
          len(t["changes"]),"byte changes")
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
