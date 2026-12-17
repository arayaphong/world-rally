"""Rebuild the case tables from DOS traces. No executable is started."""
import argparse
import csv
import gzip
import io
from collections import defaultdict
from cross import (HERE, MATRIX, Path, inventory, inputs, grid, verify, digest, read_block, write_csv,
                   probe, IN, OUT, require, selection, field, result, ARMS, TRACKED, AUDIO,
                   batches, payload, slot, Counter)
from edges import snapshots, edge_batches, replays
from live_cross import audit_live

ROOT=HERE/'batches'
DIAG=HERE/'diagnostics'
COLUMNS=('case_id a b kind_a kind_b sprite_a sprite_b box_a box_b seam d_min d_max x_min x_max '
         'h_min h_max d x h batch input_offset output_offset first_A first_B first_AB first_missA '
         'flags_AB flags_missA effect_AB effect_missA bonus_AB bonus_missA changed_fields '
         'dosbox_status native_status').split()


def controls(chunk,data,trace):
    require(data==payload(chunk),'regenerated quartet inputs')
    for i,(index,a,b,ia,ib,bounds,pos) in enumerate(chunk):
        key=f'{a.level}-CR{index:05}'
        offset=i*len(ARMS)
        rec=[trace[k*OUT:(k+1)*OUT] for k in range(offset,offset+4)]
        for arm,r,(p,j) in zip(ARMS,rec,[(a,0),(b,1)]*2,strict=True):
            require(selection(r)==(slot(p,j),1) and
                    probe.RANGE.unpack_from(r,probe.SERVICES.size)[0]==64*j,(key,arm,'first/count/offset'))
        require(result(rec[0])==result(rec[2]) and result(rec[1])==result(rec[3]),(key,'control'))
        cars=[r[-probe.CAR_SIZE-4:-4] for r in rec[2:]]
        changed=[f for f in TRACKED if field(cars[0],f)!=field(cars[1],f)]
        require(bool(changed)==(cars[0]!=cars[1]),(key,'unclassified car difference'))
        yield key,a,b,ia,ib,bounds,pos,offset,rec,cars,changed


def pairs(groups,tracks,read,output):
    courses=[]
    examples=[]
    seen=set()
    levels=defaultdict(list)
    for name,chunk in batches(groups,tracks):
        levels[name[:7]].append((name,chunk))
    totals=Counter()
    for course,blocks in levels.items():
        unique,changed_pairs,changed_flags,wrap,locations=set(),set(),set(),set(),set()
        stats=Counter()
        with (output/(course+'.csv.gz')).open('wb') as file, gzip.GzipFile(
                fileobj=file,filename='',mode='wb',mtime=0) as gz,io.TextIOWrapper(gz) as stream:
            writer=csv.writer(stream,lineterminator='\n')
            writer.writerow(COLUMNS)
            for name,chunk in blocks:
                for key,a,b,ia,ib,bounds,pos,i,rec,cars,changes in controls(chunk,*read(name)):
                    pair=a.key,b.key
                    unique.add(pair)
                    locations.add((pair,pos))
                    if not b.row:
                        wrap.add(pair)
                    if changes:
                        changed_pairs.add(pair)
                    if 'flags' in changes:
                        changed_flags.add(pair)
                    stats['box_pairs']+=1
                    stats['outside_800']+=abs(pos[1])>800
                    stats['wrap_boxes']+=not b.row
                    stats['flags_changed']+='flags' in changes
                    stats['audio_only']+=bool(changes) and set(changes)<=set(AUDIO)
                    stats['same_car']+=not changes
                    stats['bonus_changed']+='bonus' in changes
                    row=[key,*pair,a.group,b.group,a.sprite,b.sprite,ia,ib,int(not b.row),
                         *(v for bound in bounds for v in bound),*pos,name,i*IN,i*OUT,
                         *(selection(r)[0] for r in rec),*(hex(field(c,k)) for k in ('flags','effect') for c in cars),
                         *(field(c,'bonus') for c in cars),'+'.join(changes),'PASS','UNTESTED']
                    writer.writerow(row)
                    typ=(a.group,b.group,not b.row,'flags' in changes,bool(changes))
                    if typ not in seen or 'bonus' in changes:
                        examples.append(dict(zip(COLUMNS,row,strict=True)))
                        seen.add(typ)
        stats.update(dict(pairs=len(unique),wrap_pairs=len(wrap),unique_pair_points=len(locations),
                          pairs_changed=len(changed_pairs),pairs_flags_changed=len(changed_flags),
                          calls=4*stats['box_pairs']))
        require(stats['flags_changed']+stats['audio_only']+stats['same_car']==stats['box_pairs'],course)
        courses.append(dict(course=course,**stats,dosbox_status='PASS',native_status='UNTESTED'))
        totals.update(stats)
    require((len(courses),totals['pairs'],totals['box_pairs'],totals['wrap_boxes'],totals['bonus_changed'])==
            (16,23622,24027,80,1),'incomplete overlap coverage')
    write_csv(output/'courses.csv',courses)
    write_csv(output/'examples.csv',examples)
    print('Pairs',dict(totals),flush=True)
    return totals


def focused(group,read,output):
    rows=[]
    arms=defaultdict(dict)
    ab_winners={}
    winners=Counter()
    replay_post={label:next(s[-1] for s in snapshots(folder) if s[0]==f)
                 for label,folder,f,delta in replays() if not delta}
    for name,chunk in edge_batches(group):
        data,trace=read(name)
        require(data==b''.join(c[-1] for c in chunk),name)
        for i,(label,pos,arm,expected,blob) in enumerate(chunk):
            rec=trace[i*OUT:(i+1)*OUT]
            target=(65535,0) if expected=='-' else ('ABC'.index(expected),1)
            require(selection(rec)==target,(name,i,arm,'wrong hit count or selection'))
            after=probe.snapshot(rec[:-4])
            pre=blob[-probe.CAR_SIZE:]
            d,x,h=pos
            if expected!='-':
                require(after['offset']==(64 if expected!='A' and d<10816 else 0),(name,i,'row offset'))
            award=expected=='B' and label not in ('held','secondary')
            require(after['bonus']==(2 if award else field(pre,'bonus')) and
                    after['bonus_timer']==(0 if award else field(pre,'bonus_timer')) and
                    after['last_bonus']==((88 if arm.endswith('CB') else 80) if award else -1),
                    (label,pos,arm,'award'))
            flags=field(pre,'flags')
            if expected in ('A','C') and label!='suppressed':
                flags|=0x800000 if label=='timeout' else 0x420000 if x>106 and expected=='A' else 0x220000
            require(after['flags']==flags,(label,pos,arm,hex(flags),hex(after['flags'])))
            if label in replay_post and arm=='ABC':
                real=replay_post[label]
                require(all(field(real,k)==after[k] for k in ('flags','bonus_timer')) and
                        (field(real,'bonus')>=0)==award and (field(real,'last_bonus')!=-1)==award,
                        (label,'compare real car'))
            if arm=='AB':
                ab_winners[label,pos]=expected
                if label=='plane':
                    winners[expected]+=1
            arms[label,pos][arm]=result(rec)
            rows.append(dict(case_id=f'LEVEL13-E{len(rows):04}',source=label,d=d,x=x,h=h,arm=arm,
                             first=expected,count=target[1],offset=after['offset'],
                             flags_before=hex(field(pre,'flags')),flags_after=hex(after['flags']),
                             bonus_before=field(pre,'bonus'),bonus_after=after['bonus'],
                             last_after=after['last_bonus'],timer_after=after['bonus_timer'],batch=name,
                             input_offset=i*IN,output_offset=i*OUT,dosbox_status='PASS',native_status='UNTESTED'))
    for (label,pos),r in arms.items():
        require(r['missA']==r['B'],(label,pos,'missA'))
        first=ab_winners[label,pos]
        require(r['AB']==r['A' if first=='A' else 'B'],(label,pos,'AB'))
        if 'ABC' in r:
            require(r['ABC']==r['A' if first=='A' else 'BC'] and
                    r['ACB']==r['A' if first=='A' else 'CB'],(label,pos,'triple'))
    require(winners==Counter({'A':532,'B':51,'-':2}) and len(rows)==2664,winners)
    write_csv(output/'edges.csv',rows)
    write_csv(output/'focus.csv',[r for r in rows if r['source'] not in ('phase','plane','vertical')])
    print('LEVEL13',len(rows),'tests',dict(winners),flush=True)
    return len(rows)


def audit(output,repeat=None,edge_repeat=None):
    groups=inventory(MATRIX/'grids')
    setup=inputs()
    info=verify.read_json(ROOT/'probe-binary.json')
    require(info['reference_sha256']==probe.ROAD_SHA256 and info['handoff_sha256']==digest(setup[2]) and
            (info['input_bytes'],info['output_bytes'])==(IN,OUT) and
            info['source_sha256']==digest((DIAG/'assembled-pair.S').read_bytes()) and
            info['experiment_sha256']=='c5fe6e385e3ec67d9635fbcbff7855f30b1c5ced9b2cc930e77ef795d606fdeb',
            'unexpected isolated probe')
    for path in (repeat,edge_repeat,DIAG/'pilot',DIAG/'edge-pilot'):
        if path:
            require(verify.read_json(path/'probe-binary.json')==info,path)
    output.mkdir(parents=True,exist_ok=True)
    manifest=[]

    def read(name):
        data,trace,report=read_block(ROOT/name,info)
        require(verify.read_json(DIAG/'reports'/(name+'.json'))==report,(name,'archived repeat'))
        path=edge_repeat if name.startswith('edges-') else repeat
        if path:
            require(read_block(path/name,info)==(data,trace,report),(name,'second run'))
        manifest.append(dict(batch=name,cases=report['cases'],input_sha256=digest(data),output_sha256=digest(trace)))
        return data,trace

    counts=pairs(groups,setup[0],read,output)
    additional=focused(groups['13'],read,output)
    require({d.name for d in ROOT.iterdir() if d.is_dir()}=={r['batch'] for r in manifest},'batch inventory')
    write_csv(output/'digests.csv',manifest)
    n=0
    for name,chunk in batches(groups,setup[0],pilot=True):
        data,trace,_=read_block(DIAG/'pilot'/name,info)
        require(data==old_input(payload(chunk)),(name,'pilot input'))
        n+=sum(1 for _ in controls(chunk,payload(chunk),trace))
    audit_cursor(info,output)
    print('Pilot',4*n,'calls, then 2634 preliminary edge calls')
    audit_live(output,groups,setup)
    grid.track.write_json(output/'summary.json',dict(**counts,extra_level13=additional,
                         total_calls=counts['calls']+additional,batches=len(manifest),native_status='UNTESTED'))
    if repeat and edge_repeat:
        print('All 51 batches matched the second run byte for byte (input, output and report).')


def old_input(data):
    # Initial captures let the game choose the bonus-table cursor from the timer.
    prior=bytearray(data)
    for i in range(0,len(data),IN):
        prior[i:i+4]=b'\xff'*4
    return bytes(prior)


def audit_cursor(info,output):
    diffs=[]
    for name in ('LEVEL13-00','edges-0','edges-1'):
        data,trace,report=read_block(ROOT/name,info)
        require(read_block(DIAG/'locked-repeat'/name,info)==(data,trace,report),name)
        initial=old_input(data)
        trials=['initial'] if name.startswith('LEVEL') else ['initial','initial-repeat','edge-pilot']
        for trial in trials:
            original,old,status=read_block(DIAG/trial/name,info)
            require(initial.startswith(original),(name,trial,'old fixture'))
            for i in range(status['cases']):
                before=old[i*OUT:(i+1)*OUT]
                after=trace[i*OUT:(i+1)*OUT]
                if after==before:
                    continue
                at=[j for j,(u,v) in enumerate(zip(before,after)) if u!=v]
                a,b=probe.snapshot(before[:-4]),probe.snapshot(after[:-4])
                if at==[73,74,75,76] and (a['bonus_index'],b['bonus_index'])==(-1,0):
                    # Without a pickup the input cursor survives unchanged.
                    continue
                require(at==[73,3013] and (a['bonus_index'],b['bonus_index'])==(2,1),(name,i,at))
                require(a['bonus'] in (2,5) and b['bonus']==2,(name,i,'unexpected bonus'))
                diffs.append(dict(trial=trial,batch=name,record=i,output_offset=i*OUT,
                    index_before=a['bonus_index'],index_after=b['bonus_index'],
                    selector_before=a['bonus'],selector_after=b['bonus'],first=selection(before)[0]))
    write_csv(output/'cursor-diffs.csv',diffs)
    print('Changed against fixed cursor',Counter(d['trial'] for d in diffs))


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--repeat',type=Path)
    parser.add_argument('--edge-repeat',type=Path)
    args=parser.parse_args()
    audit(args.output,args.repeat,args.edge_repeat)
