"""Replay the assertions on raw DOSBox evidence, independently of the menu implementation."""
import argparse,tempfile,struct
from PIL import Image
from quit import (Path,HERE,REF,START,CASES,DOS,MENU,CFG,prof,batch,mode,events,
                  raw,read,digest,require,shell)
from check import check_files,check_image,write

FIELDS={
 "summary":"case binary autotype_keys runs start_visits mode cols errorlevel directory config native",
 "events":"case index op stage status bios_tick exe cb cf sha256",
 "choices":"case visit keys selection_path destination pressed fade black stored cb cf",
 "fade":"case visit relative_update selection destination delay exit_fade fade_mode darkness cb cf",
 "keys":"case visit update relative_to_exit key selection idle leaving",
 "frames":"case visit png update indexed_sha256 rgb_sha256",
 "dos":"case sample bios_tick mode cols rows page drive cwd cursor_x cursor_y shape largest_paragraphs head tail shift int08 int09 int10 int16 int1c int21 int2f int33 screen_sha256",
}
HIGHLIGHT=(
    "7e668872a9118bd8bca42cdd1c5c130a3862b6ca2cf68f7d47fcfe7478076808",
    "31950789464a455d2b9fd27c41eef493559a59fd7ca651aca96ea2c607101b18",
    "875531c880207e1d765a4c1f58eb138b5533182b7eb322f797a9011fa65aa079",
    "701e3b721d340951138f760bd0c344a54cd451f5d1ac418fdea74ba311290a4c",
)
BANNER=b"- World Rally Fever - Copyright (C) Team17 Software Ltd 1996."
KEYS=("esc","enter","space","up","down")

def screen(s,ready):
    cols=s[1]
    text=s[-1][:cols*50]
    expect=BANNER.ljust(80)+(b"DOS-READY" if ready else b"")
    require(text[::2]==expect.ljust(cols*25) and set(text[1::2])=={7},"B800")
    require(s[6]==(80//cols+ready)*256,"cursor")

def render(s,out):
    # The only non-space glyphs after exit are ASCII. Ninth dot is blank.
    cols=s[1]
    glyphs=s[-2]
    chars=s[-1][::2]
    dots=[bytes([170 if bits & (128>>i) else 0 for i in range(8)]+[0]) for bits in range(256)]
    pixels=b"".join(dots[glyphs[ch*16+y]] for row in range(25) for y in range(16)
                    for ch in chars[row*cols:(row+1)*cols])
    Image.frombytes("L",(cols*9,400),pixels).save(out)

def restored(b,s):
    require(s[:6]==b[:6] and s[7:12]==b[7:12] and s[13:23]==b[13:23],"DOS state")
    require(s[9]==s[10] and s[11]==0,"keyboard")

def shell_tests(d,k,visits,t,out):
    require(raw(d,"DONE.TXT")==b"OK\r\n",k)
    for suffix in ["","2"][:visits]:
        require(raw(d,"STATUS"+suffix+".TXT")==b"0\r\n" and
                raw(d,"PATH"+suffix+".TXT")==b"C:\\WORLDRAL\r\n",(k,"DOS commands"))
    for c in ("BARZQ" if visits==2 else "BAR"):
        s=DOS.unpack(raw(d,c+".DOS"))
        cwd=s[13].split(b"\0")[0].decode()
        if c=="B":
            b=s
            require(b[:6]==(mode(k) or 3,40 if mode(k)==1 else 80,0,2,25,16) and
                    cwd=="WORLDRAL" and b[8]>0,(k,"initial"))
        else:
            restored(b,s)
            ready=c in "RQ"
            screen(s,ready)
            if k in ("stock-mode1","stock-enter"):
                render(s,out/(("ready" if ready else "dos")+str(s[1])+".png"))
        t["dos"].append((k,c,s[12],s[0],s[1],s[4],s[2],s[3],cwd,s[6]%256,s[6]//256,
                         *s[7:12],*(f"{x:08x}" for x in s[14:22]),digest(s[-1][:s[1]*50])))
    return b

def dispatch(k,ch,visits,setup,t):
    route=[*prof.BOOT,START]
    stages=[2,10,8,5,1]
    if setup:
        route.extend([next(iter(prof.BOOT)),START])
        stages.extend([2,1])
    expected=list(zip(stages,stages[1:]+[255],route))*visits
    require(len(ch)==2*len(expected),(k,"route"))
    for i,(stage,to,exe) in enumerate(expected):
        a,b=ch[2*i:2*i+2]
        require(a[:3]==(0,stage,65535) and b[:3]==(1,to,0) and a[4]==b[4]==exe,(k,i,"EXEC"))
        if stage==1:
            dest=-1 if to==255 else 2
            prev=ch[2*i-1][5]
            if setup and i==6:
                require(struct.unpack_from("<ii",prev,203)==(0,-2),k)
                prev=prev[:203]+struct.pack("<i",1)+prev[207:]
            require(a[5]==prev and len(a[5])==219 and
                    b[5]==a[5][:203]+struct.pack("<ii",dest,-2)+a[5][211:],(k,i,"shared"))
        for j,(op,s,rc,tick,name,state) in enumerate((a,b)):
            cb,cf=struct.unpack_from("<ii",state,203)
            t["events"].append((k,2*i+j,op,s,rc,tick,name,cb,cf,digest(state)))

def fade(rows,selected,dest,previous):
    require(len(rows)==27,"exit length")
    for i,r in enumerate(rows):
        mode=2 if 9<=i<25 else 0
        step=0 if i<9 else 1 if i<25 else 2
        shared=(dest,-2) if i==26 else previous
        require(r[3:12]==(selected,mode,1,dest,max(9-i,0),step,*shared,min(max(i-9,0)*4,63)),
                (i,r,"exit state"))

def menu(k,j,rows,start,end,t):
    n=next(i for i,row in enumerate(rows) if row[5])
    selected=0
    path=[0]
    keys=[]
    dest=2 if k.startswith("setup") and j==1 else -1
    before=(1,-2 if j==2 and k.startswith("setup") else -1)
    require(struct.unpack_from("<ii",start,203)==before and
            struct.unpack_from("<ii",end,203)==(dest,-2),(k,"START handoff"))
    fade(rows[n:],rows[n][3],dest,before)
    for i,r in enumerate(rows):
        require(r[0]==i+1 and r[2]==1 and r[1]>0,(k,i,"elapsed"))
        if i<n:require(r[5:11]==(0,0,10,0,*before),(k,i,"early exit"))
        for index,key in enumerate(KEYS,12):
            require(r[index] in (0,128),(k,i,key))
            if r[index] and (not i or not rows[i-1][index]):
                keys.append(key)
                t["keys"].append((k,j,i+1,i-n,key,r[3],r[1],r[5]))
                if i<n:
                    require(key in ("up","down") and r[1]==700,(k,i,"navigation"))
                    selected=(selected+(1 if key=="down" else -1))%4
                    path.append(selected)
                elif i==n:
                    require(key in KEYS[:3] and (key=="esc" or selected==(1 if dest==2 else 3)),k)
                else:require(k.startswith("late-") and r[4]==2,(k,i,"late input"))
        require(r[3]==selected,(k,i,"selection"))
        if i>=n:t["fade"].append((k,j,i-n,r[3],r[6],r[7],r[8],r[4],r[11],r[9],r[10]))
    want=CASES[k].split()
    if k.startswith("setup"):want=["down","enter"] if j==1 else want[want.index("esc")+1:]
    require(keys==[x for x in want if x in KEYS] and any(rows[n][12:15]),(k,j,keys))
    t["choices"].append((k,j," ".join(keys),"-".join(map(str,path)),dest,n+1,n+10,n+26,n+27,*rows[-1][9:11]))
    return n+1

def audit(root,k,t,out,probe):
    d=root/"recorded"/k
    r=read(d/"report.json")
    check_files(d,r)
    require(r["mode"]==k and r["dosbox"]==prof.DOS and r["status"]==r["illegal"]==0,k)
    require(r["cycles"]==41000 and "memsize=64" in r["settings"] and
            raw(d,"PLAY.BAT")==batch(k) and raw(d,"CHECK.COM")==probe,(k,"fixture"))
    require(r["sha256"]["BEFORE.CFG"]==prof.BASE==r["sha256"]["AFTER.CFG"],(k,"config"))
    visits=2 if k.endswith("again") else 1
    setup=k.removeprefix("stock-").startswith("setup")
    count=visits+int(setup)
    stock=k.startswith("stock-")
    require(CFG in r["reads"] and r["reads"].count("wrf/START/BG_LOGO.RAW")==count and
            r["reads"].count("wrf/SPL/EXTRA.MOD")==count and
            r["reads"].count("wrf/MUSIC/TRACK19.WAV")==visits,(k,"assets"))
    b=shell_tests(d,k,visits,t,out)
    names=set()
    if stock:
        require(not {"MENU.OUT","NEXT.OUT","HANDOFF.BIN"}.intersection(r["sha256"]),k)
    else:
        ch=events(raw(d,"HANDOFF.BIN"))
        dispatch(k,ch,visits,setup,t)
        pairs=[(a[5],z[5]) for a,z in zip(ch[::2],ch[1::2]) if a[1]==1]
        for j,(a,z) in enumerate(pairs,1):
            rows=list(MENU.iter_unpack(raw(d,"MENU.OUT" if j==1 else "NEXT.OUT")))
            pressed=menu(k,j,rows,a,z,t)
            prefix="m" if j==1 else "n"
            for i,update in enumerate([80,pressed,pressed+17,pressed+26]):
                tag=prefix+str(i)
                names.add(tag)
                m=r["frames"][tag]
                check_image(d,tag,m)
                data=raw(d,tag.upper()+".VGA")
                if i==0:require(digest(data)=="fc981f9c9545e50edf57956116abc554ef2300d718f2428d9141eab76e866e17",k)
                if i==1:
                    require(m["rgb_sha256"]==HIGHLIGHT[rows[pressed-1][3]],(k,tag,"highlight"))
                    base=data
                if i>1:
                    require(data[:64000]==base[:64000] and max(data[64000:])==(31 if i==2 else 0),(k,tag))
                t["frames"].append((k,j,m["file"],update,m["indexed_sha256"],m["rgb_sha256"]))
    require(names==set(r["frames"])=={f.stem for f in d.glob("*.png")},(k,"screens"))
    commands=" / ".join(line.split("0.25 ")[1] for line in batch(k).decode().splitlines() if line.startswith("autotype"))
    t["summary"].append((k,"original" if stock else "trace",commands,visits,count,b[0],b[1],0,
                         "C:\\WORLDRAL","unchanged","not-run"))

def whole(root,out):
    out.mkdir(exist_ok=True)
    t={key:[] for key in FIELDS}
    name="builds/trace/patch.json"
    p=read(root/name)
    require(p==read(HERE/name),"manifest")
    for exe,sha in REF.items():
        require(p[exe]["reference"]==sha and p[exe]["experiment"]!=sha,exe)
    with tempfile.TemporaryDirectory() as tmp:
        probes={m:shell(Path(tmp),m) for m in range(4)}
        for k in CASES:audit(root,k,t,out,probes[mode(k)])
    for k,rows in t.items():write(out,k,FIELDS[k].split(),rows)
    print(len(CASES),"cases,",sum(r[3] for r in t["summary"]),"RALLY exits,",
          len(t["choices"]),"observed choices,",len(t["frames"]),"VGA snapshots")

def compare(out,target):
    for f in out.iterdir():
        require(f.read_bytes()==(target/f.name).read_bytes(),(target,f.name))

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--fresh",type=Path)
    parser.add_argument("--write",action="store_true")
    a=parser.parse_args()
    if not a.fresh:
        for v in (0,1,3):
            d=HERE/"pilot"/("stock"+str(v))
            check_files(d,read(d/"report.json"))
            require(raw(d,"PLAY.BAT")==batch("stock-enter"),d)
            with tempfile.TemporaryDirectory() as tmp:
                shell_tests(d,"mode"+str(v),1,{"dos":[]},Path(tmp))
    if a.fresh or a.write:
        root=a.fresh or HERE
        whole(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            whole(HERE,Path(tmp))
            compare(Path(tmp),HERE/"catalog")
