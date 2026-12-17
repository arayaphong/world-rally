"""Search ordinary key-driven grid runs for two cars contacting one moving entry."""
import sys,shutil
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'2026-12-15-road-moving-rivals'))
from common import inputs,grid,new_cli,require,digest,gzip,raw,struct,verify,Counter,DETAIL
import drive_contacts as drive

def handoff(state,order,option,rank=""):
    if rank:
        require(sorted(rank)==list('1234567'),rank)
        state=bytearray(state)
        for i,slot in enumerate(rank):
            struct.pack_into('<I',state,(int(slot)-1)*24+8,7-i)
        state=bytes(state)
    state=state[:0xcf]+struct.pack('<I',~option&0xffffffff)+state[0xd3:]
    require(sorted(order)==list('01234567'),order)
    return b''.join(state[int(k)*24:int(k)*24+24] for k in order)+state[192:]


def build(args,watch):
    if not watch:
        return drive.build(args)
    previous=drive.HERE
    try:
        code=(previous/'contact.S').read_text()
        for hook,call in [('.Lpost_details:','.Lsame_frame'),('.Lboth_present:','.Lsame_present')]:
            require(code.count(hook)==1,hook)
            code=code.replace(hook,hook+'\n    call '+call)
        (args.output/'contact.S').write_text(code+'\n'+(HERE/'double.S').read_text())
        drive.HERE=args.output
        return drive.build(args)
    finally:
        drive.HERE=previous


def specs(group):
    if group=='normal':
        for rank in ('3142756','2143657','4152637','2416375','3152647','4125637','3126547','2514637',
                     '2314567','3412567','4213756','3214657'):
            yield '02','01234567',0,60000,rank
    if group=='player':
        for order in ('71234560','07234561'):
            for cycles in (5400,6050,6475,6800,7300,7750,8400,9000):
                yield '02',order,-52,cycles
    if group=='close':
        for rank in ('3142756','2143657'):
            for cycles in (6075,6200,6800,7100,7400,7510,7730,9000):
                yield '02','01234567',0,cycles,rank
    if group=='seed':
        for rank in ('3142756','2143657','4152637','2416375'):
            for cycles in (6100,7500,9100,12500):
                yield '02','01234567',0,cycles,rank
    if group in ('flock','roadblocks'):
        for cycles in [5150,5500,6100,6850,7550,8300,9450,10600]:
            for order in ('01234567','07234561'):
                yield '02' if group=='flock' else '32',order,0,cycles
    if group=='early':
        for cycles in [4850,5400,6000,6550,7000,7450,8150,8600]:
            for order in ('07234561','71234560'):
                yield '20',order,-18,cycles
    if group in ('sweep','turn'):
        for cycles in ([5500,6400,7600,9000,11000,13500,15500,18500] if group=='sweep' else
                       [4700,5100,5300,5600,5900,6100,6600,7200]):
            for order in ('01234567','07234561'):
                yield '20' if group=='sweep' else '13',order,0,cycles
    if group=='pack':
        for cycles in (50500,56500,62000,70000):
            for x in [-75,-38,5,31]:
                yield '20','07234561',x,cycles
    if group=='focus':
        for order in ('07234561','71234560'):
            for x in [-68,-46,-25,-10,0,10,25,38]:
                yield '20',order,x,30000
    if group=='option':
        for i in [0,2,4,6,7]:
            order=list('01234567')
            order[i],order[-1]=order[-1],order[i]
            for x in [-45,10]:
                yield '20',''.join(order),x,60000
    if group=='initial':
        for i in [0,1,2,7]:
            order=list('01234567')
            order[i],order[-1]=order[-1],order[i]
            for x in [-45,0,30]:
                yield '20',''.join(order),x,60000


def run():
    parser=new_cli(__doc__)
    parser.add_argument('--group',default='initial')
    parser.add_argument('--jobs',type=int,default=12)
    args=parser.parse_args()
    tracks,targets,state=inputs()
    args.output.mkdir(parents=True)
    archive=args.output/'drives'
    archive.mkdir()
    grid.IMAGES+=('RIVAL','MOVING')
    watch=args.group not in ('initial','option')
    if watch:
        grid.IMAGES+=('DOUBLE',)
    binary,report=build(args,watch)
    grid.track.write_json(archive/'probe-binary.json',report)
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def one(spec):
        n,order,x,cycles=spec[:4]
        rank=spec[4] if len(spec)>4 else ""
        option=int(args.group!="option")
        name=f'{n}-{order}-x{x}-c{cycles}'+('-r'+rank if rank else '')
        cfg=dict(name=name,course=n,profile='fast',aim=[],shoulder=490,goal=(5830 if watch else 5140),mark=4870,
                 max_frame=drive.CAP-20,capacity=drive.CAP,fixed_contacts=True,special_descriptors=94,
                 biases=[[64,81,x]],speed_cap=0x7fffffff,corner_speed=0x46000,corner_heading=10000,
                 protected_cycles=cycles,order=order,option=option)
        if n=='02':
            cfg.update(goal=6500,mark=5732,biases=[[81,97,x]] if x else [])
        if n=='32':
            cfg.update(goal=6900,mark=6244,biases=[])
        if n=='13':
            cfg.update(goal=7600,mark=4772,biases=[[67,85,x]])
        if rank:cfg.update(rank=rank)
        try:
            result=grid.run_case(args,cfg,binary,setup,handoff(state,order,option,rank),tracks[n],targets[n])
        except ValueError as exc:
            if 'invalid VGA capture' not in str(exc):
                raise
            print(name,'REJECT',str(exc),flush=True)
            return False
        origin=args.output/name
        dest=archive/name
        shutil.copytree(origin,dest,ignore=shutil.ignore_patterns('dosbox'))
        digests={}
        for key in ('dosbox.log','DRIVE.IN','DETAIL.OUT','RIVALS.OUT'):
            file=origin/'dosbox'/key
            if file.is_file():
                data=file.read_bytes()
                (dest/(key+'.gz')).write_bytes(gzip.compress(data,mtime=0))
                digests[key]=digest(data)
        grid.track.write_json(dest/'extra.json',digests)
        if result['valid']:
            hits=list(grid.live.HIT.iter_unpack(raw(dest,'HITS.OUT')))
            details=raw(dest,'DETAIL.OUT')
            pairs=Counter((h[0],struct.unpack_from('<I',details,i*DETAIL)[0]) for i,h in enumerate(hits))
            race=grid.live.parse(raw(dest,'BONUS.OUT'))
            first=next((r for r in race if r['cars'][0]['lap']==1 and r['cars'][0]['distance']>=4870),race[-1])
            print(name,'DOUBLE' if any(v>1 for v in pairs.values()) else 'single',
                  [(h[0],h[1],h[5]) for h in hits[:8]],first['frame'],[(c['distance'],c['lateral']) for c in first['cars']],flush=True)
        return result['valid']
    items=list(specs(args.group))
    require(items,args.group)
    with ThreadPoolExecutor(args.jobs) as pool:
        print('Clean',sum(pool.map(one,items)),'of',len(items))


if __name__=='__main__':
    run()
