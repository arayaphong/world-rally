"""Look for a player and a rival hitting the same pool entry during an ordinary grid drive."""
from pathlib import Path
import sys,gzip,subprocess
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'2026-12-15-road-same-frame'
sys.path.insert(0,str(OLD))
from search import build,handoff,grid,new_cli,drive,verify
from events import raw,digest,inputs,group_hits,require,write_csv,check_log,inventory,MATRIX,signed_word,contacts
from overlap import bounds

def specs(group):
    if group=='scout':
        for course in ('13','32','02','20'):
            for order in ('71234560','07234561'):
                for cycles in (7400,10600,16200):
                    yield course,order,cycles,0,''

    if group=='sheep':
        for order in ('71234560','07234561'):
            for cycles in (7200,7500,8050,9250,11000,13200,14600,17100):
                yield '02',order,cycles,24,'',0

def config(course,order,cycles,x,rank,option=1):
    goal,mark,start,end={'13':(6320,4772,60,96),'32':(6790,6244,80,101),
                         '02':(6450,5732,81,97),'20':(5460,4870,64,81)}[course]
    name=f'{course}-{order}-c{cycles}-x{x}'+('-r'+rank if rank else '')+('' if option else '-opt0')
    return dict(name=name,course=course,profile='fast',aim=[],shoulder=490,goal=goal,mark=mark,
                max_frame=drive.CAP-20,capacity=drive.CAP,fixed_contacts=True,special_descriptors=94,
                biases=[[start,end,x]] if x else [],speed_cap=0x7fffffff,corner_speed=0x46000,corner_heading=10000,
                protected_cycles=cycles,order=order,option=option,rank=rank)

def analyze(folder,records):
    race=grid.live.parse(raw(folder,'BONUS.OUT'))
    doubles=[(f,ptr,[t[1][1] for t in items]) for f,ptr,items in group_hits(folder)]
    actual=[(f,hex(ptr),ids) for f,ptr,ids in doubles if 0 in ids]
    nearest=[]
    hits=[]
    for i,h,_,(ptr,cp),a,z,pre,post in contacts(folder,[]):
        f,j=h[:2]
        hits.append((f,j,h[5]))
        if h[2:6] not in records:continue
        (low,high),(left,right),_=records[h[2:6]]
        for k,car in enumerate(race[f]['cars']):
            if (j==0)==(k==0) or car['lap']!=1: continue
            d,x=car['distance'],car['lateral']
            gap=max(low-d,d-high,0)+max(left-x,x-right,0)
            nearest.append((gap,f,j,h[5],k,d,x))
    return dict(frames=len(race),hits=len(hits),player_hits=sum(j==0 for f,j,d in hits),
                matches=len(actual),joint=repr(actual),closest=repr(min(nearest,default=None)),sample=repr(hits[:12]))

from grid_repeat import clocked
BASE='13-71234560-c16200-x0'

def trials(group):
    if group=='follow':
        for cycles in range(15800,16600,25):
            cfg=config('13','71234560',cycles,0,'')
            cfg.update(goal=5000,mark=4650,brake_start=4290,biases=[[70,76,-32]])
            yield cfg
        return
    if group=='longer':
        for cycles in range(15980,16380,10):
            cfg=config('13','71234560',cycles,0,'')
            cfg.update(goal=5000,mark=4650,brake_start=4610,duration=7)
            yield cfg
        return
    if group=='approach':
        for cycles in range(15800,16600,25):
            cfg=config('13','71234560',cycles,0,'')
            cfg.update(goal=5000,mark=4650,brake_start=4620)
            yield cfg
        return
    if group=='fine':
        for cycles in range(15910,16390,20):
            cfg=config('13','71234560',cycles,0,'')
            cfg.update(goal=5100,mark=4650,brake=[4600,4720])
            yield cfg
        return
    if group=='free':
        for cycles in (13900,14600,15300,15800,16000,16100,16200,16300,16400,16500,16700,17000,17200,17500,18200,19000):
            for order in ('71234560','07234561'):
                cfg=config('13',order,cycles,0,'')
                cfg.update(goal=5100,mark=4650,brake=[4600,4720])
                yield cfg
        return
    if group=='confirm':
        for count in (5,6):
            yield pedal(318,count)
        return
    if group=='pace':
        for start in (310,312,314,316,318):
            for count in (4,5,6):
                yield pedal(start,count)
        return
    if group=='brake':
        for start in (308,310,312,314,316,318,320,322):
            for count in (1,2):
                yield pedal(start,count)
    else:
        for args in specs(group):
            yield config(*args)

def pedal(start,count):
    cfg=config('13','71234560',60000,0,'')
    cfg.update(name=f'13-b{start}-{count}',brake_frame=start,duration=count,zone_speed=start+65536*count,
               goal=4950,mark=4650)
    return cfg

def make_timed(args,folder):
    original=grid.live.make_experiment
    def attach(*a,**kw):
        src=args.output/'code/live_bonus_probe.S'
        code=src.read_text()
        require(code.count('.Lkeys:')==1,src)
        src.write_text(code.replace('.Lkeys:', '.Lkeys:\n'+(HERE/'pedal.S').read_text()))
        return original(*a,**kw)
    grid.live.make_experiment=attach
    try:
        return clocked(args,folder,args.output/'code')
    finally:
        grid.live.make_experiment=original

def main():
    parser=new_cli(__doc__)
    parser.add_argument('--group',required=True)
    parser.add_argument('--jobs',type=int,default=12)
    args=parser.parse_args()
    conf=list(trials(args.group))
    require(conf and len({c['name'] for c in conf})==len(conf),args.group)
    tracks,targets,base=inputs()
    lookup={n:{(p.sprite,signed_word(p.side),signed_word(p.z),64*p.row+p.local):bounds(p)
               for p in group if p.rest} for n,group in inventory(MATRIX/'grids').items()}
    args.output.mkdir(parents=True)
    grid.IMAGES+=('RIVAL','MOVING','DOUBLE')
    if 'brake_start' in conf[0]:
        original=grid.live.make_experiment
        def approach(*a,**kw):
            src=args.output/'live_bonus_probe.S'
            code=src.read_text()
            require(code.count('.Lkeys:')==1,src)
            keys=(HERE/'approach.S').read_text()
            if args.group=='follow':
                keys=(HERE/'follow.S').read_text()
            if args.group=='longer':
                keys=keys.replace('4620','4610').replace('long 6','long 7').replace('6 updates','7 updates')
            src.write_text(code.replace('.Lkeys:', '.Lkeys:\n'+keys))
            return original(*a,**kw)
        grid.live.make_experiment=approach
        try:
            binary,info=build(args,True)
        finally:
            grid.live.make_experiment=original
    elif 'brake_frame' in conf[0]:
        seed=HERE/'recorded/scout'/BASE
        binary,info=make_timed(args,seed)
    elif 'brake' in conf[0]:
        original=grid.build_binary
        def use_brakes(*a,**kw):
            return original(*a,brake=conf[0]['brake'],**kw)
        grid.build_binary=use_brakes
        try:
            binary,info=build(args,True)
        finally:
            grid.build_binary=original
    else:
        binary,info=build(args,True)
    grid.track.write_json(args.output/'probe-binary.json',info)
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def one(cfg):
        name=cfg['name']
        n=cfg['course']
        initial=handoff(base,cfg['order'],cfg['option'],cfg['rank'])
        folder=args.output/name
        work=folder/'dosbox'
        record=dict(trial=name,status='REJECT',exit='',illegal='',state='',hit_sha256='',detail_sha256='',
                    frames='',hits='',player_hits='',matches='',joint='',closest='',sample='',problem='')
        try:
            report=grid.run_case(args,cfg,binary,setup,initial,tracks[n],targets[n])
        except (ValueError,subprocess.TimeoutExpired) as exc:
            record['problem']=str(exc).replace(str(args.output),'.')
            report={}
        extra={}
        for k in ('STATE.BIN','DRIVE.IN','DETAIL.OUT','RIVALS.OUT','dosbox.log'):
            if not (work/k).exists():continue
            data=(work/k).read_bytes()
            (folder/(k+'.gz')).write_bytes(gzip.compress(data,mtime=0))
            extra[k]=digest(data)
        grid.track.write_json(folder/'extra.json',extra)
        log=raw(folder,'dosbox.log')
        status=(work/'STATUS.TXT').read_text().strip() if (work/'STATUS.TXT').exists() else 'missing'
        record.update(exit=status,illegal=int(b'Illegal read' in log or b'Illegal write' in log),state=extra['STATE.BIN'])
        if report.get('valid'):
            check_log(folder)
            verify.read_report(folder,initial,tracks[n],targets[n])
            record.update(analyze(folder,lookup[n]),hit_sha256=digest(raw(folder,'HITS.OUT')),detail_sha256=extra['DETAIL.OUT'])
            record['status']='MATCH' if record['matches'] else 'MISS'
        print(name,record['status'],record['joint'],record['closest'],record['sample'],flush=True)
        return record
    with ThreadPoolExecutor(args.jobs) as pool:
        rows=list(pool.map(one,conf))
    write_csv(args.output/'search.csv',rows)

if __name__=='__main__':main()
