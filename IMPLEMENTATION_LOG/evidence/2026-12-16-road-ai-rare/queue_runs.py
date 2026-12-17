"""Scotland live queue boundary trials. The original opponent code delivers the request."""
import argparse
import sys
import struct
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-15-road-pause-resume-quit"))
import observe as obs

MODES="control single4 busy4 retry4 busy7 cd0 cd1 cd48".split()
MODES.append("owner4")
PHOTOS={t:chr(65+i) for i,t in enumerate((0,1,2,3,5,7,12,20,45,70,90,100,101,103,110,130,150,162))}


def program(case):
    cmd=bytearray(1024)
    cmd[0]=MODES.index("retry4" if case=="owner4" else case)<<5
    if case=="owner4":
        cmd[2]=32
    for t,k in [(145,1),(157,2),(166,8)]:
        for j in range(t,t+{1:1,2:3,8:4}[k]):
            cmd[j*2]=k
    for t,label in PHOTOS.items():
        cmd[2*t+1]=ord(label)
    return struct.pack("<ii",120,-1)+cmd


def instrument(body):
    mark="    mov dword ptr [ebx+updated],1"
    assert body.count(mark)==1
    return body.replace(mark,"    call .Lprepare\n"+mark)+(HERE/"queue.S").read_text()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ("game","dosbox","output"):
        parser.add_argument(name,type=lambda x:Path(x).resolve())
    parser.add_argument("--cases",nargs="+",default=MODES)
    parser.add_argument("--timeout",type=int,default=150)
    parser.add_argument("--cycles",type=int,default=38500)
    args=parser.parse_args()
    dest=args.output/"recorded"
    dest.mkdir(parents=True)
    binaries,manifest=obs.build(args.game,args.output,road_source=instrument)
    obs.grid.track.write_json(dest/"patch.json",manifest)
    state=obs.inputs()[2]
    with ThreadPoolExecutor(6) as pool:
        results=list(pool.map(lambda c:obs.simulate(args,binaries,state,"00",c,args.cycles,program(c)),args.cases))
    obs.require(all(results),"inspect missed runs")


if __name__=="__main__":
    main()
