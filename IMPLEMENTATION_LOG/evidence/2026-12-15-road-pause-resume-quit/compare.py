"""Compare a fresh full replay to the reference, independently of DOSBox timing."""
import csv
import sys
from pathlib import Path
from verify import COLUMNS,HERE,read,require,verify


def compare(fresh,output):
    ref=HERE/"recorded"
    other=fresh/"recorded"
    require(read(ref/"patch.json")==read(other/"patch.json"),"patch manifest")
    tables={k:[] for k in COLUMNS}
    verify(other,tables,True)
    with (HERE/"catalog/cases.csv").open() as f:
        source={r["id"]:r for r in csv.DictReader(f)}
    with output.open("w") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow("id frames replay_frames paused replay_paused trace_same road_same same_rgb images destination dosbox native".split())
        for row in tables["cases"]:
            new=dict(zip(COLUMNS["cases"].split(),row,strict=True))
            key=new["id"]
            old=source[key]
            for name in ("course","case","prepared","cycles","releases","destination"):
                require(old[name]==str(new[name]),(key,name))
            a,b=(read(x/key/"report.json") for x in (ref,other))
            require(a["settings"]==b["settings"] and a["frames"].keys()==b["frames"].keys(),key)
            def same(label):
                return int(a["sha256"][label]==b["sha256"][label])
            require(same("STATE.BIN") and same("PLAN.BIN"),key)
            equal=sum(meta["rgb_sha256"]==b["frames"][n]["rgb_sha256"] for n,meta in a["frames"].items())
            writer.writerow([key,old["frames"],new["frames"],old["paused_frames"],new["paused_frames"],
                             same("PAUSE.OUT"),same("ROAD.OUT"),equal,len(a["frames"]),new["destination"],"PASS","UNTESTED"])


if __name__=="__main__":
    compare(*map(Path,sys.argv[1:]))
