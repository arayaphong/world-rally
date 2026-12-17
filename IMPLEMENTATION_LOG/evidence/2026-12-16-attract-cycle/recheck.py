"""Verify repeat captures by restoring duplicate files as temporary links to the first run."""
import argparse,csv,tempfile,shutil
from verify import digest,raw,events,ROLL, HERE,compare,CASES,read,require,Path,whole,write
VISITS=[k for k in CASES if k!="live"]

def save(source,target):
    for k in VISITS:
        folder=target/"recorded"/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        for f in (source/"recorded"/k).iterdir():
            original=first/f.name
            if not original.exists() or original.read_bytes()!=f.read_bytes():
                shutil.copyfile(f,folder/f.name)
    for k in VISITS:
        folder=target/"builds"/k
        folder.mkdir(parents=True)
        shutil.copyfile(source/"builds"/k/"patch.json",folder/"patch.json")
    whole(source,target/"catalog",VISITS)

def check(source):
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        (root/"builds").symlink_to(source/"builds")
        for k in VISITS:
            d=root/"recorded"/k
            d.mkdir(parents=True)
            src=source/"recorded"/k
            report=read(src/"report.json")
            for name in ["report.json",*(f+".gz" for f in report["sha256"]),
                         *(m["file"] for m in report["frames"].values())]:
                saved=src/name
                (d/name).symlink_to(saved if saved.exists() else HERE/"recorded"/k/name)
        whole(root,root/"catalog",VISITS)
        compare(root/"catalog",source/"catalog")

def table(root,name):
    return list(csv.DictReader((root/"catalog"/(name+".csv")).read_text().splitlines()))

def compare_case(k,root,control=False):
    other="control-"+k if control else k
    pairs={"timeline":"ordinal stage exe level scene_cb_in scene_cb_out next_stage",
           "events":"index op stage child status circuit cb cf marker"}
    if not control:
        pairs.update(menus="tag row cb_in fade_in pending_stage",demo="tag level scan_in final_scan outcome",
                     score="tag scan_in scan_out action pages",intro="tag scan_in scan_out outcome cb_out")
    for name,fields in pairs.items():
        a=[r for r in table(HERE,name) if r["case"]==k]
        b=[r for r in table(root,name) if r["case"]==other]
        for x,y in zip(a,b,strict=True):
            for key in fields.split():
                require(x[key]==y[key],(name,k,root,key))
    return next(r["seconds"] for r in table(root,"summary") if r["case"]==other)

def diagnostics():
    rows=[]
    for d in sorted((HERE/"diagnostics").glob("illegal*")):
        r=read(d/"report.json")
        ch=events(raw(d,"HANDOFF.BIN"))
        require(r["illegal"]==2 and ch[-1][0:3]==(1,1,32) and ch[-1][4]==ROLL,d)
        require(raw(d,"STATUS.TXT").strip()==b"43",d)
        for f,sha in r["sha256"].items():require(digest(raw(d,f))==sha,d)
        lines=[s.split("Illegal read from ")[1].split(",")[0] for s in raw(d,"dosbox.log").decode().splitlines()
               if "Illegal read from " in s]
        which=sum(ev[0]==0 and ev[4]==ROLL for ev in ch)-1
        rows.append((d.name,r["mode"],"D"+str(which),len(raw(d,f"D{which}.OUT"))//48,
                     " ".join(lines),32,43))
    return rows

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--save",type=Path,nargs=2)
    a=p.parse_args()
    roots=[HERE/"second",HERE/"third"]
    if a.save:
        for src,target in zip(a.save,roots):save(src,target)
    for root in roots:check(root)
    rows=[]
    for first in table(HERE,"summary"):
        k=first["case"]
        if k not in CASES:continue
        extra=[compare_case(k,root) for root in roots] if k in VISITS else ["-","-"]
        rows.append((k,first["levels"],first["seconds"],compare_case(k,HERE,True),*extra))
    with tempfile.TemporaryDirectory() as tmp:
        write(Path(tmp),"repeat","case levels trace_seconds control_seconds second_seconds third_seconds".split(),rows)
        write(Path(tmp),"warnings","folder case tag samples illegal_reads child_status dos_status".split(),diagnostics())
        for f in Path(tmp).glob("*.csv"):
            target=HERE/"catalog"/f.name
            if a.save:shutil.copyfile(f,target)
            require(target.read_bytes()==f.read_bytes(),f)
    print("6 route pairs and two extra sets of 5 cases agree")
if __name__=="__main__":main()
