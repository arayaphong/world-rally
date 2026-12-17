#!/usr/bin/env python3
"""Audit real player contacts and distinguish a pickup from an already held item."""
import argparse
from collections import Counter
import csv
from tempfile import TemporaryDirectory
from capture_boxes import build
from hashlib import sha256
from read_boxes import (HERE, FIRST, Path, snapshots, field, raw, RECORD, grid, struct, verify,
                        inputs, require, inventory, MATRIX, rows, contains, write_csv, probe)
from geometry import signed_word, volumes
from verify_matrix import check_log

CASES = {'13': [(7198,7214,'LEVEL13-01971'),(7198,7254,'LEVEL13-01972')],
         '30': [(5414,5422,'LEVEL30-05179')]}


def describe(p):
    return probe.OBJECT.pack(p.sprite,p.side,p.z,p.local)


def height(car):
    offset, correction=struct.unpack_from('<ii',car,0x78)
    return -((correction - field(car,'height') - offset) >> 16)


def inspect(folder, tracks, targets, state, objects, check=True):
    report=verify.read_json(folder/'report.json')
    cfg=report['case']
    n=cfg['course']
    start=FIRST[n]
    group=objects[n]
    trial=folder.parent.name+'/'+folder.name
    if check:
        verify.verify_binary(folder.parent,fixed_contacts=True)
        check_log(folder)
        verify.read_report(folder,state,tracks[n],targets[n])
        opts=(2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
              cfg['max_frame'],0,0,0,1,len(tracks[n])*64)
        require(raw(folder,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),trial+' drive parameters')
        require(raw(folder,'SPECIAL.OUT')==raw(MATRIX/'grids'/(n+'-center'),'SPECIAL.OUT'),trial+' special table')
    require(report['valid'] and report['result']['max_distance']>=cfg['goal'],trial+' incomplete')
    race={s['frame']:s for s in grid.live.parse(raw(folder,'BONUS.OUT'))}
    if cfg.get('right_at'):
        turn=struct.unpack_from('<H',raw(folder,'ROUTE.IN'),250*4)[0]
        steering=[r['buttons'] for f,r in race.items() if f>report['result']['line_frame']
                  and turn<=race[f-1]['cars'][0]['distance']<=10824]
        require(turn==cfg['right_at'] and steering and all(k&12==8 for k in steering), trial+' steering')
    fixed=grid.track.decode(grid.FIXED_ROW,grid.FIXED_FIELDS,raw(folder,'FIXED.OUT'))
    hits={s['frame']:s for s in fixed}
    require(len(hits)==len(fixed),trial+' multiple hits in a frame')
    ref=169 if n=='13' else 160
    by_offset={p.offset:p for p in group[ref]}
    bonus=by_offset[CASES[n][0][0]]
    obs=[(by_offset[offset],label) for _,offset,label in CASES[n]]
    expected_frames=[f for f,s in race.items() if f>report['result']['line_frame']
                     and abs(s['cars'][0]['distance']-start)<=96]
    snap=list(snapshots(folder))
    require([s[0] for s in snap]==expected_frames and len(snap)>0,trial+' target window')
    first=next(f for f in expected_frames if race[f]['cars'][0]['distance']>=start)
    require(len(set(s[1] for s in snap))==1 and 'mark' in report['captures'],trial+' box pointer')
    events=[]
    pictures={}
    for index,(f,ptr,obj,car,post,after) in enumerate(snap):
        c=race[f]['cars'][0]
        d,x,h=field(car,'distance'),field(car,'lateral'),height(car)
        require((d,x,field(car,'speed'),field(car,'height'),field(after,'flags'),field(after,'bonus'))==
                (c['distance'],c['lateral'],c['speed'],c['height'],c['flags'],c['selector']), (trial,f,'race'))
        require(c['lap']==1 and field(car,'bonus')==race[f-1]['cars'][0]['selector'],(trial,f,'carry'))
        for p in [bonus]+[o for o,label in obs]:
            j=p.offset-bonus.offset
            require(obj[j:j+8]==post[j:j+8]==describe(p),(trial,f,p.key,'live OBJ'))
        require(h==-((c['height_correction']-c['height']-c['height_offset'])>>16), (trial,f,'height'))
        tested=[p for row in (d//64,d//64+1) for p in group[row] if contains(p,(d,x,h))]
        hit=hits.get(f)
        selected=None
        if hit:
            possible=[p for p in tested if (p.row*64+p.local,p.sprite,signed_word(p.side)-400,signed_word(p.z))==
                      (hit['object_distance'],hit['sprite'],hit['object_lateral'],hit['object_z'])]
            require(len(possible)==1 and possible[0]==tested[0],(trial,f,'selection',hit,[p.key for p in tested]))
            selected=possible[0]
            require((d,x,field(car,'speed'),struct.unpack_from('<H',selected.descriptor)[0])==
                    (hit['distance'],hit['lateral'],hit['speed'],hit['descriptor_flags']),(trial,f,'fixed'))
        elif tested:
            require(field(car,'previous')&probe.RECOVER,(trial,f,'missing contact'))
        held=field(car,'bonus')
        item=field(after,'bonus')
        if selected==bonus:
            require(field(after,'flags')==field(car,'flags'),(trial,f,'box changed flags'))
        if held!=item:
            require(held==-1 and item>=0 and selected==bonus and c['last_bonus']==ptr
                    and field(after,'last_bonus')==ptr and field(after,'bonus_timer')==0,(trial,f,'award'))
        overlap=[label for ob,label in obs if ob in tested and bonus in tested]
        if f==first:
            pictures['mark']=f
        for ob,label in obs:
            pic='late' if label=='LEVEL13-01972' else 'near'
            if pic in report['captures'] and pic not in pictures and any(
                    a[0][0]<=d<=a[0][1] and a[1][0]<=x<=a[1][1] for a in volumes(bonus)) and any(
                    a[0][0]<=d<=a[0][1] and a[1][0]<=x<=a[1][1] for a in volumes(ob)):
                pictures[pic]=f
        event='NONE'
        if selected==bonus:
            event='PICKUP' if held!=item else 'BOX_HELD' if held>=0 else 'BOX_NO_AWARD'
        elif selected:
            event='OBSTACLE' if selected in [p for p,label in obs] else 'OTHER'
        events.append(dict(trial=trial,frame=f,distance=d,x=x,height=h,speed=c['speed'],buttons=race[f]['buttons'],
            delta=race[f]['delta'],protected_cycles=cfg['protected_cycles'],
            overlap='|'.join(overlap),eligible='|'.join(p.key for p in tested),selected=selected.key if selected else '',
            event=event,selector_before=held,selector_after=item,last_bonus_before=field(car,'last_bonus'),
            last_bonus_after=field(after,'last_bonus'),box_pointer=ptr,timer_before=field(car,'bonus_timer'),
            timer_after=field(after,'bonus_timer'),flags_before=hex(field(car,'flags')),
            flags_after=hex(field(after,'flags')),changed_bits=hex(field(car,'flags')^field(after,'flags')),
            surface_state=field(car,'surface_state'),box_offset=index*RECORD,
            png='|'.join(pic+'.png' for pic,num in pictures.items() if num==f)))
    require(set(pictures)==({'mark','near','late'} & report['captures'].keys()), trial+' pictures')
    return events


def check_reference(events,trials,output):
    # These are checkpoints in the archived runs only. Live timing and awards can vary.
    expected=[
        ('LEVEL13-01971','turn13/13-x180',3933,0),
        ('LEVEL13-01972','stepin13/13-x0-r10605',266,2),
        ('LEVEL30-05179','aim30/30-x-40',2543,1),
    ]
    with (HERE/'diagnostics/search.csv').open() as source:
        search={row['trial']:row for row in csv.DictReader(source)}
    for trial in trials:
        original=search[trial['trial']]
        require(original['status']=='CLEAN' and original['box_sha256']==trial['box_sha256'],
                trial['trial']+' search record')
    lookup={(r['trial'],r['frame']):r for r in events}
    records=[]
    for label,trial,frame,item in expected:
        r=lookup[trial,frame]
        require(label in r['overlap'].split('|') and r['event']=='PICKUP' and
                r['selector_after']==item and r['png'], (label,trial,'missing pickup'))
        records.append(dict(case_id=label,**r,dosbox_status='OBSERVED',native_status='UNTESTED'))
    for trial,frame,event,was,now,bits in [
            ('turn13/13-x180',3934,'OTHER',0,0,'0x220000'),
            ('steer13/13-x0-r10620',4573,'OTHER',-1,-1,'0x220000'),
            ('steer13/13-x0-r10620',4574,'PICKUP',-1,1,'0x0'),
            ('wide13/13-x-15-r10520',4339,'BOX_HELD',2,2,'0x0'),
            ('aim30/30-x-25',2519,'OBSTACLE',-1,-1,'0x220000'),
            ('aim30/30-x-25',2520,'PICKUP',-1,0,'0x0')]:
        r=lookup[trial,frame]
        require((r['event'],r['selector_before'],r['selector_after'],r['changed_bits'])==
                (event,was,now,bits), (trial,frame,'control'))
    write_csv(output/'reference.csv',records)


def rebuild(reference):
    # The selected runs use three different payloads. Reassemble each once.
    rebuilt={}
    for path in sorted((HERE/'recorded').glob('*/probe-binary.json')):
        manifest=verify.read_json(path)
        name=path.parent.name
        key=(name not in {'aim30','repeat30'},name in {'steer13','stepin13','wide13','repeatlate'})
        if key not in rebuilt:
            with TemporaryDirectory() as tmp:
                options=argparse.Namespace(game=reference.resolve(), output=Path(tmp), focus=key[0],
                                           right_at=key[1], jump_row=None)
                binary,patch=build(options)
                require(sha256(binary).hexdigest()==patch['experiment_sha256'],name)
                rebuilt[key]=patch
        require(rebuilt[key]==manifest,name+' probe mismatch')
    print(len(rebuilt),'distinct probes rebuilt')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--recorded',type=Path,help='inspect a separate live capture without requiring archived checkpoints')
    parser.add_argument('--rebuild-from',type=Path,help='also verify the archived DOS probes against a prepared WAV input')
    args=parser.parse_args()
    if args.rebuild_from:
        rebuild(args.rebuild_from)
    ctx=inputs()
    objects={n:rows(g) for n,g in inventory(MATRIX/'grids').items() if n in FIRST}
    events=[]
    summary=[]
    trials=[]
    for path in sorted((args.recorded or HERE/'recorded').glob('*/*/report.json')):
        folder=path.parent
        data=inspect(folder,*ctx,objects)
        events+=data
        info=verify.read_json(path)
        trial=data[0]['trial']
        race=grid.live.parse(raw(folder,'BONUS.OUT'))
        goal=next(r for r in race if r['frame']>info['result']['line_frame'] and
                  r['cars'][0]['distance']>=info['case']['goal'])
        trials.append(dict(trial=trial,green=info['result']['green_frame'],line=info['result']['line_frame'],
                           goal_frame=goal['frame'],goal_distance=goal['cars'][0]['distance'],
                           goal_selector=goal['cars'][0]['selector'],final_selector=race[-1]['cars'][0]['selector'],
                           samples=len(data),box_sha256=sha256(raw(folder,'BOX.OUT')).hexdigest(),
                           pickups=sum(r['event']=='PICKUP' for r in data)))
        for _,_,label in CASES[info['case']['course']]:
            shared=[r for r in data if label in r['overlap']]
            if not shared:
                continue
            row=next((r for r in shared if r['event']=='PICKUP'),shared[0])
            summary.append(dict(case_id=label,shared_frames=len(shared),**row,dosbox_status='OBSERVED',
                                native_status='UNTESTED'))
    require(trials,'no trials to inspect')
    args.output.mkdir(parents=True,exist_ok=True)
    if args.recorded is None:
        check_reference(events,trials,args.output)
    write_csv(args.output/'trials.csv',trials)
    write_csv(args.output/'frames.csv',events)
    if summary:
        write_csv(args.output/'cases.csv',summary)
    print(len(trials),'grid runs',len(events),'frame records')
    print(Counter((r['case_id'],r['event']) for r in summary))


if __name__=='__main__':
    main()
