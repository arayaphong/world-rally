"""Reject invalid records even when their digests are recomputed."""
from audit import trial,HERE,Path,tempfile,read,raw,digest
import json,gzip
def reject(key,name,at):
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        (root/"builds").symlink_to(HERE/"builds")
        src=HERE/"recorded"/key
        dest=root/"recorded"/key
        dest.mkdir(parents=True)
        for f in src.iterdir():
            if f.name not in (name+".gz","report.json"):
                (dest/f.name).symlink_to(f)
        data=bytearray(raw(src,name))
        data[at]^=1
        meta=read(src/"report.json")
        meta["sha256"][name]=digest(data)
        (dest/"report.json").write_text(json.dumps(meta))
        (dest/(name+".gz")).write_bytes(gzip.compress(data,mtime=0))
        try:trial(root,key,read(HERE/"samples.json"))
        except ValueError:return
        raise AssertionError((key,name,at))
cases=[("inject-1","WRAP.BIN",i) for i in (0,8,16,20,24,36,40,44,48,60,72,80,88,96,104,108)]
cases += [("reset-1","WRAP.BIN",i) for i in (96,100)]
cases += [("inject-3","WRAP.BIN",112+64),("inject-1","REGS.BIN",20),("reset-3","STATUS.TXT",0)]
for args in cases:reject(*args)
print(len(cases),"inconsistent records rejected")
