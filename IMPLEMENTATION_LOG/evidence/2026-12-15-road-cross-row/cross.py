"""Find simultaneous candidates in the current and next MAP rows, including the lap seam."""
import sys
from pathlib import Path
from collections import Counter
from itertools import product

HERE = Path(__file__).resolve().parent
PAIR = HERE.parent/'2026-12-15-road-pair-order'
sys.path.insert(0,str(PAIR))
from geometry import (MATRIX, inputs, inventory, volumes, contains, rows, grid, verify,
                      raw, require, write_csv, probe, signed_word, struct)
from capture_pairs import slot, prepare, execute, IN, OUT, digest
from verify_pairs import read_block, TRACKED, AUDIO
from drive import field


def overlaps(group,length):
    index = rows(group)
    for row in range(length):
        start = 64*row
        other = (row+1)%length
        for a,b in product(index[row],index[other]):
            for ia,av in enumerate(volumes(a)):
                for ib,bv in enumerate(volumes(b)):
                    shift = 0 if other else 64*length
                    lo = max(start,av[0][0],bv[0][0]+shift)
                    hi = min(start+63,av[0][1],bv[0][1]+shift)
                    if hi<lo:
                        continue
                    bounds = ((lo,hi),*( (max(x[0],y[0]),min(x[1],y[1])) for x,y in zip(av[1:],bv[1:]) ))
                    if all(l<=r for l,r in bounds):
                        yield a,b,ia,ib,bounds


if __name__=='__main__':
    tracks = inputs()[0]
    for n,g in inventory(MATRIX/'grids').items():
        tests = list(overlaps(g,len(tracks[n])))
        print(n,len(tracks[n]),len(tests),len({(a.key,b.key) for a,b,*_ in tests}),
              'wrap',sum(b.row==0 for a,b,*_ in tests),
              Counter((a.group,b.group) for a,b,*_ in tests))
        for a,b,i,j,bounds in tests:
            if 8 in (a.kind,b.kind):
                print(a.key,b.key,bounds)


ARMS=('A','B','AB','missA')
LIMIT=600


def trial(a,b,pos,*,pre=None,arm='AB',third=None,**fields):
    """Preserve row sizes, car phase and object offsets even across the last-to-first boundary."""
    d,x,h=pos
    require(a.heights[1:]==b.heights[:4],(a.key,b.key))
    first,second=(1,2) if b.row else (3,0)
    heights=a.heights if b.row else tuple(a.heights[i] for i in (2,3,0,1,2))
    local=64*first+d-64*a.row
    require(0<=local<256,(a.key,d))
    car=dict(flags=1,lateral=x,height=h<<16,distance=local)
    car.update(fields)
    table={k:() for k in range(4)}
    descriptors={}
    for i,(p,row) in enumerate(((a,first),(b,second))):
        idx=slot(p,i)
        desc=p.descriptor
        if arm=='missA' and not i:
            desc=desc[:4]+probe.BOX.pack(-32768,-32768,0,0)*4
        descriptors[3 if idx==4097 else idx]=desc
        if arm=='missA' or 'AB'[i] in arm:
            table[row]=((idx,p.side,p.z,p.local),)
    if third is not None:
        require(third.row==b.row and slot(third,2)==2,third.key)
        descriptors[2]=third.descriptor
        c=((2,third.side,third.z,third.local),)
        if 'C' in arm:
            table[second]=c+table[second] if arm.endswith('CB') else table[second]+c
    # A nonnegative cursor chooses the table entry directly, independent of the live timer.
    blob=probe.fixture(car=car,rows=table,heights=heights,descriptors=descriptors,
                       bonus_index=0 if 8 in (a.kind,b.kind) else -1)
    if pre is not None:
        require(not fields and len(pre)==probe.CAR_SIZE and field(pre,'last_bonus')==-1,'car input')
        copy=bytearray(pre)
        struct.pack_into('<I',copy,0x24,local)
        blob=blob[:-probe.CAR_SIZE]+copy
    return blob


def batches(groups,tracks,pilot=False):
    for n,g in groups.items():
        chunk=[]
        batch=0
        for k,(a,b,i,j,bounds) in enumerate(overlaps(g,len(tracks[n]))):
            if pilot and k and b.row and 8 not in (a.kind,b.kind):
                continue
            pos=tuple((lo+hi)//2 for lo,hi in bounds)
            chunk.append((k,a,b,i,j,bounds,pos))
            if len(chunk)==LIMIT:
                yield f'LEVEL{n}-{batch:02}',chunk
                chunk=[]
                batch+=1
        if chunk:
            yield f'LEVEL{n}-{batch:02}',chunk


def payload(chunk):
    return b''.join(trial(a,b,pos,arm=arm) for k,a,b,i,j,bounds,pos in chunk for arm in ARMS)


def selection(record):
    return struct.unpack_from('<HH',record,OUT-4)


def result(record):
    start=probe.SERVICES.size+probe.RANGE.size+probe.SCRATCH.size
    return (record[-4-8*probe.CAR_SIZE:-4],record[:probe.SERVICES.size],
            record[start:start+probe.IMPACT.size])
