"""Moving-object interactions for every original placement, testing driver identity and slot order."""
from common import (MATRIX, inventory, probe, signed_word, struct, prepare, execute, new_cli, Counter,
                    IN, OUT, field, require, selection)
from itertools import islice
from concurrent.futures import ThreadPoolExecutor

PROGRAMS=[
    ('player',3,0x18000,0,0),('ai',0,0x18000,0,0),
    ('player_slow',3,0x17fff,0,0),('ai_slow',0,0x17fff,0,0),
    ('player_stop',3,0,0,0),('ai_stop',0,0,0,0),
    ('player_shield',3,0x18000,1,0),('ai_shield',0,0x18000,1,0),
    ('player_expired',3,0x18000,-1,0),('ai_expired',0,0x18000,-1,0),
    ('player_recover',3,0x18000,0,probe.RECOVER),('ai_recover',0,0x18000,0,probe.RECOVER),
    ('primary_only',1,0x18000,0,0),('player_bit_only',2,0x18000,0,0),
    ('player_then_ai',0,0x31000,0,0),('ai_then_player',3,0x31000,0,0),
    ('shield_then_ai',0,0x31000,0,0),('ai_then_shield',3,0x31000,1,0),
    ('player_then_recover',0,0x31000,0,probe.RECOVER),('recover_then_player',3,0x31000,0,0),
]
MOVING_START=probe.SERVICES.size+probe.RANGE.size+probe.SCRATCH.size+probe.IMPACT.size


def car_at(blob,index,tail=0):
    at=len(blob)-tail-(8-index)*probe.CAR_SIZE
    return blob[at:at+probe.CAR_SIZE]


def generate(g):
    for p in g:
        if not p.rest:
            continue
        require(p.kind in (4,5) and len(p.boxes)==1,p.key)
        l,bot,r,top=p.boxes[0]
        x=signed_word(p.side)-400+(l+r)//2
        h=p.floor-signed_word(p.z)-(bot+top+46)//2
        for tag,flags,speed,timer,previous in PROGRAMS:
            blob=p.fixture(x,h,flags=flags,speed=speed,steering=-5,protected_ticks=timer,previous=previous)
            if '_then_' in tag:
                first=tag.split('_then_')[0]
                driver=p.fixture(x,h,flags=0 if first=='ai' else 3,speed=0x22000,steering=7,
                                 protected_ticks=int(first=='shield'),previous=probe.RECOVER if first=='recover' else 0)
                blob=blob[:-8*probe.CAR_SIZE]+car_at(driver,7)+blob[-7*probe.CAR_SIZE:]
            yield p,tag,x,h,blob


def batches(groups):
    for n,g in groups.items():
        stream=generate(g)
        i=0
        while part:=list(islice(stream,2000)):
            yield f'MOVE{n}-{i}',part
            i+=1


def predict(p,car):
    flags=field(car,'flags')
    if field(car,'previous')&probe.RECOVER:
        return flags,None,0
    speed=field(car,'speed')
    launch=field(car,'protected_ticks')<=0 and (p.kind==5 or speed>=0x18000)
    event=(0x684ec if p.kind==4 else 0x684e6) if flags&2 else 0
    values=list(p.rest)
    if p.kind==4:
        values[0]=0
        values[2:6]=[field(car,'steering')*(40 if flags&1 else 640)&0xffffffff,speed*70&0xffffffff,0,0]
    else:
        values[:3]=[1,p.descriptor[1]&15,speed]
    return flags|(0x40000 if launch else 0),tuple(values),event


def check(case,rec):
    p,tag,x,h,blob=case
    require(selection(rec)==(65535,0),(p.key,tag,'fixed'))
    event=0
    state=p.rest
    active=[]
    for slot in (0,7):
        car=car_at(blob,slot)
        after=car_at(rec,slot,4)
        flags,changed,signal=predict(p,car)
        if changed is not None:
            state=changed
            active.append(slot)
        event=signal or event
        sound=(p.descriptor[0]>>4)&15
        effect=0x2b+sound if sound and changed is not None else field(car,'effect')
        require((field(after,'flags'),field(after,'effect'))==(flags,effect),
                (p.key,tag,slot,hex(field(after,'flags')),hex(flags),field(after,'effect'),effect))
    obj=probe.MOVING.unpack_from(rec,MOVING_START)
    require(obj==(0,p.side,p.z,64+p.local,*state),(p.key,tag,obj,state))
    require(struct.unpack_from('<I',rec)[0]==event,(p.key,tag,'event'))
    return event,obj,active


def main():
    parser=new_cli(__doc__)
    parser.add_argument('--pilot',action='store_true')
    args=parser.parse_args()
    config=prepare(args)
    def run(item):
        name,part=item
        if args.pilot:
            part=part[:len(PROGRAMS)]
        trace=execute(args,*config,name,b''.join(c[-1] for c in part))
        errors=[]
        for j,case in enumerate(part):
            try:
                check(case,trace[j*OUT:(j+1)*OUT])
            except ValueError as error:
                errors.append(str(error))
        print(name,len(part),'exceptions',len(errors),errors[:2],flush=True)
        return not errors
    with ThreadPoolExecutor(5) as pool:
        require(all(list(pool.map(run,batches(inventory(MATRIX/'grids'))))),'moving cases')


if __name__=='__main__':
    main()
