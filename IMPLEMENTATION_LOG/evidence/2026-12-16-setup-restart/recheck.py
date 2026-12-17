"""Verify repeat captures by restoring duplicate files as temporary links to the first run."""
import argparse,csv,tempfile,shutil
from verify import HERE,FIELDS,CASES,read,require,Path,whole,write
VISITS=[k+str(v) for k in CASES for v in (1,2)]

def save(source,target):
    for k in VISITS:
        folder=target/"recorded"/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        for f in (source/"recorded"/k).iterdir():
            original=first/f.name
            if not original.exists() or original.read_bytes()!=f.read_bytes():
                shutil.copyfile(f,folder/f.name)
    for k in ("control","trace"):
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
        for key in FIELDS:
            name=key+".csv"
            require((root/"catalog"/name).read_bytes()==(source/"catalog"/name).read_bytes(),name)
            if key in ("summary","restart","keys","frames","changes"):
                require((HERE/"catalog"/name).read_bytes()==(source/"catalog"/name).read_bytes(),name)

def table(folder):
    return list(csv.DictReader((folder/"catalog/visits.csv").read_text().splitlines()))

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--save",type=Path,nargs=2)
    a=p.parse_args()
    roots=[HERE,HERE/"second",HERE/"third"]
    if a.save:
        for source,target in zip(a.save,roots[1:]):save(source,target)
    for root in roots[1:]:check(root)
    rows=[]
    for group in zip(*(table(d) for d in roots)):
        first=group[0]
        require(all(r['closing_cfg']==first['closing_cfg'] and r['keys']==first['keys'] for r in group),first['case'])
        rows.append((first["case"],first["visit"],first["closing_cfg"],*(r[c] for c in ("setup_ticks","setup_updates") for r in group)))
    with tempfile.TemporaryDirectory() as tmp:
        write(Path(tmp),"repeat","case visit cfg_sha256 ticks1 ticks2 ticks3 updates1 updates2 updates3".split(),rows)
        target=HERE/"catalog/repeat.csv"
        if a.save:shutil.copyfile(Path(tmp)/"repeat.csv",target)
        require(target.read_bytes()==(Path(tmp)/"repeat.csv").read_bytes(),"repeat")
    print("All",len(CASES),"cases agree across three sets of paired launches")

if __name__=="__main__":main()
