"""Keep the original hit records and car/object pointers for each valid attempt, including misses."""
import sys,shutil,gzip
from pathlib import Path
from collections import Counter
from hunt import (trials,verify,inputs,handoff,grid,raw,digest,group_hits,require,write_csv,check_log)
GROUPS=('scout','sheep','brake','pace','free','fine','approach','longer','follow')

def collect(work,out):
    tracks,targets,base=inputs()
    out.mkdir(parents=True)
    rows=[]
    hits=bytearray()
    details=bytearray()
    for group in GROUPS:
        origin=work/group
        folder=out/group
        folder.mkdir()
        lines=(work/(group+'.log')).read_text().splitlines()
        (folder/'console.log').write_text(''.join(line.rstrip()+'\n' for line in lines))
        shutil.copyfile(origin/'probe-binary.json',folder/'probe-binary.json')
        for cfg in trials(group):
            name=cfg['name']
            item=origin/name
            drive=item/'dosbox'
            n=cfg['course']
            row=dict(group=group,trial=name,cycles=cfg['protected_cycles'],status='NOT_STARTED',
                     exit='',illegal='',handoff_sha256='',hit_offset='',detail_offset='',hits='',shared='',
                     hit_sha256='',detail_sha256='')
            rows.append(row)
            if not drive.exists():continue
            log=(drive/'dosbox.log').read_bytes()
            illegal=b'Illegal read' in log or b'Illegal write' in log
            status=(drive/'STATUS.TXT').read_text().strip() if (drive/'STATUS.TXT').exists() else ''
            state=digest((drive/'STATE.BIN').read_bytes())
            row.update(exit=status,illegal=int(illegal),handoff_sha256=state)
            if group=='brake':
                # The original analyzer stopped on the former "brake" option name.
                # Re-check the raw output with the corrected frame-indexed option.
                blobs={k:raw(item,k) for k in grid.trace_names(cfg)}
                result=grid.inspect(cfg,blobs,targets[n],len(tracks[n])*64)
                valid=not result['problems'] and not illegal and status=='0'
            elif (item/'report.json').is_file() and verify.read_json(item/'report.json')['valid']:
                report=verify.read_report(item,handoff(base,cfg['order'],cfg['option'],cfg['rank']),tracks[n],targets[n])
                require(report['case']==cfg and report['handoff_sha256']==state,(group,name))
                check_log(item)
                valid=True
            else:
                valid=False
            if not valid:
                row['status']='TIMEOUT' if not status else 'REJECT'
                (folder/(name+'.log.gz')).write_bytes(gzip.compress(log,mtime=0))
                continue
            h=(drive/'HITS.OUT').read_bytes()
            d=(drive/'DETAIL.OUT').read_bytes()
            require(len(h)%48==0 and len(d)==728*(len(h)//48) and not illegal and status=='0',name)
            if group=='brake':
                (item/'DETAIL.OUT.gz').write_bytes(gzip.compress(d,mtime=0))
            require(raw(item,'HITS.OUT')==h and raw(item,'DETAIL.OUT')==d,name)
            shared=sum(0 in [z[1][1] for z in items] for _,_,items in group_hits(item))
            row.update(status='MATCH' if shared else 'MISS',hit_offset=len(hits),detail_offset=len(details),
                       hits=len(h)//48,shared=shared,hit_sha256=digest(h),detail_sha256=digest(d))
            hits+=h
            details+=d
    for file,buf in (('HITS.OUT',hits),('DETAIL.OUT',details)):
        (out/(file+'.gz')).write_bytes(gzip.compress(bytes(buf),mtime=0))
    write_csv(out/'search.csv',rows)
    for g in GROUPS:
        print(g,Counter(r['status'] for r in rows if r['group']==g))
    print('total',Counter(r['status'] for r in rows),'hits',len(hits)//48)

if __name__=='__main__':collect(Path(sys.argv[1]),Path(sys.argv[2]))
