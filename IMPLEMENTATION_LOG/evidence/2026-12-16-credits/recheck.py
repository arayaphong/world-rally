"""Retain differing files only, rehydrate the second run in a temporary directory."""
import argparse,shutil,tempfile
from pathlib import Path
from verify import HERE,MAIN,FIELDS,whole,read,require
SECOND=HERE/"second"

def save(root):
    for k in MAIN:
        folder=SECOND/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        src=root/"recorded"/k
        for f in src.iterdir():
            baseline=first/f.name
            if not baseline.exists() or baseline.read_bytes()!=f.read_bytes():
                shutil.copyfile(f,folder/f.name)
    shutil.copytree(root/"catalog",SECOND/"catalog")

def check(root):
    for k in MAIN:
        folder=root/"recorded"/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        report=read(SECOND/k/"report.json")
        for name in ["report.json",*(f+".gz" for f in report["sha256"]),
                     *(m["file"] for m in report["frames"].values())]:
            source=SECOND/k/name
            (folder/name).symlink_to(source if source.exists() else first/name)
        build=root/"builds"/k
        build.mkdir(parents=True)
        (build/"patch.json").symlink_to(first/"patch.json")
    whole(root,root/"catalog")
    for n in FIELDS:
        name=n+".csv"
        require((root/"catalog"/name).read_bytes()==(SECOND/"catalog"/name).read_bytes(),name)

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--save",type=Path)
    args=p.parse_args()
    if args.save:save(args.save)
    with tempfile.TemporaryDirectory() as tmp:check(Path(tmp))
