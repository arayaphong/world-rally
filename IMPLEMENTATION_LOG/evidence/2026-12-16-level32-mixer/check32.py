"""Correlate the IRQ stack, buffer, task-local registers and every faulty read."""
from session import *
from road_history import warnings,write,swapped
from check import RACE,motion,check_image
from variant import MODES

KEYS="original nested-340 wait-340 guard-340 plain-340 restore-340 nested-920 wait-920 select-340 replay-340 select-1000 match-340".split()
MASK=0xffffffff
MIX=0x1fcd6a
FILL=0x2052d6
SLOT=0x1fabd9
TICK=0x1d573c
BUF=0x1f2d40
FALSE=BUF+74
TABLE=0x1f394c
ORIG=warnings(EXTRA["log"])
COLUMNS={
"runs":"case triggered tick target_before target_inner target_resume warnings full_reads tail_reads jump road dos frames finish end vga",
"tracks":"case saved_esi saved_ebp saved_edx active6 active7 eligible irq_ip full_sp saved_edi remaining false_edi sample position end step tail_count route predicted_ip",
"errors":"case stop frame esp ebx ebp esi edi eip slot",
"match":"index old_address old_ip new_address new_ip same_pair",
"frames":"case file indexed_sha256 rgb_sha256",
"comparison":"case warnings common_ips common_pairs last_ip"}
def word(a,n=0):
    return struct.unpack_from("<I",a,n)[0]
def regs(d,tag):return struct.unpack("<10I",raw(d,tag+".BIN"))

def extract(root):
    for f in sorted(root.glob("*-*.TMP")):
        key,tag=f.stem.rsplit("-",1)
        d=root/"recorded"/key
        mem=f.read_bytes()
        sp=regs(d,tag)[4]
        require(len(mem)==0x300000 and 256<=sp<0x2fff00,f)
        regions=[(TICK,4),(SLOT,4),(BUF-4,4),(FALSE,32),(sp-192,256),
            (0x1f9df6,48),(0x2000ff,1),(0x1f3f86,3*74)]
        sample=mem[FALSE+2]
        regions.extend((TABLE+sample*4+256*j,4) for j in range(4))
        grid.track.write_json(d/(tag+".json"),{hex(a):mem[a:a+n].hex() for a,n in regions})

def state(d,tag,t):
    v=read(d/(tag+".json"))
    data=lambda a:bytes.fromhex(v[hex(a)])
    val=lambda a:word(data(a))
    r=regs(d,tag)
    t["errors"].append((d.name,tag,val(TICK),*(hex(r[j]) for j in [4,3,5,6,7,8]),hex(val(SLOT))))
    require(val(BUF-4)==317 and (tag!="JUMP" or val(SLOT)==r[8]),(d.name,tag))
    return r,data,val

def destination(di,loop):
    remaining=((BUF+634-di)&MASK)>>1
    return ((0x204420-14*remaining) if loop else (0x205a44-6*remaining))&MASK

def trace(d,k,kind,info,blob,pairs,t):
    tick=word(blob,20)
    r,get,u=state(d,"FULL",t)
    first=pairs.index((r[6],r[8]))
    require(u(TICK)==tick and u(SLOT)==MIX and r[8]==MIX+14 and r[7]==BUF+2 and
            r[5]==0xba703ca and r[6]==0x740008+r[5] and r[3]>>8==0x1f3f,k)
    require(get(FALSE)==blob[88:120] and get(0x2000ff)==b"\x18",k)
    sp=r[4]
    stack=lambda i:word(get(sp-192),192+i)
    require(stack(0)==BUF and stack(4)==3 and word(blob,36)==BUF and word(blob,52)==0x1f3f86
            and word(blob,68)==3 and word(blob,32)==MIX and word(blob,64)==FILL,k)
    irq="-"
    if kind!="nested":
        lo,hi=map(lambda x:int(x,16),info["spin"])
        require(stack(-84)==0x1f9e23 and stack(-44)==0x868 and lo<=stack(-48)<hi and
                word(blob,40)==0x740008 and word(blob,44)==0xba703ca and r[2]==word(blob,56),k)
        irq=hex(stack(-48))
    require((r[1],r[2])==(r[2],0x22e if kind=="nested" else word(blob,56)),k)
    full=[((0x740008+i*r[5]+((i*r[2])>>32))&MASK,MIX+i*14) for i in range(317)]
    full=[point for point in full if point[0]>=32<<20]
    require(len(full)==312 and pairs[first:first+312]==full==ORIG[:312],k)
    # POP BX consumes the first 2 bytes of the saved EDI, misaligning the next pops.
    di=word(get(sp-192),194)
    fake=(r[3]&0xffff0000)+(stack(0)&65535)+74
    require(di==0x3001f and fake==FALSE,k)
    predicted=full[:]
    num=pos=end=step="-"
    count=0
    loop=False
    if (d/"TAIL.BIN.gz").exists():
        tail,load,val=state(d,"TAIL",t)
        block=load(fake)
        num=block[2]
        pos,end,step=word(block,4),word(block,8),word(block,16)
        require(block[0] and 0<=end-pos<0x80000000 and step>0,k)
        count=((end-pos)<<16)//step
        require(0<count<317 and tail[4]==sp and tail[7]==di and tail[3]&65535==0x8a,k)
        # Buffer samples 37-46 all receive 0x3f18 except sample 44, which was readable.
        for j in (0,2,4,6,8,10,16,18):
            old=int.from_bytes(blob[88+j:90+j],"little")
            require(int.from_bytes(block[j:j+2],"little")==((old+0x3f18)&65535),k)
        base,size,begin,limit=[val(TABLE+num*4+256*j) for j in range(4)]
        loop=begin!=limit
        start=(base+pos)&MASK
        ip=0x201144-count*14
        require(tail[5]==step>>16 and tail[2]==(step<<16)&MASK and tail[6]==start and
                tail[8]==val(SLOT)==ip and (tail[1],val(TICK))==(0,tick),k)
        predicted.extend(((start+((i*step)>>16))&MASK,ip+14*i) for i in range(count))
        if not loop:
            cursor=pos+((count*step)>>16)
            if cursor>size:cursor=begin
            addr=(base+cursor-(step>>16))&MASK
            if addr>=32<<20:predicted.append((addr,0x2044e2))
    else:
        # Negative remaining distance dispatches to fill without a partial block.
        pre=blob[88:120]
        pos,end,step=[word(pre,j)+0x3f183f18 for j in (4,8,16)]
        require(pos>end,k)
    next_di=di+2*count
    jump=destination(next_di,loop)
    j,_,last=state(d,"JUMP",t)
    require(j[7]==next_di and j[8]==jump and last(TICK)==tick,k)
    predicted.extend([(jump,jump),(jump+1,jump)])
    require(pairs[first:]==predicted,(k,len(predicted),len(pairs)-first,pairs[-3:],predicted[-3:]))
    if kind in ("match","select"):
        require(count==11 and jump==0xff5af784 and len(predicted)==325,k)
    if kind=="match":
        require(predicted==ORIG,k)
        t["match"].extend((i,hex(a),hex(ip),hex(b),hex(jp),int((a,ip)==(b,jp)))
                          for i,((a,ip),(b,jp)) in enumerate(zip(ORIG,predicted),1))
    t["tracks"].append((k,hex(word(blob,40)),hex(word(blob,44)),hex(word(blob,56)),blob[72],blob[80],
        word(blob,120),irq,hex(sp),hex(stack(0)),stack(4),hex(di),num,hex(pos),hex(end),hex(step),
        count,"loop" if loop else "fill",hex(jump)))
    return len(full),count

def trial(root,k,t):
    d=root/"recorded"/k
    report=read(d/"report.json")
    meta=read(root/"builds"/k/"patch.json")
    require(meta==read(HERE/"builds"/k/"patch.json") and meta[ROAD]["reference"]==race.HASHES[ROAD],k)
    require(report["key"]==k and report["dosbox"]==prof.DOS and
        {"core=normal","memsize=32","irq=7","cpu_cycles_protected=21500"}<=set(report["settings"]),k)
    if report.get("collector")=="interrupted":
        require(k in ("guard-340","plain-340") and report["reads"] is None and report["status"] is None
            and report["mounted"]=={name:meta[name]["experiment"] for name in (ROAD,PARENT)}
            and b"exited normally]" in raw(d,"dosbox.log"),k)
    else:
        require(report["status"]==0 and {"WorldRal/ROAD.EXE","wrf/MAP/LEVEL32.MAP",
                "wrf/MUSIC/TRACK04.WAV","wrf/SPL/NEWYORK.MOD"}<=set(report["reads"]),k)
    for n,h in report["sha256"].items():require(digest(raw(d,n))==h,(k,n))
    require(raw(d,"STATE.BIN")==STATE and raw(d,"CHECK.BAT")==BATCH,k)
    for tag,v in report["frames"].items():
        check_image(d,tag,v)
        t["frames"].append((k,v["file"],v["indexed_sha256"],v["rgb_sha256"]))
    pairs=warnings(raw(d,"dosbox.log").decode(errors="replace"))
    if k.startswith(("select-","match-","replay-")):
        ips=sum(a[1]==b[1] for a,b in zip(pairs,ORIG))
        both=sum(a==b for a,b in zip(pairs,ORIG))
        t["comparison"].append((k,len(pairs),ips,both,hex(pairs[-1][1])))
        if root.resolve()==HERE and k.startswith("select-"):
            require((len(pairs),ips,both)==(325,325,314),k)
    rc,stage=struct.unpack("<HB",raw(d,"STAGES.OUT"))
    dos=int(raw(d,"STATUS.TXT"))
    require((rc,stage,dos) in [(32,255,43),(0,11,0)],k)
    before=inner=resume=tick=fired=jump="-"
    full=count=0
    if k=="original":
        require(meta[ROAD]["experiment"]==ARCHIVE["patches"]["extra"][ROAD]["experiment"],k)
    else:
        kind,frame=k.split("-")
        data=raw(d,"PROBE.BIN")
        info=meta[ROAD]["patch"]["sound"]
        marker,mode,arm,fired,tick,before,inner,resume=struct.unpack_from("<8s7I",data)
        require(len(data)==128 and marker==b"L15TEST!" and mode==MODES[kind] and arm==int(frame)
            and fired==1 and tick>=arm and before==FILL and word(data,68)==3 and data[80],k)
        require(inner==(FILL if kind=="plain" else MIX) and
            resume==(FILL if kind in ("plain","guard","restore") else MIX),k)
        if resume==MIX:
            require(rc==32,k)
            full,count=trace(d,k,kind,info,data,pairs,t)
    if (d/"OTHER.BIN.gz").exists():
        other,_,_=state(d,"OTHER",t)
        require((other[6],other[8]) in pairs,k)
        if k=="plain-340" and root.resolve()==HERE:
            require(other[8]==0x2032d8 and other[2]==65536,k)
            start=(other[6]-other[5])&MASK
            seq=[((start+i*other[5])&MASK,0x2032ca+14*i) for i in range(317)]
            require(pairs==[a for a in seq if a[0]>=32<<20],k)
    frames=finish=end="-"
    if rc:
        jump=pairs[-1][1]
        require(pairs[-2:]==[(jump,jump),(jump+1,jump)],k)
        if not full:
            _,_,val=state(d,"JUMP",t)
            require(jump in [swapped(i)[1] for i in range(8)] and (k=="original" or val(TICK)>tick),k)
    else:
        race_data=raw(d,"RACE.OUT")
        base,end,frames=struct.unpack_from("<3I",race_data)
        rows=list(RACE.iter_unpack(race_data[12:]))
        require(frames==len(rows) and base==BASE and "end" in report["frames"] and rows[-1][6]==1,k)
        green=next(x[0] for x in rows if x[2]<=0)
        finish=motion(rows,16000,5,0,green,k,[])[6]
        require(green<finish<=end<frames,k)
    t["runs"].append((k,fired,tick,*[hex(x) if isinstance(x,int) else x for x in (before,inner,resume)],
        len(pairs),full,count,hex(jump) if rc else "-",rc,dos,frames,finish,end,len(report["frames"])))

def verify(root,out):
    out.mkdir(exist_ok=True)
    t={n:[] for n in COLUMNS}
    require(digest(EXTRA["log"].encode())==read(HERE/"reference.json")["report"]["sha256"]["dosbox.log"]
            and len(ORIG)==325,"extra/32")
    for k in KEYS:trial(root,k,t)
    require(len(t["match"])==325,"missing match")
    for name in COLUMNS:write(out,name,COLUMNS[name].split(),t[name])
    print(len(t["runs"]),"sessions,",len(t["tracks"]),"reversed dispatches,",
          len(t["frames"]),"VGA pictures,",sum(x[-1] for x in t["match"]),"matched address pairs")

if __name__=="__main__":
    if len(sys.argv)>1:
        root=Path(sys.argv[1])
        extract(root)
        verify(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE,Path(tmp))
            for name in COLUMNS:
                csv=name+".csv"
                require((Path(tmp)/csv).read_bytes()==(HERE/"catalog"/csv).read_bytes(),csv)
