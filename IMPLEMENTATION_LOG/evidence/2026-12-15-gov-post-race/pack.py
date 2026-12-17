"""Collect complete DOSBox executions, retaining a separate record of all attempts."""
import gzip,json,shutil,sys,tempfile
from pathlib import Path
from play import CASES,build,require,grid
from retries import selected
from check import read,raw,write

def pack(root,out):
    runs=selected(root)
    require(runs.keys()==CASES.keys(),"missing standalone cases")
    rec=out/"recorded"
    diag=out/"diagnostics"
    rec.mkdir(parents=True)
    diag.mkdir()
    for series in [False,True]:
        with tempfile.TemporaryDirectory() as tmp:
            build(root/"game",Path(tmp),{0} if series else set(range(6)),series)
            target=rec/("series-patch.json" if series else "patch.json")
            shutil.copyfile(Path(tmp)/"patch.json",target)
    entries,details=[],{}
    for path in sorted(root.glob("*/recorded/*/report.json")):
        f=path.parent
        group=f.parents[1]
        name=group.name
        if name=="pack":continue
        report=read(path)
        log=raw(f,"dosbox.log")
        key=name+"/"+f.name
        if name.startswith("series") and report["complete"] and not name.startswith(("seriesnone","seriesfx")):
            runs.setdefault("series",f)
        selected_name=next((n for n,folder in runs.items() if f==folder),"")
        if selected_name:
            manifest=read(rec/("series-patch.json" if selected_name=="series" else "patch.json"))
            patches=read(group/"patch.json")
            require(all(manifest[k]==v for k,v in patches.items()),key)
            shutil.copytree(f,rec/selected_name)
        samples={file:raw(f,file).hex() for file in ("HANDOFF.BIN","STATE.BIN","STATUS.TXT","BEFORE.CFG","AFTER.CFG")
                 if file in report["sha256"]}
        details[key]=dict(report=report,patch=read(group/"patch.json"),log=log.decode(errors="replace"),samples=samples)
        entries.append([key,report["cycles"],report["status"],report["illegal"],len(samples.get("HANDOFF.BIN",""))//582,
                        report["complete"],selected_name])
    require("series" in runs,"no successful series with default audio")
    write(diag,"attempts","trial cycles exit illegal events complete retained".split(),entries)
    (diag/"details.json.gz").write_bytes(gzip.compress(json.dumps(details).encode(),mtime=0))
    print(len(entries),"attempts,",len(runs),"retained")

if __name__=="__main__":
    pack(*map(Path,sys.argv[1:]))
