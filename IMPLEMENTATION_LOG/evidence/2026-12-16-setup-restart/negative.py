"""Exercise failures using mutated in-memory copies only."""
from verify import HERE,FIELDS,U,raw,events,actions,dispatch,require,patch,read
def change(rows,i,j,val):
    data=list(rows); row=list(data[i]); row[j]=val; data[i]=tuple(row)
    return data
def reject(fn,*args):
    try:fn(*args,{k:[] for k in FIELDS})
    except ValueError:return
    raise AssertionError("accepted invalid "+fn.__name__)
def case(name):
    d=HERE/"recorded"/name
    return list(U.iter_unpack(raw(d,"OPTIONS.OUT"))),raw(d,"BEFORE.CFG"),raw(d,"AFTER.CFG")
rows,a,b=case("graphics1")
for i,j,val in [(0,1,0),(0,-1,b),(10,0,500),(-1,2,7),(-1,-1,a)]:
    reject(actions,"graphics",1,change(rows,i,j,val),a,b)
rows,a,b=case("language2")
reject(actions,"language",2,change(rows,10,-1,patch(a,{66:0})),a,b)
rows,a,b=case("graphics-back1")
reject(actions,"graphics-back",1,[r[:-1]+(a,) for r in rows],a,b)
rows,a,b=case("language-esc1")
reject(actions,"language-esc",1,rows,a,patch(a,{66:1}))
ch=events(raw(HERE/"recorded/audio2","HANDOFF.BIN"))
for i,j,val in [(9,1,0),(11,2,1),(10,5,ch[9][5]),(12,4,"UNKNOWN")]:
    reject(dispatch,"audio",2,change(ch,i,j,val))
print("Rejected 12 damaged records")
d=HERE/"diagnostics/unaligned/graphics1"
require(read(d/"report.json")["status"]==-6 and b"IRET:Illegal descriptor type" in raw(d,"dosbox.log"),"pilot")
reject(dispatch,"graphics",1,events(raw(d,"HANDOFF.BIN")))
print("Excluded interrupted SETUP pilot")
