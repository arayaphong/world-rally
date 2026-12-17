"""Measure proximity at first actual contact, using archived grid runs only."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'2026-12-15-road-moving-rivals'))
from common import *
from overlap import bounds
import json

def rank(root):
 groups=inventory(MATRIX/'grids')
 lookup={n:{(p.sprite,signed_word(p.side),signed_word(p.z),64*p.row+p.local):p for p in g if p.rest} for n,g in groups.items()}
 ranks=[]
 for file in root.rglob('HITS.OUT.gz'):
    folder=file.parent
    if folder.resolve().is_relative_to(Path(__file__).resolve().parent): continue
    if not (folder/'report.json').exists(): continue
    r=json.loads((folder/'report.json').read_text())
    if not r.get('valid'):continue
    n=r['case']['course']
    hits=[h for h in grid.live.HIT.iter_unpack(raw(folder,'HITS.OUT')) if h[2:6] in lookup[n] and h[6]==65535]
    if not hits:continue
    blob=raw(folder,'BONUS.OUT')
    for h in hits:
        f,j=h[:2]
        p=lookup[n][h[2:6]]
        bound=bounds(p)
        at=f*grid.live.RECORD_SIZE
        if struct.unpack_from('<I',blob,at)[0]!=f:continue
        cars=grid.live.parse(blob[at:at+grid.live.RECORD_SIZE])[0]['cars']
        for k,c in enumerate(cars):
            if k==j:continue
            d,x=c['distance'],c['lateral']
            misses=[max(lo-v,v-hi,0) for (lo,hi),v in zip(bound,(d,x))]
            ranks.append((sum(misses),*misses,p.key,f,j,k,d,x,cars[j]['distance'],cars[j]['lateral'],str(folder.relative_to(root))))
 print('total',len(ranks))
 for player in (True,False):
    data=sorted(r for r in ranks if (0 in r[5:7])==player)
    for r in data[:8]:print(*r)
    for n in groups:
        per=[r for r in data if r[3][5:7]==n]
        if per:print(n,len(per),*per[0])
if __name__=='__main__':rank(Path(sys.argv[1]))
