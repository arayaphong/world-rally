"""Invalidate one observation at a time without modifying recorded traces."""
from verify import (HERE,raw,read,events,dispatch,fade,split,bigi,check_files,require,F,S,B,FIELDS)

def changed(data,row,col,val):
    copy=list(data)
    fields=list(copy[row])
    fields[col]=val
    copy[row]=tuple(fields)
    return copy

def reject(fn,*args):
    try:fn(*args,{k:[] for k in FIELDS})
    except ValueError:return
    raise AssertionError((fn.__name__,"accepted invalid data"))

d=HERE/"recorded/split-esc"
handoff=events(raw(d,"HANDOFF.BIN"))
for row,col,val in [(3,1,5),(5,2,1),(6,5,handoff[5][5]),(8,5,handoff[2][5])]:
    reject(dispatch,"split-esc",changed(handoff,row,col,val))
f=list(F.iter_unpack(raw(d,"FADE.OUT")))
reject(fade,"split-esc",f[:-1])
reject(fade,"split-esc",changed(f,100,-1,bytes(768)))
s=list(S.iter_unpack(raw(d,"SPLIT.OUT")))
for row,col,val in [(0,4,209),(0,2,0),(69,10,1),(69,-1,bytes(768)),(-1,7,0),(-1,1,0)]:
    reject(split,"split-esc",changed(s,row,col,val),156)
b=list(B.iter_unpack(raw(d,"SCENE.OUT")))
reject(bigi,"split-esc",changed(b,0,3,1),129)
reject(bigi,"split-esc",changed(b,-1,8,1),129)
print("Rejected 14 invalid observations")

for k in ("early","single","control-single"):
    d=HERE/"diagnostics"/k
    check_files(d,read(d/"report.json"))
    if k=="early":
        reject(fade,"micro",list(F.iter_unpack(raw(d,"FADE.OUT"))))
    else:
        ch=events(raw(d,"HANDOFF.BIN"))
        require(ch[5][3]-ch[4][3]==(76 if k=="single" else 6),k)
        require(raw(d,"PLAY.BAT").startswith(b"autotype -w 10 enter\r\n"),k)
print("Verified 3 excluded pilot samples")
