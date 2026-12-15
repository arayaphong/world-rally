#!/usr/bin/env python3
"""Verify dispatch, pickup and the timer sequence with raw LEVEL30 DOSBox captures."""
import argparse
from collections import Counter
from hashlib import sha256
from tempfile import TemporaryDirectory
from drive_refill import (HERE,PRIOR,Path,grid,inputs,dispatch,build,field,raw,struct,
                          require,decode,HOOK)
from drive_bonus import verify,inventory,MATRIX,write_csv,probe
from geometry import observe_grid, contains
from drive_bonus import height
from archive_runs import unpack

TABLE = bytes.fromhex((HERE/'selector-table.hex').read_text())
ITEMS = {0,1,2,5,6}
A = 'LEVEL30-095-F09024'
B = 'LEVEL30-160-F05414'


def timers(car):
    return struct.unpack_from('<hhh',car,0x118)


def signed_cd(car):
    return struct.unpack_from('<i',car,0x10c)[0]


def object_changes(before,after,item,used,d,trial):
    pool = grid.live.OBJECT
    diff = Counter(pool.iter_unpack(after))-Counter(pool.iter_unpack(before))
    added = list(diff.elements())
    count = {0:1,1:1,6:7}.get(item,0) if used else 0
    require(len(added)==count,(trial,'spawn count',len(added),count))
    for obj in added:
        require((obj[0],obj[3],obj[4])==((18,d,4) if item==1 else (14,d-1,3)),(trial,'object'))
    if not count:
        require(before==after,(trial,'unexpected pool change'))
    return added


def inspect(path,ctx,group):
    trial = path.parent.name+'/'+path.name
    tracks,targets,state = ctx
    verify.verify_binary(path.parent,True)
    report = verify.read_report(path,state,tracks['30'],targets['30'])
    cfg = report['case']
    require(report['result']['max_distance']>=cfg['goal'] and cfg['course']=='30',trial)
    opts = (2,0,cfg['goal'],cfg['mark'],0,cfg['speed_cap'],cfg['corner_speed'],cfg['corner_heading'],
            cfg['max_frame'],0,0,0,1,len(tracks['30'])*64)
    require(raw(path,'DRIVE.IN')==grid.live.CONFIG.pack(*opts),(trial,'config'))
    route = raw(path,'ROUTE.IN')
    injected = cfg.get('cooldown_input')
    for row,value in [(215,cfg['start_delay']),(235,cfg['use_at']),(255,injected or 0)]:
        require(struct.unpack_from('<H',route,row*4)[0]==value,(trial,'route',row))
    race = {q['frame']:q for q in grid.live.parse(raw(path,'BONUS.OUT'))}
    cars = {i:q['cars'][0] for i,q in race.items()}
    f,dt,c,before,r,after = dispatch(path)
    first_command = next(i for i,v in cars.items() if v['lap']==1 and v['distance']>=cfg['use_at']
                         and v['selector']>=0)+1
    require([i for i,q in race.items() if q['buttons']&32]==[f]==[first_command] and
            dt==race[f]['delta'] and 'used' in report['captures'],(trial,'use input'))
    item = field(c,'bonus')
    require(item in ITEMS and item==cars[f-1]['selector'] and field(c,'flags')&0x10000 and
            not field(r,'flags')&0x10000,(trial,'request'))
    require(cars[f-1]['cooldown']==0 and signed_cd(c)==signed_cd(r)==
            (injected-dt if injected else 0),(trial,'command timer',signed_cd(c),dt))
    used = signed_cd(c)<=0
    require(field(r,'bonus')==(-1 if used else item) and
            field(c,'last_bonus')==field(r,'last_bonus')==cars[f-1]['last_bonus'],(trial,'dispatch'))
    effect = struct.unpack_from('<H',r,0x124)[0]
    require((effect==0x33)==used,(trial,'use sound',effect))
    boost,reverse,shield = timers(r)
    require(timers(c)==(0,0,0) and (boost,reverse,shield)==
            (450-dt if item==2 and used else 0,0,700-dt if item==5 and used else 0),(trial,'timers'))
    d = field(c,'distance')
    added = object_changes(before,after,item,used,d,trial)
    hits = [h for h in observe_grid(path,group) if h['kind']=='8']
    records = list(decode(path))
    require([v[0] for v in records]==[h['frame'] for h in hits],(trial,'contacts'))
    boxes = {p.key:p for p in group if p.key in (A,B)}
    ptrs = {}
    touches = {}
    earned = []
    for h,(i,ptr,obj,j,pre,k,post) in zip(hits,records,strict=True):
        label = h['placement']
        p = boxes[label]
        require(obj==probe.OBJECT.pack(p.sprite,p.side,p.z,p.local) and ptrs.setdefault(label,ptr)==ptr,
                (trial,i,'object'))
        old = field(pre,'bonus')
        new = field(post,'bonus')
        require(old==(field(r,'bonus') if i==f else cars[i-1]['selector']) and
                (field(pre,'last_bonus')&0xffffffff)==cars[i-1]['last_bonus'] and
                (field(pre,'distance'),field(pre,'lateral'))==(h['distance'],h['x']),(trial,i,'pre'))
        require((new,field(post,'last_bonus')&0xffffffff,signed_cd(post),k)==
                (cars[i]['selector'],cars[i]['last_bonus'],cars[i]['cooldown'],race[i]['bonus_index']),
                (trial,i,'post'))
        if old!=new:
            require(old==-1 and new in ITEMS and field(pre,'last_bonus')!=ptr and
                    field(post,'last_bonus')==ptr and k!=j and TABLE[k]==new and signed_cd(post)==0,
                    (trial,i,'award'))
            earned.append((label,i,new,j,k))
        else:
            require((old!=-1 or field(pre,'last_bonus')==ptr) and j==k and
                    pre[0x10c:0x118]==post[0x10c:0x118],(trial,i,'denied'))
        touches[i] = (label,h['distance'],old,new,ptr,j,k)
    require(earned and earned[0][:3]==(A,earned[0][1],item),trial)
    bframes = [i for i,h in touches.items() if h[0]==B]
    mark = next(i for i,v in cars.items() if v['lap']==1 and v['distance']>=cfg['mark'])
    recovering = []
    if not bframes:
        for i,v in cars.items():
            h = -((v['height_correction']-v['height']-v['height_offset'])>>16)
            if v['lap']==1 and contains(boxes[B],(v['distance'],v['lateral'],h)):
                require(v['previous_flags'] & probe.RECOVER,(trial,i,'unexplained miss'))
                recovering.append(i)
        require(cfg.get('brake_ticks') and any(hit['frame']==mark and hit['sprite']==8
                for hit in observe_grid(path,group)),(trial,'miss without obstacle'))
    else:
        require(set(ptrs)=={A,B} and ptrs[A]!=ptrs[B],trial)
    expected = next((i for i in bframes if i>=f and used),None)
    require([q[1] for q in earned[1:]]==([expected] if expected else []),(trial,'refill'))
    require(all(cars[i]['selector']==item and cars[i]['last_bonus']==ptrs[A] and cars[i]['cooldown']==0
                for i in range(earned[0][1],f)),(trial,'carry'))
    result = ('RECOVERY' if recovering else 'MISSED_X' if not bframes else 'USE_BLOCKED' if not used else 'SAME_FRAME' if expected==f else
              'LATER_FRAME' if expected else 'PAST_BOX')
    require(result!='PAST_BOX' or d>10276,(trial,'miss'))
    in_box = contains(boxes[B],(d,field(c,'lateral'),height(c)))
    require(in_box==(f in bframes),(trial,'contact bounds'))
    require((cars[f]['distance'],cars[f]['lateral'])==(d,field(c,'lateral')),(trial,'location'))
    if cfg['use_at']==10248:
        require(bframes[0]==f-1 and f in bframes,(trial,'not on second box'))
    brake_ticks = 0
    expiry = ''
    detail = []
    bt,sh = boost,shield
    for i in range(min(mark,f)-1,max(cars)+1):
        v,q = cars[i],race[i]
        if i>=f:
            if i>f and brake_ticks<cfg.get('brake_ticks',0):
                require(q['buttons']&3==2,(trial,i,'braking'))
                brake_ticks += q['delta']
            if i!=f:
                bt = bt-q['delta'] if bt>0 else bt
                sh = sh-q['delta'] if sh>0 else sh
            cd = signed_cd(r)
            require((v['boost'],v['protection'])==(bt,sh),(trial,i,'effect timer',v['boost'],v['protection'],bt,sh))
            if (boost>0 or shield>0) and not expiry and max(bt,sh)<=0:
                expiry = i
            if signed_cd(r)>0 and i>f:
                prev = cars[i-1]['cooldown']
                cd = prev-q['delta'] if prev>0 else prev
            if expected and i>=expected:
                cd = 0
            require(v['cooldown']==cd and v['selector']==(earned[1][2] if expected and i>=expected
                    else field(r,'bonus')),(trial,i,'inventory',v['cooldown'],cd))
        detail.append(dict(trial=trial,frame=i,distance=v['distance'],x=v['lateral'],delta=q['delta'],
            buttons=q['buttons'],dispatch_before=item if i==f else '',dispatch_after=field(r,'bonus') if i==f else '',
            contact=touches[i][0] if i in touches else '',contact_before=touches[i][2] if i in touches else '',
            selector=v['selector'],pointer=v['last_bonus'],draw=q['bonus_index'],cooldown=v['cooldown'],
            boost=v['boost'],protection=v['protection']))
    if cfg.get('brake_ticks'):
        require(brake_ticks>=730 and (not (boost or shield) or expiry),(trial,'short brake sample'))
    output = dict(trial=trial,mode='KEYS' if injected is None else 'CONTROL',first_frame=earned[0][1],
        first_item=item,first_pointer=ptrs[A],first_touch_B=bframes[0] if bframes else '',last_touch_B=bframes[-1] if bframes else '',
        recovering_in_box=len(recovering),mark_frame=mark,mark_distance=cars[mark]['distance'],mark_x=cars[mark]['lateral'],
        use_frame=f,distance=d,x=field(c,'lateral'),height=height(c),touch_at_use=in_box,delta=dt,buttons=race[f]['buttons'],
        cooldown_input=injected if injected is not None else '',cooldown_dispatch=signed_cd(c),
        after_command=field(r,'bonus'),boost=boost,protection=shield,sound=hex(effect),created=len(added),
        object_id=added[0][0] if added else '',second_pointer=ptrs.get(B,''),refill_frame=expected or '',
        gap=expected-f if expected else '',new_item=earned[1][2] if expected else '',
        index_A=earned[0][4],index_B=earned[1][4] if expected else '',
        boost_at_B=cars[expected]['boost'] if expected else '',protection_at_B=cars[expected]['protection'] if expected else '',
        brake_ticks=brake_ticks,expiry_frame=expiry,
        expiry_ticks=sum(race[i]['delta'] for i in range(f,expiry+1)) if expiry else '',
        end_item=cars[max(cars)]['selector'],end_cooldown=cars[max(cars)]['cooldown'],
        result=result,dosbox_status='OBSERVED',native_status='UNTESTED',
        dispatch_sha256=sha256(raw(path,'DISPATCH.OUT')).hexdigest(),touches_sha256=sha256(raw(path,'TOUCHES.OUT')).hexdigest())
    return output,detail


def earlier(ctx,group):
    """Follow old grid pickups until recovery and the next box, including every decrement."""
    controls = []
    for a,key,amount in [(140,'protection',700),(200,'boost',450)]:
        folder = PRIOR/'recorded/empty30'/f'30-a{a}-b-40'
        tracks,targets,state = ctx
        verify.verify_binary(folder.parent,True)
        verify.read_report(folder,state,tracks['30'],targets['30'])
        race = {q['frame']:q for q in grid.live.parse(raw(folder,'BONUS.OUT'))}
        cars = {i:q['cars'][0] for i,q in race.items()}
        f = next(i for i,q in race.items() if q['buttons']&32)
        hits = list(observe_grid(folder,group))
        second = next(h['frame'] for h in hits if h['placement']==B)
        end = next(i for i in range(f,second) if cars[i][key]<=0)
        hit, = [h for h in hits if h['frame']==end-1]
        require(cars[f-1][key]==0 and cars[f-1]['selector']==(2 if key=='boost' else 5)
                and cars[f]['selector']==-1 and cars[second]['selector']>=0 and
                cars[second]['last_bonus']!=cars[second-1]['last_bonus'],folder)
        counter = amount
        for i in range(f,end):
            counter -= race[i]['delta']
            require(cars[i][key]==counter,(folder,i,key))
        require(cars[end-1]['flags'] & probe.RECOVER and cars[end]['speed']==0 and
                counter>race[end]['delta'] and cars[end][key]==0,(folder,'early reset'))
        controls.append(dict(trial='empty30/'+folder.name,used=cars[f-1]['selector'],use_frame=f,
            timer=key,start=amount,obstacle=hit['placement'],contact_frame=end-1,
            distance=cars[end-1]['distance'],remaining=counter,next_delta=race[end]['delta'],
            reset_frame=end,after=cars[end][key],refill=second,new_item=cars[second]['selector'],
            dosbox_status='OBSERVED',native_status='UNTESTED'))
    return controls


def audit(args,folder):
    ctx = inputs()
    group = inventory(MATRIX/'grids')['30']
    binaries = {}
    results,rows,failed = [],[],[]
    require(sha256(TABLE).hexdigest()=='91fec051b17563bb120bc9bc6a60d3844b50c975cec6ee97831f5fa6ec3ba5e2','selector table')
    if args.rebuild:
        src = (args.rebuild/'WorldRal/ROAD.EXE').read_bytes()
        require(sha256(src).hexdigest()==grid.live.ROAD_SHA256 and
                grid.live.load_le(src).image[0x4cea6:0x4cfa6]==TABLE,'game version')
    for path in sorted(folder.glob('*/*/report.json')):
        report = verify.read_json(path)
        cfg = report['case']
        controlled = 'cooldown_input' in cfg
        manifest = verify.read_json(path.parents[1]/'probe-binary.json')
        require(any(h['object_offset']==hex(HOOK[0]) and h['before']==HOOK[1] for h in manifest['hooks']),path)
        variant = controlled, bool(cfg.get('brake_ticks'))
        if args.rebuild:
            if variant not in binaries:
                with TemporaryDirectory() as tmp:
                    binary,patch = build(args.rebuild.resolve(),Path(tmp),*variant)
                    require(sha256(binary).hexdigest()==patch['experiment_sha256'],'build')
                    binaries[variant] = patch
            require(binaries[variant]==manifest,'binary mismatch')
        if not report['valid']:
            failed.append(dict(trial=path.parents[1].name+'/'+path.parent.name,**report['status'],
                               problems=str(report['result']['problems'])))
            continue
        item,events = inspect(path.parent,ctx,group)
        results.append(item)
        rows.extend(events)
    require(results,'no successful runs')
    args.output.mkdir(parents=True,exist_ok=True)
    if failed:
        write_csv(args.output/'excluded.csv',failed)
    write_csv(args.output/'cases.csv',results)
    write_csv(args.output/'frames.csv',rows)
    write_csv(args.output/'early-use.csv',earlier(ctx,group))
    ordinary = [r for r in results if r['mode']=='KEYS']
    controls = [r for r in results if r['mode']=='CONTROL']
    if args.recorded is None:
        same = [r for r in ordinary if r['result']=='SAME_FRAME']
        require({r['first_item'] for r in same}==ITEMS,'incomplete item coverage')
        require(Counter(r['result'] for r in ordinary)==Counter(SAME_FRAME=31,PAST_BOX=16,
                LATER_FRAME=12,MISSED_X=4,RECOVERY=4),'timing coverage')
        require(len(controls)==10 and all(r['delta']==2 for r in controls),'controlled samples')
        require([r['trial'] for r in failed]==['last/x260-at10270-d10'],'excluded trials')
        require({r['first_item'] for r in ordinary if r['trial'].startswith('slow/') and
                 r['result']=='LATER_FRAME'}==ITEMS,'after brake')
        require({(r['first_item'],r['expiry_ticks']) for r in ordinary if r['expiry_frame']}==
                {(2,450),(5,700)},'natural expiry')
        require({r['cooldown_input'] for r in controls}=={0,1,2,3,8},'cooldown controls')
        for distance,outcome in [(10276,'SAME_FRAME'),(10277,'PAST_BOX')]:
            require(any((r['distance'],r['x'],r['height'],r['first_item'],r['result'])==
                        (distance,-165,7,1,outcome) for r in ordinary),('boundary',distance))
        for picture in (HERE/'screens').glob('*.png'):
            name,label = picture.name.rsplit('-',1)
            batch,run = name.split('-',1)
            require(picture.read_bytes()==(folder/batch/run/label).read_bytes(),picture)
        print('Verified all five items and the two adjacent boundary observations.')
    summary = []
    for item in sorted(ITEMS):
        samples = [r for r in ordinary if r['first_item']==item]
        if not samples:
            continue
        counts = Counter(r['result'] for r in samples)
        example = next((r for r in samples if r['trial'].startswith(('onbox/','seek6/'))),samples[0])
        summary.append(dict(item=item,live_runs=len(samples),same_frame=counts['SAME_FRAME'],
                            later=counts['LATER_FRAME'],past=counts['PAST_BOX'],missed_x=counts['MISSED_X'],recovery=counts['RECOVERY'],example=example['trial'],
                            frame=example['use_frame'],received=example['new_item'],native_status='UNTESTED'))
    if summary:
        write_csv(args.output/'items.csv',summary)
    print(len(binaries),'probe rebuilds,',len(results),'accepted,',len(failed),'excluded,',len(rows),'frames')
    print(Counter((r['mode'],r['result']) for r in results))


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('output',type=Path)
    p.add_argument('--recorded',type=Path,help='folder containing one directory per live group')
    p.add_argument('--rebuild',type=Path,help='prepared WAV data for optional DOS binary checks')
    args = p.parse_args()
    if args.recorded:
        audit(args,args.recorded)
    else:
        with TemporaryDirectory() as tmp:
            unpack(HERE/'recorded',Path(tmp))
            audit(args,Path(tmp))


if __name__=='__main__':
    main()
