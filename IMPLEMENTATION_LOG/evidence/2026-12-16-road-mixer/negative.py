"""Corrupt the evidence and refresh file digests before checking the invariants."""
from validate import trial,HERE,Path,tempfile,read,raw,digest,FIELDS
import json,gzip
def reject(key,name,at):
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        (root/"builds").symlink_to(HERE/"builds")
        src=HERE/"recorded"/key
        dest=root/"recorded"/key
        dest.mkdir(parents=True)
        for f in src.iterdir():
            if f.name not in (name+".gz","report.json","first.json"):
                (dest/f.name).symlink_to(f)
        meta=read(src/"report.json")
        if name!="first.json":
            data=bytearray(raw(src,name))
            data[at]^=1
            meta["sha256"][name]=digest(data)
            (dest/(name+".gz")).write_bytes(gzip.compress(data,mtime=0))
        if (src/"first.json").exists():
            vals=read(src/"first.json")
            if name=="first.json":vals[at]="00000000"
            (dest/"first.json").write_text(json.dumps(vals))
        (dest/"report.json").write_text(json.dumps(meta))
        try:trial(root,key,{n:[] for n in FIELDS})
        except (ValueError,AssertionError):return
        raise AssertionError((key,name,at))

cases=[("wait-6","PROBE.BIN",i) for i in (0,8,12,16,20,24,28,32,36,40,44)]
cases += [("edge-1","WRAP.BIN",i) for i in (0,16,20,24,40,44,48,60,72,80,88,96,104,108)]
cases += [("guard-6","PROBE.BIN",40),("nested-6","JUMP.BIN",28),("nested-6","first.json","0x1fabd9"),
          ("reset-1","WRAP.BIN",96),("reset-2","WRAP.BIN",100),("live-24000","READ.BIN",20),
          ("quiet-22500","STATUS.TXT",0),("single-6","STATE.BIN",15),("wait-6","STAGES.OUT",0)]
for args in cases:reject(*args)
print(len(cases),"inconsistent records rejected")
