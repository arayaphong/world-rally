"""Reconstruct the second collection from diagnostics, changed data and shared files."""
import csv,gzip,json,shutil,tempfile
from pathlib import Path
from verify import HERE,CASES,require,verify
from compare import compare

def restore(root):
    archive=HERE/"recheck"
    details=json.loads(gzip.decompress((archive/"details.json.gz").read_bytes()))
    seen=set()
    with (archive/"attempts.csv").open() as stream:
        for rec in csv.DictReader(stream):
            key=rec["retained"]
            if not key:continue
            require(key not in seen,key)
            seen.add(key)
            run=details[rec["trial"]]
            f=root/"recorded"/key
            shutil.copytree(HERE/"recorded"/key,f)
            if (archive/key).is_dir():
                shutil.copytree(archive/key,f,dirs_exist_ok=True)
            (f/"report.json").write_text(json.dumps(run["report"]))
            for name,data in [("HANDOFF.BIN",bytes.fromhex(run["samples"]["HANDOFF.BIN"])),
                              ("dosbox.log",run["log"].encode())]:
                (f/(name+".gz")).write_bytes(gzip.compress(data,mtime=0))
    require(seen==set(CASES)|{"series"},"incomplete repeat")
    verify(root,root/"catalog")
    compare(root,root/"catalog")
    for file in ["summary.csv","repeat.csv"]:
        require((archive/file).read_bytes()==(root/"catalog"/file).read_bytes(),file)
    for file in ["scores.csv","awards.csv","final.csv"]:
        require((HERE/"catalog"/file).read_bytes()==(root/"catalog"/file).read_bytes(),file)

if __name__=="__main__":
    with tempfile.TemporaryDirectory() as tmp:
        restore(Path(tmp))
