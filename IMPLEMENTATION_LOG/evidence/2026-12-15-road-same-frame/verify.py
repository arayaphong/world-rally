"""Verify original grid traces, pair replay, object isolation and clocked DOS repeats."""
from events import (Path,HERE,episodes,cases,verify,group_hits,raw,grid,handoff,require,digest,struct,
                    inputs,field,car_at,pairs,probe,hit_box,predict,selection,MOVING_START,IN,OUT,DETAIL,
                    PIN,POUT,read_block,check_log,write_csv)
from overlap import contacts
from collect import NEAR,GROUPS,specs
from verify_contacts import read_pairs,CAR_SHA,OBJECT_SHA
from collections import Counter
import argparse,csv

GRID_SHA='8211b610acc1879a4f8e05cb23b99a1c1ad790774adba5a03628f65ef36a7d8f'
TIMED_FILES=('BONUS.OUT','HITS.OUT','DETAIL.OUT','RIVALS.OUT','DOUBLE.VGA')


def search_log():
    diag=HERE/'diagnostics'
    with (diag/'search.csv').open() as stream:
        rows=list(csv.DictReader(stream))
    require(len(rows)==sum(len(list(specs(g))) for g in GROUPS)==194,'search size')
    require(Counter(r['status'] for r in rows)=={'NO_MATCH':173,'REJECT':16,'MATCH':5},'search totals')
    trials=[(g,*spec[:4],spec[4] if len(spec)>4 else '') for g in GROUPS for spec in specs(g)]
    for r,(group,course,order,x,cycles,rank) in zip(rows,trials):
        trial=f'{course}-{order}-x{x}-c{cycles}'+('-r'+rank if rank else '')
        require((r['group'],r['trial'],r['course'],r['order'],int(r['bias']),int(r['cycles']),r['rank'],int(r['option']))
                ==(group,trial,course,order,x,cycles,rank,int(group!='option')),trial)
        if r['status']=='REJECT':
            log=raw(diag/'rejected'/r['group']/r['trial'],'dosbox.log')
            require(b'Illegal read' in log or b'Illegal write' in log,r['trial'])
        else:
            require(r['guest_exit']==r['illegal_access']=='0' and
                    int(r['dual_frames'])==int(r['status']=='MATCH'),r['trial'])
    return {(r['group'],r['trial']):r for r in rows if r['status']=='MATCH' or r['trial']==NEAR}


def grid_runs():
    tracks,targets,base=inputs()
    runs=search_log()
    paths=sorted((HERE/'recorded').glob('*/*/report.json'))
    require(len(paths)==len(runs)==6,'recorded grids')
    for path in paths:
        folder=path.parent
        row=runs[folder.parent.name,folder.name]
        cfg=verify.read_json(path)['case']
        n=cfg['course']
        verify.verify_binary(folder.parent,fixed_contacts=True)
        manifest=verify.read_json(folder.parent/'probe-binary.json')
        require(manifest['experiment_sha256']==GRID_SHA==row['binary'],folder)
        check_log(folder)
        initial=handoff(base,cfg['order'],cfg['option'],cfg.get('rank',''))
        report=verify.read_report(folder,initial,tracks[n],targets[n])
        require(digest(raw(folder,'STATE.BIN'))==report['handoff_sha256']==row['state_sha256'],folder)
        opts=(2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
              cfg['max_frame'],0,0,0,1,len(tracks[n])*64)
        require(raw(folder,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),folder)
        extra=verify.read_json(folder/'extra.json')
        require(set(extra)=={'DRIVE.IN','DETAIL.OUT','RIVALS.OUT','dosbox.log'} and
                all(digest(raw(folder,k))==v for k,v in extra.items()),folder)
        require(digest(raw(folder,'HITS.OUT'))==row['hit_sha256'],folder)
        hits=group_hits(folder)
        require(len(hits)==int(row['dual_frames'])==int('double' in report['captures']),folder)
        # Same sprite in the same frame is insufficient. Verify distinct pool entries
        # both in a near miss and when a third car hits a different barrel.
        if folder.name in (NEAR,'20-01234567-x0-c5500'):
            frame=126 if folder.name==NEAR else 97
            observed=[(h[1],h[2],h[5],ptr,field(car,'distance'))
                      for _,h,_,(ptr,_),_,_,car,_ in contacts(folder,[]) if h[0]==frame]
            if frame==126:
                require(not hits and observed==[(1,5,5992,0x1c82d4,5980),(3,5,6016,0x1c8334,5993)],folder)
            else:
                require(observed==[(0,3,4736,0x1c8174,4735),(3,3,6411,0x1c8374,6410),
                                   (5,3,6411,0x1c8374,6409)],folder)


def check_clock(folder,directory):
    record=verify.read_json(directory/'report.json')
    require(record['status']==grid.CLEAN_EXIT and record['binary']['reference_sha256']==probe.ROAD_SHA256,directory)
    require(any(h['object_offset']=='0x64664' and h['before']=='e8eb4effff'
                for h in record['binary']['hooks']),directory)
    check_log(directory)
    for k in TIMED_FILES:
        data=raw(directory,k)
        require(data==raw(folder,k) and record['checks'][k]==dict(same=True,bytes=len(data),sha256=digest(data)),
                (folder,'clocked replay',k))
    return record['binary']


def batches(root,repeat=False):
    result=[]
    for topic,name,expected,read in [('cars','pairs',CAR_SHA,read_pairs),('objects','cases',OBJECT_SHA,read_block)]:
        group=root/topic
        if repeat:group=group/'batches'
        info=verify.read_json(group/'probe-binary.json')
        require(info['reference_sha256']==probe.ROAD_SHA256 and info['experiment_sha256']==expected and
                info['handoff_sha256']==grid.HANDOFF,group)
        result.extend(read(group/name,info)[:2])
    return tuple(result)


def live(episode,source,output):
    folder,f,ptr,items,p,key=episode
    race=grid.live.parse(raw(folder,'BONUS.OUT'))
    r=race[f]
    base=r['base']
    index,rem=divmod(ptr-base-0x570b4,32)
    require(r['frame']==f and not rem and 0<=index<256 and len(items)==2,(folder,'object pointer'))
    (before,after),=[(a,b) for frame,a,b in pairs(folder) if frame==f]
    require(source==before and after==output,(folder,'DOS pair result'))
    slots=[item[1][1] for item in items]
    require(0<slots[0]<slots[1]<8,(folder,'processing order'))
    result=[]
    common=items[0][3]
    current=common
    last=items[-1][4]
    for i,h,cp,a,z,car,post in items:
        j=h[1]
        require(cp==base+0x4f698+j*328 and car==car_at(after,j),(folder,j,'car identity'))
        require(h[0]==f and (h[2],h[3]&65535,h[4]&65535,h[5])==a[:4] and
                h[6]==a[4]+256*a[5] and h[7]==a[6] and h[10:]==(field(car,'previous'),field(car,'flags')),
                (folder,j,'hit mismatch'))
        require(a==current and z==last,(folder,j,'object chain'))
        flags,values,_=predict(p,car)
        current=common[:4]+values
        require(field(post,'flags')==flags and flags&0x40000 and
                field(post,'effect')==0x2b+(p.descriptor[0]>>4) and car[0x100:0x108]==post[0x100:0x108],
                (folder,j,'impact response'))
        require(all(field(post,k)==r['cars'][j][k] for k in ('flags','distance','lateral','speed')),
                (folder,j,'post-contact car'))
        distance=field(car,'distance')
        require(0<=a[3]-distance<=20+int.from_bytes(p.descriptor[2:4],'little'),(folder,j,'depth'))
        box=hit_box(p,car)
        require(box==(0 if key else 2),(folder,j,'expected box'))
        queued=struct.unpack_from('<i',post,0x104)[0]
        speed=race[f+1]['cars'][j]['speed']
        require(queued==-1 or queued==speed,(folder,j,'queued speed'))
        result.append(dict(trial=folder.name,frame=f,delta=r['delta'],driver=j,car_address=hex(cp),
            object_address=hex(ptr),pool_slot=index,placement=key or '',object_id=a[0],object_side=a[1],
            object_distance=a[3],box_number=box+1,car_distance=distance,car_lateral=field(car,'lateral'),
            car_speed=field(car,'speed'),steering=field(car,'steering'),state_before=a[4],
            value_before=a[6],value_written=current[6],final_value=z[6],final_forward=z[7],
            flags_before=hex(field(car,'flags')),flags_after=hex(flags),effect=hex(field(post,'effect')),
            queued_speed=queued,next_speed=speed,hit_offset=i*grid.live.HIT.size,detail_offset=i*DETAIL,
            dosbox_status='PASS',native_status='UNTESTED'))
    require(last==current and items[1][3]!=last,(folder,'last writer'))
    return result


def control(episode,mode,order,blob,out):
    folder,f,ptr,items,p,key=episode
    slots=[item[1][1] for item in items]
    require(selection(out)==(65535,0),(folder,mode,'fixed contact'))
    expect=mode not in ('miss','third_only') if key else mode not in (
            'primary','stop_after_primary','stop_before_third','miss')
    values=p.rest
    active=[]
    for j,k in zip(slots,order):
        car=car_at(blob,j)
        post=car_at(out,j,4)
        if k is None:
            require(field(post,'previous')&probe.RECOVER and not field(post,'flags')&0x40000,(folder,j,mode))
            continue
        if expect:
            flags,values,_=predict(p,car)
            effect=0x2b+(p.descriptor[0]>>4)
            active.append(j)
        else:
            flags,effect=field(car,'flags'),field(car,'effect')
        require(field(post,'flags')==flags and field(post,'effect')==effect and
                car[0x100:0x108]==post[0x100:0x108],(folder,mode,j,'car response'))
    obj=probe.MOVING.unpack_from(out,MOVING_START)
    require(obj==(0,p.side,p.z,64+p.local,*values),(folder,mode,'replay object'))
    if mode=='both':
        require(obj[4:]==items[1][4][4:],(folder,'live vs replay'))
    if mode=='reverse':
        require(obj[4:]==items[1][3][4:],(folder,'reverse order'))
    return dict(trial=folder.name,frame=f,variant=mode,active_slots='+'.join(map(str,active)),
                state=obj[4],parameter=obj[5],value=obj[6],forward=obj[7],dosbox_status='PASS',native_status='UNTESTED')


def audit(out,repeat=None,clock=None):
    grid_runs()
    data=batches(HERE/'replayed')
    if repeat:require(data==batches(repeat,True),'new DOS results differ')
    pin,pout,source,trace=data
    observations,controls=[],[]
    for n,ep in enumerate(episodes(HERE/'recorded')):
        folder=ep[0]
        manifest=check_clock(folder,HERE/'timed'/folder.name)
        if clock:require(check_clock(folder,clock/folder.name)==manifest,'clock probe')
        observed=live(ep,pin[n*PIN:(n+1)*PIN],pout[n*POUT:(n+1)*POUT])
        observations.extend(observed)
        for mode,order,blob in cases(ep[4],ep[3]):
            i=len(controls)
            require(blob==source[i*IN:(i+1)*IN],(folder,mode,'input differs'))
            row=control(ep,mode,order,blob,trace[i*OUT:(i+1)*OUT])
            controls.append(dict(case_id=f'SHARED-{i:03}',input_offset=i*IN,output_offset=i*OUT,**row))
    require(len(observations)==10 and len(controls)==50 and len(pin)==5*PIN and len(source)==50*IN,'totals')
    out.mkdir(parents=True,exist_ok=True)
    write_csv(out/'impacts.csv',observations)
    write_csv(out/'controls.csv',controls)
    print('Verified 5 simultaneous contacts, 10 driver responses, 5 complete grid repeats and 50 object controls')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out',type=Path)
    parser.add_argument('--repeat',type=Path)
    parser.add_argument('--clock',type=Path)
    args=parser.parse_args()
    audit(args.out,args.repeat,args.clock)
