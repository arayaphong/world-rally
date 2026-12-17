"""Locate same-frame, same-placement hits by different drivers among prior grid traces."""
from pathlib import Path
from collections import defaultdict,Counter
import gzip,struct,json
from hashlib import sha256
import sys

def scan(root):
    stats=Counter()
    matches=[]
    hit=struct.Struct('<IIIiiIIIIiII')
    for f in sorted(root.glob('2026-12-*/**/HITS.OUT.gz')):
        if f.parent.is_relative_to(Path(__file__).resolve().parent):
            continue
        p=f.parent/'report.json'
        data=gzip.decompress(f.read_bytes())
        if len(data)%hit.size:continue
        stats['files']+=1
        if not data:continue
        report=json.loads(p.read_text()) if p.exists() else {}
        n=report.get('case',{}).get('course',f.parent.name[:2])
        groups=defaultdict(list)
        for r in hit.iter_unpack(data):
            groups[r[:1]+r[2:6]].append(r)
            stats['hits']+=1
            stats[n]+=1
        for key,hits in groups.items():
            if len({h[1] for h in hits})<2:continue
            matches.append((str(f.relative_to(root)),sha256(data).hexdigest(),report.get('valid'),hits))
    print(stats,len(matches))
    for match in matches:print(match)
if __name__=='__main__':scan(Path(__file__).resolve().parents[1])
