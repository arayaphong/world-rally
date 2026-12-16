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
            "summary":"case evidence input outcome result_cb last_scan menu native",
            "events":"case ordinal op stage rc exe result_cb",
        }.items():
            a,b=table(HERE,name),table(root,name)
            require(len(a)==len(b),name)
            for r,s in zip(a,b):
                for col in columns.split():require(r[col]==s[col],(n,r["case"],col))
        for name in ("phases","frames"):
            for which in ("first","current"):
                # Compare the handoff pictures and completed phase order independently of timing jitter.
                data=table(HERE if which=="first" else root,name)
                if name=="frames":
                    sig=[(x["case"],x["moment"],x["rgb_sha256"]) for x in data if x["moment"] in ("final","next")]
                else:
                    sig=[(x["case"],x["phase"],x["terminal"]) for x in data if x["case"]!="late"]
                if which=="first":expected=sig
                else:require(sig==expected,(n,name))
        result.append(table(root,"summary"))
    cols="bios_ticks updates last_phase".split()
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
