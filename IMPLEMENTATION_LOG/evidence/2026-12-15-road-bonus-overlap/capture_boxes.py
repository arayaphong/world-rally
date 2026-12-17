#!/usr/bin/env python3
"""Race from the DOS starting grid, logging the two bonus locations and their neighbours."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from pathlib import Path
import shutil
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'2026-12-15-road-pair-order'))
from geometry import inputs, grid, require

CAP=5700
FIRST={'13':10792,'30':10248}


def build(args):
    original=grid.live.HERE
    text=(original/'live_bonus_probe.S').read_text()
    require(text.count('    call original_contact')==1,'contact hook')
    def call(label):
        return f'    pushfd\n    pushad\n    base\n    cld\n    call .Lbox_{label}\n    popad\n    popfd'
    text=text.replace('    call original_contact', call('before')+'\n    call original_contact\n'+call('after'))
    text=text.replace('    call .Lgrid_fixed_flush','    call .Lgrid_fixed_flush\n    call .Lbox_flush')
    if args.right_at:
        text=text.replace('.Lkeys:', '''.Lkeys:
    cmp dword ptr [ebx + grid_line], -1
    je .Lkeep_grid_keys
    mov eax, [ebx + CARS + 0x24]
    cmp eax, 10824
    ja .Lkeep_grid_keys
    movzx ecx, word ptr [ebx + grid_route + 250*4]
    cmp eax, ecx
    jb .Lkeep_grid_keys
    and dword ptr [ebx + pressed], -13
    or dword ptr [ebx + pressed], 8
.Lkeep_grid_keys:''')
    if args.focus:
        text=text.replace('    call .Ltransition_present','    call .Ltransition_present\n    call .Lfocus_present')
        text+='\n'+(HERE/'focus.S').read_text()
        if 'NEAR' not in grid.IMAGES:
            grid.IMAGES+=('NEAR','LATE')
    (args.output/'live_bonus_probe.S').write_text(text+'\n'+(HERE/'box_probe.S').read_text())
    grid.live.HERE=args.output
    try:
        return grid.build_binary(args.game,args.output,capacity=CAP,fixed_contacts=True,special_descriptors=94,
                                 flat_leap=bool(args.jump_row))
    finally:
        grid.live.HERE=original


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for arg in ('game','dosbox','output'):
        parser.add_argument(arg,type=lambda v:Path(v).resolve())
    parser.add_argument('--focus',action='store_true')
    parser.add_argument('--jobs',type=int,default=8)
    parser.add_argument('--courses',nargs='+',default=['13','30'])
    parser.add_argument('--biases',nargs='+',type=int)
    parser.add_argument('--right-at',nargs='+',type=int)
    parser.add_argument('--jump-row',type=int)
    parser.add_argument('--lead',type=int,default=7)
    parser.add_argument('--cycles',type=int,default=60000)
    parser.add_argument('--speed-cap',type=int,default=0x7fffffff)
    args=parser.parse_args()
    tracks,targets,state=inputs()
    args.output.mkdir(parents=True)
    archive=args.output/'drives'
    archive.mkdir()
    binary,patch=build(args)
    grid.track.write_json(archive/'probe-binary.json',patch)
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])

    def run(pair):
        course,x,turn=pair
        row=169 if course=='13' else 160
        start=FIRST[course]
        cfg=dict(name=f'{course}-x{x}',course=course,profile='center',shoulder=490,mark=start,
                 goal=start+104,max_frame=CAP-20,capacity=CAP,fixed_contacts=True,special_descriptors=94,
                 biases=[[row-args.lead,row+max(3,-args.lead),x]],speed_cap=args.speed_cap,corner_speed=0x46000,
                 corner_heading=56,protected_cycles=args.cycles)
        if turn:
            cfg['name']+=f'-r{turn}'
            cfg['biases'].append([250,250,turn])
            cfg['right_at']=turn
        if args.jump_row:
            cfg['leaps']=[[args.jump_row,args.jump_row+1]]
        report=grid.run_case(args,cfg,binary,setup,state,tracks[course],targets[course])
        folder=args.output/cfg['name']
        dest=archive/cfg['name']
        shutil.copytree(folder,dest,ignore=shutil.ignore_patterns('dosbox'))
        for name in ('BOX.OUT','dosbox.log','DRIVE.IN'):
            if not (folder/'dosbox'/name).exists():
                continue
            data=(folder/'dosbox'/name).read_bytes()
            (dest/(name+'.gz')).write_bytes(gzip.compress(data,mtime=0))
        return report['valid']

    tests=[(n,x,t) for n in args.courses for x in (args.biases or
           ([-40,0,40,80] if n=='13' else [-220,-180,-140,-100])) for t in (args.right_at or [0])]
    with ThreadPoolExecutor(args.jobs) as pool:
        reports=list(pool.map(run,tests))
    require(all(reports),'check runs')


if __name__=='__main__':
    main()
