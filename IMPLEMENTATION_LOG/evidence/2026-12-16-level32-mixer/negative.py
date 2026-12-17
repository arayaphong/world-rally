"""Check that a wrong probe, stack, sample record or final destination is rejected."""
from check32 import HERE,Path,tempfile,read,raw,digest,trial,COLUMNS
import json,gzip
def reject(key,name,at):
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp)
        (root/"builds").symlink_to(HERE/"builds")
        d=root/"recorded"/key
        d.mkdir(parents=True)
        src=HERE/"recorded"/key
        for f in src.iterdir():
            if f.name not in (name+".gz",name,"report.json"):
                (d/f.name).symlink_to(f)
        meta=read(src/"report.json")
        if name.endswith(".json"):
            saved=read(src/name)
            data=bytearray.fromhex(saved[at[0]])
            data[at[1]]^=1
            saved[at[0]]=data.hex()
            (d/name).write_text(json.dumps(saved))
        else:
            data=bytearray(raw(src,name))
            data[at]^=1
            meta["sha256"][name]=digest(data)
            (d/(name+".gz")).write_bytes(gzip.compress(data,mtime=0))
        (d/"report.json").write_text(json.dumps(meta))
        try:trial(root,key,{n:[] for n in COLUMNS})
        except (ValueError,AssertionError):return
        raise AssertionError((key,name,at))

tests=[("match-340","PROBE.BIN",i) for i in (0,8,12,16,20,24,28,32,36,40,44,52,56,64,68,88)]
tests+=[("match-340",file,pos) for file,pos in
        [("STATUS.TXT",0),("STAGES.OUT",0),("FULL.BIN",24),("TAIL.BIN",28),("JUMP.BIN",32),
         ("JUMP.json",("0x1fabd9",1)),("TAIL.json",("0x1f2d8a",4)),("TAIL.json",("0x1f2d8a",16))]]
tests+=[("select-340","FULL.json",("0xf52c",192+pos)) for pos in (-84,-48,-44,0,4)]
tests+=[("nested-340","STATE.BIN",0),("restore-340","PROBE.BIN",32)]
for args in tests:reject(*args)
print(len(tests),"modified records rejected")
