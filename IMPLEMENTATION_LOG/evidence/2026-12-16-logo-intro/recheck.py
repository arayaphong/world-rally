"""Store repeat captures without duplicate files and independently audit each replay."""
import argparse,csv,tempfile,shutil
from verify import HERE,FIELDS,CASES,read,require,Path,whole,write

def save(source,target):
    for k in CASES:
        folder=target/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        src=source/"recorded"/k
        for f in src.iterdir():
            original=first/f.name
            if not original.exists() or original.read_bytes()!=f.read_bytes():
                shutil.copyfile(f,folder/f.name)
        shutil.copyfile(source/"builds"/k/"patch.json",folder/"patch.json")
    shutil.copytree(source/"catalog",target/"catalog")

def verify_repeat(source,root):
    for k in CASES:
        folder=root/"recorded"/k
        folder.mkdir(parents=True)
        first=HERE/"recorded"/k
        report=read(source/k/"report.json")
        for name in ["report.json",*(f+".gz" for f in report["sha256"]),
                     *(m["file"] for m in report["frames"].values())]:
            saved=source/k/name
            (folder/name).symlink_to(saved if saved.exists() else first/name)
        build=root/"builds"/k
        build.mkdir(parents=True)
        (build/"patch.json").symlink_to(source/k/"patch.json")
    whole(root,root/"catalog")
    for k in FIELDS:
        name=k+".csv"
        require((root/"catalog"/name).read_bytes()==(source/"catalog"/name).read_bytes(),name)

def table(folder,name):
    return list(csv.DictReader((folder/"catalog"/(name+".csv")).read_text().splitlines()))

def compare(out,all_runs):
    result=[]
    for n,root in enumerate(all_runs,1):
        if n>1:
            with tempfile.TemporaryDirectory() as tmp:verify_repeat(root,Path(tmp))
        for name,columns in {
            "summary":"case source input split_trigger bigi_scan outcome result_cb menu native",
            "events":"case ordinal op stage rc exe cb cf shared_sha256",
        }.items():
            a,b=table(HERE,name),table(root,name)
            require(len(a)==len(b),name)
            for r,s in zip(a,b):
                for col in columns.split():require(r[col]==s[col],(n,r["case"],col))
        def signature(folder):
            return [(x["case"],x["file"],x["rgb_sha256"]) for x in table(folder,"frames")
                    if x["file"] in ("f101.png","f301.png","final.png","next.png")]
        require(signature(HERE)==signature(root),(n,"VGA"))
        result.append(table(root,"summary"))
    cols="fade_ticks split_ticks split_updates first_press bigi_ticks bigi_updates".split()
    write(out,"repeat",["case","outcome"]+[f"{col}_{i+1}" for col in cols for i in range(len(result))],
          [[rows[0]["case"],rows[0]["outcome"]]+[r[c] for c in cols for r in rows] for rows in zip(*result)])
    print("Compared",len(CASES),"outcomes across",len(result),"runs")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--save",type=Path)
    p.add_argument("--as-run",choices=("second","third"))
    a=p.parse_args()
    if a.save:
        require(a.as_run,"--as-run")
        save(a.save,HERE/a.as_run)
    with tempfile.TemporaryDirectory() as tmp:
        roots=[HERE,HERE/"second",HERE/"third"]
        compare(Path(tmp),[x for x in roots if x.exists()])
        ref=HERE/"catalog/repeat.csv"
        if a.save:shutil.copyfile(Path(tmp)/"repeat.csv",ref)
        require((Path(tmp)/"repeat.csv").read_bytes()==ref.read_bytes(),"repeat table")
