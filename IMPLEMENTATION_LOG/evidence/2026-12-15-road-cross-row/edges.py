"""LEVEL13 overlap boundaries and controls including a captured pre-contact car."""
import argparse
from itertools import product, islice
import sys
from cross import (HERE, Path, inventory, MATRIX, prepare, execute, trial, field, require,
                   contains, probe, OUT, selection)

BONUS=HERE.parent/'2026-12-15-road-bonus-overlap'
sys.path.insert(0,str(BONUS))
from read_boxes import snapshots
from verify_boxes import inspect, height


def targets(group):
    by_key={p.offset:p for p in group if not p.rest and p.row in (168,169)}
    return tuple(by_key[k] for k in (7180,7198,7214))


def samples(group):
    # One layer around all D/X edges at ground level, then the two row phases.
    for d,x in product(range(10791,10806),range(9,48)):
        yield 'plane',(d,x,0),{},None
    for d,x in product((10775,10776,10815,10816,10820,10821),(-165,-164,9,10,46,47,203,204)):
        yield 'phase',(d,x,0),{},None
    for h in (-335,-334,-43,-42,133,134,154,155):
        yield 'vertical',(10797,10,h),{},None
    for key,settings in [('suppressed',dict(surface_state=1)),('recovery',dict(previous=probe.RECOVER)),
                         ('held',dict(bonus=0)),('timeout',dict(contact_ticks=16)),('secondary',dict(flags=0))]:
        yield key,(10797,10,0),settings,None
    for label,folder,f,delta in replays():
        pre=next(c for number,_,_,c,_,_ in snapshots(folder) if number==f)
        d=field(pre,'distance')+delta
        yield label,(d,field(pre,'lateral'),height(pre)),{},pre


def replays():
    fast=HERE/'recorded/fast/13-x0-r10605'
    turn=HERE/'recorded/turn/13-x174'
    older=BONUS/'recorded/steer13/13-x0-r10620'
    return [('grid4573',older,4573,0),('grid4574',older,4574,0),
            ('edge251',fast,251,0),('edge251plus1',fast,251,1),('turn4471',turn,4471,0)]


def cases(group):
    a,b,c=targets(group)
    for label,pos,settings,pre in samples(group):
        arms=('A','B','AB','missA')
        if label not in ('plane','phase','vertical'):
            arms+=('C','AC','BC','ABC','CB','ACB')
        for arm in arms:
            order=arm if arm!='missA' else 'B'
            hit=[k for k in order if contains(dict(A=a,B=b,C=c)[k],pos)]
            expected=hit[0] if hit and label!='recovery' else '-'
            data=trial(a,b,pos,pre=pre,arm=arm,third=c,**settings)
            yield (label,pos,arm,expected,data)


def edge_batches(group):
    stream=cases(group)
    n=0
    while chunk:=list(islice(stream,2000)):
        yield f'edges-{n}',chunk
        n+=1


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('game','dosbox','output'):
        parser.add_argument(name,type=lambda v:Path(v).resolve())
    args=parser.parse_args()
    config=prepare(args)
    group=inventory(MATRIX/'grids')['13']
    for name,chunk in edge_batches(group):
        trace=execute(args,*config,name,b''.join(c[-1] for c in chunk))
        unexpected=0
        for i,(label,pos,arm,expected,blob) in enumerate(chunk):
            rec=trace[i*OUT:(i+1)*OUT]
            target=(65535,0) if expected=='-' else ('ABC'.index(expected),1)
            if selection(rec)!=target:
                unexpected+=1
                if unexpected<=3:
                    print('unexpected',label,pos,arm,expected,selection(rec))
            if label not in ('plane','phase','vertical') and arm in ('ABC','B','ACB','CB'):
                s=probe.snapshot(rec[:-4])
                print(label,arm,selection(rec),s['offset'],hex(s['flags']),s['bonus'],s['last_bonus'],s['bonus_timer'])
        print(name,len(chunk),'exceptions',unexpected)


if __name__=='__main__':
    main()
