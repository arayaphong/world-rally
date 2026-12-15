"""Verify player/AI shared-object evidence without running the game. Optionally compare a fresh DOS repeat."""
import argparse,csv,struct
from pathlib import Path
from collections import Counter
from hunt import (HERE,BASE,trials,config,pedal,verify,inputs,grid,handoff,group_hits,raw,check_log,digest,
                  require,contacts,write_csv)
from isolate import ROOT,HIT,MISS,FRAME,samples,layout,pair_data
from events import (signed_word,probe,car_at,field,pairs,hit_box,MOVING_START,IN,OUT)
from verify import batches,GRID_SHA

PEDAL_SHA='b56bacb57836cfea20cbd74cfd70a4bc0ab663cda8fc23d8cd2ab7a2427d821d'
FLAGS={HIT:0x21260003,MISS:0x21a04003}
OBJ=0x1c80d4
def read_grid(folder,cfg,expected):
    tracks,targets,base=inputs()
    verify.verify_binary(folder.parent,True)
    meta=verify.read_json(folder.parent/'probe-binary.json')
    require(meta['experiment_sha256']==expected,folder)
    check_log(folder)
    state=handoff(base,cfg['order'],cfg['option'],cfg['rank'])
    report=verify.read_report(folder,state,tracks['13'],targets['13'])
    require(report['case']==cfg and report['handoff_sha256']==digest(raw(folder,'STATE.BIN')),folder)
    extras=verify.read_json(folder/'extra.json')
    require(set(extras)=={'STATE.BIN','DRIVE.IN','RIVALS.OUT','DETAIL.OUT','dosbox.log'}
            and all(digest(raw(folder,k))==sha for k,sha in extras.items()),folder)
    opts=(2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
          cfg['max_frame'],0,0,cfg.get('zone_speed',0),1,len(tracks['13'])*64)
    require(raw(folder,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),folder)
    return grid.live.parse(raw(folder,'BONUS.OUT'))

def check_pair_identity(hits,frame,ptr):
    require(len(hits)==2,'hit count')
    require([h[1][1] for h in hits]==[0,6],'drivers')
    for i,h,_,(target,car),a,z,pre,post in hits:
        require(h[0]==frame and target==ptr,'same frame and pointer')
        require(car==0x1c0698+h[1]*328,'car pointer')
    require(hits[0][4][4:7]==(255,255,0xffffffff) and hits[1][4][4:7]==(1,1,305579),'intermediate state')
    require(hits[0][5]==hits[1][5] and hits[1][5][4:7]==(1,1,462864),'last writer')

def grid_cases(repeat):
    seed=read_grid(HERE/'recorded/scout'/BASE,config('13','71234560',16200,0,''),GRID_SHA)
    races={}
    rows=[]
    m,s=layout()
    for name,n in ((HIT,6),(MISS,5)):
        folder=ROOT/name
        race=read_grid(folder,pedal(318,n),PEDAL_SHA)
        races[name]=race
        require(len(race)==(352 if name==HIT else 405) and race[:318]==seed[:318],name)
        require(all((r['delta'],r['random'])==(seed[i]['delta'],seed[i]['random'])
                    for i,r in enumerate(race)),(name,'clock'))
        require([i for i,r in enumerate(race) if r['buttons']&2]==list(range(318,318+n)),(name,'braking'))
        if repeat:
            other=repeat/name
            read_grid(other,pedal(318,n),PEDAL_SHA)
            require(verify.read_json(other/'report.json')==verify.read_json(folder/'report.json'),(name,'report'))
            for path in folder.glob('*.gz'):
                if path.name!='dosbox.log.gz':
                    require(raw(other,path.stem)==raw(folder,path.stem),(name,path.stem,'DOS repeat'))
        hits=[x for x in contacts(folder,[]) if x[1][0]==FRAME]
        shared=group_hits(folder)
        if name==HIT:
            require([(f,p) for f,p,_ in shared]==[(FRAME,OBJ)],'shared entry')
            check_pair_identity(hits,FRAME,OBJ)
            require(raw(folder,'DOUBLE.VGA')==raw(folder,'MOVING.VGA'),'first shared frame')
        else:
            require(not shared and len(hits)==1 and hits[0][1][1]==6 and hits[0][4][4:7]==(255,255,0xffffffff)
                    and not (folder/'DOUBLE.VGA.gz').exists(),'player missed')
        [(src,out)]=[(a,b) for f,a,b in pairs(folder) if f==FRAME]
        r=race[FRAME]
        base=r['base']
        require(OBJ==base+0x570b4+32 and r['delta']==7 and r['random']==1300,'frame base')
        expect_event=0x684e6 if name==HIT else 0x684f0
        require(r['event']==base+expect_event,(name,'event'))
        fixed=[x for x in grid.FIXED_ROW.iter_unpack(raw(folder,'FIXED.OUT')) if x[0]==FRAME]
        player=car_at(out,0)
        require(fixed==[(324,48,field(player,'distance'),field(player,'lateral'),field(player,'speed'),
                         field(player,'flags')|(0x40000 if name==HIT else 0),4800,-27,-99,3,18,68)],'fixed stage')
        for i,h,_,(ptr,cp),a,z,pre,post in hits:
            j=h[1]
            require(ptr==OBJ and cp==base+0x4f698+j*328 and pre==car_at(out,j),'snapshot identity')
            require(a[:4]==z[:4]==(m.sprite,m.side,m.z,4800) and a[7:]==z[7:]==m.rest[3:],'same moving entry')
            require(h[2:8]==(6,315,-214,4800,a[4]+256*a[5],a[6]) and
                    h[10:]==(field(pre,'previous'),field(pre,'flags')),'hit fields')
            require(4772<=field(pre,'distance')<=4800 and hit_box(m,pre)==0,'first box')
            require(field(post,'flags')==r['cars'][j]['flags'] and field(post,'flags')&0x40000 and
                    post[0x100:0x108]==pre[0x100:0x108] and z[4:7]==(1,1,462864),'response')
        for j in (0,6):
            car=car_at(out,j)
            end=r['cars'][j]
            nxt=race[FRAME+1]['cars'][j]
            hit=next((x for x in hits if x[1][1]==j),None)
            require(all(field(car,k)==end[k] for k in ('speed','distance','lateral')),'car position')
            expected=(4784,90,462864,0x21040000,318584) if j else (
                (4796,-10,305579,FLAGS[name],104820) if name==HIT else (4801,-8,337043,FLAGS[name],0))
            require((end['distance'],end['lateral'],end['speed'],end['flags'],nxt['speed'])==expected,'live response')
            rows.append(dict(trial=name,frame=FRAME,brake_frames=n,driver=j,car=hex(base+0x4f698+j*328),
                distance=end['distance'],lateral=end['lateral'],speed=end['speed'],flags_in=hex(field(car,'flags')),
                moving=m.key if hit else '',address=hex(hit[3][0]) if hit else '',value_in=hit[4][6] if hit else '',
                written=field(car,'speed') if hit else '',final=hit[5][6] if hit else '',fixed=s.key if j==0 else '',
                flags_out=hex(end['flags']),sound=end['contact_sound']&65535,next_speed=nxt['speed'],
                hit_offset=hit[0]*48 if hit else '',detail_offset=hit[0]*728 if hit else '',
                dosbox_status='PASS',native_status='UNTESTED'))
    require(races[HIT][:323]==races[MISS][:323] and [races[k][323]['buttons'] for k in (HIT,MISS)]==[10,9],
            'first input difference')
    return rows,races

def controls(races,repeat):
    results=batches(HERE/'replayed')
    if repeat:
        require(results==batches(repeat,True),'isolated DOS results differ')
    pin,pout,src,output=results
    pairs=list(pair_data())
    require(pin==b''.join(r[3] for r in pairs) and pout==b''.join(r[4] for r in pairs),'pair replay')
    m,s=layout()
    rows=[]
    for i,(name,mode,data) in enumerate(samples()):
        require(data==src[i*IN:(i+1)*IN],(name,mode,'input'))
        rec=output[i*OUT:(i+1)*OUT]
        moving=mode not in ('fixed','empty')
        fixed=mode in ('fixed','both')
        active=[]
        value=None
        event=0
        carfields={}
        for j in (0,6):
            car=car_at(data,j)
            end=car_at(rec,j,4)
            player=bool(field(car,'flags')&2)
            hit=moving and not field(car,'previous')&probe.RECOVER and 36<=field(car,'distance')<=64
            flags=field(car,'flags')
            sound=field(car,'effect')
            if hit:
                require(hit_box(m,car)==0,(name,mode,'box'))
                value=field(car,'speed')
                flags|=0x40000
                active.append('player' if player else 'AI')
                if player:
                    event=0x684e6
            if fixed and player:
                flags=FLAGS[name] if mode=='both' else FLAGS[name]&~0x40000
                sound=46
            require(field(end,'flags')==flags and field(end,'effect')==sound and
                    car[0x100:0x108]==end[0x100:0x108],(mode,j,'response'))
            if mode=='both':
                race=races[name][FRAME]['cars'][j]
                require((flags,sound)==(race['flags'],race['contact_sound']&65535),(name,'live car'))
                for _,h,_,_,_,_,_,post in contacts(ROOT/name,[]):
                    if h[:2]==(FRAME,j):
                        require(end[:0x24]+post[0x24:0x28]+end[0x28:]==post,(name,'live car bytes'))
            carfields.update({f'flags_{j}':hex(flags),f'sound_{j}':sound})
        obj=probe.MOVING.unpack_from(rec,MOVING_START)
        require(struct.unpack_from('<I',rec)[0]==event,(mode,'player event'))
        if moving:
            require(obj==(0,315,65322,64,1,1,value,*m.rest[3:]),(mode,'moving state'))
        else:
            require(obj[0]==65535,(mode,'expected empty pool'))
        rows.append(dict(trial=name,variant=mode,active_in_order='+'.join(active),fixed=int(fixed),
            event=hex(event),final_value=value,**carfields,input_offset=i*IN,output_offset=i*OUT,
            dosbox_status='PASS',native_status='UNTESTED'))
    require(len(rows)==15 and len(src)==15*IN and len(output)==15*OUT,'control count')
    return rows

def reject_wrong_pairs():
    source=[x for x in contacts(ROOT/HIT,[]) if x[1][0]==FRAME]
    check_pair_identity(source,FRAME,OBJ)
    def change(t,i,v):
        return t[:i]+(v,)+t[i+1:]
    for part,index,value in [(1,0,325),(3,0,OBJ+32),(1,1,0),(3,1,0x1c0698),(4,6,305580),(5,6,305579)]:
        a,b=source
        alt=change(b,part,change(b[part],index,value))
        try:
            check_pair_identity([a,alt],FRAME,OBJ)
        except ValueError:
            continue
        raise AssertionError((part,index,'invalid pair accepted'))

def check_search():
    from archive import GROUPS
    from collections import defaultdict
    directory=HERE/'search'
    hits=raw(directory,'HITS.OUT')
    details=raw(directory,'DETAIL.OUT')
    with (directory/'search.csv').open() as file:
        rows=list(csv.DictReader(file))
    targets=[(g,c) for g in GROUPS for c in trials(g)]
    counts=Counter()
    require(len(rows)==len(targets),'attempts')
    end=0
    matches=[]
    for row,(g,cfg) in zip(rows,targets):
        name=cfg['name']
        status=row['status']
        counts[status]+=1
        require((row['group'],row['trial'],int(row['cycles']))==(g,name,cfg['protected_cycles']),name)
        if status=='NOT_STARTED':
            require(not row['handoff_sha256'],name)
            continue
        if status in ('REJECT','TIMEOUT'):
            log=raw(directory/g,name+'.log')
            require(int(row['illegal'])==int(b'Illegal read' in log or b'Illegal write' in log),name)
            require(not row['exit'] if status=='TIMEOUT' else row['illegal']=='1' or row['exit']!='0',name)
            continue
        require(status in ('MATCH','MISS') and row['exit']==row['illegal']=='0',name)
        require((int(row['hit_offset']),int(row['detail_offset']))==(end*48,end*728),name)
        n=int(row['hits'])
        h,d=hits[end*48:(end+n)*48],details[end*728:(end+n)*728]
        require(digest(h)==row['hit_sha256'] and digest(d)==row['detail_sha256'],name)
        end+=n
        events=defaultdict(set)
        for i,item in enumerate(grid.live.HIT.iter_unpack(h)):
            ptr,car=struct.unpack_from('<II',d,i*728)
            obj=probe.MOVING.unpack_from(d,i*728+8)
            require(item[2:6]==(obj[0],signed_word(obj[1]),signed_word(obj[2]),obj[3]),(g,name,i))
            base=car-0x4f698-item[1]*328
            slot,remainder=divmod(ptr-base-0x570b4,32)
            require(0<=item[1]<8 and 0<=slot<256 and remainder==0,(g,name,i,'slot'))
            events[item[0],ptr].add(item[1])
        joint=[k for k,v in events.items() if 0 in v and len(v)>1]
        require(len(joint)==int(row['shared']) and bool(joint)==(status=='MATCH'),name)
        if joint:
            matches.append((g,name,joint))
        saved=HERE/'recorded'/g/name
        if saved.is_dir():
            require(raw(saved,'HITS.OUT')==h and raw(saved,'DETAIL.OUT')==d and
                    row['handoff_sha256']==digest(raw(saved,'STATE.BIN')),(g,name))
    require(len(hits)==end*48 and len(details)==end*728,'record counts')
    print('Search',counts,'records',end,'shared',matches)
    require(counts=={'MISS':183,'TIMEOUT':26,'REJECT':13,'NOT_STARTED':8,'MATCH':1} and end==648,'survey totals')
    require(matches==[('pace',HIT,[(FRAME,OBJ)])],'expected shared contact')


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out',type=Path)
    parser.add_argument('--grid',type=Path)
    parser.add_argument('--isolated',type=Path)
    args=parser.parse_args()
    check_search()
    rows,races=grid_cases(args.grid)
    checks=controls(races,args.isolated)
    reject_wrong_pairs()
    args.out.mkdir(parents=True)
    write_csv(args.out/'contacts.csv',rows)
    write_csv(args.out/'controls.csv',checks)
    print('Verified LEVEL13 grid hit and one-unit miss, 2 car-pair replays, 15 object controls, 6 rejected mutations')

if __name__=='__main__':main()
