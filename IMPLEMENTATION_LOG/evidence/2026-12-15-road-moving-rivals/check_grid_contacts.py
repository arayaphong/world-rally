"""Validate DOS grid frames, pointer identity, contact effects and the queued speed on the next update."""
from common import (HERE,grid,verify,probe,pair,raw,require,field,digest,struct,check_log,write_csv,
                    Counter,pairs,DETAIL,SIZE)
from rivals import RECORDED
from overlap import contacts
from moving import car_at,predict


def car_frames(folder,trial,course,race,length):
    observed=list(pairs(folder))
    require(len({f for f,_,_ in observed})==len(observed),trial)
    output=[]
    starts=[]
    for i,(f,blob,result) in enumerate(observed):
        require(pair.HEADER.unpack_from(blob)[0]==length,(trial,f,'row count'))
        current=race[f]
        active=[]
        for j in range(8):
            pre=car_at(blob,j)
            post=car_at(result,j)
            c=current['cars'][j]
            require(all(field(pre,k)==field(post,k)==c[k] for k in ('distance','lateral','speed')),
                    (trial,f,j,'car identity'))
            if field(post,'flags')&0x4000:
                active.append(j)
        if not active:
            continue
        require(course=='00' and set(active)<={0,7},(trial,f,active))
        a,b=car_at(blob,0),car_at(blob,7)
        d=field(b,'distance')-field(a,'distance')
        dx=field(b,'lateral')-field(a,'lateral')
        require(abs(d)<20,(trial,f,'gap'))
        correction=pair.CURVE.unpack_from(blob,40)[19+d]
        expected=[j for j,x in [(0,dx+correction),(7,-dx)] if abs(x)<=82]
        require(active==expected,(trial,f,'projection',active,expected))
        if 0 in active:
            starts.append(f)
        rec=dict(trial=trial,frame=f,pair_offset=i*SIZE,distance=field(a,'distance'),gap=d,
                 x0=field(a,'lateral'),x7=field(b,'lateral'),raw_dx=dx,correction=correction,
                 player_dx=dx+correction,hit_slots='+'.join(map(str,active)))
        for j in (0,7):
            pre=car_at(blob,j)
            post=car_at(result,j)
            queued=struct.unpack_from('<i',post,0x104)[0]
            next_speed=race[f+1]['cars'][j]['speed']
            if j in active:
                require(field(post,'effect')==42 and queued>=0 and next_speed==min(queued,0xa0000),
                        (trial,f,j,'queued',queued,next_speed))
            else:
                require(queued==-1,(trial,f,j,'unexpected speed queue'))
            rec.update({f'flags_before{j}':hex(field(pre,'flags')),f'flags_after{j}':hex(field(post,'flags')),
                        f'speed{j}':field(pre,'speed'),f'queued{j}':queued,f'next{j}':next_speed})
        rec['picture']='rival.png' if starts==[f] else ''
        output.append(rec)
    require(starts==[f for f,c in race.items() if c['cars'][0]['flags']&0x4000],(trial,'player hits'))
    return output,len(observed)


def moving_frames(folder,trial,group,race):
    events=[]
    starts=[]
    frames={f for f,_,_ in pairs(folder)}
    for i,hit,p,(ptr,cp),before,after,car,post in contacts(folder,group):
        f,slot=hit[:2]
        base=race[f]['base']
        index,rem=divmod(ptr-base-0x570b4,32)
        require(f in frames and cp-base==0x4f698+328*slot and not rem and 0<=index<256,
                (trial,f,slot,'pointers'))
        require((hit[2],hit[3]&65535,hit[4]&65535,hit[5])==before[:4] and
                hit[6]==before[4]+256*before[5] and (hit[10],hit[11])==(field(car,'previous'),field(car,'flags')),
                (trial,f,'moving trace'))
        c=race[f]['cars'][slot]
        require(all(field(post,k)==c[k] for k in ('flags','distance','lateral','speed')),(trial,f,'after'))
        if not slot:
            starts.append(i)
        if p:
            flags,values,event=predict(p,car)
            require(before[:4]==after[:4] and values==after[4:] and field(post,'flags')==flags and
                    (not event or race[f]['event']==base+event),(trial,f,'impulse'))
        else:
            require(before==after and before[4]==2,(trial,f,'unexpected entry'))
        events.append(dict(trial=trial,frame=f,slot=slot,detail_offset=i*DETAIL,pool_index=index,
                           key=p.key if p else '',sprite=before[0],kind=p.kind if p else '',
                           state_before=before[4],state_after=after[4],param_after=after[5],
                           distance=field(car,'distance'),x=field(car,'lateral'),speed=field(car,'speed'),
                           next_speed=race[f+1]['cars'][slot]['speed'],steering=field(car,'steering'),
                           velocity_after=after[6],longitudinal_after=after[7],flags_before=hex(field(car,'flags')),
                           flags_final=hex(field(post,'flags')),effect_final=hex(field(post,'effect')),
                           picture='moving.png' if starts==[i] else ''))
    return events


def audit(groups,setup,output):
    tracks,targets,state=setup
    drives=[]
    rivals=[]
    hits=[]
    for file in sorted(RECORDED.glob('*/*/report.json')):
        folder=file.parent
        trial=folder.parent.name+'/'+folder.name
        report=verify.read_json(file)
        cfg=report['case']
        n=cfg['course']
        status=report['status']
        extra=verify.read_json(folder/'extra.json')
        require(all(digest(raw(folder,k))==v for k,v in extra.items()),trial)
        verify.verify_binary(folder.parent,fixed_contacts=True)
        patch=verify.read_json(folder.parent/'probe-binary.json')
        require(any(h['object_offset']=='0x646be' and h['before']=='e8e388feff' for h in patch['hooks']),trial)
        count=0
        observed=[]
        moving=[]
        if report['valid']:
            check_log(folder)
            verify.read_report(folder,state,tracks[n],targets[n])
            require(set(extra)=={'DRIVE.IN','RIVALS.OUT','DETAIL.OUT','dosbox.log'},trial)
            opts=(2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
                  cfg['max_frame'],0,0,0,1,len(tracks[n])*64)
            require(raw(folder,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),trial+' config')
            race={c['frame']:c for c in grid.live.parse(raw(folder,'BONUS.OUT'))}
            observed,count=car_frames(folder,trial,n,race,len(tracks[n]))
            moving=moving_frames(folder,trial,groups[n],race)
            for name,events in [('moving',moving),('rival',observed)]:
                require(sum(bool(e['picture']) for e in events)==int(name in report['captures']),(trial,name))
            rivals.extend(observed)
            hits.extend(moving)
        else:
            require(status['illegal_access'] and b'Illegal read' in raw(folder,'dosbox.log'),trial)
        drives.append(dict(trial=trial,course=n,valid=int(report['valid']),guest_exit=status['dos_child_exit'],
                           illegal_access=int(status['illegal_access']),pairs=count,rival_frames=len(observed),
                           moving_calls=len(moving),player_moving=sum(e['slot']==0 for e in moving),
                           probe_sha256=patch['experiment_sha256'],native_status='UNTESTED'))
    write_csv(output/'drives.csv',drives)
    write_csv(output/'rival-frames.csv',rivals)
    write_csv(output/'moving-frames.csv',hits)
    stats=dict(drives=len(drives),clean=sum(d['valid'] for d in drives),car_replays=sum(d['pairs'] for d in drives),
               rival_frames=len(rivals),moving_calls=len(hits),authored_hits=sum(bool(e['key']) for e in hits))
    print(stats,Counter(r['hit_slots'] for r in rivals),Counter((e['kind'],bool(e['slot'])) for e in hits))
    require(tuple(stats.values())==(32,30,166,20,201,35),stats)
    return stats


if __name__=='__main__':
    from common import inventory,MATRIX,inputs,Path,sys
    out=Path(sys.argv[1])
    out.mkdir(parents=True,exist_ok=True)
    audit(inventory(MATRIX/'grids'),inputs(),out)
