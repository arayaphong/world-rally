#!/usr/bin/env python3
"""Capture LEVEL22 at the start of the shared contact interval, in two orders."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
import shutil
from geometry import HERE, Path, grid, inputs, require, struct, probe
from capture_pairs import digest


def build(args, order):
    output = args.output/order
    output.mkdir()
    # Use the same grid extension in both arms, changing only the pair exchange.
    original = grid.live.HERE
    asm = (original/'live_bonus_probe.S').read_text()
    require(asm.count('    call original_contact')==1, 'unexpected contact hook')
    asm = asm.replace('    call original_contact', '''    pushfd
    pushad
    base
    cld
    call .Lpair_before
    popad
    popfd
    call original_contact
    pushfd
    pushad
    base
    cld
    call .Lpair_after
    popad
    popfd''')
    asm = asm.replace('    call .Lgrid_fixed_flush','    call .Lgrid_fixed_flush\n    call .Lpair_flush')
    if order=='BA':
        asm += '\n.equ PAIR_REVERSE,1\n'
    asm += '\n'+(HERE/'drive_pair.S').read_text()
    (output/'live_bonus_probe.S').write_text(asm)
    grid.live.HERE = output
    try:
        binary, patch = grid.build_binary(args.game,output,capacity=2200,
                                          fixed_contacts=True,special_descriptors=94)
    finally:
        grid.live.HERE = original
    grid.track.write_json(args.output/'drives'/f'{order}.json',patch)
    return binary


def decode(data):
    width = 16 + probe.CAR_SIZE
    require(len(data)==4+2*width,'short pair trace')
    before, after = data[4:4+width],data[4+width:]
    return struct.unpack_from('<I',data)[0],before[:16],before[16:],after[:16],after[16:]


def field(car, key):
    off, fmt = probe.FIELDS[key]
    return struct.unpack_from('<'+fmt,car,off)[0]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('game','dosbox','output'):
        parser.add_argument(name,type=lambda p:Path(p).resolve())
    parser.add_argument('--biases',nargs='+',type=int,default=[610,620,630])
    parser.add_argument("--orders", nargs="+", choices=["AB","BA"], default=["AB","BA"])
    parser.add_argument('--jobs',type=int,default=4)
    args=parser.parse_args()
    tracks,targets,state=inputs()
    args.output.mkdir(parents=True)
    archive=args.output/'drives'
    archive.mkdir()
    binaries={o:build(args,o) for o in ('AB','BA')}
    setup,_=grid.live.build([grid.live.TESTS/'road_replay_probe.c'])

    def run(key):
        order,bias=key
        cfg=dict(name=f'{order}-{bias}',course='22',profile='center',shoulder=490,goal=720,
                 mark=568,max_frame=2100,capacity=2200,fixed_contacts=True,special_descriptors=94,
                 biases=[[6,18,bias]],speed_cap=0x7fffffff,corner_speed=0x46000,corner_heading=56)
        report=grid.run_case(args,cfg,binaries[order],setup,state,tracks['22'],targets['22'])
        folder=args.output/cfg['name']
        dest=archive/cfg['name']
        shutil.copytree(folder,dest,ignore=shutil.ignore_patterns('dosbox'))
        for name in ['PAIR.OUT','dosbox.log']:
            data=(folder/'dosbox'/name).read_bytes()
            (dest/(name+'.gz')).write_bytes(gzip.compress(data,mtime=0))
            if name=='PAIR.OUT':
                frame,objects,car,restored,result=decode(data)
                print(cfg['name'],frame,objects.hex(),[field(car,k) for k in ('distance','lateral','speed')],
                      hex(field(car,'flags')),hex(field(result,'flags')),flush=True)
        return report['valid']

    with ThreadPoolExecutor(args.jobs) as pool:
        status=list(pool.map(run,[(o,b) for b in args.biases for o in args.orders]))
    require(all(status),'failed grid trial')


if __name__=='__main__':
    main()
