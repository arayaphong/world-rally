"""Report repeatability of full frames and result blocks separately from rule validation."""
import sys
from pathlib import Path
from play import HERE,CASES,digest,events,require
from check import raw,read,write

def compare(fresh,out):
    rows=[]
    for name in [*CASES,"series"]:
        old=HERE/"recorded"/name
        new=fresh/"recorded"/name
        a,b=[read(f/"report.json") for f in (old,new)]
        def record(category,item,x,y):
            rows.append([name,category,item,x,y,int(x==y)])
        for item in ("STATE.BIN","AFTER.CFG"):
            record("input" if item=="STATE.BIN" else "config",item,a["sha256"][item],b["sha256"][item])
        for item in a["sha256"]:
            if item.startswith(("GOV","POST")):
                record("updates" if item.startswith("POST") else "block",item,a["sha256"][item],b["sha256"][item])
        require(a["frames"].keys()==b["frames"].keys() or name=="series",name)
        for item in sorted(set(a["frames"])|set(b["frames"])):
            record("rgb",item,a["frames"].get(item,{}).get("rgb_sha256",""),b["frames"].get(item,{}).get("rgb_sha256",""))
        for i,(x,y) in enumerate(zip(events(raw(old,"HANDOFF.BIN")),events(raw(new,"HANDOFF.BIN")),strict=True)):
            require(x[:3]==y[:3] and x[4]==y[4],(name,i,"route"))
            record("transfer",str(i),digest(x[-1]),digest(y[-1]))
    out.mkdir(exist_ok=True)
    write(out,"repeat","id kind item original_sha256 repeat_sha256 equal".split(),rows)
    for kind in sorted({r[1] for r in rows}):
        eq=[r[-1] for r in rows if r[1]==kind]
        print(kind,sum(eq),"/",len(eq))

if __name__=="__main__":
    compare(*map(Path,sys.argv[1:]))
