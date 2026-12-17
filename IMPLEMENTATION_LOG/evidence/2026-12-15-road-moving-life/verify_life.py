"""Check DOS grid evidence and full-pool replays, then export per-case observations."""
import argparse
import gzip
from trace_life import (HERE,Path,raw,grid,require,unpack,HEADER,WIDTH,struct,probe,field,inventory,MATRIX,
                        predict,verify,inputs,write_csv,check_log,digest,Object,obj,FMT)
from track import follow
from replay import fixtures,m

LIVE='a3a5944d5cbb00e52c97d4490643550c726d3bd4b83407c39a55926eccd0ad2e'
REPLAY='5c849394ef0af673528bb851ba1d1b689f3c6641ab3496dc39bbc219548bfd8e'
DOS='95b7f058e626afc40f1d71e5d655d0f4a78423d0f0170adff23e90ba280d3f24'


def check_replay(directory,fixture,repeat):
    state,data=fixture
    check_log(directory)
    report=verify.read_json(directory/'report.json')
    require(report['status']==dict(road_sha256=REPLAY,dosbox_exit=0,dos_child_exit=0,
            illegal_access=False,console='') and report['state']==digest(state),directory)
    sha=report['sha']
    require(set(sha)=={'MOVING.IN','MOVING.OUT','dosbox.log'} and
            all(digest(raw(directory,k))==v for k,v in sha.items()),directory)
    trace=raw(directory,'MOVING.OUT')
    require(raw(directory,'MOVING.IN')==data and len(trace)==479*m.RECORD_SIZE,directory)
    if repeat:
        require(check_replay(repeat,fixture,None)==trace,(repeat,'different replay'))
    return trace


def compare(trial,rows,replay,contacts,hits,race):
    """The live pool includes later vehicle contacts. Check every difference against the hit stream."""
    for i,(frame,dt,entries,pool) in enumerate(rows[1:]):
        at=i*m.RECORD_SIZE+4
        pre=replay[at:at+8192]
        require(replay[at+8192:at+8224]==m.END,(trial,frame,'guard'))
        if pre==pool:
            continue
        for j in range(256):
            if pre[32*j:32*j+32]==pool[32*j:32*j+32]:
                continue
            a,b=obj(pre,32*j),obj(pool,32*j)
            h,=[h for h in hits if h[0]==frame and h[2:6]==a[:4]]
            speed=race[frame]['cars'][h[1]]['speed']
            require(h[6]==a.state+256*a.count and h[7]==a.vx&0xffffffff and a[:4]==b[:4],(trial,frame,j))
            if b.state==0:
                require(a.state in (0,255) and b==a._replace(state=0,vx=b.vx,vd=speed*70,fx=0,fd=0)
                        and b.vx%(40 if h[11]&1 else 640)==0,(trial,frame,j,'drift'))
            else:
                require(a.state in (1,255) and b==a._replace(state=1,count={'02':2,'32':0}[trial.split('/')[1][:2]],
                        vx=speed),(trial,frame,j,'split'))
            contacts.append(dict(trial=trial,frame=frame,driver=h[1],pool_index=j,sprite=a.sprite,x=a.x,z=a.z,
                distance=a.d,speed=speed,state_before=a.state,state_after=b.state,vx_before=a.vx,vx_after=b.vx,
                vd_after=b.vd,replay_offset=at+j*32,live_offset=HEADER+(i+1)*WIDTH+8+j*32))


def impact(group,rows,car,index,hit):
    f,driver,sprite,x,z,d=hit[:6]
    p,=[p for p in group if p.rest and (p.sprite,p.side,p.z,64*p.row+p.local)==(sprite,x&65535,z&65535,d)]
    before=rows[0][2][index]
    parent=rows[1][2][index]
    _,values,_=predict(p,car)
    require(hit[10:]==(field(car,'previous'),field(car,'flags')) and hit[6]==65535 and
            FMT.pack(*before)==probe.MOVING.pack(sprite,p.side,p.z,d,*p.rest) and
            FMT.pack(*parent)==probe.MOVING.pack(sprite,p.side,p.z,d,*values),(f,driver,p.key))
    return p


def export(rows,index,base,replay,case,timeline,results):
    start=case['frame']
    for child,seed,history in follow(rows,index,base,replay):
        events=[(f,dt,index,None,event,objs[index]) for (f,dt,objs,_),event in zip(rows,('before','hit'))]
        events.extend(history)
        key=case['trial']+'-'+str(child)
        for f,dt,j,n,event,o in events:
            timeline.append(dict(case_id=key,frame=f,relative=f-start,delta=dt,event=event,pool_index=j,
                life_offset=HEADER+(f-start+1)*WIDTH+8+j*32 if o else '',visits=n,
                hidden=int(o.z==0x4000) if o else '',**dict(zip(Object._fields,o or ['']*16))))
        lands=[f for f,_,_,_,e,_ in history if e=='land']
        air=[(f,o) for f,_,_,_,_,o in history if o and o.state==2 and o.z!=0x4000]
        peaks=[]
        if seed.state==2:
            require(len(lands)==4 and history[-1][0]==lands[-1]+1,(key,lands))
            for lo,hi in zip([start]+lands,lands):
                peaks.append(min(o.z for f,o in air if lo<f<hi))
            require(all(z < -seed.limit for z in peaks),(key,peaks))
        last=history[-1][5] or history[-2][5]
        results.append(dict(case_id=key,placement=case['placement'],driver=case['driver'],hit=start,
            sprite=seed.sprite,child=child,span=seed.span if air else '',height_limit=seed.limit if air else '',
            contacts=' '.join(map(str,lands)),rebounds=max(len(lands)-1,0),min_z_per_arc=' '.join(map(str,peaks)),
            hidden_frames=sum(1 for *_,o in history if o and o.z==0x4000),
            hit_again=' '.join(str(f) for f,_,_,_,e,_ in history if e=='hit_again'),
            endpoint=history[-1][4],end_frame=history[-1][0],elapsed=history[-1][0]-start,
            last_x=last.x,last_z=last.z,last_distance=last.d,distinct_slots=len({r[2] for r in events if r[2]>=0}),
            max_visits=max(r[3] for r in history),dosbox_status='PASS',native_status='UNTESTED'))


def audit(out,repeat=None):
    require(digest((HERE/'diagnostics/patterns.bin').read_bytes())==
            '698451580de292dbf1cacaf3a818dabbf83d301e5996ec8f3150d95a1ceb4c9a','split pattern')
    tracks,targets,state=inputs()
    groups=inventory(MATRIX/'grids')
    patch=verify.read_json(HERE/'replay/patch.json')
    require((patch['reference'],patch['experiment'],patch['dosbox'],patch['patch']['moving_target'])==
            (m.ROAD_SHA256,REPLAY,DOS,hex(m.ENTRY)),patch)
    if repeat:
        require(verify.read_json(repeat/'patch.json')==patch,repeat)
    drives,contacts,timeline,results=[],[],[],[]
    for path in sorted((HERE/'recorded').glob('*/*/report.json')):
        folder=path.parent
        trial=folder.relative_to(HERE/'recorded').as_posix()
        cfg=verify.read_json(path)['case']
        n=cfg['course']
        verify.verify_binary(folder.parent,fixed_contacts=True)
        manifest=verify.read_json(folder.parent/'probe-binary.json')
        require(manifest['experiment_sha256']==LIVE and
                manifest==verify.read_json(HERE/'recorded/player/probe-binary.json'),trial)
        check_log(folder)
        info=verify.read_report(folder,state,tracks[n],targets[n])
        extra=verify.read_json(folder/'extra.json')
        require(set(extra)=={'dosbox.log','LIFE.OUT','DRIVE.IN'} and
                all(digest(raw(folder,k))==v for k,v in extra.items()),trial)
        opts=(2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
              cfg['max_frame'],0,0,0,1,len(tracks[n])*64)
        require(raw(folder,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),trial)
        trace=raw(folder,'BONUS.OUT')
        race={c['frame']:c for c in grid.live.parse(trace)}
        start,index,hit,car,rows=unpack(folder)
        hits=list(grid.live.HIT.iter_unpack(raw(folder,'HITS.OUT')))
        ai=cfg['mark']&1
        candidates=[i for i,h in enumerate(hits) if bool(h[1])==ai and h[6]&255==255]
        require(len(hits)<512 and hit==(candidates[0] if candidates else -1),trial)
        for i,(frame,dt,entries,pool) in enumerate(rows):
            end=(frame+1)*grid.live.RECORD_SIZE
            require(dt==race[frame]['delta'] and trace[end-128:end]==pool[:128] and
                    frame==(start-1+i if start>=0 else max(race)),(trial,frame))
        pictures={'contact','air','later'}&set(info['captures'])
        drive=dict(trial=trial,course=n,actor='ai' if ai else 'player',bias=cfg['biases'][0][2],
            rows=len(rows),status='NO_TRIGGER',frame='',hit_index='',driver='',placement='',pool_index='',
            speed='',steering='',replayed=0,equal=0,contact_frames=0,config_sha256=digest(raw(folder,'DRIVE.IN')),
            life_sha256=extra['LIFE.OUT'],native_status='UNTESTED')
        drives.append(drive)
        if start<0:
            require(index==hit==start==-1 and len(rows)==1 and not pictures,trial)
            continue
        require(len(rows)==480 and hits[hit][0]==start and len(pictures)==3,trial)
        p=impact(groups[n],rows,car,index,hits[hit])
        replay=check_replay(HERE/'replay'/trial,fixtures(folder,tracks,state),repeat/trial if repeat else None)
        count=len(contacts)
        compare(trial,rows,replay,contacts,hits,race)
        changed={c['frame'] for c in contacts[count:]}
        require(start in changed and contacts[count]['pool_index']==index,trial)
        drive.update(status='TRACKED',frame=start,hit_index=hit,driver=hits[hit][1],placement=p.key,pool_index=index,
                     speed=field(car,'speed'),steering=field(car,'steering'),replayed=479,
                     equal=479-len(changed),contact_frames=len(changed))
        export(rows,index,race[start]['base'],replay,drive,timeline,results)
    stats=dict(drives=len(drives),tracked=sum(d['status']=='TRACKED' for d in drives),
               updates=sum(d['replayed'] for d in drives),equal=sum(d['equal'] for d in drives),
               collisions=len(contacts),trajectories=len(results),removed=sum(r['endpoint']=='removed' for r in results),
               at_rest=sum(r['endpoint']=='rest' for r in results),rehit=sum(bool(r['hit_again']) for r in results))
    print(stats)
    require(tuple(stats.values())==(20,10,4790,4755,35,17,12,5,1),stats)
    out.mkdir(parents=True,exist_ok=True)
    for name,data in [('drives',drives),('contacts',contacts),('cases',results),('events',[e for e in timeline if e['event']]),
                      ('timeline',timeline)]:
        write_csv(out/(name+'.csv'),data)
    table=out/'timeline.csv'
    (out/'timeline.csv.gz').write_bytes(gzip.compress(table.read_bytes(),mtime=0))
    table.unlink()


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out',type=Path)
    parser.add_argument('--repeat',type=Path)
    args=parser.parse_args()
    audit(args.out,args.repeat)
