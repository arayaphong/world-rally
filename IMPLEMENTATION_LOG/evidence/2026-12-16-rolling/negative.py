"""Exercise failure paths on copies in memory only."""
from verify import HERE,FIELDS,raw,events,read,dispatch,motion,menu,MENU,DEMO

def rejects(fn,*args):
    try:fn(*args,{k:[] for k in FIELDS})
    except ValueError:return 1
    raise AssertionError(fn.__name__)

def change(rows,index,column):
    z=list(rows);r=list(z[index]);r[column]^=1;z[index]=tuple(r)
    return z

def test():
    n=0
    for case,idx,field in [("live02",698,1),("live02",699,6),("live02",708,4),
                           ("down02",262,3),("live02",-1,10)]:
        data=list(MENU.iter_unpack(raw(HERE/"recorded"/case,"MENU.OUT")))
        n+=rejects(menu,case,1,change(data,idx,field))
    for case,idx,field in [("idle02",0,5),("idle02",0,13),("live02",0,16),("live02",1,0),
            ("live02",4,18),("live02",322,31),("live02",1749,13),("live02",-1,7),
            ("live02",-1,31),("esc02",372,5),("esc02",-1,5)]:
        data=list(DEMO.iter_unpack(raw(HERE/"recorded"/case,"DEMO.OUT")))
        n+=rejects(motion,case,change(data,idx,field))
    d=HERE/"recorded/cycle02"
    chain=events(raw(d,"HANDOFF.BIN"));reads=read(d/"report.json")["reads"]
    for bad in [chain[:-1],change(chain,2,1),change(chain,3,2),chain[:6]+chain[2:6]+chain[10:]]:
        n+=rejects(dispatch,"cycle02",bad,reads)
    n+=rejects(dispatch,"cycle02",chain,[s for s in reads if "LEVEL13" not in s])
    print("Rejected",n,"altered inputs")

if __name__=="__main__":test()
