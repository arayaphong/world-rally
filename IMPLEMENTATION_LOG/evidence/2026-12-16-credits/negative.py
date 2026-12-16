"""Reject single-field changes without mutating any evidence."""
from verify import ROW,HERE,FIELDS,events,raw,trace,handoff,require

def reject(fn,key,rows):
    try:
        fn(key,rows,{k:[] for k in FIELDS})
    except ValueError:
        return
    raise ValueError(("accepted bad evidence",key))

def main():
    total=0
    for key,tick,field in [("idle",10657,9),("idle",10690,8),("idle",11390,5),
            ("enter",100,3),("space",100,12),("escape",100,13),("gap",110,6),
            ("end-1",135,1),("end-32",166,8),("end-33",167,7),("held",101,11),
            ("start-61",1200,7),("start-62",63,7),("early",12385,9)]:
        rows=list(ROW.iter_unpack(raw(HERE/"recorded"/key,"ROLL.OUT")))
        r=list(rows[tick-1])
        r[field]^=1
        rows[tick-1]=tuple(r)
        reject(trace,key,rows)
        total+=1
    chain=events(raw(HERE/"recorded/idle","HANDOFF.BIN"))
    for name,bad in [("idle",chain[:-1]),("stock-mid",chain),("early",chain[:4]),
                     ("idle",chain[:3]+[chain[3][:-1]+(chain[0][-1],)]+chain[4:])]:
        reject(handoff,name,bad)
        total+=1
    print("Rejected",total,"altered traces and handoffs")

if __name__=="__main__":
    main()
