"""Record short DOSBox pool windows from grid races using keyboard steering only."""
from pathlib import Path
import sys
import shutil
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'2026-12-15-road-moving-rivals'))
from common import grid,inputs,require,new_cli,digest,gzip,raw,struct,probe,verify,write_csv,check_log

ROUTES={'20':(4672,76,[-160,-60,0]),'02':(5696,89,[130,230]),'32':(6272,98,[-80,0,80]),
        '03':(5568,87,[340,380]),'22':(416,6,[610,680])}
CAP=4400
HEADER=16+328
WIDTH=8+8192


def build(args):
    original=grid.live.HERE
    source=(original/'live_bonus_probe.S').read_text()
    for line,extra in [('    call .Lgrid_fixed_flush','    call .Llife_flush'),
                       ('    call .Ltransition_present','    call .Llife_present'),
                       ('    jae .Lskip_hit','    call .Llife_hit'),
                       ('.Lrecord:','    call .Llife_record')]:
        require(source.count(line)==1,line)
        source=source.replace(line,line+'\n'+extra)
    (args.output/'live_bonus_probe.S').write_text(source+'\n'+(HERE/'life.S').read_text())
    grid.live.HERE=args.output
    try:
        return grid.build_binary(args.game,args.output,capacity=CAP,fixed_contacts=True,special_descriptors=94)
    finally:
        grid.live.HERE=original


def main():
    parser=new_cli(__doc__)
    parser.add_argument('--courses',nargs='+',default=['02','20','32'])
    parser.add_argument('--biases',nargs='+',type=int)
    parser.add_argument('--ai',action='store_true')
    parser.add_argument('--jobs',default=8,type=int)
    parser.add_argument('--cycles',default=60000,type=int)
    args=parser.parse_args()
    tracks,targets,state=inputs()
    args.output.mkdir(parents=True)
    archive=args.output/'drives'
    archive.mkdir()
    grid.IMAGES+=('CONTACT','AIR','LATER')
    binary,report=build(args)
    grid.track.write_json(archive/'probe-binary.json',report)
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def drive(spec):
        n,x,ai=spec
        start,row,_=ROUTES[n]
        cfg=dict(name=f'{n}-x{x}'+('-ai' if ai else ''),course=n,profile='center',shoulder=490,
                 goal=start+3300,mark=start-int(ai),max_frame=CAP-20,capacity=CAP,fixed_contacts=True,
                 special_descriptors=94,biases=[[row-6,row+7,x]],speed_cap=0x7fffffff,corner_speed=0x46000,
                 corner_heading=56,protected_cycles=args.cycles)
        result=grid.run_case(args,cfg,binary,setup,state,tracks[n],targets[n])
        origin=args.output/cfg['name']
        dest=archive/cfg['name']
        shutil.copytree(origin,dest,ignore=shutil.ignore_patterns('dosbox'))
        digests={}
        for name in ('dosbox.log','DRIVE.IN','LIFE.OUT'):
            f=origin/'dosbox'/name
            if f.exists():
                data=f.read_bytes()
                (dest/(name+'.gz')).write_bytes(gzip.compress(data,mtime=0))
                digests[name]=digest(data)
        grid.track.write_json(dest/'extra.json',digests)
        if 'LIFE.OUT' in digests:
            life=raw(dest,'LIFE.OUT')
            frame,slot,index,count=struct.unpack_from('<4i',life)
            info=list(grid.live.HIT.iter_unpack(raw(dest,'HITS.OUT')))[index][:6] if frame>=0 else ()
            print(cfg['name'],frame,slot,index,count,info,flush=True)
        return result['valid']
    specs=[(n,x,args.ai) for n in args.courses for x in (args.biases or ROUTES[n][2])]
    with ThreadPoolExecutor(args.jobs) as pool:
        print('Clean',sum(pool.map(drive,specs)),'of',len(specs))


if __name__=='__main__':
    main()
