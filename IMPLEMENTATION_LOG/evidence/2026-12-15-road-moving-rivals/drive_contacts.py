"""Observe both consecutive contact calls on an unarranged DOS grid."""
from common import (grid, HERE, inputs, require, new_cli, digest, gzip, SIZE, DETAIL, raw, Counter)
from concurrent.futures import ThreadPoolExecutor
import shutil

CAP=4400
# Distance, goal, target row, lateral steering targets.
ROUTES={'20':(4672,5250,76,[-160,-60,0]),'32':(6272,6740,98,[-80,0,80]),
        '02':(5696,6040,89,[130,230]),'00':(640,1540,8,[-180,0,180]),
        '22':(416,1250,6,[520,620]),'11':(8832,9500,144,[-160,-40,40])}


def build(args):
    live=grid.live
    folder=live.HERE
    original=live.make_experiment
    text=(folder/'live_bonus_probe.S').read_text()
    for line,extra in [('    call .Lgrid_fixed_flush','    call .Lboth_flush'),
                       ('    call .Ltransition_present','    call .Lboth_present'),
                       ('    jae .Lskip_hit','    call .Ldetail'),
                       ('    call original_contact\n    pushfd\n    pushad\n    base\n    cld',
                        '    pushad\n    call .Lpost_details\n    popad')]:
        require(text.count(line)==1,line)
        text=text.replace(line,line+'\n'+extra)
    (args.output/'live_bonus_probe.S').write_text(text+'\n'+(HERE/'contact.S').read_text())
    def link(*args,**kw):
        kw['extra_hooks']+=((0x646be,'e8e388feff','record_rivals'),)
        kw['extra_targets']['original_pair']=0x4cfa6
        return original(*args,**kw)
    live.HERE=args.output
    live.make_experiment=link
    try:
        return grid.build_binary(args.game,args.output,capacity=CAP,fixed_contacts=True,special_descriptors=94)
    finally:
        live.HERE=folder
        live.make_experiment=original


def main():
    parser=new_cli(__doc__)
    parser.add_argument('--courses',nargs='+',default=['20','32','02'])
    parser.add_argument('--biases',nargs='+',type=int)
    parser.add_argument('--jobs',type=int,default=8)
    parser.add_argument('--cycles',type=int,default=60000)
    parser.add_argument('--chase',action='store_true')
    parser.add_argument('--bend',action='store_true')
    parser.add_argument('--early',action='store_true')
    args=parser.parse_args()
    global CAP
    if args.chase:
        CAP=5950
        for n in args.courses:
            ROUTES[n]=(9500,13400,157,[0])
    if args.bend:
        ROUTES['00']=(5700,6250,89,[-150,-100,-50,-25,0,25,50,100])
        args.courses=['00']
    tracks,targets,state=inputs()
    args.output.mkdir(parents=True)
    archive=args.output/'drives'
    archive.mkdir()
    grid.IMAGES+=('RIVAL','MOVING')
    binary,report=build(args)
    grid.track.write_json(archive/'probe-binary.json',report)
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def drive(spec):
        n,x=spec
        mark,goal,row,_=ROUTES[n]
        cfg=dict(name=f'{n}-x{x}',course=n,profile='center',shoulder=490,goal=goal,mark=mark,
                 max_frame=CAP-20,capacity=CAP,fixed_contacts=True,special_descriptors=94,
                 biases=[[row-6,row+7,x]],speed_cap=0x7fffffff,corner_speed=0x46000,corner_heading=56,
                 protected_cycles=args.cycles)
        if args.chase:
            cfg.update(profile='fast',aim=[],biases=[[149,171,x]] if x else [],corner_heading=10000)
        if args.bend:
            cfg.update(profile='fast',aim=[],corner_heading=10000)
        if args.early:
            cfg.update(biases=[[62,85,x]],mark=4960)
        result=grid.run_case(args,cfg,binary,setup,state,tracks[n],targets[n])
        origin=args.output/cfg['name']
        dest=archive/cfg['name']
        shutil.copytree(origin,dest,ignore=shutil.ignore_patterns('dosbox'))
        digests={}
        for name in ('dosbox.log','DRIVE.IN','DETAIL.OUT','RIVALS.OUT'):
            f=origin/'dosbox'/name
            if f.exists():
                data=f.read_bytes()
                (dest/(name+'.gz')).write_bytes(gzip.compress(data,mtime=0))
                digests[name]=digest(data)
        grid.track.write_json(dest/'extra.json',digests)
        if result['valid']:
            print(cfg['name'],len(raw(dest,'RIVALS.OUT'))//SIZE,'snapshots',
                  Counter((h[1],h[2]) for h in grid.live.HIT.iter_unpack(raw(dest,'HITS.OUT'))),
                  sorted(result['captures']),flush=True)
        return result['valid']
    specs=[(n,x) for n in args.courses for x in (args.biases or ROUTES[n][3])]
    with ThreadPoolExecutor(args.jobs) as pool:
        print('Clean',sum(pool.map(drive,specs)),'of',len(specs))


if __name__=='__main__':
    main()
