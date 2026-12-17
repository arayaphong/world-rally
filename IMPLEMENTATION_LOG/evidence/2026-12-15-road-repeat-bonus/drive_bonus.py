#!/usr/bin/env python3
"""Drive between real bonus boxes. Only the normal key table is used to control the car."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
PREV = HERE.parent / '2026-12-15-road-bonus-overlap'
sys.path.insert(0, str(PREV))
from read_boxes import grid, inputs, require, raw, verify, field, struct, probe, MATRIX, inventory, write_csv
from verify_boxes import height

NAMES = ('FRESH', 'EMPTY', 'FULL', 'HELD')
SIZE = 24 + 2*probe.CAR_SIZE
CAP = 5700


def build(game, output, release, lap=1):
    old, live = grid.HERE, grid.live.HERE
    text = (live/'live_bonus_probe.S').read_text()
    def inject(site, extra):
        nonlocal text
        require(text.count(site)==1, site)
        text = text.replace(site,site+'\n'+extra)
    inject('    call original_contact', '''    pushfd
    pushad
    base
    cld
    call .Lrepeat_after
    popad
    popfd''')
    inject('    call .Lgrid_fixed_flush', '    call .Lrepeat_flush')
    inject('    call .Ltransition_present', '    call .Lrepeat_present')
    if release:
        inject('.Lkeys:', '''    cmp dword ptr [ebx + grid_line], -1
    je .Lnormal
    cmp dword ptr [ebx + CARS + 0x114], -1
    je .Lnormal
    or dword ptr [ebx + pressed], 32
.Lnormal:''')
    recorder = (HERE/'repeat.S').read_text()
    if lap==2:
        recorder = recorder.replace('    mov [ebx + repeat_photo], edx', '''
    cmp word ptr [ebp + 0xa2], 2
    jne .Lnormal_picture
    mov edx, 4
.Lnormal_picture:
    mov [ebx + repeat_photo], edx''').replace('    cmp ecx, 3','    cmp ecx, 4')
        recorder += r'''
.balign 16
repeat_return: .asciz "C:RETURN.VGA"
'''
        recorder = recorder.replace('    lea edx, [ebx + repeat_names + ecx]', '''
    lea edx, [ebx + repeat_names + ecx]
    cmp ecx, 64
    jne .Lnormal_name
    lea edx, [ebx + repeat_return]
.Lnormal_name:''')
    (output/'live_bonus_probe.S').write_text(text + '\n' + recorder)
    fixed = (old/'grid_fixed_probe.S').read_text()
    site = '    inc dword ptr [ebx + grid_fixed_count]'
    require(fixed.count(site)==1, site)
    (output/'grid_fixed_probe.S').write_text(fixed.replace(site,site+'\n    call .Lrepeat_before'))
    shutil.copyfile(old/'grid_drive.S', output/'grid_drive.S')
    grid.HERE = grid.live.HERE = output
    try:
        return grid.build_binary(game,output,capacity=CAP,fixed_contacts=True,special_descriptors=94,target_lap=lap)
    finally:
        grid.HERE, grid.live.HERE = old, live


def decode(folder):
    data = raw(folder,'TOUCHES.OUT')
    require(len(data)%SIZE==0 and len(data)<256*SIZE,folder)
    for i in range(0,len(data),SIZE):
        frame,ptr,obj,index,before,end,after = struct.unpack_from('<II8si328si328s',data,i)
        yield frame,ptr,obj,index,before,end,after


def archive_return(folder, dest):
    # C:RETURN.VGA is relative to ROAD's active DOS directory.
    image = folder/'wrf/RETURN.VGA'
    if not image.is_file():
        return
    require(not (folder/'RETURN.VGA').exists(), 'duplicate return capture')
    info = verify.read_json(dest/'report.json')
    data = image.read_bytes()
    (dest/'RETURN.VGA.gz').write_bytes(gzip.compress(data,mtime=0))
    info['trace']['RETURN.VGA'] = dict(bytes=len(data),sha256=sha256(data).hexdigest())
    info['captures'].update(grid.live.save_frames(image.parent,dest,('RETURN',)))
    grid.track.write_json(dest/'report.json',info)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for label in ('game','dosbox','output'):
        parser.add_argument(label,type=lambda x:Path(x).resolve())
    parser.add_argument('--course',choices=['13','30'],required=True)
    parser.add_argument('--release',action='store_true')
    parser.add_argument('--first',type=int,nargs='+',default=[0])
    parser.add_argument('--second',type=int,nargs='+',default=[-40])
    parser.add_argument('--lap',type=int,choices=[1,2],default=1)
    parser.add_argument('--cycles',type=int,default=60000)
    parser.add_argument('--jobs',type=int,default=6)
    args = parser.parse_args()
    n = args.course
    tracks,targets,state = inputs()
    archive = args.output/'drives'
    archive.mkdir(parents=True)
    grid.IMAGES += NAMES + ('RETURN',)
    binary,patch = build(args.game,args.output,args.release,args.lap)
    grid.track.write_json(archive/'probe-binary.json',patch)
    setup,_ = grid.live.build([grid.live.TESTS/'road_replay_probe.c'])
    def run(pair):
        a,b = pair
        mark = 10248 if n=='30' else 10792
        biases = [[88,98,a],[153,163,b]] if n=='30' else [[162,172,b]]
        cfg = dict(name=f'{n}-a{a}-b{b}', course=n, profile='center', shoulder=490,
                   mark=mark,goal=mark+104,max_frame=CAP-20,capacity=CAP,fixed_contacts=True,
                   special_descriptors=94,biases=biases,release=args.release,speed_cap=0x7fffffff,
                   corner_speed=0x46000,corner_heading=56,protected_cycles=args.cycles)
        if args.lap==2:
            cfg['target_lap'] = 2
        info = grid.run_case(args,cfg,binary,setup,state,tracks[n],targets[n])
        folder = args.output/cfg['name']
        dest = archive/cfg['name']
        shutil.copytree(folder,dest,ignore=shutil.ignore_patterns('dosbox'))
        for filename in ['TOUCHES.OUT','dosbox.log','DRIVE.IN']:
            src = folder/'dosbox'/filename
            if src.exists():
                (dest/(filename+'.gz')).write_bytes(gzip.compress(src.read_bytes(),mtime=0))
        if args.lap==2:
            archive_return(folder/'dosbox',dest)
        if info['valid']:
            print(cfg['name'],[(f,field(c,'distance'),field(c,'bonus'),field(r,'bonus'),
                                 field(c,'last_bonus'),ptr) for f,ptr,obj,j,c,k,r in decode(dest)][:15],flush=True)
        return info['valid']
    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(run,[(a,b) for a in args.first for b in args.second]))
    require(all(results),'check individual reports')


if __name__=='__main__':
    main()
