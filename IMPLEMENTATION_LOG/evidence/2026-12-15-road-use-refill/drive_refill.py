#!/usr/bin/env python3
"""Drive LEVEL30 from the stationary grid and press Use once at the requested distance."""
import argparse
import gzip
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
PRIOR = HERE.parent / '2026-12-15-road-repeat-bonus'
sys.path.insert(0,str(PRIOR))
from drive_bonus import grid, require, inputs, field, decode, raw, struct, CAP, NAMES
import drive_bonus

HOOK = (0x501D1,'e876280000','record_use')
BLOCK = 328 + 256*32


def build(game, output, controlled=False, brake=False):
    old = grid.live.HERE
    make = grid.live.make_experiment
    def instrument(*args, **kw):
        kw['extra_targets']['original_powerup'] = 0x52A4C
        kw['extra_hooks'] = (*kw['extra_hooks'], HOOK)
        return make(*args,**kw)
    source = (old/'live_bonus_probe.S').read_text()
    for site, fn in [('.Lkeys:', '.Lrefill_keys'),('    call .Ltransition_present','.Luse_present'),
                     ('    call .Lgrid_fixed_flush','.Luse_flush')]:
        require(source.count(site)==1,site)
        source = source.replace(site,site+'\n    call '+fn)
    observer = (HERE/'dispatch.S').read_text()
    if brake:
        # Keep ordinary steering, change only accelerate/brake after pressing Use.
        observer = observer.replace('.Lrefill_keys:', '''.Lrefill_keys:
    cmp dword ptr [ebx + fired], 0
    je .Lbefore_use
    cmp dword ptr [ebx + brake_ticks], 730
    jae .Lrefill_ret
    mov eax, [ebx + DELTA]
    add [ebx + brake_ticks], eax
    and dword ptr [ebx + pressed], -2
    or dword ptr [ebx + pressed], 2
    ret
.Lbefore_use:''')
        observer += '\n.balign 4\nbrake_ticks: .long 0\n'
    if controlled:
        site = '    mov dword ptr [ebx + fired], 1'
        require(observer.count(site)==1,site)
        observer = observer.replace(site,'''    movzx eax, word ptr [ebx + grid_route + 255*4]
    mov [ebx + CARS + 0x10c], eax
''' + site)
    with TemporaryDirectory() as tmp:
        grid.live.HERE = Path(tmp)
        (grid.live.HERE/'live_bonus_probe.S').write_text(source+'\n'+observer)
        grid.live.make_experiment = instrument
        try:
            return drive_bonus.build(game,output,False)
        finally:
            grid.live.HERE,grid.live.make_experiment = old,make


def dispatch(folder):
    data = raw(folder,'DISPATCH.OUT')
    require(len(data)==8+BLOCK*2,folder)
    frame,delta = struct.unpack_from('<iI',data)
    return frame,delta,data[8:336],data[336:8+BLOCK],data[8+BLOCK:336+BLOCK],data[336+BLOCK:]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for label in ('game','dosbox','output'):
        parser.add_argument(label,type=lambda x:Path(x).resolve())
    parser.add_argument('--first',type=int,nargs='+',default=[200])
    parser.add_argument('--second',type=int,default=-40)
    parser.add_argument('--at',type=int,nargs='+',default=[10248])
    parser.add_argument('--delay',type=int,nargs='+',default=[0])
    parser.add_argument('--cooldown',type=int,nargs='+',
                        help='controlled trials only: set +0x10c once just before the use-frame update')
    parser.add_argument('--brake',action='store_true',help='brake for at least 730 ticks after use')
    parser.add_argument('--jobs',type=int,default=8)
    args = parser.parse_args()
    tracks,targets,state = inputs()
    archive = args.output/'drives'
    archive.mkdir(parents=True)
    grid.IMAGES += NAMES + ('USED',)
    binary,patch = build(args.game,args.output,args.cooldown is not None,args.brake)
    grid.track.write_json(archive/'probe-binary.json',patch)
    setup,_ = grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def run(combo):
        a,start,delay,cd = combo
        cfg = dict(name=f'x{a}-at{start}-d{delay}',course='30',profile='center',shoulder=490,
                   mark=10248,goal=10352,max_frame=CAP-20,capacity=CAP,fixed_contacts=True,
                   special_descriptors=94,biases=[[88,98,a],[153,163,args.second],[215,215,delay],[235,235,start]],
                   speed_cap=0x7fffffff,corner_speed=0x46000,corner_heading=56,
                   protected_cycles=60000,start_delay=delay,use_at=start)
        if args.brake:
            cfg['brake_ticks'] = 730
        if cd is not None:
            cfg['cooldown_input'] = cd
            cfg['biases'].append([255,255,cd])
            cfg['name'] += f'-cd{cd}'
        info = grid.run_case(args,cfg,binary,setup,state,tracks['30'],targets['30'])
        folder = args.output/cfg['name']
        dest = archive/cfg['name']
        shutil.copytree(folder,dest,ignore=shutil.ignore_patterns('dosbox'))
        for filename in ['TOUCHES.OUT','DISPATCH.OUT','dosbox.log','DRIVE.IN']:
            src = folder/'dosbox'/filename
            if src.exists():
                (dest/(filename+'.gz')).write_bytes(gzip.compress(src.read_bytes(),mtime=0))
        if info['valid']:
            f,delta,c,_,r,_ = dispatch(dest)
            picks = [(n,field(post,'bonus')) for n,ptr,obj,j,pre,k,post in decode(dest)
                     if field(pre,'bonus')!=field(post,'bonus')]
            print(cfg['name'],'use',f,field(c,'bonus'),'picks',picks,flush=True)
        return info['valid']
    tests = [(a,start,d,cd) for a in args.first for start in args.at for d in args.delay for cd in (args.cooldown or [None])]
    require(len(tests)==len(set(tests)),'duplicate runs')
    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(run,tests))
    require(all(results),'inspect individual reports')


if __name__=='__main__':
    main()
