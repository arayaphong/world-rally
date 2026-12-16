"""Compare LE and on-disk mixer ranges, keep ROAD instructions and check the previous DOS runs."""
from road import HERE,WR,OLD,race,grid,ROAD,Path,sys,require,read,digest,BASE,gzip,subprocess,tempfile
from check import write
import json,re
MASK=0xffffffff
ENTRY=0x2032ca
BUFFER=0x1f2d40
def swapped(ch):
    edi=((BUFFER&65535)<<16)|((0x1f3e14+74*ch)&65535)
    size=((BUFFER+634-edi)&MASK)>>1
    return edi,(0x205a44-6*size)&MASK

def compare(game,out):
    pair=[]
    for name,expected in [(ROAD,race.HASHES[ROAD]),("ROLLING.EXE",read(WR/"builds/watch-13/patch.json")["ROLLING.EXE"]["original"])]:
        src=(game/"WorldRal"/name).read_bytes()
        le=race.load_le(src)
        require(digest(src)==expected and le.data_file_offset==0xde00,name)
        pair.append((src,le.image))
    records=[]
    for start,end in [(0x88df6,0x94a59),(0x98c75,0x98cb0)]:
        for pos,label,delta in [(0,"file",0xde00),(1,"LE",0)]:
            a,b=(item[pos][start+delta:end+delta] for item in pair)
            require(a==b and len(a)==end-start,label)
            records.append((label,hex(start+delta),hex(end+delta),len(a),digest(a),digest(b)))
    write(out,"comparison","type start exclusive_end bytes road_sha256 rolling_sha256".split(),records)
    lines=[f"; {ROAD} SHA256 {digest(pair[0][0])} data 0xde00"]
    with tempfile.TemporaryDirectory() as tmp:
        f=Path(tmp)/"image"
        f.write_bytes(pair[0][1])
        for a,b in [(0x88df6,0x88e35),(0x89c08,0x89cf9),(0x8ceb2,0x8cf7f),
                    (0x90136,0x90259),(0x922ca,0x922e6),(0x93412,0x934ee),
                    (0x94a38,0x94a59),(0x98c75,0x98c7a)]:
            block=subprocess.check_output(["objdump","-D","-b","binary","-mi386","-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",f],text=True)
            lines.extend(x.rstrip() for x in block.splitlines() if ":" in x and "\t" in x)
    (out/"ROAD.asm").write_text("\n".join(lines)+"\n")

def warnings(log):
    reads=[(int(addr,16),int(ip,16)) for addr,ip in re.findall(
        r"\| Illegal read from ([0-9a-f]+), CS:IP +868: *([0-9a-f]+)",log)]
    require(len(reads)==log.count("| Illegal read") and "Illegal write" not in log,"unexpected diagnostics")
    return reads

def blocks(pairs):
    groups=[]
    for addr,ip in pairs:
        require(ENTRY<=ip<0x204420 and (ip-ENTRY)%14==0,hex(ip))
        if not groups or ip<=groups[-1][-1][1]:groups.append([])
        groups[-1].append((addr,ip))
    return groups

def match(obs,seq,limit):
    beyond=[(a,ip) for a,ip in seq if a>=limit]
    gaps=[pair for pair in beyond if pair not in obs]
    require([p for p in beyond if p not in gaps]==obs and all(a>>24==0xd0 for a,_ in gaps),
            (obs[:2],beyond[:2],gaps[:3]))
    return gaps

def earlier(out):
    archive=json.loads(gzip.decompress((race.HERE/"diagnostics/runs.json.gz").read_bytes()))
    rows=[]
    for key,d in archive["details"].items():
        if "| Illegal read" not in d["log"]:continue
        report=d["report"]
        m=archive["patches"][key.rsplit("/",1)[0]][ROAD]
        require(m["reference"]==race.HASHES[ROAD] and "memsize=32" in d["log"],key)
        h=report["sha256"]
        status=next(((child,dos) for child,dos,stages in [(32,43,[32,0,255]),(0,0,[0,0,11,0,0,6,0,0,255])]
            if h.get("STAGES.OUT")==digest(bytes(stages)) and h.get("STATUS.TXT")==digest(f"{dos}\r\n".encode())),None)
        if not status:require(report["status"] is None and "STATUS.TXT" not in h,key)
        pairs=warnings(d["log"])
        first,ip=pairs[0]
        channel=next((ch for ch in range(8) if swapped(ch)[1]==ip),None)
        missed=[]
        steps=[]
        if channel is not None:
            require(pairs==[(ip,ip),(ip+1,ip)] and status==(32,43),key)
            kind="jump"
        elif key=="extra/32":
            require(ip==0x1fcd78 and pairs[-2][0]==0xff5af784 and status==(32,43),key)
            kind="other"
        else:
            kind="sample"
            for chunk in blocks(pairs):
                a,i=chunk[0]
                b,j=chunk[1]
                require(j==i+14,key)
                delta=(b-a)&MASK
                start=(a-(i-ENTRY)//14*delta)&MASK
                seq=[((start+n*delta)&MASK,ENTRY+n*14) for n in range(317)]
                missed+=match(chunk,seq,32<<20)
                steps.append(hex(delta))
            require(status in (None,(0,0)),key)
        rows.append((key,report.get("prepared",0),kind,len(pairs),hex(first),hex(ip),
            channel if channel is not None else "-","/".join(steps) or "-",
            "/".join(hex(a) for a,_ in missed) or "-",*(status or ("-","-"))))
    write(out,"previous","run prepared signature reads first ip channel inferred_steps gaps road dos".split(),rows)
    print(len(archive["details"]),"records,",len(rows),"with warnings")
if __name__=="__main__":compare(*map(Path,sys.argv[1:]))
