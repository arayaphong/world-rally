"""Repeat captured moving hits and isolate simultaneous pairs in both list orders."""
from itertools import combinations,islice
from common import (MATRIX,inventory,probe,struct,prepare,execute,new_cli,field,require,selection,
                    signed_word,raw,grid,OUT)
from moving import MOVING_START,car_at,predict
from rivals import clean_runs


def bounds(p):
    left,bottom,right,top=p.boxes[0]
    x=signed_word(p.side)-400
    h=p.floor-signed_word(p.z)
    d=p.row*64+p.local
    return ((d-20-int.from_bytes(p.descriptor[2:4],'little'),d),
            (x+left-41,x+right+41),(h-top-46,h-bottom))


def shared(groups):
    for n,g in groups.items():
        for a,b in combinations([p for p in g if p.rest],2):
            common=[(max(i,k),min(j,l)) for (i,j),(k,l) in zip(bounds(a),bounds(b))]
            if any(hi<lo for lo,hi in common):
                continue
            d,x,h=((lo+hi)//2 for lo,hi in common)
            first=min((a,b),key=lambda p:p.row)
            shift=64*(1-first.row)
            descriptors={0:a.descriptor,1:b.descriptor}
            for flags in (3,0):
                car=dict(flags=flags,distance=d+shift,lateral=x,height=h<<16,steering=7)
                for arm in ('A','B','AB','BA'):
                    objects={}
                    for k,letter in enumerate(arm):
                        index='AB'.index(letter)
                        p=(a,b)[index]
                        require(p.row-first.row in (0,1),p.key)
                        objects[k]=probe.MOVING.pack(index,p.side,p.z,p.row*64+p.local+shift,*p.rest)
                    data=probe.fixture(car=car,objects=objects,heights=first.heights,descriptors=descriptors,
                                       rows={3:()})
                    yield ('shared',a,b,arm,d,x,h,flags,data,None)


def contacts(folder,group):
    lookup={(p.sprite,p.side,p.z,p.row*64+p.local):p for p in group if p.rest}
    details=raw(folder,'DETAIL.OUT')
    hits=list(grid.live.HIT.iter_unpack(raw(folder,'HITS.OUT')))
    require(len(details)==728*len(hits) and len(hits)<512,folder)
    for i,hit in enumerate(hits):
        d=details[i*728:(i+1)*728]
        car=d[40:368]
        before=probe.MOVING.unpack_from(d,8)
        after=probe.MOVING.unpack_from(d,368)
        p=lookup.get(before[:4])
        yield i,hit,p,struct.unpack_from('<II',d),before,after,car,d[-328:]


def captured(groups):
    for folder,report in clean_runs():
        g=groups[report['case']['course']]
        for i,hit,p,ptr,before,after,pre,post in contacts(folder,g):
            if not p:
                continue
            frame,slot=hit[:2]
            pos=field(pre,'distance'),field(pre,'lateral'),-((struct.unpack_from('<i',pre,0x7c)[0]-
                 field(pre,'height')-struct.unpack_from('<i',pre,0x78)[0])>>16)
            require(all(lo<=v<=hi for (lo,hi),v in zip(bounds(p),pos)),(folder,frame,pos,bounds(p)))
            for label in ('actual','shield','recover','miss'):
                car=bytearray(pre)
                struct.pack_into('<I',car,0x24,pos[0]+64*(1-p.row))
                # Normalize the unrelated last-bonus pointer before the LE fixture rebases it.
                struct.pack_into('<i',car,0x110,-1)
                if label=='shield':
                    struct.pack_into('<h',car,0x11c,1)
                if label=='recover':
                    struct.pack_into('<I',car,0xd0,field(pre,'previous')|probe.RECOVER)
                if label=='miss':
                    struct.pack_into('<i',car,0x44,bounds(p)[1][1]+1)
                data=probe.fixture(objects={0:probe.MOVING.pack(0,p.side,p.z,64+p.local,*before[4:])},
                   heights=p.heights,descriptors={0:p.descriptor},rows={3:()})
                source=f'{folder.parent.name}/{folder.name}/{frame}/{slot}/{i}'
                yield source,p,None,label,*pos,field(pre,'flags'),data[:-probe.CAR_SIZE]+car,(before,after,post)


def batches(groups):
    for name,generate in [('joint',shared),('observed',captured)]:
        stream=generate(groups)
        i=0
        while chunk:=list(islice(stream,1600)):
            yield f'{name}-{i}',chunk
            i+=1


def check(case,rec):
    source,a,b,arm,d,x,h,flags,data,live=case
    car=car_at(data,7)
    out=car_at(rec,7,4)
    p=a if live or arm[0]=='A' else b
    target,change,event=predict(p,car)
    if arm=='miss':
        target,change,event=flags,None,0
    values=probe.MOVING.unpack_from(rec,MOVING_START)
    before=probe.MOVING.unpack_from(data,24+70+5*36)
    require(selection(rec)==(65535,0) and values[:4]==before[:4] and
            values[4:]==(change if change is not None else before[4:]) and
            field(out,'flags')==target and struct.unpack_from('<I',rec)[0]==event,
            (source,p.key,arm,values,target,field(out,'flags')))
    if not live:
        require(values[0]==('AB'.index(arm[0])) and
                rec[MOVING_START+32:MOVING_START+64]==data[306:338],(p.key,arm,'second changed'))
    if arm=='actual':
        _,after,post=live
        require(values[4:]==after[4:] and field(out,'flags')==field(post,'flags') and
                field(out,'effect')==field(post,'effect'),(source,'live mismatch'))
    return values,out,event


def main():
    args=new_cli(__doc__).parse_args()
    config=prepare(args)
    for name,chunk in batches(inventory(MATRIX/'grids')):
        trace=execute(args,*config,name,b''.join(c[-2] for c in chunk))
        errors=[]
        for i,case in enumerate(chunk):
            try:
                check(case,trace[i*OUT:(i+1)*OUT])
            except ValueError as e:
                errors.append(str(e))
        print(name,len(chunk),'exceptions',len(errors),errors[:3],flush=True)
        require(not errors,name)


if __name__=='__main__':
    main()
