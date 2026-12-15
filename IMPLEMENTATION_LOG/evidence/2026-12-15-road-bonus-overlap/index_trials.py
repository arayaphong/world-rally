#!/usr/bin/env python3
"""Index the route search, retaining near-target raw data for unselected and failed runs."""
import argparse
import gzip
import json
import tarfile
import shutil
from hashlib import sha256
from read_boxes import FIRST, Path, verify, raw, RECORD, snapshots, field, write_csv
from verify_boxes import height

BAD_TURN={'right13','hold13'}


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('work',type=Path)
    parser.add_argument('output',type=Path)
    args=parser.parse_args()
    log=args.output
    log.mkdir(parents=True)
    catalog=[]
    for source in sorted(args.work.glob('*/drives/probe-binary.json')):
        batch=source.parents[1]
        name=batch.name
        dest=log/name
        dest.mkdir(exist_ok=True)
        shutil.copyfile(source,dest/source.name)
        shutil.copyfile(batch/'combined-probe.S',dest/'combined-probe.S')
        shutil.copyfile(batch.with_suffix('.log'),dest/'run.log')
        for file in sorted(source.parent.glob('*/report.json')):
            folder=file.parent
            full=batch/folder.name/'dosbox'
            info=verify.read_json(file)
            cfg=info['case']
            n=cfg['course']
            trial=name+'/'+folder.name
            data=(folder/'BOX.OUT.gz')
            compressed=raw(folder,'BOX.OUT') if data.exists() else b''
            count=len(compressed)//RECORD
            state='CLEAN'
            if name in BAD_TURN:
                state='INVALID_TURN'
            elif not info['valid']:
                state='RUN_ERROR'
            elif info['result']['max_distance']<cfg['goal']:
                state='SHORT'
            elif count>=256:
                state='BUFFER_FULL'
            elif not count:
                state='NO_TRACE'
            values=[]
            if state=='CLEAN':
                for f,ptr,obj,c,after,r in snapshots(folder):
                    d=field(c,'distance')
                    if FIRST[n]<=d<=FIRST[n]+28:
                        values.append([f,d,field(c,'lateral'),height(c),field(c,'bonus'),field(r,'bonus')])
            trial_dir=dest/folder.name
            trial_dir.mkdir(exist_ok=True)
            for filename in ['BOX.OUT','FIXED.OUT','ROUTE.IN','DRIVE.IN','dosbox.log']:
                if (full/filename).is_file():
                    (trial_dir/(filename+'.gz')).write_bytes(gzip.compress((full/filename).read_bytes(),mtime=0))
            shutil.copyfile(file,trial_dir/'report.json')
            catalog.append(dict(trial=trial,course=n,status=state,cycles=cfg['protected_cycles'],
                    bias=cfg['biases'][0][-1],first_row=cfg['biases'][0][0],right_at=cfg.get('right_at',''),
                    jump=cfg.get('leaps',[]),child_exit=info['status']['dos_child_exit'],
                    illegal_access=info['status']['illegal_access'],maximum=info['result'].get('max_distance',''),
                    records=count,box_sha256=sha256(compressed).hexdigest() if compressed else '',
                    samples=json.dumps(values,separators=(',',':'))))
    write_csv(log/'search.csv',catalog)
    with tarfile.open(log/'traces.tar.xz','w:xz') as bundle:
        for path in sorted(log.iterdir()):
            if path.is_dir():
                bundle.add(path,arcname=path.name)
    from collections import Counter
    print(len(catalog),Counter(c['status'] for c in catalog))


if __name__=='__main__':
    main()
