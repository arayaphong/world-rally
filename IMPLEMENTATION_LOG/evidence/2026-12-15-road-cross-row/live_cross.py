"""Validate existing early-grid traces and the new LEVEL13 window including rejected starts."""
from cross import (HERE, MATRIX, rows, grid, inputs, verify, raw, require, write_csv, contains,
                   inventory, Counter, digest, Path)
from edges import inspect, replays
from verify_matrix import observe_grid


def early(groups,tracks,targets,state):
    for run in ('grids','repeat-grids','bump'):
        verify.verify_binary(MATRIX/run,fixed_contacts=True)
        for n,g in groups.items():
            folder=MATRIX/run/(n+'-center')
            if not folder.exists():
                continue
            verify.read_report(folder,state,tracks[n],targets[n])
            byrow=rows(g)
            race={r['frame']:r['cars'][0] for r in grid.live.parse(raw(folder,'BONUS.OUT'))}
            for hit in observe_grid(folder,g):
                car=race[hit['frame']]
                d,x=hit['distance'],hit['x']
                h=-((car['height_correction']-car['height']-car['height_offset'])>>16)
                row=d//64
                nxt=(row+1)%len(tracks[n])
                a=[p for p in byrow[row] if contains(p,(d,x,h))]
                b=[p for p in byrow[nxt] if contains(p,(d if nxt else d-64*len(tracks[n]),x,h))]
                if a and b:
                    require(hit['placement']==a[0].key,(run,hit))
                    yield dict(run=run,**hit,height=h,current='|'.join(p.key for p in a),
                               following='|'.join(p.key for p in b))


def audit_live(output,groups,setup):
    records=list(early(groups,*setup))
    print('Early grids',len(records),Counter(r['course'] for r in records))
    if records:
        write_csv(output/'early.csv',records)
    indexed={'13':rows(groups['13'])}
    events=[]
    drives=[]
    for file in sorted((HERE/'recorded').glob('*/*/report.json')):
        folder=file.parent
        report=verify.read_json(file)
        name=folder.parent.name+'/'+folder.name
        cfg=report['case']
        status=report['status']
        require(cfg['course']=='13' and cfg['name']==folder.name,name)
        checkpoint=[]
        if report['valid']:
            checkpoint=inspect(folder,*setup,indexed)
            events.extend(checkpoint)
        else:
            require(status==dict(dosbox_exit=0,dos_child_exit=32,illegal_access=True) and
                    b'Illegal read' in raw(folder,'dosbox.log') and report['result']['problems']==['missing trace'],
                    (name,status))
        drives.append(dict(trial=name,cycles=cfg['protected_cycles'],status='CLEAN' if checkpoint else 'RUN_ERROR',
                           exit=status['dos_child_exit'],illegal_access=int(status['illegal_access']),
                           frames=len(checkpoint),route_sha256=digest(raw(folder,'ROUTE.IN')),
                           drive_sha256=digest(raw(folder,'DRIVE.IN')),
                           box_sha256=digest(raw(folder,'BOX.OUT')) if checkpoint else ''))
    require(len(drives)==32 and sum(r['status']=='CLEAN' for r in drives)==27,'drive inventory')
    lookup={(e['trial'],e['frame']):e for e in events}
    for trial,f,d,x,selected,held,item in [
        ('fast/13-x0-r10605',251,10804,20,'168-F07180',-1,-1),
        ('turn/13-x174',4471,10794,8,'169-F07198',-1,0),
        ('turn/13-x174',4472,10800,11,'168-F07180',0,0),
        ('turn/13-x174',4473,10802,5,'169-F07198',0,0)]:
        e=lookup[trial,f]
        require((e['distance'],e['x'],e['selected'],e['selector_before'],e['selector_after'])==
                (d,x,'LEVEL13-'+selected,held,item),(trial,f))
        if selected.startswith('168'):
            require(e['changed_bits']=='0x220000' and 'F07198' in e['eligible'] and
                    'F07214' in e['eligible'],(trial,f,'joint contact'))
        if f in (251,4471):
            require('mark.png' in e['png'],e)
    previous=inspect(replays()[0][1],*setup,indexed)
    require([(r['frame'],r['selected'],r['selector_after']) for r in previous if r['frame'] in (4573,4574)]==
            [(4573,'LEVEL13-168-F07180',-1),(4574,'LEVEL13-169-F07198',1)],'previous grid')
    write_csv(output/'drives.csv',drives)
    write_csv(output/'window.csv',events)
    simultaneous=[e for e in events if 'F07180' in e['eligible'] and 'F07198' in e['eligible']]
    print('New drives',Counter(d['status'] for d in drives),'window',len(events),'A+B',len(simultaneous))
    write_csv(output/'checkpoints.csv',[e for e in events if e in simultaneous or
              (e['trial']=='turn/13-x174' and 4471<=e['frame']<=4473)])


if __name__=='__main__':
    import sys
    out=Path(sys.argv[1])
    out.mkdir(parents=True,exist_ok=True)
    audit_live(out,inventory(MATRIX/'grids'),inputs())
