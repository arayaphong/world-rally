"""Feed the DOS car-pair result directly into the moving-object probe for one simulated tick."""
from common import (probe,pair,struct,inputs,inventory,MATRIX,prepare,execute,raw,POUT,OUT,new_cli,require,
                    signed_word,field,selection)
from moving import MOVING_START,car_at,predict
from rivals import capture
from argparse import Namespace

MODES=['trailing','leading','guard0','guard7']


def samples(groups,tracks):
    for g in groups.values():
        for p in g:
            if not p.rest:
                continue
            l,b,r,t=p.boxes[0]
            x=signed_word(p.side)-400+(l+r)//2
            h=p.floor-signed_word(p.z)-(b+t+46)//2
            for mode in MODES:
                car_data=bytearray(probe.fixture()[-8*probe.CAR_SIZE:])
                for j in (0,7):
                    ahead=(j==0)==(mode=='leading')
                    car=dict(lateral=x+(5 if j else -5),height=h<<16,flags=0 if j else 3,
                             distance=64+p.local-(4 if ahead else 8),speed=0x30000 if j else 0x40000,
                             steering=-5 if j else 7,protected_ticks=int(mode==f'guard{j}'))
                    body=bytearray(probe.fixture(car=car)[-probe.CAR_SIZE:])
                    struct.pack_into('<ii',body,0x100,-1,-1)
                    car_data[j*probe.CAR_SIZE:(j+1)*probe.CAR_SIZE]=body
                header=(len(tracks[p.level[-2:]]),100,200,*pair.IMPACT_INITIAL,*pair.PAIR_INITIAL)
                data=pair.fixture(header,{},{})[:118]+car_data
                yield p,mode,data


def first_stage(items):
    return [('duel',[(None,None,None,blob,None) for p,mode,blob in items])]


def second_stage(items,trace):
    require(len(trace)==len(items)*POUT,'pair result count')
    rows=[]
    for i,(p,mode,blob) in enumerate(items):
        prior=trace[i*POUT:(i+1)*POUT]
        src=p.fixture(0,0)
        data=src[:-8*probe.CAR_SIZE]+prior[28:]
        rows.append((p,mode,data,prior))
    return [('combined',rows)]


def check(case,rec):
    p,mode,blob,prior=case
    require(selection(rec)==(65535,0),p.key)
    # Expected queued speed and pending response by slot.
    queued={'trailing':(0x24000,0x40000),'leading':(0x4c000,0x24000),
            'guard0':(-1,0x18000),'guard7':(0,-1)}
    expected=(0x2b+(p.descriptor[0]>>4)) if p.descriptor[0]>>4 else 0x2a
    for k,j in enumerate((0,7)):
        pre=car_at(prior,j)
        post=car_at(rec,j,4)
        flags,state,event=predict(p,pre)
        need=(0x80000 if mode==f'guard{7-j}' else -1,queued[mode][k])
        require(field(pre,'flags')==(0x404000 if j else 0x204003) and field(pre,'effect')==42 and
                field(post,'flags')==flags and field(post,'effect')==expected and
                struct.unpack_from('<ii',pre,0x100)==need and pre[0x100:0x108]==post[0x100:0x108],
                (p.key,mode,j,hex(field(pre,'flags')),hex(field(post,'flags')),
                 field(post,'effect'),expected,struct.unpack_from('<ii',pre,0x100),need))
    require(probe.MOVING.unpack_from(rec,MOVING_START)[4:]==state,p.key)


if __name__=='__main__':
    args=new_cli(__doc__).parse_args()
    args.output.mkdir(parents=True)
    items=list(samples(inventory(MATRIX/'grids'),inputs()[0]))
    def stage(name):
        return Namespace(game=args.game,dosbox=args.dosbox,output=args.output/name)
    capture(stage('duel'),first_stage(items))
    trace=raw(args.output/'duel/batches/duel','CARPAIR.OUT')
    args2=stage('combined')
    config=prepare(args2)
    for name,rows in second_stage(items,trace):
        result=execute(args2,*config,name,b''.join(c[2] for c in rows))
        errors=[]
        for i,case in enumerate(rows):
            try:
                check(case,result[i*OUT:(i+1)*OUT])
            except ValueError as err:
                errors.append(str(err))
        print(name,len(rows),'exceptions',len(errors),errors[:3])
        require(not errors,name)
