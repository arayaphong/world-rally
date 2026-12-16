"""Fault injections in memory only. Each must be rejected for its intended reason."""
from verify import HERE,DOS,MENU,raw,restored,screen,fade,dispatch,events,require

def changed(seq,i,x):
    return seq[:i]+(x,)+seq[i+1:]

def reject(fn,*args):
    try:fn(*args)
    except ValueError:return
    raise AssertionError(fn.__name__)

d=HERE/"recorded/up-enter"
b,a,r=[DOS.unpack(raw(d,c+".DOS")) for c in "BAR"]
restored(b,a)
screen(a,False)
screen(r,True)
for i in (0,3,8,10,11,14,15,16,17,18,19,20,21):
    reject(restored,b,changed(a,i,a[i]^1))
reject(screen,a,True)
reject(screen,changed(a,6,0),False)
rows=list(MENU.iter_unpack(raw(d,"MENU.OUT")))[-27:]
fade(rows,3,-1,(1,-1))
for i,f in [(0,6),(1,3),(9,4),(17,11),(25,8),(25,9),(26,10)]:
    bad=rows.copy()
    bad[i]=changed(bad[i],f,0)
    reject(fade,bad,3,-1,(1,-1))
ch=events(raw(d,"HANDOFF.BIN"))
for i,v in [(1,1),(2,1),(5,ch[-2][5])]:
    reject(dispatch,"up-enter",ch[:-1]+[changed(ch[-1],i,v)],1,False,{"events":[]})
print("25 negative checks passed")
