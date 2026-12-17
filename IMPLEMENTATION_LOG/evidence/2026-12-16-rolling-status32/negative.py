"""Prove that matching digests alone cannot make a broken explanation pass."""
import gzip,json,tempfile
from verify import HERE,Path,read,digest,raw,audit,FIELDS,BASE,SLOT
def check(case,name,pos):
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        (root/"builds").symlink_to(HERE/"builds")
        d=root/"recorded"/case
        d.mkdir(parents=True)
        saved=HERE/"recorded"/case
        for f in saved.iterdir():
            if f.name not in ("report.json","first-read.json",name+".gz"):
                (d/f.name).symlink_to(f)
        report=read(saved/"report.json")
        if (saved/"first-read.json").exists():
            info=read(saved/"first-read.json")
            if name=="slot":info[hex(SLOT)]="00000000"
            if name=="frame-size":info[hex(BASE+0x81d3c)]="01000000"
            (d/"first-read.json").write_text(json.dumps(info))
        if name in report["sha256"]:
            data=bytearray(raw(saved,name))
            data[pos]^=1
            (d/(name+".gz")).write_bytes(gzip.compress(bytes(data),mtime=0))
            report["sha256"][name]=digest(data)
        (d/"report.json").write_text(json.dumps(report))
        try:audit(root,case,{key:[] for key in FIELDS})
        except ValueError:return
        raise AssertionError((case,name,pos))

for name,pos in [("slot",0),("frame-size",0),("REGS.BIN",28),("REGS.BIN",32),("STATUS.TXT",0)]:
    check("test1-50-5",name,pos)
for pos in (8,16,24,28,32,36,40,44):
    check("test2-50-4","PROBE.BIN",pos)
print("13 deliberately inconsistent records rejected")
