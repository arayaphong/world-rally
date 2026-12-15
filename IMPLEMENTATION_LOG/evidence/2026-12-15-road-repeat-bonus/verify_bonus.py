#!/usr/bin/env python3
"""Reconstruct bonus contacts and lap changes from the DOS captures, including unsuccessful pickups."""
import argparse
from collections import Counter
from tempfile import TemporaryDirectory
from drive_bonus import (HERE, NAMES, Path, build, decode, field, grid, height, inputs, inventory,
                         MATRIX, probe, raw, require, sha256, SIZE, struct, verify, write_csv)
from geometry import observe_grid, contains
from replay_bonus import generate, audit
from verify_pairs import read_block


def state(car):
    return field(car,'bonus'),field(car,'last_bonus'),field(car,'bonus_timer')


def check_run(directory,ctx,groups):
    tracks,targets,handoff = ctx
    trial = directory.parent.name+'/'+directory.name
    n = directory.name[:2]
    verify.verify_binary(directory.parent,fixed_contacts=True)
    report = verify.read_report(directory,handoff,tracks[n],targets[n])
    cfg,stats = report['case'],report['result']
    require(n==cfg['course'] and stats['max_distance']>=cfg['goal'],(trial,'goal'))
    options = (2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
               cfg['max_frame'],0,0,0,1,len(tracks[n])*64)
    require(raw(directory,'DRIVE.IN')==grid.live.CONFIG.pack(*options),(trial,'inputs'))
    require(raw(directory,'SPECIAL.OUT')==raw(MATRIX/'grids'/(n+'-center'),'SPECIAL.OUT'),trial)
    race = {row['frame']:row for row in grid.live.parse(raw(directory,'BONUS.OUT'))}
    line = stats.get('target_line_frame',stats['line_frame'])
    mark = next(f for f,row in race.items() if f>line and row['cars'][0]['distance']>=cfg['mark'])
    hits = [h for h in observe_grid(directory,groups[n]) if h['kind']=='8']
    data = list(decode(directory))
    require([h['frame'] for h in hits]==[r[0] for r in data],(trial,'hit coverage'))
    placements = {p.key:p for p in groups[n] if p.kind==8 and not p.rest}
    at = {d[0]:d for d in data}
    crossing = []
    presses = []
    for f,row in race.items():
        if f<=stats['line_frame']:
            continue
        prev = race[f-1]['cars'][0]
        cur = row['cars'][0]
        use = bool(row['buttons'] & 32)
        require(use==(cfg['release'] and prev['selector']>=0),(trial,f,'key'))
        if use:
            presses.append(f)
        if prev['lap']!=cur['lap']:
            require(cur['last_bonus']==0xffffffff and cur['selector']==prev['selector'],(trial,f,'lap reset'))
            crossing.append(dict(trial=trial,frame=f,lap=cur['lap'],distance_before=prev['distance'],
                distance_after=cur['distance'],selector_before=prev['selector'],selector_after=cur['selector'],
                last_before=-1 if prev['last_bonus']==0xffffffff else prev['last_bonus'],last_after=-1))
        elif f not in at:
            require(cur['last_bonus']==prev['last_bonus'],(trial,f,'unexpected pointer change'))
            require(cur['selector']==(-1 if use else prev['selector']),(trial,f,'unexpected inventory change'))
    seen = set()
    events = []
    pointers = {}
    for i,(hit,record) in enumerate(zip(hits,data,strict=True)):
        f,ptr,obj,j,c,k,r = record
        row = race[f]
        prev,cur = race[f-1]['cars'][0],row['cars'][0]
        p = placements[hit['placement']]
        d,x,h = field(c,'distance'),field(c,'lateral'),height(c)
        require(contains(p,(d,x,h)) and obj==probe.OBJECT.pack(p.sprite,p.side,p.z,p.local)
                and pointers.setdefault(p.key,ptr)==ptr,(trial,f,'object'))
        require((d,x,field(c,'speed'),field(c,'flags'))==
                (hit['distance'],hit['x'],hit['speed'],int(hit['flags_before'],16)),(trial,f,'fixed'))
        held,last,timer = state(c)
        item,new,tick = state(r)
        require((held,last & 0xffffffff)==(-1 if f in presses else prev['selector'],prev['last_bonus']),
                (trial,f,'before'))
        require((item,new & 0xffffffff,tick & 0xffffffff,k,field(r,'flags'))==
                (cur['selector'],cur['last_bonus'],cur['cooldown'] & 0xffffffff,row['bonus_index'],cur['flags']),
                (trial,f,'after'))
        same = last==ptr
        if held==-1 and not same:
            require(item in (0,1,2,5,6) and new==ptr and tick==0 and k!=j,(trial,f,'pickup'))
            result = 'PICKUP'
        else:
            require(state(c)==state(r) and j==k,(trial,f,'blocked'))
            result = 'BLOCKED'
        relation = 'SAME' if same else 'NONE' if last==-1 else 'OTHER'
        photo = 'return' if cur['lap']==2 else NAMES[int(same)+2*int(held>=0)].lower()
        pictures = []
        if photo not in seen:
            pictures.append(photo+'.png')
            seen.add(photo)
        if f==mark:
            pictures.append('mark.png')
        events.append(dict(trial=trial,frame=f,lap=cur['lap'],distance=d,x=x,height=h,box=p.key,
            box_ptr=ptr,buttons=row['buttons'],previous_item=prev['selector'],held=held,relation=relation,
            last_before=last,timer_before=timer,index_before=j,selector_after=item,last_after=new,
            timer_after=tick,index_after=k,result=result,offset=SIZE*i,png='|'.join(pictures),
            dosbox_status='OBSERVED',native_status='UNTESTED'))
    require(seen==({'return',*(s.lower() for s in NAMES)} & report['captures'].keys()),(trial,'captures'))
    require(len(pointers)==len(set(pointers.values())),(trial,'pointer alias'))
    summary = dict(trial=trial,green=stats['green_frame'],start=stats['line_frame'],target_line=line,
                   cycles=cfg['protected_cycles'],release=cfg['release'],use_frames='|'.join(map(str,presses)),
                   last_frame=stats['last_frame'],boxes=len(pointers),contacts=len(data),
                   pickups=sum(e['result']=='PICKUP' for e in events),
                   sha256=sha256(raw(directory,'TOUCHES.OUT')).hexdigest())
    return summary,events,crossing


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--recorded',type=Path,help='a new capture set, grouped like recorded/')
    parser.add_argument('--rebuild-from',type=Path,help='prepared DOS WAV reference')
    args = parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    if args.recorded is None:
        fixtures = list(generate())
        source = b''.join(b for _,b in fixtures)
        trace = audit(HERE/'batches',fixtures,source,args.output)
        alt = read_block(HERE/'diagnostics/replay-repeat',verify.read_json(HERE/'batches/probe-binary.json'))
        require((source,trace)==alt[:2],'second DOS run')
    ctx = inputs()
    groups = inventory(MATRIX/'grids')
    trials,contacts,crossings = [],[],[]
    binaries = {}
    for path in sorted((args.recorded or HERE/'recorded').glob('*/*/report.json')):
        directory = path.parent
        if args.rebuild_from:
            cfg = verify.read_json(path)['case']
            key = cfg['release'],cfg.get('target_lap',1)
            if key not in binaries:
                with TemporaryDirectory() as tmp:
                    binary,manifest = build(args.rebuild_from.resolve(),Path(tmp),*key)
                    require(sha256(binary).hexdigest()==manifest['experiment_sha256'],key)
                    binaries[key] = manifest
            require(binaries[key]==verify.read_json(directory.parent/'probe-binary.json'),directory)
        summary,events,lap = check_run(directory,ctx,groups)
        trials.append(summary)
        contacts.extend(events)
        crossings.extend(lap)
    require(trials,'no reports')
    if args.recorded is None:
        require(len(trials)==18 and len(contacts)==159 and len(crossings)==5,'incomplete archive')
        require(sum(row['last_before']!=-1 for row in crossings)==4,'missing pointer resets')
        for relation,held,result in [('NONE',True,'BLOCKED'),('NONE',False,'PICKUP')]:
            returns = [e for e in contacts if e['lap']==2 and e['relation']==relation and
                       (e['held']>=0)==held and e['result']==result and any(
                       c['trial']==e['trial'] and c['last_before']==e['box_ptr'] for c in crossings)]
            require(len(returns)==2,'missing lap 2 comparisons')
    matrix = []
    for held in (False,True):
        for relation in ('NONE','OTHER','SAME'):
            matches = [e for e in contacts if (e['held']>=0)==held and e['relation']==relation]
            if not matches:
                require(args.recorded is not None,('missing control',held,relation))
                continue
            sample = next((e for e in matches if e['png']),matches[0])
            matrix.append(dict(slot='HELD' if held else 'EMPTY',last_box=relation,
                               contacts=len(matches),runs=len({e['trial'] for e in matches}),
                               result=sample['result'],example=sample['trial'],frame=sample['frame'],
                               screenshot=sample['png'],native_status='UNTESTED'))
    if matrix:
        write_csv(args.output/'matrix.csv',matrix)
    for name,data in [('trials',trials),('contacts',contacts),('crossings',crossings)]:
        if data:
            write_csv(args.output/(name+'.csv'),data)
    print(len(binaries),'probe rebuilds,',len(trials),'runs,',len(contacts),'contacts,',len(crossings),'lap changes')
    print(Counter(('empty' if r['held']==-1 else 'held',r['relation'],r['result']) for r in contacts))


if __name__=='__main__':
    main()
