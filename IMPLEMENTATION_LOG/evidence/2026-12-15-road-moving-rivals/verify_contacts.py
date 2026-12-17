"""Rebuild tables from archived LE outputs without running the game."""
import argparse
import chain
from common import (HERE,MATRIX,inputs,inventory,grid,verify,probe,pair,field,raw,struct,digest,
                    Path,read_block,check_log,require,write_csv,Counter,IN,OUT,PIN,POUT)
import moving
import overlap
import rivals
import check_grid_contacts
from moving import car_at

DIAG=HERE/'diagnostics'
OBJECT_SHA='c5fe6e385e3ec67d9635fbcbff7855f30b1c5ced9b2cc930e77ef795d606fdeb'
CAR_SHA='3d2e1278864a0536ff9f92b7deccac1c1f16f76cb3cae5330b970bb6fc8e7c0f'


def read_pairs(folder,info):
    check_log(folder)
    report=verify.read_json(folder/'report.json')
    status=report['status']
    require(status['road_sha256']==info['experiment_sha256'] and not status['illegal_access']
            and status['dosbox_exit']==status['dos_child_exit']==0,folder)
    data,trace=raw(folder,'CARPAIR.IN'),raw(folder,'CARPAIR.OUT')
    require((digest(data),digest(trace))==(report['input_sha256'],report['output_sha256']) and
            len(data)==report['cases']*PIN and len(trace)==report['cases']*POUT,folder)
    return data,trace,report


def records(topic,stream,repeat,manifest):
    folder=HERE/topic
    info=verify.read_json(folder/'probe-binary.json')
    cars=topic in ('rivals','duel')
    read=read_pairs if cars else read_block
    si,so=(PIN,POUT) if cars else (IN,OUT)
    require(info['experiment_sha256']==(CAR_SHA if cars else OBJECT_SHA) and
            info['reference_sha256']==probe.ROAD_SHA256 and info['handoff_sha256']==grid.HANDOFF,topic)
    if repeat:
        require(verify.read_json(repeat/'probe-binary.json')==info,'probe differs')
    seen=set()
    for name,chunk in stream:
        data,trace,report=read(folder/name,info)
        require(verify.read_json(DIAG/'repeats'/(name+'.json'))==report,(name,'second digest'))
        if repeat:
            require(read(repeat/name,info)==(data,trace,report),(name,'repeat'))
        require(len(chunk)==report['cases'],name)
        seen.add(name)
        manifest.append(dict(group=topic,batch=name,count=len(chunk),input_size=si,output_size=so,
                             input_sha256=digest(data),output_sha256=digest(trace)))
        for i,case in enumerate(chunk):
            blob=case[-1] if topic=='moving' else case[-2]
            require(data[i*si:(i+1)*si]==blob,(name,i,'regenerated input'))
            yield dict(case_id=f'{name}-{i:04}',batch=name,input_offset=i*si,output_offset=i*so,
                       dosbox_status='PASS',native_status='UNTESTED'),case,trace[i*so:(i+1)*so]
    require({d.name for d in folder.iterdir() if d.is_dir()}==seen,topic)


def audit_moving(stream,output,by_course):
    results=[]
    for row,case,record in stream:
        p,tag,x,h,blob=case
        event,obj,active=moving.check(case,record)
        row.update(key=p.key,kind=p.kind,sprite=p.sprite,variant=tag,distance=p.row*64+p.local,x=x,height=h,
                   active_slots='+'.join(map(str,active)),event=hex(event),state=obj[4],parameter=obj[5],
                   lateral_velocity=obj[6],longitudinal_velocity=obj[7])
        for index in (0,7):
            pre=car_at(blob,index)
            car=car_at(record,index,4)
            row.update({f'flags_in{index}':hex(field(pre,'flags')),f'speed{index}':field(pre,'speed'),
                        f'shield{index}':field(pre,'protected_ticks'),f'previous{index}':hex(field(pre,'previous')),
                        f'flags_out{index}':hex(field(car,'flags')),f'effect{index}':hex(field(car,'effect'))})
        results.append(row)
        course=by_course[p.level]
        course['moving_cases']+=1
        if tag=='player':
            course['placements']+=1
            course['type'+str(p.kind)]+=1
            course['silent']+=field(car,'effect')==0xbeef
    require(len(results)==8940,len(results))
    write_csv(output/'moving.csv',results)
    return len(results)


def audit_overlap(stream,output,by_course):
    shared=[]
    observed=[]
    controls={}
    for row,case,record in stream:
        source,a,b,arm,d,x,h,flags,blob,live=case
        obj,car,event=overlap.check(case,record)
        row.update(source=source,a=a.key,b=b.key if b else '',arm=arm,d=d,x=x,height=h,flags=hex(flags),
                   flags_after=hex(field(car,'flags')),effect=hex(field(car,'effect')),event=hex(event),
                   first_slot_id=obj[0],state=obj[4],parameter=obj[5],velocity=obj[6])
        if live:
            observed.append(row)
            by_course[a.level]['live_controls']+=1
        else:
            result=record[:moving.MOVING_START+32],record[-4-8*probe.CAR_SIZE:]
            key=a.key,b.key,flags,arm[0]
            if len(arm)==1:
                controls[key]=result
            else:
                require(result==controls[key],(key,'isolated contact'))
            shared.append(row)
            by_course[a.level]['joint_cases']+=1
    require((len(shared),len(observed))==(2576,140),'overlap inventory')
    write_csv(output/'joint.csv',shared)
    write_csv(output/'observed.csv',observed)
    return len(shared),len(observed)


def seam(tag,ref,scene):
    course,slot,direction=map(int,ref.split('/'))
    expected={'correct_in':(True,False),'correct_out':(False,True)}.get(
        tag,(False,False) if tag.startswith('beyond') or tag.endswith('recover') else (True,True))
    for j,i in enumerate((0,slot)):
        c=scene['cars'][i]
        flags=3 if not j else 0
        pending=speed=0xffffffff
        effect=0xbeef
        if expected[j]:
            effect=0x2a
            right=tag=='tie' or (direction>0)==(j==0)
            flags|=pair.HIT_RIGHT if right else pair.HIT_LEFT
            self_protected=tag in ('both_shield','ai_shield' if j else 'human_shield')
            other_protected=tag in ('both_shield','human_shield' if j else 'ai_shield')
            if other_protected:
                pending=0x80000
            if not self_protected:
                ahead=tag=='tie' or (direction>0)==(j==1)
                if other_protected:
                    speed=(0x1e000 if j else 0x30000) if ahead else 0
                else:
                    speed=(0x54000 if j else 0x6f000) if ahead else 0x2d000
        require((c['flags'],c['pending_speed'],c['pending_contact'],c['effect'])==
                (flags,speed,pending,effect),(tag,ref,i,c['flags'],c['pending_speed'],flags,speed))
    return slot


def audit_rivals(stream,output,by_course,tracks):
    table=[]
    summary=Counter()
    actual={}
    legacy={test[0]:test for test in pair.CASES}
    for row,(mode,name,ref,blob,expected),record in stream:
        scene=pair.snapshot(record)
        slot=7
        cars=scene['cars']
        if mode=='legacy':
            test=legacy[name]
            slot=list(test[4])[1]
            require(pair.check_case(scene,*test[4:]),name)
        elif mode=='seam':
            slot=seam(name,ref,scene)
            n=ref.split('/')[0]
            require(pair.HEADER.unpack_from(blob)[0]==len(tracks[n]),ref)
            by_course['LEVEL'+n]['seam_cases']+=1
        elif mode=='grid':
            require(record==expected,(name,ref,'full post-call state'))
            actual[name,ref]=scene
        else:
            ref_scene=actual[name,ref]
            require(cars[1:]==ref_scene['cars'][1:],(mode,name,ref,'AI changed'))
            dx=field(car_at(blob,7),'lateral')-field(car_at(blob,0),'lateral')
            projected=dx if mode=='zero_curve' else int(mode[5:])
            hit=abs(projected)<=82
            out=cars[0]
            require(bool(out['flags']&0x4000)==hit and (out['pending_speed']!=0xffffffff)==hit,
                    (mode,name,ref,dx))
            if hit:
                require(out['flags']&(0x200000 if projected>=0 else 0x400000),(mode,name,ref,'side'))
        summary[mode]+=1
        row.update(mode=mode,source=name,reference=ref,slot=slot)
        for k,j in [('player',0),('other',slot)]:
            car=cars[j]
            row.update({k+'_distance':car['distance'],k+'_x':field(car_at(blob,j),'lateral'),
                        k+'_flags':hex(car['flags']),k+'_queue':car['pending_speed'],
                        k+'_contact':hex(car['pending_contact']),k+'_effect':hex(car['effect'])})
        table.append(row)
    require(len(table)==2983 and len(actual)==166 and summary['seam']==2688,summary)
    write_csv(output/'rivals.csv',table)
    return dict(summary)


def audit_chain(groups,tracks,repeat,manifest,output,by_course):
    items=list(chain.samples(groups,tracks))
    first=records('duel',chain.first_stage(items),repeat/'duel/batches' if repeat else None,manifest)
    data=list(first)
    trace=b''.join(record for row,case,record in data)
    second=records('combined',chain.second_stage(items,trace),
                   repeat/'combined/batches' if repeat else None,manifest)
    table=[]
    for (duel,_,before),(row,case,rec) in zip(data,second,strict=True):
        p,mode,source,prior=case
        require(before==prior and source[-8*probe.CAR_SIZE:]==before[28:],p.key)
        chain.check(case,rec)
        row.update(preceding=duel['case_id'],key=p.key,mode=mode,kind=p.kind,
                   sound=(p.descriptor[0]>>4)&15)
        for j in (0,7):
            a=car_at(before,j)
            b=car_at(rec,j,4)
            pending,speed=struct.unpack_from('<ii',b,0x100)
            row.update({f'flags_pair{j}':hex(field(a,'flags')),f'flags_final{j}':hex(field(b,'flags')),
                        f'pending_contact{j}':pending,f'queued_speed{j}':speed,
                        f'effect_pair{j}':hex(field(a,'effect')),f'effect_final{j}':hex(field(b,'effect'))})
        table.append(row)
        by_course[p.level]['combined_scenarios']+=1
    require(len(table)==1788 and sum(not r['sound'] for r in table)==60,'combined contacts')
    write_csv(output/'combined.csv',table)
    return len(table)


def audit(args):
    setup=inputs()
    groups=inventory(MATRIX/'grids')
    output=args.output
    output.mkdir(parents=True,exist_ok=True)
    by_course={'LEVEL'+n:Counter(dict(placements=0,type4=0,type5=0,silent=0,moving_cases=0,
                  joint_cases=0,live_controls=0,seam_cases=0,combined_scenarios=0)) for n in groups}
    manifest=[]
    single=audit_moving(records('moving',moving.batches(groups),args.moving,manifest),output,by_course)
    joint,observed=audit_overlap(records('overlap',overlap.batches(groups),args.overlap,manifest),output,by_course)
    car=audit_rivals(records('rivals',rivals.batches(setup[0]),args.rivals,manifest),output,by_course,setup[0])
    linked=audit_chain(groups,setup[0],args.chain,manifest,output,by_course)
    stats=check_grid_contacts.audit(groups,setup,output)
    summary=dict(moving=single,joint=joint,observed=observed,rivals=car,grid=stats,
                 combined_scenarios=linked,total_calls=single+joint+observed+sum(car.values())+2*linked,batches=len(manifest),native_status='UNTESTED')
    write_csv(output/'courses.csv',[dict(course=n,**counts) for n,counts in by_course.items()])
    write_csv(output/'digests.csv',manifest)
    grid.track.write_json(output/'summary.json',summary)
    print(summary)
    if args.moving and args.overlap and args.rivals and args.chain:
        print('Two DOS runs matched byte for byte in all 24 input and output batches.')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output',type=Path)
    for name in ('moving','overlap','rivals','chain'):
        parser.add_argument('--'+name,type=Path)
    audit(parser.parse_args())
