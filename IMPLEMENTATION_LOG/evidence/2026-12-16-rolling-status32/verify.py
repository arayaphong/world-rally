"""Verify the 32/43 signature separately from other DOSBox warnings."""
import re,struct,tempfile,argparse
from record import Path,HERE,REF,ROLL,RALLY,START,CFG,cycle,grid,events,digest,raw,read,require,prof
from check import check_image,write

BASE=0x171000
MIX=BASE+0x81d40
SLOT=BASE+0x89bd9
CHANNEL=BASE+0x82e14
N=317
MIX_ENTRY=BASE+0x8cec0-14*N
FILL_ENTRY=BASE+0x94a44-6*N
NATURAL=[prefix+kind+str(i) for prefix in ("","cli-") for kind in ("stock","trace") for i in range(1,5)]
TESTS=[f"test{mode}-{start}" for start in ("100","280","50-3","50-4","50-5","50-6") for mode in range(3)]
FIELDS={"summary":"case rolling_status dos_status illegal_reads first_read first_eip outcome demo_samples vga",
        "nested":"case mode armed_at fired_at channel channel_ptr edi frames slot_before slot_after_call slot_resume rolling_status",
        "faults":"case frame esp stack_dword edi jump_slot eip channel predicted",
        "mapping":"original_case level first_read inferred_channel controlled_case controlled_eip child dos wav offset length",
        "frames":"case png indexed_sha256 rgb_sha256"}
def predicted(channel):
    # PUSH BX then POP EDI instead of POP BX + POP EDI.
    swapped=((MIX&65535)<<16)|((CHANNEL+74*channel)&65535)
    remaining=((MIX+2*N-swapped)&0xffffffff)>>1
    return swapped,(BASE+0x94a44-6*remaining)&0xffffffff

def u32(s,i):return struct.unpack_from("<I",s,i)[0]

def slices(root):
    for f in sorted(root.glob("*.ram")):
        d=root/"recorded"/f.stem
        data=f.read_bytes()
        esp=u32(raw(d,"REGS.BIN"),16)
        require(len(data)==0x600000 and 256<=esp<len(data)-192,f)
        spans=[(esp-256,448),(BASE+0x646c0,4),(MIX-4,4),(SLOT,4),
               (BASE+0x88df6,48),(BASE+0x89c9f,90),(BASE+0x9346c,130)]
        evidence={hex(at):data[at:at+n].hex() for at,n in spans}
        grid.track.write_json(d/"first-read.json",evidence)

def verify_fault(d,k,first,t):
    regs=struct.unpack("<10I",raw(d,"REGS.BIN"))
    sp,edi,ip=regs[4],regs[7],regs[8]
    state=read(d/"first-read.json")
    get=lambda a:bytes.fromhex(state[hex(a)])
    require(u32(get(MIX-4),0)==N,(k,"block length"))
    jump=u32(get(SLOT),0)
    require(u32(get(BASE+0x89c9f),0x89cf5-0x89c9f)==SLOT,k)
    frame=u32(get(BASE+0x646c0),0)
    stack=get(sp-256)
    word=u32(stack,256)
    ch=next((i for i in range(8) if predicted(i)==(edi,ip)),None)
    if first==ip:
        require(ch is not None and jump==ip and edi==word,(k,"bad dispatch"))
        if k=="trace1" and (HERE/"recorded"/k)==d:
            require(frame==223 and u32(stack,246)==BASE+0x89ce4 and u32(stack,250)==0x868 and
                    u32(stack,256-46)==BASE+0x88e23,(k,"nested IRQ trace"))
    else:
        require(0x201180<=ip<0x204420 and regs[6]==first,(k,"sample read",hex(ip)))
    t["faults"].append((k,frame,hex(sp),hex(word),hex(edi),hex(jump),hex(ip),
                        ch if ch is not None else "-",hex(predicted(ch)[1]) if ch is not None else "-"))
    return ip

def audit(root,k,t):
    d=root/"recorded"/k
    r=read(d/"report.json")
    require(r["mode"]==k and r["dosbox"]==prof.DOS and r["status"]==0,(k,"host"))
    require(r["cycles"]==41000 and "memsize=64" in r["settings"] and "irq=7" in r["settings"],k)
    for name,h in r["sha256"].items():require(digest(raw(d,name))==h,(k,name))
    require(raw(d,"PLAY.BAT")==cycle.schedule("down") and r["sha256"]["BEFORE.CFG"]==
            r["sha256"]["AFTER.CFG"]==prof.BASE and CFG in r["reads"],(k,"fixture"))
    manifest=read(root/"builds"/k/"patch.json")
    for name in (RALLY,ROLL,START):
        require(manifest[name]["original"]==REF[name],(k,name))
        if name==ROLL:require((manifest[name]["patched"]==REF[name])==k.startswith("stock"),k)
        if name==START:require((manifest[name]["patched"]==REF[name])==("trace" not in k),k)
    if (HERE/"builds"/k/"patch.json").exists():
        require(manifest==read(HERE/"builds"/k/"patch.json"),k)
    log=raw(d,"dosbox.log")
    illegal=[int(x,16) for x in re.findall(rb"\| Illegal read from ([0-9a-f]+)",log)]
    require(len(illegal)==r["illegal"] and b"Illegal write" not in log,k)
    ip=verify_fault(d,k,illegal[0],t) if illegal else None
    ch=events(raw(d,"HANDOFF.BIN"))
    require(len(ch) in (12,14) and ch[11][4]==ROLL,(k,"chain"))
    rc=ch[11][2]
    dos=int(raw(d,"STATUS.TXT"))
    require(rc in (0,32) and dos==(43 if rc else 0),(k,"status"))
    seq=[2,10,8,5,1,13]+([] if rc else [1])
    require([s for op,s,*_ in ch if not op]==seq and ch[11][1]==1,k)
    require(all(ev[2]==0 for i,ev in enumerate(ch) if i%2 and i!=11),k)
    require("wrf/MAP/LEVEL02.MAP" in r["reads"] and "wrf/MUSIC/TRACK03.WAV" in r["reads"],k)
    if rc:require(illegal==[ip,ip+1],(k,"signature"))
    if k.startswith("test"):
        marker,mode,arm,fired,tick,voice,edi,before,after,resume,n=struct.unpack("<8s10I",raw(d,"PROBE.BIN"))
        require(marker==b"R32TEST!" and fired==1 and tick>=arm and edi==MIX and n==N,k)
        chan,rem=divmod(voice-CHANNEL,74)
        design=list(map(int,k[4:].split("-")))
        require(rem==0 and design[:2]==[mode,arm] and (len(design)==2 or chan==design[2]),k)
        require(before==MIX_ENTRY and after==(FILL_ENTRY if mode else MIX_ENTRY) and
                resume==(FILL_ENTRY if mode==1 else MIX_ENTRY),(k,"slot"))
        require(rc==(32 if mode==1 else 0) and (mode!=1 or ip==predicted(chan)[1]),k)
        t["nested"].append((k,mode,arm,tick,chan,hex(voice),hex(edi),n,hex(before),hex(after),hex(resume),rc))
    for tag,m in r["frames"].items():
        check_image(d,tag,m)
        t["frames"].append((k,m["file"],m["indexed_sha256"],m["rgb_sha256"]))
    rows="-"
    if "trace" in k:
        rows=len(raw(d,"D0.OUT"))//48
        require(("m10080" in r["frames"])==(rc==0),(k,"menu"))
    outcome="status32" if rc else "returned-with-reads" if illegal else "returned"
    t["summary"].append((k,rc,dos,len(illegal),hex(illegal[0]) if illegal else "-",
                        hex(ip) if ip else "-",outcome,rows,len(r["frames"])))
    return rc,ip

def whole(root,out):
    t={k:[] for k in FIELDS}
    results={k:audit(root,k,t) for k in NATURAL+TESTS}
    for case,info in read(HERE/"audio.json").items():
        old=cycle.HERE/"diagnostics"/case
        hit=int(re.search(rb"Illegal read from ([0-9a-f]+)",raw(old,"dosbox.log"))[1],16)
        chan=next(i for i in range(8) if predicted(i)[1]==hit)
        name=f"test1-50-{chan}"
        rc,ip=results[name]
        require(digest(raw(old,"GUEST.LOG"))==info["guest_sha256"] and ip==hit and rc==32 and
                events(raw(old,"HANDOFF.BIN"))[-1][2]==rc and int(raw(old,"STATUS.TXT"))==43,case)
        t["mapping"].append((case,"03" if case=="illegal-5" else "02",hex(hit),chan,name,hex(ip),
                             rc,43,info["track"],info["offset"],info["length"]))
    out.mkdir(exist_ok=True)
    for key,rows in t.items():write(out,key,FIELDS[key].split(),rows)
    print(len(t["summary"]),"runs,",len(t["nested"]),"controlled trials,",len(t["mapping"]),
          "previous addresses matched,",len(t["frames"]),"VGA frames")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--fresh",type=Path)
    p.add_argument("--write",action="store_true")
    a=p.parse_args()
    if a.fresh or a.write:
        root=a.fresh or HERE
        slices(root)
        whole(root,root/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            whole(HERE,Path(tmp))
            for name in FIELDS:
                f=name+".csv"
                require((Path(tmp)/f).read_bytes()==(HERE/"catalog"/f).read_bytes(),f)
