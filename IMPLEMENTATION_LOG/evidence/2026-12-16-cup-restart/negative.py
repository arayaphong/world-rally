"""Independently falsify decoded observations, keeping source files untouched."""
from verify import (HERE,HEAD,CHAIN,templates,raw,read,require,events,boot_case,
                    save_case,verify_series,file_activity,menu_output,restart,with_mask)
from unittest.mock import patch

def reject(tag,reason,fn,*args):
    try:
        fn(*args)
    except ValueError as exc:
        require(reason in str(exc),(tag,exc))
        print("rejected",tag)
        return
    raise AssertionError(tag)

def tests():
    tables={k:[] for k in HEAD}
    rec=HERE/"recorded"
    refs=templates()
    for k,bits in [("3",2),("7",3),("repeat1",0),("loss7",15),("option",7)]:
        parent,result=CHAIN[k]
        f=rec/("save-"+k)
        def altered(folder,item):
            data=raw(folder,item)
            return with_mask(data,bits) if folder==f and item=="AFTER.CFG" else data
        with patch("verify.raw",altered):
            reject("save-"+k,"saved bits",save_case,f,result,parent,raw(f,"BEFORE.CFG"),tables)
    for key,file,ofs,reason in [
        ("7","LOADED.CFG",57,"disk vs loaded"),("7","AFTER.CFG",57,"disk vs loaded"),
        ("3","CUPS.OUT",64,"live mask"),("3","CUPS.OUT",118*68+40,"accept"),
        ("8","CUPS.OUT",117*68+12,"key"),("7","HANDOFF.BIN",12*291+72+199,"handoff")]:
        f=rec/f"boot-{key}-3"
        def corrupt(folder,item):
            data=bytearray(raw(folder,item))
            if item==file:data[ofs]^=1
            return bytes(data)
        with patch("verify.raw",corrupt):
            reject(file+" "+reason,reason,boot_case,f,3,key,raw(f,"BEFORE.CFG"),tables,refs)
    f=rec/"boot-7-3"
    with patch("verify.region",return_value=refs[3,"LOCKED"]):
        reject("stale caption","trophy",boot_case,f,3,"7",raw(f,"BEFORE.CFG"),tables,refs)
    c=events(raw(f,"HANDOFF.BIN"))
    reject("wrong cup selector","selection block",menu_output,"test",c[-3][-1],c[-1][-1],2,True)
    report=read(rec/"io-shortcut/report.json")
    report["io"].append(["WorldRal/SETUP/SETUP.CFG","modify"])
    reject("shortcut writes CFG","write phase",file_activity,report,"shortcut",tables)
    def different(path):
        r=read(path)
        if path.parent.name=="seq-01":
            r["before_stat"][3]+=1
        return r
    with patch("verify.read",different):
        reject("broken CFG chain","continuity",verify_series,rec,raw(rec/"seq-00","BEFORE.CFG"),tables,refs)

if __name__=="__main__":
    tests()
