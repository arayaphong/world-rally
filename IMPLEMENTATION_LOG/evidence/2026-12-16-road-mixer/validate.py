"""Verify the ROAD-only runs and correlate them with previous DOSBox traces."""
from road import *
from road_history import warnings,swapped,earlier,match,write,ENTRY,BUFFER
from check import RACE,motion,check_image
import audit as wrap
import re
KEYS="nested-6 live-32000 quiet-22500 edge-1 reset-1 single-6 guard-6 live-22500 live-19500 live-24000 live-27000 nested-4 edge-2 reset-2 wait-6".split()
SLOT=0x1fabd9
FRAME=0x1d573c
VOICE=0x1f3fd0
MIX=0x1fcd6a
FILL=0x2052d6
FIELDS={
    "races":"case mode road dos warnings captured_frames green finish finish_picture vga",
    "nested":"case mode triggered frame channel before inner resume wrong_edi eip road dos",
    "wraps":"case event frame seeded channel sample position end step incoming saved restored_ebp restored_edx used_ebp used_edx start next outside_sample illegal_reads gaps",
    "faults":"case frame esp stack_dword slot ebp esi edi eip engine_sha256",
    "pictures":"case file indexed_sha256 rgb_sha256",
}
def extract(root):
    for f in sorted(root.glob("*-*.TMP")):
        key,kind=f.stem.rsplit("-",1)
        if kind=="AUDIO":continue
        d=root/"recorded"/key
        mem=f.read_bytes()
        require(len(mem)==0x600000,key)
        esp=struct.unpack_from("<I",raw(d,kind+".BIN"),16)[0]
        spans=[(esp-256,384),(FRAME,4),(SLOT,4),(BUFFER-4,4),(VOICE,32),
          (BASE+0x88df6,48),(0x1f39d4,4),(0x1f3ad4,4),(0x1f3bd4,4),(0x1f3cd4,4)]
        data={hex(addr):mem[addr:addr+size].hex() for addr,size in spans}
        if kind=="READ":data["engine"]=digest((root/(key+"-AUDIO.TMP")).read_bytes())
        grid.track.write_json(d/"first.json",data)

def snapshot(d,k,first,t):
    s=read(d/"first.json")
    get=lambda a:bytes.fromhex(s[hex(a)])
    u=lambda a:int.from_bytes(get(a),"little")
    jump=first[0]==first[1]
    _,cx,dx,_,sp,bp,si,di,ip,_=struct.unpack("<10I",raw(d,"JUMP.BIN" if jump else "READ.BIN"))
    stack=get(sp-256)
    at=lambda i:struct.unpack_from("<I",stack,256+i)[0]
    expected=0xfb if k.startswith(("live-","wait-")) else 0xfa
    require(ip==first[1] and u(BUFFER-4)==317 and get(BASE+0x88df6)[0x27]==expected,k)
    if jump:
        require((di,ip) in [swapped(i) for i in range(8)] and u(SLOT)==ip and at(0)==di,k)
        if k=="wait-6":
            probe=int(read(d.parents[1]/"builds"/k/"patch.json")[ROAD]["patch"]["mixer"]["at"],16)
            require(at(-82)==0x1f9e23 and at(-42)==0x868 and
                    0xa5<=at(-46)-BASE-probe<0xaf and at(-50)==MIX,(k,"saved IRQ"))
    else:
        i=(ip-ENTRY)//14
        require(0<=i<317 and ip==ENTRY+14*i and di==BUFFER+2*i and cx==(dx*i)&0xffffffff
            and si==first[0] and u(SLOT)==ENTRY and at(0)&65535==VOICE&65535,k)
        require(s["engine"]==next(m["sample_sha256"] for m in read(WR/"samples.json") if m["file"]=="ENGLAND.MOD")
            and get(VOICE)[2]==34 and [u(a) for a in (0x1f3ad4,0x1f3bd4,0x1f3cd4)]==[12394,46,12392],k)
    t["faults"].append((k,u(FRAME),hex(sp),hex(at(0)),hex(u(SLOT)),hex(bp),hex(si),hex(di),hex(ip),s.get("engine","-")))
    return u(FRAME),bp,dx,at(18),u(0x1f39d4)

def inspect_wrap(d,k,kind,number,pairs,fault,t):
    seed,fix,fired,original,rows=wrap.observations(d)
    forced=kind in ("edge","reset")
    require((seed,fix)==(options("inject-"+str(number))[0] if forced else 0,int(kind=="reset")),k)
    require(bool(fired)==forced and (original<12394 if forced else original==0),k)
    cursor=0
    for n,row in enumerate(rows,1):
        (tick,ch,num,pos,end,step,base,lo,hi,prior,rem,saved,start,dst,bp,dx,
         whole,frac,after,output)=row
        require(ch in (VOICE,VOICE+74) and (num,end,lo,hi)==(34,12392,46,12392) and
                0<=pos<=end and step>0 and divmod((end-pos)<<16,step)==(0,rem),(k,row))
        require(start==base+lo+pos-end and dst==BUFFER and dx==rem and bp==(seed if n==fired else prior),k)
        require((whole,frac)==((step>>16,(step<<16)&0xffffffff) if fix else (bp,dx)),k)
        seq=list(wrap.projected(start,whole,frac))
        require(after==seq[-1][0] and output==BUFFER+634,k)
        points=seq[:-1]
        outside=sum(not base<=a<base+12394 for a,ip in points)
        if fix:require(not outside,k)
        if n==fired:require(ch==VOICE and tick>=100 and end-pos==1 and step>65536,k)
        obs=[]
        for a,ip in points:
            if cursor<len(pairs) and (a,ip)==pairs[cursor]:
                if not cursor:require(fault==(tick,whole,frac,saved,base),(k,fault))
                cursor+=1
                obs.append((a,ip))
        gaps=match(obs,points,64<<20)
        if n==fired and not fix:require(len(obs)>290,k)
        t["wraps"].append((k,n,tick,int(n==fired),6+(ch-VOICE)//74,num,pos,end,hex(step),hex(prior),hex(saved),hex(bp),
            hex(dx),hex(whole),hex(frac),hex(start),hex(after),outside,len(obs),len(gaps)))
    require(cursor==len(pairs),(k,cursor,len(pairs)))

def inspect_nested(d,k,kind,number,rc,dos,jumps,fault,t):
    tag,mode,arm,fired,tick,ch,dest,a,b,c,length=struct.unpack("<8s10I",raw(d,"PROBE.BIN"))
    require(tag==b"R32TEST!" and mode=={"nested":1,"guard":2,"single":0,"wait":3}[kind] and arm==340,k)
    if not fired:
        require(k=="nested-4" and not any((tick,ch,dest,a,b,c,length,rc,dos)),k)
        t["nested"].append((k,mode,0,"-",number,"-","-","-","-","-",rc,dos))
        return
    require(fired==1 and tick>=arm and ch==0x1f3e14+74*number and dest==BUFFER and length==317,k)
    # Channel 4 may fire while the last voice also uses the ordinary mixing path.
    require(a==MIX and b in ((MIX,FILL) if number==4 else ((FILL,) if mode else (MIX,)))
            and c==(a if mode==2 else b),(k,a,b,c))
    wrong,ip=swapped(number)
    if c==FILL:
        require(rc==32 and jumps==[(ip,ip),(ip+1,ip)] and fault[0]==tick,k)
    else:require(rc==0 and not jumps,k)
    t["nested"].append((k,mode,fired,tick,number,hex(a),hex(b),hex(c),
        hex(wrong) if rc else "-",hex(ip) if rc else "-",rc,dos))

def trial(root,k,t):
    kind,number=k.split("-")
    number=int(number)
    d=root/"recorded"/k
    r=read(d/"report.json")
    require(r["key"]==k and r["status"]==0 and r["dosbox"]==prof.DOS,k)
    require({"memsize=64","core=normal","irq=7","sbtype=sbpro2","cpu_cycles_protected="+
        str(number if kind in ("live","quiet") else 22500)}<=set(r["settings"]),k)
    require({"WorldRal/ROAD.EXE","WorldRal/RALLY.EXE","wrf/SPL/ENGLAND.MOD","wrf/MAP/LEVEL00.MAP",
             "wrf/MUSIC/TRACK05.WAV"}<=set(r["reads"]),k)
    for name,h in r["sha256"].items():require(digest(raw(d,name))==h,(k,name))
    require(raw(d,"STATE.BIN")==STATE and raw(d,"CHECK.BAT")==BATCH,k)
    meta=read(root/"builds"/k/"patch.json")
    require(meta==read(HERE/"builds"/k/"patch.json") and
            all(meta[n]["reference"]==race.HASHES[n] for n in (PARENT,ROAD)),k)
    for tag,v in r["frames"].items():
        check_image(d,tag,v)
        t["pictures"].append((k,v["file"],v["indexed_sha256"],v["rgb_sha256"]))
    rc,stage=struct.unpack("<HB",raw(d,"STAGES.OUT"))
    dos=int(raw(d,"STATUS.TXT"))
    require(rc in (0,32) and stage==(255 if rc else 11) and dos==(43 if rc else 0),(k,rc,stage,dos))
    pairs=warnings(raw(d,"dosbox.log").decode(errors="replace"))
    fault=snapshot(d,k,pairs[0],t) if pairs else None
    jumps=pairs[-2:] if rc else []
    if rc:require(jumps[0][1] in {swapped(j)[1] for j in range(8)} and len(jumps)==2 and jumps[0][0]==jumps[0][1] and jumps[1]==(jumps[0][0]+1,jumps[0][1]),k)
    samples=pairs[:-2] if rc else pairs
    if kind in ("live","quiet","edge","reset"):
        inspect_wrap(d,k,kind,number,samples,fault,t)
    else:
        inspect_nested(d,k,kind,number,rc,dos,jumps,fault,t)
        # A run targeting the first problem can also encounter the second.
        if samples:
            tick,bp,dx,saved,start=fault
            require(bp==saved and dx==65536,k)
            seq=list(wrap.projected(start+45,bp,dx))[:-1]
            match(samples,seq,64<<20)
    count=green=finish=end="-"
    if not rc:
        trace=raw(d,"RACE.OUT")
        base,end,count=struct.unpack_from("<3I",trace)
        rows=list(RACE.iter_unpack(trace[12:]))
        require(len(rows)==count and base==BASE and rows[-1][6]==1 and
                len(raw(d,"ROAD.OUT"))==219 and {"drive","end","lap5"}<=set(r["frames"]),k)
        green=next(row[0] for row in rows if row[2]<=0)
        finish=motion(rows,18944,4,0,green,k,[])[5]
        require(0<green<finish<=end<count,k)
    t["races"].append((k,kind,rc,dos,len(pairs),count,green,finish,end,len(r["frames"])))

def verify(root,out):
    out.mkdir(exist_ok=True)
    earlier(out)
    t={name:[] for name in FIELDS}
    for key in KEYS:trial(root,key,t)
    require(any(row[0]=="nested-6" and row[2]==1 for row in t["nested"]),"missing nested trial")
    if root.resolve()==HERE:
        require(any(row[:8]==("nested-4",1,1,1318,4,hex(MIX),hex(MIX),hex(MIX))
                    for row in t["nested"]),"unchanged channel 4 target")
        require(any(row[0]=="live-24000" and row[2:5]==(32,43,312) for row in t["races"]),"natural combined case")
    for name,fields in FIELDS.items():write(out,name,fields.split(),t[name])
    print(len(t["races"]),"runs,",len(t["wraps"]),"zero-length events,",len(t["pictures"]),"VGA images")
if __name__=="__main__":
    if len(sys.argv)>1:
        root=Path(sys.argv[1])
        extract(root)
        verify(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE,Path(tmp))
            for name in [*FIELDS,"previous"]:
                f=name+".csv"
                require((Path(tmp)/f).read_bytes()==(HERE/"catalog"/f).read_bytes(),f)
