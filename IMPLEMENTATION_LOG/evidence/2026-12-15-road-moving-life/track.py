"""Follow one impact, its fragments and any subsequent impulse to the same barrel."""
from trace_life import HERE,Object,advance,obj,require,struct,FMT
from replay import m


def seeds(parent,slot,base,spawn):
    if parent.state==0:
        return [parent]
    require(parent.state==1 and parent.count in (0,2),parent)
    pattern=struct.unpack('96b',(HERE/'diagnostics/patterns.bin').read_bytes())
    out=[]
    for i in range(8):
        k=8*parent.count+i
        if not pattern[k]:
            break
        sprite=parent.sprite+pattern[k]
        side,vertical=pattern[32+k],pattern[64+k]
        origin=parent.z+vertical
        address=base+0x570b4+32*(slot+i)
        span=((address>>3)&63)+63
        spread=((address>>4)&0xf0000)*(-1 if i%2 else 1)
        vx=(side+(vertical>>1))*0x40000+spread
        vd=max(0,parent.vx*50-abs(side)*0x20000+vertical*0x40000)
        limit,={o.limit for o in spawn if o.state==2 and o.sprite==sprite and o.span==span and o.origin==origin}
        out.append(Object(sprite,parent.x+side,origin,parent.d,2,4,vx,vd,0,0,limit,span,0,origin,0,8+i))
    return out


def identify(previous,dt,moving,frame):
    candidate=previous
    for visits in range(257):
        if candidate is None:
            return visits,-1,None
        key=FMT.pack(*candidate)
        j=moving.find(key)
        while j>=0 and j%32:
            j=moving.find(key,j+1)
        if j>=0:
            require(all(moving[k:k+32]!=key for k in range(j+32,8192,32)),(frame,'ambiguous',candidate))
            return visits,j//32,obj(moving,j)
        if candidate.state==255:
            break
        candidate=advance(candidate,dt)
    raise ValueError((frame,previous,dt,'cannot find next record'))


def follow(rows,index,base,replay):
    start=rows[1][0]
    parent=rows[1][2][index]
    used=set()
    for child,seed in enumerate(seeds(parent,index,base,rows[2][2])):
        last=seed
        history=[]
        for i,(frame,dt,entries,pool) in enumerate(rows[2:],1):
            offset=i*m.RECORD_SIZE+4
            moving=replay[offset:offset+8192]
            visits,slot,before=identify(last,dt,moving,frame)
            if before is None:
                require(last.state==2 and last.count==0 and len(entries)<len(rows[i][2]),(frame,last))
                history.append((frame,dt,-1,visits,'removed',None))
                break
            require(slot<len(entries) and (frame,slot) not in used,(frame,slot))
            used.add((frame,slot))
            current=entries[slot]
            if before!=current:
                require(current.state==0 and current[:4]==before[:4],(frame,current,before))
                event='hit_again'
            elif current.state==255:
                require(last.state==0 and last.vd<0x8000,(frame,last))
                event='rest'
            elif last.state==2 and current.count!=last.count:
                require(current.count==last.count-1,(frame,last,current))
                event='land'
            elif frame==start+1 and current.state==2:
                event='spawn'
            else:
                event=''
            history.append((frame,dt,slot,visits,event,current))
            if event=='rest':
                require(all(current in rest[2] for rest in rows[i+2:]),(frame,'moves again'))
                break
            last=current
        require(history[-1][4] in ('rest','removed'),history[-1])
        yield child,seed,history
