"""Summarize the full search, keep every dual contact and a near miss, retain failure diagnostics."""
from events import (Path,verify,grid,require,raw,write_csv,digest,group_hits,inputs,check_log,handoff)
from search import specs,shutil,sys,gzip
from collections import Counter

GROUPS='initial option focus pack sweep turn early flock roadblocks seed close player normal'.split()
NEAR='02-01234567-x0-c7500-r3142756'

def collect(root,dest):
    tracks,targets,base=inputs()
    diag=dest/'diagnostics'
    diag.mkdir(parents=True,exist_ok=True)
    runs=[]
    for g in GROUPS:
        group=root/g
        archive=group/'drives'
        shutil.copyfile(root/(g+'.log'),diag/(g+'.log'))
        for spec in specs(g):
            n,order,x,cycles=spec[:4]
            rank=spec[4] if len(spec)>4 else ''
            name=f'{n}-{order}-x{x}-c{cycles}'+('-r'+rank if rank else '')
            folder=archive/name
            work=group/name/'dosbox'
            state=(work/'STATE.BIN').read_bytes()
            log=(work/'dosbox.log').read_bytes()
            illegal=b'Illegal read' in log or b'Illegal write' in log
            status=(work/'STATUS.TXT').read_text().strip() if (work/'STATUS.TXT').exists() else 'missing'
            report=verify.read_json(folder/'report.json') if (folder/'report.json').exists() else {}
            data=(work/'HITS.OUT').read_bytes() if (work/'HITS.OUT').exists() else None
            summary=dict(group=g,trial=name,course=n,order=order,rank=rank,option=int(g!='option'),bias=x,cycles=cycles,
                status='REJECT',guest_exit=status,illegal_access=int(illegal),hits=len(data)//48 if data is not None else '',
                dual_frames='',state_sha256=digest(state),hit_sha256=digest(data) if data is not None else '',
                binary=verify.read_json(archive/'probe-binary.json')['experiment_sha256'])
            runs.append(summary)
            if not report.get('valid'):
                failed=diag/'rejected'/g/name
                failed.mkdir(parents=True)
                (failed/'dosbox.log.gz').write_bytes(gzip.compress(log,mtime=0))
                if report:
                    shutil.copyfile(folder/'report.json',failed/'report.json')
                else:
                    for pic in work.glob('*.VGA'):
                        if pic.stat().st_size!=64768:
                            (failed/(pic.name+'.gz')).write_bytes(gzip.compress(pic.read_bytes(),mtime=0))
                continue
            require(status=='0' and not illegal and data==raw(folder,'HITS.OUT') and
                    digest(state)==report['handoff_sha256'],folder)
            check_log(folder)
            verify.read_report(folder,handoff(base,order,summary['option'],rank),tracks[n],targets[n])
            grouped=group_hits(folder)
            if g not in ('initial','option'):
                require(('double' in report['captures'])==bool(grouped),folder)
            summary.update(status='MATCH' if grouped else 'NO_MATCH',dual_frames=len(grouped))
            if grouped or name==NEAR:
                output=dest/'recorded'/g
                output.mkdir(parents=True,exist_ok=True)
                shutil.copyfile(archive/'probe-binary.json',output/'probe-binary.json')
                shutil.copytree(folder,output/name)
                (output/name/'STATE.BIN.gz').write_bytes(gzip.compress(state,mtime=0))
    write_csv(diag/'search.csv',runs)
    print(len(runs),Counter(r['status'] for r in runs))

if __name__=='__main__':
    collect(Path(sys.argv[1]),Path(sys.argv[2]))
