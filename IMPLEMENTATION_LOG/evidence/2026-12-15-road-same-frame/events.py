"""Join both car snapshots by frame and object address, then create DOS isolation controls."""
from search import HERE,handoff,grid,raw,verify,struct,require,digest,DETAIL
from common import (field,MATRIX,inventory,check_log,probe,pairs,signed_word,inputs,selection,IN,OUT,
                    prepare,execute,new_cli,write_csv,POUT,PIN,read_block)
from overlap import contacts
from moving import predict,MOVING_START,car_at
from collections import defaultdict
from dataclasses import replace
from pathlib import Path

def group_hits(folder):
    grouped=defaultdict(list)
    for i,h,_,(ptr,cp),a,z,pre,post in contacts(folder,[]):
        grouped[h[0],ptr].append((i,h,cp,a,z,pre,post))
    return [(f,ptr,items) for (f,ptr),items in grouped.items() if len({h[1] for _,h,*_ in items})>=2]


def source(group,track,before):
    sprite,x,z,d=before[:4]
    originals=[p for p in group if p.rest and p.sprite==sprite]
    require(len({p.descriptor for p in originals})==1,before)
    row,local=divmod(d,64)
    heights=tuple(track[i%len(track)][0] for i in range(row-1,row+4))
    p=replace(originals[0],row=row,local=local,side=x,z=z,heights=heights,rest=before[4:])
    key=next((a.key for a in originals if (a.side,a.z,a.row,a.local)==(x,z,row,local)),None)
    return p,key


def hit_box(p,car):
    x=field(car,'lateral')
    h=(struct.unpack_from('<i',car,0x7c)[0]-field(car,'height')-struct.unpack_from('<i',car,0x78)[0])>>16
    origin=signed_word(p.side)-400
    elevation=signed_word(p.z)-p.floor
    def word(n):
        return signed_word(n&65535)
    for i,(l,b,r,t) in enumerate(probe.BOX.iter_unpack(p.descriptor[4:])):
        if l==b==-1:
            break
        if (word(origin+l)<=word(x+41) and word(origin+r)>=word(x-41) and
                word(h)>=word(elevation+b) and word(h-46)<=word(elevation+t)):
            return i
    return -1


def episodes(root):
    groups=inventory(MATRIX/'grids')
    tracks,targets,state=inputs()
    for path in sorted(root.glob('*/*/report.json')):
        folder=path.parent
        report=verify.read_json(path)
        if not report['valid']: continue
        n=report['case']['course']
        for f,ptr,items in group_hits(folder):
            p,key=source(groups[n],tracks[n],items[0][3])
            yield folder,f,ptr,items,p,key


def cases(p,items):
    require(len(items)==2,'two drivers expected')
    cars=[item[5] for item in items]
    slots=[item[1][1] for item in items]
    for mode,order in [('both',[0,1]),('first',[0,None]),('last',[None,1]),('reverse',[1,0]),
                       ('primary',[0,1]),('stop_after_primary',[0,1]),('stop_before_third',[0,1]),
                       ('stop_before_fourth',[0,1]),('third_only',[0,1]),('miss',[0,1])]:
        desc=p.descriptor
        if mode=='primary':
            desc=desc[:12]+bytes([255])*24
        if mode=='stop_after_primary':
            desc=desc[:12]+bytes([255])*4+desc[16:]
        if mode=='stop_before_third':
            desc=desc[:20]+bytes([255])*4+desc[24:]
        if mode=='stop_before_fourth':
            desc=desc[:28]+bytes([255])*4+desc[32:]
        if mode=='third_only':
            desc=desc[:4]+desc[20:28]+bytes([255])*24
        if mode=='miss':
            desc=desc[:4]+bytes([255])*32
        obj=probe.MOVING.pack(0,p.side,p.z,64+p.local,*p.rest)
        blob=bytearray(probe.fixture(objects={0:obj},heights=p.heights,descriptors={0:desc},rows={3:()}))
        for j in range(8):
            at=len(blob)-(8-j)*328
            struct.pack_into('<I',blob,at+0xd0,probe.RECOVER)
        for j,k in zip(slots,order):
            if k is None:continue
            car=bytearray(cars[k])
            struct.pack_into('<I',car,0x24,field(car,'distance')+64*(1-p.row))
            struct.pack_into('<i',car,0x110,-1)
            at=len(blob)-(8-j)*328
            blob[at:at+328]=car
        yield mode,order,bytes(blob)


if __name__=='__main__':
    import sys
    for folder,f,ptr,items,p,key in episodes(Path(sys.argv[1])):
        print(folder.name,f,key,p.row,p.sprite,p.kind,p.floor,[hit_box(p,i[5]) for i in items])
