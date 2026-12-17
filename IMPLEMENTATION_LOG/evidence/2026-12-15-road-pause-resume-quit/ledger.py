"""Index successful and unsuccessful observer runs, retaining diagnostic traces separately."""
import csv
import gzip
import json
import sys
from pathlib import Path
from verify import HERE,raw,read


def main(root,out):
    out.mkdir(parents=True,exist_ok=True)
    diagnostics={"patches":{},"attempts":{},"logs":{}}
    selected=set()
    with (out/"attempts.csv").open("w") as stream:
        table=csv.writer(stream,lineterminator="\n")
        table.writerow("batch id cycles exit illegal stages capture archived native".split())
        for report in sorted(root.rglob("recorded/*/report.json")):
            f=report.parent
            group=str(f.parent.parent.relative_to(root))
            key=f.name
            r=read(report)
            patch=read(f.parent/"patch.json")
            diagnostics["patches"][group]=patch
            details=dict(report=r,log=raw(f,"dosbox.log").decode(errors="replace"),
                         plan=raw(f,"PLAN.BIN").hex(),state=raw(f,"STATE.BIN").hex())
            for filename in ("STAGES.OUT","GUEST.LOG","STATUS.TXT"):
                if filename in r["sha256"]:
                    details[filename]=raw(f,filename).hex()
            diagnostics["attempts"][group+"/"+key]=details
            archived=(HERE/"recorded"/key/"report.json").read_bytes()==report.read_bytes()
            if archived:
                selected.add(key)
            table.writerow([group,key,r["cycles"],r["status"],r["illegal"],details.get("STAGES.OUT",""),
                            "PASS" if r["complete"] else "FAIL",int(archived),"UNTESTED"])
    for log in sorted(root.glob("*.log")):
        diagnostics["logs"][log.name]=log.read_text(errors="replace")
    (out/"attempts.json.gz").write_bytes(gzip.compress(json.dumps(diagnostics,sort_keys=True).encode(),mtime=0))
    print("archived",len(selected),"total",len(diagnostics["attempts"]))


if __name__=="__main__":
    main(Path(sys.argv[1]),Path(sys.argv[2]))
