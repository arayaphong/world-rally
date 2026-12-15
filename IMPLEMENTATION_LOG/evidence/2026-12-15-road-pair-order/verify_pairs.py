#!/usr/bin/env python3
"""Offline audit of all DOSBox object-order quartets, including the raw car and service blocks."""
import argparse
from collections import Counter
import csv
import gzip
import io
from geometry import HERE, MATRIX, Path, inventory, probe, inputs, verify, require, write_csv, grid, raw
from capture_pairs import chunks, digest, IN, OUT, slot, ORDER
from drive import field
from verify_matrix import check_log

AUDIO = ('effect','pitch','pan','level')
TRACKED = ('flags','bonus','last_bonus','bonus_timer',*AUDIO)
FIELDS = ['case_id','a','b','kind_a','kind_b','sprite_a','sprite_b','d_min','d_max','x_min','x_max',
          'h_min','h_max','distance','x','height','batch','input_offset','output_offset',
          'first_AB','first_BA','flags_AB','flags_BA','effect_AB','effect_BA','bonus_AB','bonus_BA',
          'changed_fields','dosbox_status','native_status']


def read_block(folder, info):
    check_log(folder)
    report = verify.read_json(folder/'report.json')
    status = report['status']
    require(status['road_sha256']==info['experiment_sha256'] and status['dosbox_exit']==status['dos_child_exit']==0
            and not status['illegal_access'], folder)
    data, trace = raw(folder,'OBJTEST.IN'),raw(folder,'OBJTEST.OUT')
    require(digest(data)==report['input_sha256'] and digest(trace)==report['output_sha256'] and
            len(data)==report['cases']*IN and len(trace)==report['cases']*OUT,folder)
    return data,trace,report


def load_quartet(trace,offset,a,b,identity):
    records=[]
    for j,target in enumerate([slot(a,0),slot(b,1),slot(a,0),slot(b,1)]):
        start = offset+j*OUT
        data = trace[start:start+OUT]
        require(data[-4:]==target.to_bytes(2,'little')+b'\x01\x00',(identity,ORDER[j],'wrong selection/count'))
        # Include all cars, the service record and the impact block. Exclude the object list itself.
        records.append((data[-4-8*probe.CAR_SIZE:-4],data[:probe.SERVICES.size],
                        data[probe.SERVICES.size+probe.RANGE.size+probe.SCRATCH.size:][:probe.IMPACT.size]))
    require(records[0]==records[2] and records[1]==records[3],(identity,'control mismatch'))
    return tuple(record[0][-probe.CAR_SIZE:] for record in records[2:])


def audit(output,repeat):
    groups=inventory(MATRIX/'grids')
    folder=HERE/'batches'
    info=verify.read_json(folder/'probe-binary.json')
    require(info['reference_sha256']==probe.ROAD_SHA256 and info['handoff_sha256']==digest(inputs()[2]) and
            info['input_bytes']==IN and info['output_bytes']==OUT and
            [(h['object_offset'],h['before']) for h in info['hooks']]==[
                ('0x646c3','e8a67bfeff'),('0x4ca34','0fbaa5cc00000001')], 'bad manifest')
    require(digest((HERE/'diagnostics/assembled-pair.S').read_bytes())==info['source_sha256'],'assembly digest')
    if repeat:
        require(verify.read_json(repeat/'probe-binary.json')==info,'different probes')
    output.mkdir(parents=True,exist_ok=True)
    totals=Counter()
    examples, batch_rows, courses=[],[],[]
    example_keys=set()
    for num, group in groups.items():
        level='LEVEL'+num
        stats=Counter()
        positions=set()
        unique, differing, flags_changed=set(),set(),set()
        with (output/(level+'.csv.gz')).open('wb') as dest, gzip.GzipFile(
                fileobj=dest,mode='wb',filename='',mtime=0) as stream, io.TextIOWrapper(stream) as text:
            writer=csv.writer(text,lineterminator='\n')
            writer.writerow(FIELDS)
            for count,chunk in enumerate(chunks(group)):
                batch=f'{level}-{count:02}'
                data,trace,report=read_block(folder/batch,info)
                require(len(chunk)*4==report['cases'],batch)
                if repeat:
                    require(read_block(repeat/batch,info)==(data,trace,report),batch+' repeat')
                batch_rows.append(dict(batch=batch,cases=report['cases'],input_sha256=digest(data),
                                       output_sha256=digest(trace)))
                for i,(index,a,b,bounds,pos,blob) in enumerate(chunk):
                    key=f'{level}-{index:05}'
                    start=i*4*IN
                    require(data[start:start+4*IN]==blob,(key,'fixture'))
                    ab,ba=load_quartet(trace,i*4*OUT,a,b,key)
                    changes=[k for k in TRACKED if field(ab,k)!=field(ba,k)]
                    require(bool(changes)==(ab!=ba),(key,'unclassified car change'))
                    pair=(a.key,b.key)
                    unique.add(pair)
                    positions.add((pair,pos))
                    stats['before_zero']+=pos[0]<0
                    stats['points']+=1
                    stats['outside_800']+=abs(pos[1])>800
                    if changes:
                        differing.add(pair)
                    if 'flags' in changes:
                        flags_changed.add(pair)
                    stats['flags_changed']+='flags' in changes
                    stats['bonus_changed']+='bonus' in changes
                    stats['audio_only']+=bool(changes) and set(changes)<=set(AUDIO)
                    stats['same_car']+=ab==ba
                    row=[key,a.key,b.key,a.group,b.group,a.sprite,b.sprite,*(v for bound in bounds for v in bound),
                         *pos,batch,start,i*4*OUT,hex(slot(a,0)),hex(slot(b,1)),hex(field(ab,'flags')),
                         hex(field(ba,'flags')),hex(field(ab,'effect')),hex(field(ba,'effect')),
                         field(ab,'bonus'),field(ba,'bonus'),'+'.join(changes),'PASS','UNTESTED']
                    writer.writerow(row)
                    typ=(a.group,b.group,'flags' in changes,bool(changes))
                    if typ not in example_keys or 'bonus' in changes or (
                            a.key=='LEVEL22-009-F00002' and b.key=='LEVEL22-009-F00010'):
                        example_keys.add(typ)
                        examples.append(dict(zip(FIELDS,row,strict=True)))
        stats['unique_positions_by_pair']=len(positions)
        stats['pairs']=len(unique)
        stats['pairs_changed']=len(differing)
        stats['pairs_flags_changed']=len(flags_changed)
        stats['cases']=stats['points']*4
        require(stats['flags_changed']+stats['audio_only']+stats['same_car']==stats['points'],level)
        courses.append(dict(course=level,**stats,dosbox_status='PASS',native_status='UNTESTED'))
        totals.update(stats)
        print(level,stats['points'],stats['pairs'],stats['flags_changed'],flush=True)
    require({d.name for d in folder.iterdir() if d.is_dir()}=={r['batch'] for r in batch_rows},'batch list')
    write_csv(output/'courses.csv',courses)
    write_csv(output/'examples.csv',examples)
    write_csv(output/'digests.csv',batch_rows)
    result=dict(courses=len(courses),batches=len(batch_rows),**totals)
    grid.track.write_json(output/'summary.json',result)
    print(result)
    if repeat:
        print('All repeated input and output records are byte-identical.')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    parser.add_argument('--repeat',type=Path)
    args=parser.parse_args()
    audit(args.output,args.repeat)
