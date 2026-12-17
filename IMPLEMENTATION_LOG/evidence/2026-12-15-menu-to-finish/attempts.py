"""Keep discarded trials separate. Include DOSBox log, handoff bytes, inputs and manifest."""
import csv, gzip, json, sys
from pathlib import Path
from drive import HERE, digest, require
from collect import events

def main(root,out,recorded=HERE/"recorded"):
    out.mkdir(exist_ok=True,parents=True)
    detail={}
    with (out/"attempts.csv").open("w") as stream:
        table=csv.writer(stream,lineterminator="\n")
        table.writerow("id cycles dosbox_exit dos_status access_errors events last_exe last_event last_code last_lap accepted".split())
        for f in sorted(root.glob("**/runtime.json")):
            path=f.parent
            w=path/"work"
            if not (w/"HANDOFF.BIN").exists():
                continue
            key=str(path.relative_to(root))
            runtime=json.loads(f.read_text())
            files={a.name:digest(a.read_bytes()) for a in w.iterdir() if a.is_file()}
            snapshots={name:(w/name).read_bytes().hex() for name in
                       ("HANDOFF.BIN","STATUS.TXT","PLAY.BAT","GUEST.LOG","RALLY.OUT") if name in files}
            log=(w/"dosbox.log").read_text(errors="replace")
            detail[key]=dict(runtime=runtime,files=files,selected_hex=snapshots,log=log,
                             patch=json.loads((path/"patch.json").read_text()))
            entries=events((w/"HANDOFF.BIN").read_bytes())
            k,stage,code,_,exe,_=entries[-1]
            status=(w/"STATUS.TXT").read_text().strip() if "STATUS.TXT" in files else ""
            last=max((int(a[3]) for a in files if a.startswith("LAP") and a.endswith(".VGA")),default="")
            errors=log.count("Illegal read")+log.count("Illegal write")
            accepted=recorded/key/"report.json"
            if accepted.exists():
                require(json.loads(accepted.read_text())["sha256"]["HANDOFF.BIN"]==files["HANDOFF.BIN"],key)
            table.writerow([key,runtime["cycles"],runtime["status"],status,errors,len(entries),
                            exe,"return" if k else "exec",code if k else "",last,int(accepted.exists())])
    (out/"details.json.gz").write_bytes(gzip.compress(json.dumps(detail,sort_keys=True).encode(),mtime=0))
    print(len(detail),"attempts")

if __name__=="__main__":
    main(*map(Path,sys.argv[1:]))
