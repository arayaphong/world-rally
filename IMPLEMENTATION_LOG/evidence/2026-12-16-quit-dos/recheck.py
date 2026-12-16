"""Verify repeat captures by restoring duplicate files as temporary links to the first run."""
import argparse,csv,tempfile,shutil
from verify import HERE,compare,CASES,read,require,Path,whole,write
VISITS=list(CASES)

def save(source,target):
    for k in VISITS:
        folder=target/"recorded"/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        for f in (source/"recorded"/k).iterdir():
            original=first/f.name
            if not original.exists() or original.read_bytes()!=f.read_bytes():
                shutil.copyfile(f,folder/f.name)
    for k in ("trace",):
        folder=target/"builds"/k
        folder.mkdir(parents=True)
        shutil.copyfile(source/"builds"/k/"patch.json",folder/"patch.json")
    shutil.copytree(source/"catalog",target/"catalog")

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
        whole(root,root/"catalog")
        compare(root/"catalog",source/"catalog")
        for name in ("summary.csv","fade.csv","ready80.png","ready40.png","dos80.png","dos40.png"):
            require((HERE/"catalog"/name).read_bytes()==(source/"catalog"/name).read_bytes(),name)

def table(folder,name):
    return list(csv.DictReader((folder/"catalog"/(name+".csv")).read_text().splitlines()))

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--save",type=Path,nargs=2)
    a=p.parse_args()
    roots=[HERE,HERE/"second",HERE/"third"]
    if a.save:
        for source,target in zip(a.save,roots[1:]):save(source,target)
    for root in roots[1:]:check(root)
    rows=[]
    for name,ignore in [("choices",{"pressed","fade","black","stored"}),("frames",{"update"}),
                        ("dos",{"bios_tick"}),("events",{"bios_tick"})]:
        for group in zip(*(table(d,name) for d in roots),strict=True):
            first=group[0]
            for field in first.keys()-ignore:
                require(all(r[field]==first[field] for r in group),(name,first["case"],field))
            if name=="dos" and first["sample"] in ("A","Z"):
                rows.append((first["case"],first["sample"],first["mode"],first["screen_sha256"],
                             *(r["bios_tick"] for r in group)))
    with tempfile.TemporaryDirectory() as tmp:
        write(Path(tmp),"repeat","case sample mode screen_sha256 tick1 tick2 tick3".split(),rows)
        target=HERE/"catalog/repeat.csv"
        if a.save:shutil.copyfile(Path(tmp)/"repeat.csv",target)
        require(target.read_bytes()==(Path(tmp)/"repeat.csv").read_bytes(),"repeat")
    print(len(CASES),"cases agree across 3 sets,",3*len(rows),"returns to DOS")

if __name__=="__main__":main()
