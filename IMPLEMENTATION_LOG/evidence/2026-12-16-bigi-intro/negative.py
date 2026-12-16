"""Tamper with decoded records in memory only."""
from verify import HERE,FIELDS,REC,raw,events,trace,dispatch,require

def change(rows,index,column,value):
    z=list(rows)
    r=list(z[index])
    r[column]=value
    z[index]=tuple(r)
    return z

def reject(fn,key,rows):
    try:fn(key,rows,{k:[] for k in FIELDS})
    except ValueError:return
    raise AssertionError((key,"accepted damaged data"))

def frames(key):
    return list(REC.iter_unpack(raw(HERE/"recorded"/key,"SCENE.OUT")))

full=frames("full")
for index,column,value in [(1,1,3),(0,3,0),(0,5,0),(-1,13,0),(-1,30,64<<16)]:
    reject(trace,"full",change(full,index,column,value))
reject(trace,"full",full[:-1])
reject(trace,"phase2",change(frames("phase2"),-1,4,156))
reject(trace,"cold",change(frames("cold"),0,8,0))
reject(trace,"release",change(frames("release"),997,4,28))
ch=events(raw(HERE/"recorded/cold","HANDOFF.BIN"))
for index,column,value in [(7,2,1),(8,1,13),(8,5,ch[6][5])]:
    reject(dispatch,"cold",change(ch,index,column,value))
print("Rejected 12 damaged traces or handoffs")

# The early schedule shortened SPLIT and left BIGI running. Never count it as a skip.
from verify import check_files,read,schedule
for k in ("control-key-enter","control-key-esc"):
    d=HERE/"diagnostics"/k
    check_files(d,read(d/"report.json"))
    require(raw(d,"PLAY.BAT")==schedule(k).replace(b", "*26,b", "*12),k)
    require(read(d/"patch.json")==read(HERE/"recorded"/k/"patch.json"),k)
    handoff=events(raw(d,"HANDOFF.BIN"))
    require(handoff[7][3]-handoff[6][3]==485 and handoff[7][5][203]==0,k)
    reject(dispatch,k,handoff)
print("Rejected 2 mistimed pilot runs as evidence for key skips")
