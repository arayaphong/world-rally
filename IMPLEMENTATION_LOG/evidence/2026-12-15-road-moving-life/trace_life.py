"""Track by the complete 32-byte motion state, even when the game sorts the pool."""
from capture_life import (HERE,WIDTH,HEADER,Path,struct,raw,require,grid,probe,verify,digest,
                          write_csv,inputs,check_log)
from collections import namedtuple
from common import field,inventory,MATRIX
from moving import predict

FMT=struct.Struct('<HhhIBBiiHHHBBhBB')
Object=namedtuple('Object','sprite x z d state count vx vd fx fd limit span tick origin hide show')
def obj(buf,offset=0):
    return Object(*FMT.unpack_from(buf,offset))


def unpack(folder):
    data=raw(folder,'LIFE.OUT')
    start,index,hit,total=struct.unpack_from('<4i',data)
    require(0<total<=480 and len(data)==HEADER+total*WIDTH,folder)
    rows=[]
    for i in range(total):
        at=HEADER+i*WIDTH
        frame,dt=struct.unpack_from('<II',data,at)
        pool=data[at+8:at+WIDTH]
        count=next(j for j in range(256) if pool[32*j:32*j+2]==b'\xff\xff')
        rows.append((frame,dt,[obj(pool,32*j) for j in range(count)],pool))
    return start,index,hit,data[16:HEADER],rows


def advance(o,dt):
    """One visit to a drifting or airborne slot. Ignore its index in the sorted pool."""
    sprite,x,z,d,state,count,vx,vd,fx,fd,limit,span,tick,origin,hide,show=o
    if state==2 and count==0:
        return None
    if state==0 and vd<0x8000:
        state=count=255
    for _ in range(dt):
        dx=vx>>5
        dd=min(vd>>5,0x80000) if state==2 else vd>>5
        vx-=dx
        vd-=dd
        x,fx=divmod((x<<16)+fx+dx,65536)
        d,fd=divmod((d<<16)+fd+dd,65536)
        if state==2:
            half=span>>1
            z=origin+((tick-half)**2>>4)-(half**2>>4)
            tick+=1
            if z>=-limit:
                z=-limit
                origin=z-1
                count=(count-1)&255
                tick=0
                span>>=1
    if state==2:
        show-=1
        if show<hide:
            z=0x4000
            show=16
            if hide+dt<16:
                hide+=dt
    return Object(sprite,x,z,d,state,count,vx,vd,fx,fd,limit,span,tick,origin,hide,show)


def scan(folder):
    start,index,hit,car,rows=unpack(folder)
    if start<0:
        return print(folder.name,'no hit')
    print(folder.name,start,index,hit,len(rows),rows[1][2][index])
    for frame,dt,entries,pool in rows[:5]:
        print(frame,dt,len(entries),[(j,o.sprite,o.x,o.z,o.d,o.state,o.count,o.span,o.tick)
          for j,o in enumerate(entries) if o.state!=255][:13])


if __name__=='__main__':
    import sys
    for path in sys.argv[1:]:
        scan(Path(path))
