"""Prove the checks reject altered data in memory, independently of the file digests."""
from trace_life import HERE,unpack,raw,grid
from track import follow
from replay import m
from verify_life import compare


def reject(label,check,*args):
    try:
        list(check(*args) or [])
    except ValueError:
        print('Rejected',label)
        return
    raise AssertionError('unexpected pass for '+label)


def setup(name):
    folder=HERE/'recorded'/name
    _,index,_,_,rows=unpack(folder)
    race={r['frame']:r for r in grid.live.parse(raw(folder,'BONUS.OUT'))}
    hits=list(grid.live.HIT.iter_unpack(raw(folder,'HITS.OUT')))
    data=raw(HERE/'replay'/name,'MOVING.OUT')
    return index,rows,race,hits,data


def main():
    index,rows,race,hits,data=setup('player/02-x230')
    start=rows[1][0]
    base=race[start]['base']
    _,_,history=next(follow(rows,index,base,data))
    for event,offset,label in [('land',11,'wrong landing count'),('land',4,'wrong height'),
                               ('spawn',12,'wrong velocity')]:
        frame,_,j,_,_,_=next(row for row in history if row[4]==event)
        corrupted=bytearray(data)
        corrupted[(frame-start)*m.RECORD_SIZE+4+j*32+offset]^=1
        reject(label,follow,rows,index,base,corrupted)
    reject('trace ends before deletion',follow,rows[:history[-1][0]-start+1],index,base,data)
    trial='rivals/20-x160-ai'
    index,rows,race,hits,data=setup(trial)
    _,_,history=next(follow(rows,index,race[rows[1][0]]['base'],data))
    frame=next(row[0] for row in history if row[4]=='hit_again')
    reject('missing second impact',compare,trial,rows,data,[],[h for h in hits if h[0]!=frame],race)
    _,_,slot,_,_,_=history[-1]
    frame,dt,entries,pool=rows[-1]
    altered=entries.copy()
    altered[slot]=altered[slot]._replace(x=altered[slot].x+1)
    reject('movement after rest',follow,rows[:-1]+[(frame,dt,altered,pool)],index,race[frame]['base'],data)


if __name__=='__main__':
    main()
