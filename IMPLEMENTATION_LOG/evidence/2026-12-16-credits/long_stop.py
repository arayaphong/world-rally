"""Observe the unmodified credit program past the ordinary idle duration."""
import argparse
from record import HERE,Path,prof,batch_for,build,raw,read,require,SOURCE,play,monitor,events,CRED,digest
from check import check_files,check_image

def check(folder):
    d=folder/"recorded/stock-mid"
    r=read(d/"report.json")
    baseline=HERE/"recorded/stock-mid"
    patch=read(folder/"builds/stock-mid/patch.json")
    require(patch==read(baseline/"patch.json") and patch[CRED]["experiment"]==play.REF[CRED],"stock")
    require(r["timeout"]==200 and r["status"] is None and not r["illegal"] and r["dosbox"]==prof.DOS,"timeout")
    check_files(d,r)
    require(raw(d,"PLAY.BAT")==batch_for("stock-mid"),"schedule")
    require(r["reads"]==read(baseline/"report.json")["reads"],"opens")
    for name in ("GOV.IN","GOV.OUT","BEFORE.CFG","AFTER.CFG","POST.OUT","W.VGA","R.VGA","F.VGA"):
        require(raw(d,name)==raw(SOURCE,name),name)
    for tag,meta in r["frames"].items():check_image(d,tag,meta)
    def route(f):
        return [a[:3]+a[4:] for a in events(raw(f,"HANDOFF.BIN"))]
    require(route(d)==route(baseline) and len(route(d))==3,"CREDITS did not stay active")
    print("Stock CREDITS still active after 200 seconds")

if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("--fresh",type=Path)
    p.add_argument("--dosbox",type=Path)
    a=p.parse_args()
    if a.dosbox:
        root,db=a.fresh.resolve(),a.dosbox.resolve()
        require(digest(db.read_bytes())==prof.DOS,"DOSBox")
        root.mkdir()
        (root/"game").symlink_to("../game")
        key="stock-mid"
        bins=build(root,root/"builds"/key,key)
        prof.launch(root,db,key,bins,raw(SOURCE,"BEFORE.CFG"),dict(mode=key,timeout=200),
                    batch_for(key),41000,raw(SOURCE,"GOV.IN"),200,watch=monitor)
    check(a.fresh or HERE/"long-stop")
