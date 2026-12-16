"""Check the old CPU snapshots, every logged read and the new IRQ samples."""
from measure import *
from check import check_image,write
import tempfile,re
MASK=0xffffffff
RAM=64<<20
BLOCK=317
BUFFER=0x1f2d40
ENTRY=0x204420-14*BLOCK
VOICE=0x1f3fd0
WATCH=[f"watch-{i}" for i in range(1,16)]+["carry-1","reload-1"]
TESTS=[f"{mode}-{i}" for mode in ("inject","reset") for i in (1,2,3)]
def messages(d):
    data=raw(d,"dosbox.log")
    pairs=[(int(a,16),int(ip,16)) for a,ip in re.findall(
        rb"\| Illegal read from ([0-9a-f]+), CS:IP +868: +([0-9a-f]+)",data)]
    require(data.count(b"| Illegal read")==len(pairs)==read(d/"report.json")["illegal"]
            and b"Illegal write" not in data,d)
    return pairs

def projected(start,whole,frac):
    for i in range(BLOCK+1):
        yield (start+i*whole+((i*frac)>>32))&MASK,ENTRY+14*i

def historical(k):
    d=OLD/"recorded"/k
    _,cx,dx,_,sp,bp,si,di,ip,_=regs(d)
    snapshot=read(d/"first-read.json")
    stack=bytes.fromhex(snapshot[hex(sp-256)])
    saved=struct.unpack_from("<I",stack,274)[0]
    at=(di-BUFFER)//2
    require(stack[256:258]==struct.pack("<H",VOICE&65535) and
        saved==bp and dx==65536 and cx==at*dx and ip==ENTRY+14*at and
        int.from_bytes(bytes.fromhex(snapshot["0x1fabd9"]),"little")==ENTRY,k)
    start=(si-at*bp)&MASK
    seq=list(projected(start,bp,dx))[:-1]
    bad=[pair for pair in seq if pair[0]>=RAM]
    require(bad==messages(d) and bad[0]==(si,ip) and int(raw(d,"STATUS.TXT"))==0 and
            events(raw(d,"HANDOFF.BIN"))[11][2]==0,k)
    frame=int.from_bytes(bytes.fromhex(snapshot["0x1d56c0"]),"little")
    return k,frame,hex(saved),hex(start),at,hex(si),hex(ip),len(bad)

def sample_info(game):
    matches=[]
    for path in sorted((game/"wrf/SPL").glob("*.MOD")):
        data=path.read_bytes()
        inst=data[50:80]
        if inst[:7]!=b"Engine\0":continue
        length,_,_,start,size=struct.unpack(">HBBHH",inst[22:])
        first=2*int.from_bytes(data[42:44],"big")
        offset=1084+(max(data[952:952+data[950]])+1)*1024+first
        sample=data[offset:offset+2*length]
        matches.append(dict(file=path.name,sha256=digest(data),offset=hex(offset),name="Engine",
            bytes=len(sample),loop_start=start*2,loop_end=(start+size)*2,sample_sha256=digest(sample)))
    return matches

def extract(root):
    modules=sample_info(root/"game")
    grid.track.write_json(root/"samples.json",modules)
    for f in root.glob("*.ram"):
        mem=f.read_bytes()
        d=root/"recorded"/f.stem
        esp=regs(d)[4]
        base=struct.unpack_from("<I",mem,0x1f394c+4*34)[0]
        sample=mem[base:base+12394]
        require(len(mem)==0x600000 and len(sample)==12394,f)
        spans=[(esp,42),(VOICE,32),(0x1fabd9,4),(0x1d56c0,4),(0x1f2d3c,4),
               (0x30b2b4,32)]+[(i+34*4,4) for i in [0x1f394c,0x1f3a4c,0x1f3b4c,0x1f3c4c]]
        grid.track.write_json(d/"fault.json",dict(sample_sha256=digest(sample),
            memory={hex(a):mem[a:a+n].hex() for a,n in spans}))

def observations(d):
    blob=raw(d,"WRAP.BIN")
    marker,n,active,seed,fix,fired,original=struct.unpack_from("<8s6I",blob)
    require(marker==b"WRAPREAD" and 0<=fired<=n<128 and len(blob)==32+n*80,d)
    return seed,fix,fired,original,list(struct.iter_unpack("<20I",blob[32:]))

def fault(d,row,bad,modules):
    _,cx,dx,_,sp,bp,si,di,ip,_=regs(d)
    data=read(d/"fault.json")
    get=lambda a:bytes.fromhex(data["memory"][hex(a)])
    u=lambda a:int.from_bytes(get(a),"little")
    i=(ip-ENTRY)//14
    require((si,ip)==bad[0] and di==BUFFER+2*i and cx==(i*dx)&MASK and
            (bp,dx)==row[16:18] and u(0x1fabd9)==ENTRY and u(0x1d56c0)==row[0] and
            u(0x1f2d3c)==BLOCK and int.from_bytes(get(sp)[:2],"little")==VOICE&65535 and
            struct.unpack_from("<I",get(sp),18)[0]==row[11],d)
    require(get(VOICE)[2]==34 and struct.unpack_from("<II",get(VOICE),4)==(45,12392)
        and struct.unpack_from("<I",get(VOICE),16)[0]==row[5]
        and tuple(u(0x1f39d4+256*j) for j in range(4))==(row[6],12394,46,12392),d)
    require(any(m["sample_sha256"]==data["sample_sha256"] and m["bytes"]==12394 and
            (m["loop_start"],m["loop_end"])==(46,12392) for m in modules),d)

def trial(root,key,modules):
    d=root/"recorded"/key
    r=read(d/"report.json")
    require(r["mode"]==key and r["status"]==0 and r["dosbox"]==prof.DOS and
            {"memsize=64","core=normal","cpu_cycles_protected=41000","irq=7"}<=set(r["settings"]),key)
    for name,h in r["sha256"].items():require(digest(raw(d,name))==h,(key,name))
    require(raw(d,"PLAY.BAT")==cycle.schedule("down") and
            r["sha256"]["BEFORE.CFG"]==r["sha256"]["AFTER.CFG"]==prof.BASE and
            {CFG,"wrf/MAP/LEVEL02.MAP","wrf/MUSIC/TRACK03.WAV"}<=set(r["reads"]),key)
    chain=events(raw(d,"HANDOFF.BIN"))
    require(len(chain)==14 and [s for op,s,*_ in chain if not op]==[2,10,8,5,1,13,1]
            and chain[11][4]==ROLL and chain[13][4]==START and all(ev[2]==0 for ev in chain[1::2])
            and int(raw(d,"STATUS.TXT"))==0,(key,"return"))
    patch=read(root/"builds"/key/"patch.json")
    require(patch==read(HERE/"builds"/key/"patch.json") and
            all(patch[k]["original"]==REF[k] for k in (RALLY,START,ROLL)),key)
    for tag,meta in r["frames"].items():check_image(d,tag,meta)
    last=max(tag for tag in r["frames"] if tag.startswith("d"))
    require("m10080" in r["frames"] and int(last[1:])>=1700,key)
    seed,fix,fired,original,rows=observations(d)
    require((seed,fix)==options(key) and (seed or not fired),key)
    if key in TESTS:require(fired and 0<=original<12394,(key,"edge"))
    else:require(not original,key)
    logs=messages(d)
    table=[]
    all_bad=[]
    for n,row in enumerate(rows,1):
        (tick,ch,num,pos,end,step,base,lo,hi,prior,rem,saved,start,dst,bp,dx,
            whole,frac,after,output)=row
        require((ch,num)==(VOICE,34) and (end,lo,hi)==(12392,46,12392) and base<RAM and
                0<=pos<=end and step>0 and divmod((end-pos)<<16,step)==(0,rem),row)
        require(start==base+lo+pos-end and dst==BUFFER and dx==rem and
                bp==(seed if n==fired else prior),row)
        require((whole,frac)==((step>>16,(step<<16)&MASK) if fix else (bp,dx)),row)
        seq=list(projected(start,whole,frac))
        require(after==seq[-1][0] and output==BUFFER+2*BLOCK,row)
        points=seq[:-1]
        bad=[pair for pair in points if pair[0]>=RAM]
        outside=sum(not base<=addr<base+12394 for addr,_ in points)
        if bad and not all_bad:fault(d,row,bad,modules)
        all_bad+=bad
        if fix:require(outside==0,row)
        if key in TESTS and n==fired:
            require(tick>=100 and end-pos==1 and step>65536 and
                len(bad)==(0 if fix else historical(OLD_CASES[int(key[-1])-1])[-1]),key)
        table.append((key,n,tick,int(n==fired),pos,end,hex(step),hex(prior),hex(saved),
            hex(bp),hex(dx),hex(whole),hex(frac),hex(start),hex(after),outside,len(bad)))
    if root.resolve()==HERE:
        require(all(row[9]==row[11] for row in rows),(key,"saved EBP"))
    require(all_bad==logs,(key,"read sequence",len(logs),len(all_bad)))
    return (key,len(rows),fired,hex(seed),fix,len(logs),chain[11][2],int(raw(d,"STATUS.TXT")),
        last+".png",len(r["frames"])),table

def verify(root,out):
    modules=read(root/"samples.json")
    require(modules==read(HERE/"samples.json"),"modules")
    results=[trial(root,key,modules) for key in WATCH+TESTS]
    runs=[r for r,_ in results]
    wraps=[w for _,rows in results for w in rows]
    old=[historical(k) for k in OLD_CASES]
    require(sum(r[-1] for r in old)==1522,"historical count")
    if root.resolve()==HERE:
        natural=[(w[0],w[2],w[-1]) for w in wraps if not w[3]]
        require(natural==[("watch-11",847,0),("watch-13",1172,306),("inject-3",394,299)],natural)
        require(sum(r[-1] for r in runs)==230,"VGA count")
    out.mkdir(exist_ok=True)
    write(out,"previous","case frame saved_ebp inferred_start first_index address ip reads".split(),old)
    write(out,"runs","case zero_count seed_row seed reload reads rolling dos last_demo vga".split(),runs)
    write(out,"wraps",("case event frame seeded position end step prior_ebp saved_ebp restored_ebp "
          "restored_edx used_ebp used_edx first next outside_sample illegal_reads").split(),wraps)
    print(len(old),"previous cases,",sum(r[-1] for r in old),"previous reads,",len(runs),
          "new runs,",len(wraps),"wraps,",sum(r[5] for r in runs),"new reads,",sum(r[-1] for r in runs),"frames")

if __name__=="__main__":
    if len(sys.argv)==2:
        root=Path(sys.argv[1])
        extract(root)
        verify(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            verify(HERE,Path(tmp))
            for name in ["runs","wraps","previous"]:
                path=name+".csv"
                require((HERE/"catalog"/path).read_bytes()==(Path(tmp)/path).read_bytes(),name)
