"""Replay verification for a second series, comparing each image and result to the first run."""
import argparse,tempfile
from pathlib import Path
from verify import HERE,HEAD,digest,require,raw,read,templates,verify_series,write,events

def compare(root,out):
    tables={k:[] for k in HEAD}
    original=HERE/"recorded"
    initial=raw(original/"save-1","BEFORE.CFG")
    verify_series(root/"recorded",initial,tables,templates())
    rows=[]
    for step in tables["sequence"]:
        key=step[0]
        new=root/"recorded"/key
        ref=original/key
        for file in ["BEFORE.CFG","AFTER.CFG","LOADED.CFG","CUPS.OUT","POST.OUT","GOV.IN","GOV.OUT"]:
            if (ref/(file+".gz")).exists():
                x,y=[digest(raw(f,file)) for f in [ref,new]]
                rows.append([key,file,x,y,int(x==y)])
        a,b=[read(f/"report.json")["frames"] for f in [ref,new]]
        require(a.keys()==b.keys(),key)
        for tag in sorted(a):
            x,y=a[tag]["rgb_sha256"],b[tag]["rgb_sha256"]
            rows.append([key,tag+".png",x,y,int(x==y)])
        x,y=[digest(b"".join(row[-1] for row in events(raw(f,"HANDOFF.BIN")))) for f in [ref,new]]
        rows.append([key,"blocks",x,y,int(x==y)])
    out.mkdir(exist_ok=True)
    write(out,"comparison","id item first_sha256 second_sha256 same".split(),rows)
    write(out,"sequence",HEAD["sequence"].split(),tables["sequence"])
    print("Repeated 14 launches,",sum(r[-1] for r in rows),"of",len(rows),"items identical")

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--fresh",type=Path)
    args=parser.parse_args()
    if args.fresh:
        compare(args.fresh,args.fresh/"catalog")
    else:
        with tempfile.TemporaryDirectory() as tmp:
            compare(HERE/"recheck",Path(tmp))
            for file in ["comparison.csv","sequence.csv"]:
                require((Path(tmp)/file).read_bytes()==(HERE/"recheck/catalog"/file).read_bytes(),file)
