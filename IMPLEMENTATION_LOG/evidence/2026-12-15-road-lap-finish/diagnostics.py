"""Bundle the reports and logs of all attempts, including discarded runs."""
from check import raw,read,write
from pathlib import Path
import gzip
import json
import sys


def collect(root,out):
    out.mkdir(exist_ok=True)
    logs={f.name:f.read_text(errors="replace") for f in root.glob("*.log")}
    trials=[]
    details={}
    patches={}
    for report in sorted(root.rglob("recorded/??/report.json")):
        f=report.parent
        r=read(report)
        group=str(f.parent.parent.relative_to(root))
        key=group+"/"+f.name
        patch=read(f.parent/"patch.json")
        patches[group]=patch
        log=raw(f,"dosbox.log").decode(errors="replace")
        errors=[s for s in log.splitlines() if "Illegal read" in s or "Illegal write" in s]
        kind="GOV" if group.startswith(("score","govtest")) else "repeat" if "/" in group else "race"
        mode=r.get("prepared",0)
        reason="ok" if r["complete"] else "timeout" if r["status"] is None else "illegal" if errors else "missing"
        details[key]=dict(report=r,log=log,guest=raw(f,"GUEST.LOG").decode(errors="replace")
                          if (f/"GUEST.LOG.gz").exists() else None)
        trials.append([key,kind,r["option"],mode,r["cycles"],len(patch["GO/GOV.EXE"]["patch"]["hooks"])>1,
                       group in ("frames","window0","again"),r["status"],len(errors),
                       "PASS" if r["complete"] else "FAIL",reason,"UNTESTED"])
    write(out,"trials","id kind option prepared cycles screen windows exit errors capture reason native".split(),trials)
    data=json.dumps(dict(logs=logs,details=details,patches=patches),sort_keys=True).encode()
    (out/"runs.json.gz").write_bytes(gzip.compress(data,mtime=0))


if __name__=="__main__":
    collect(Path(sys.argv[1]),Path(sys.argv[2]))
