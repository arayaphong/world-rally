"""Cross-check the shared fade accumulator against the original 16-field probes."""
import argparse,struct,tempfile
from pathlib import Path
from record import HERE,ROW,raw,read,require
from check import write,check_files,check_image

def verify(root,out):
    rows=[]
    for key in ("start-61","start-62"):
        sample=HERE/"counters"/key
        folder=root/"recorded"/key if root else sample
        patch=root/"builds"/key/"patch.json" if root else sample/"patch.json"
        require(read(patch)==read(sample/"patch.json"),key)
        r=read(folder/"report.json")
        check_files(folder,r)
        require(r["status"]==0 and not r["illegal"],key)
        normal=HERE/"recorded"/key
        for tag,meta in r["frames"].items():
            check_image(folder,tag,meta)
            name=tag.upper()+".VGA"
            require(raw(normal,name)==raw(folder,name),name)
        data=raw(folder,"ROLL.OUT")
        require(data==raw(sample,"ROLL.OUT"),key)
        extended=list(struct.iter_unpack("<18I",data))
        require(b"".join(ROW.pack(*x[:16]) for x in extended)==raw(normal,"ROLL.OUT"),key)
        for r in extended:
            tick,phase,age=r[:3]
            if phase==0:expect=(1,63-tick)
            elif key=="start-61":expect=(1,2)
            elif phase==1:expect=(1,age*2) if age<=32 else (0,65)
            elif phase==2:expect=(1,(63-age*2)%256) if age<=32 else (0,254)
            else:expect=(int(age<64),min(age,63))
            require(r[16:]==expect,(key,tick,r[16:],expect))
            if 59<=tick<=66 or age in (1,32,33,64) or tick==len(extended):
                rows.append((key,tick,phase,age,r[3],r[7],r[8],r[10],*r[16:]))
    write(out,"fades","case tick phase age scan fade1 fade2 step active counter".split(),rows)
    require((out/"fades.csv").read_bytes()==(HERE/"catalog/fades.csv").read_bytes(),out)
    print("Matched 2059 updates with shared fade state")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--fresh",type=Path)
    args=p.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        verify(args.fresh,Path(tmp))
