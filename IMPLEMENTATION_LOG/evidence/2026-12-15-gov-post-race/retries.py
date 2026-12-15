"""Run only outstanding scenarios in new DOSBox directories at each clock setting."""
import sys,subprocess,json
from pathlib import Path
from play import HERE,CASES

def selected(root):
    passed={}
    for batch in ("main","retry1","retry2","retry3","retry4","retry5","retry6","retry7","retry8","retry9","retry10"):
        for f in sorted((root/batch/"recorded").glob("*/report.json")):
            if json.loads(f.read_text())["complete"]:
                passed.setdefault(f.parent.name,f.parent)
    return passed

def main(game,db,root):
    for batch,cycles in enumerate((41000,60000,45500,26500,55500,38500,50000,35000,48000,61000,42000)):
        name="retry"+str(batch) if batch else "main"
        if (root/name).exists():continue
        missing=[k for k in CASES if k not in selected(root)]
        if not missing:break
        print(name,len(missing),missing,flush=True)
        cmd=[sys.executable,"-B",HERE/"play.py",game,db,root/name,"--cycles",str(cycles),"--cases",*missing]
        with (root/(name+".log")).open("w") as log:
            done=subprocess.run(cmd,stdout=log,stderr=subprocess.STDOUT)
        if done.returncode and "incomplete attempts" not in (root/(name+".log")).read_text():
            raise SystemExit("see "+name+".log")
    missing=CASES.keys()-selected(root).keys()
    if missing:raise SystemExit("incomplete: "+str(missing))
    print("captures complete",len(CASES))

if __name__=="__main__":
    main(*map(Path,sys.argv[1:]))
