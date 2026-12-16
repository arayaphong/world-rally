"""Only mutate copies of recorded samples in memory."""
from verify import (HERE,ROW,raw,events,read,menu,demo,score,intro,audit_events,COLUMNS,require)

def reject(fn,*args):
    try:fn(*args)
    except ValueError:return
    raise AssertionError(fn.__name__)

def alter(seq,i,val):
    return seq[:i]+(val,)+seq[i+1:]

def rows(k,tag):
    return list(ROW.iter_unpack(raw(HERE/"recorded"/k,tag+".OUT")))

def changed(data,i,j,x):
    bad=data.copy()
    bad[i]=alter(data[i],j,x)
    return bad

t={f:[] for f in COLUMNS}
d=HERE/"recorded/cold"
ch=events(raw(d,"HANDOFF.BIN"))
reads=read(d/"report.json")["reads"]
for index,col,x in [(11,2,1),(14,1,13),(18,1,12),(34,5,ch[10][5]),(46,5,ch[34][5])]:
    reject(audit_events,"cold",changed(ch,index,col,x),reads,t)
reject(audit_events,"cold",ch[:-2],reads,t)
reject(audit_events,"cold",ch,reads[::-1],t)
for i,j,x in [(0,1,700),(79,3,1),(699,6,2),(-1,9,-1),(10,4,1)]:
    reject(menu,"live","M3",changed(rows("live","M3"),i,j,x),0,13,t)
for i,j,x in [(0,9,0),(-1,10,2),(-1,6,5),(10,10,2)]:
    reject(demo,"live","D0",changed(rows("live","D0"),i,j,x),"02",t)
reject(score,"advance","H0",changed(rows("advance","H0"),0,2,700),t)
reject(score,"skip-chain","H0",changed(rows("skip-chain","H0"),-1,11,0),t)
reject(intro,"live","B1",rows("live","B1"),1,t)
reject(intro,"cold","B0",changed(rows("cold","B0"),0,10,1),1,t)
print("20 negative checks passed")
