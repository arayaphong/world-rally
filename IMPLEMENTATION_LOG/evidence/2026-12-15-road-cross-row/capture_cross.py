"""Capture current / next row controls from the DOS ROAD contact entry."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from cross import (Path, prepare, inputs, inventory, MATRIX, batches, payload, execute, selection,
                   OUT, slot, result, probe)


def run():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('game','dosbox','output'):
        parser.add_argument(name,type=lambda v:Path(v).resolve())
    parser.add_argument('--jobs',type=int,default=6)
    parser.add_argument('--pilot',action='store_true')
    parser.add_argument('--course',help='two digits, e.g. 13')
    args=parser.parse_args()
    config=prepare(args)
    groups=inventory(MATRIX/'grids')
    if args.course:
        groups={args.course:groups[args.course]}
    tracks=inputs()[0]

    def batch(pair):
        name,chunk=pair
        trace=execute(args,*config,name,payload(chunk))
        failures=[]
        for k,(_,a,b,i,j,bounds,pos) in enumerate(chunk):
            rec=[trace[t*OUT:(t+1)*OUT] for t in range(4*k,4*k+4)]
            ids=[selection(r) for r in rec]
            offsets=[probe.snapshot(r[:-4])['offset'] for r in rec]
            if (ids!=[(slot(p,n),1) for p,n in ((a,0),(b,1))*2] or
                list(map(result,rec[:2]))!=list(map(result,rec[2:])) or offsets!=[0,64,0,64]):
                failures.append((a.key,b.key,pos,ids,offsets))
        print(name,len(chunk),'exceptions',len(failures),failures[:2],flush=True)

    with ThreadPoolExecutor(args.jobs) as pool:
        list(pool.map(batch,batches(groups,tracks,args.pilot)))


if __name__=='__main__':
    run()
