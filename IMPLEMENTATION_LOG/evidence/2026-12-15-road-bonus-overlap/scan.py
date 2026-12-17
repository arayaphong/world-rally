#!/usr/bin/env python3
"""Print a compact first-pass summary for tuning key sequences."""
from read_boxes import FIRST, Path, snapshots, field, raw, RECORD, grid
import sys


def scan(folder):
    start=FIRST[folder.name[:2]]
    if len(raw(folder,'BOX.OUT'))==256*RECORD:
        print(folder.name,'BUFFER_FULL')
        return
    hits={i['frame']:i for i in grid.track.decode(grid.FIXED_ROW,grid.FIXED_FIELDS,raw(folder,'FIXED.OUT'))}
    window=[]
    for f,ptr,objs,c,after,r in snapshots(folder):
        d,x=field(c,'distance'),field(c,'lateral')
        if 0<=d-start<=28:
            got=field(c,'bonus')!=field(r,'bonus')
            hit=hits.get(f,{}).get('sprite','-')
            window.append(f"{d-start}/{x}/{hit}"+('*' if got else ''))
    print(folder.name,len(window),' '.join(window[:12]),' '.join(p.stem for p in folder.glob('*.png') if p.stem in ('near','late')))


if __name__=='__main__':
    for dest in sys.argv[1:]:
        for report in sorted(Path(dest).glob('*/report.json')):
            if (report.parent/'BOX.OUT.gz').exists():
                scan(report.parent)
