#!/usr/bin/env python3
"""Verify LEVEL22 order at the live checkpoint, then replay each pre-contact car under both orders."""
import argparse
import gzip
from collections import Counter
from geometry import (HERE, MATRIX, Path, grid, probe, verify, inventory, inputs, raw, rows, contains, struct,
                      observe_grid, write_csv, require)
from capture_pairs import digest, IN, OUT, prepare, execute, quartet, ORDER, slot
from drive import field, decode
from verify_pairs import read_block, check_log, TRACKED


def live_data(root):
    tracks,targets,state=inputs()
    group=inventory(MATRIX/'grids')['22']
    a,b=rows(group)[9][:2]
    pair=[probe.OBJECT.pack(p.sprite,p.side,p.z,p.local) for p in (a,b)]
    items=[]
    fixtures=[]
    for folder in sorted(root.glob('*/*-*')):
        order=folder.name[:2]
        info=verify.read_json(folder.parent/(order+'.json'))
        require(info['reference_sha256']==probe.ROAD_SHA256 and
                any(h['object_offset']=='0x4ca34' and h['before']==grid.FIXED_HOOK[1] for h in info['hooks']),folder)
        report=verify.read_report(folder,state,tracks['22'],targets['22'])
        check_log(folder)
        require(report['case']['course']=='22' and report['case']['mark']==568,folder)
        data=raw(folder,'PAIR.OUT')
        frame,objects,car,restored,result=decode(data)
        require(objects==b''.join(pair if order=='AB' else pair[::-1]) and restored==b''.join(pair),folder)
        race={item['frame']:item for item in grid.live.parse(raw(folder,'BONUS.OUT'))}
        mark=next(f for f,v in race.items() if f>report['result']['line_frame'] and v['cars'][0]['distance']>=568)
        require(mark==frame,(folder,frame,mark))
        current=race[frame]['cars'][0]
        nxt=race[frame+1]['cars'][0]
        require(all(field(car,key)==current[key] for key in ('distance','lateral','speed','height')) and
                field(result,'flags')==current['flags'],folder)
        height=-((current['height_correction']-current['height']-current['height_offset'])>>16)
        pos=field(car,'distance'),field(car,'lateral'),height
        eligible=''.join(k for k,p in zip('AB',(a,b)) if contains(p,pos))
        hits=[h for h in observe_grid(folder,group) if h['frame']==frame]
        origin=folder.relative_to(root).as_posix()
        row=dict(trial=origin,order=order,frame=frame,distance=pos[0],x=pos[1],height=height,
                 speed=current['speed'],buttons=race[frame]['buttons'],surface_state=field(car,'surface_state'),
                 eligible=eligible,observed='+'.join(h['placement'] for h in hits),
                 flags_before=hex(field(car,'flags')),flags_after=hex(field(result,'flags')),
                 next_x=nxt['lateral'],next_speed=nxt['speed'],pair_sha256=digest(data),
                 image='drives/'+origin+'/mark.png')
        items.append((row,car,result))
        # Normalize longitudinal distance into the fixture table. Keep all other car bytes.
        mapped=bytearray(car)
        struct.pack_into('<I',mapped,0x24,64+pos[0]-9*64)
        source=bytearray(quartet(a,b,pos))
        for j in range(4):
            end=(j+1)*IN
            source[end-probe.CAR_SIZE:end]=mapped
        fixtures.append(source)
    return items,b''.join(fixtures),a,b


def compare(items,trace,a,b,output):
    results=[]
    for idx,(row,car,result) in enumerate(items):
        order=row['order']
        observed=row['observed']
        eligible=row['eligible']
        matches={}
        for j,variant in enumerate(ORDER):
            end=(idx*4+j+1)*OUT
            record=trace[end-OUT:end]
            first,n=struct.unpack_from('<HH',record,OUT-4)
            selected=next((k for k in variant if k in eligible),None)
            expected={'A':slot(a,0),'B':slot(b,1),None:65535}[selected]
            require((first,n)==(expected,int(selected is not None)),(row,variant,first,n))
            matches[variant]=record[-4-probe.CAR_SIZE:-4]
        selected=next((k for k in order if k in eligible),None)
        require(observed=={'A':a.key,'B':b.key,None:''}[selected], (row,'live object'))
        for variant in ('AB','BA'):
            key=next((k for k in variant if k in eligible),None)
            if key:
                require(matches[variant]==matches[key],(row,'control',variant))
        fields=('flags','effect','pitch','pan','level','bonus','bonus_timer')
        require(all(field(matches[order],k)==field(result,k) for k in fields),(row,'live response'))
        changed=[k for k in TRACKED if field(matches['AB'],k)!=field(matches['BA'],k)]
        row.update(replayed_AB=hex(field(matches['AB'],'flags')),replayed_BA=hex(field(matches['BA'],'flags')),
                   changed_fields='+'.join(changed),input_offset=4*idx*IN,output_offset=4*idx*OUT,
                   dosbox_status='PASS',native_status='UNTESTED')
        results.append(row)
    output.mkdir(parents=True,exist_ok=True)
    write_csv(output/'drives.csv',results)
    print('Eligibility and changed fields',Counter((r['eligible'],r['changed_fields']) for r in results))
    for row in results:
        if row['eligible']=='AB':
            print(row['trial'],row['frame'],row['x'],row['flags_after'],row['changed_fields'] or 'unchanged')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=lambda v:Path(v).resolve())
    parser.add_argument('--drives',type=Path,default=HERE/'drives')
    parser.add_argument('--record',nargs=2,type=lambda v:Path(v).resolve(),metavar=('GAME','DOSBOX'))
    args=parser.parse_args()
    items,data,a,b=live_data(args.drives)
    if args.record:
        args.game,args.dosbox=args.record
        config=prepare(args)
        trace=execute(args,*config,'live',data)
    else:
        info=verify.read_json(HERE/'batches/probe-binary.json')
        source,trace,_=read_block(HERE/'live-replay',info)
        require(source==data,'replay source')
    compare(items,trace,a,b,args.output)


if __name__=='__main__':
    main()
