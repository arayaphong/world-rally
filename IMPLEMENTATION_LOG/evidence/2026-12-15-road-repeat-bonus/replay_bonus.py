#!/usr/bin/env python3
"""Isolate last-box identity and held item at four observed contact frames in DOS ROAD."""
import argparse
from collections import Counter
from itertools import product
from drive_bonus import HERE, PREV, Path, verify, raw, field, struct, inventory, MATRIX, probe, require, write_csv
from read_boxes import snapshots
from capture_pairs import IN, OUT, prepare, execute, digest
from verify_pairs import read_block
from geometry import contains
from verify_boxes import height

# Each trial ID is in the previous DOSBox evidence, not a synthesized starting car.
SOURCES = [('turn13/13-x180',3933),('stepin13/13-x0-r10605',266),
           ('wide13/13-x-15-r10520',4339),('aim30/30-x-40',2543)]
LAST = {'NONE':-1, 'OTHER':120, 'SAME':40}
SELECTORS = [-1,0,1,2,5,6]
TIMERS = [0,7,0xffffffff]


def generate():
    groups = inventory(MATRIX/'grids')
    for trial,f in SOURCES:
        folder = PREV/'recorded'/trial
        n = verify.read_json(folder/'report.json')['case']['course']
        row = 169 if n=='13' else 160
        box, = [p for p in groups[n] if p.kind==8 and p.row==row and not p.rest]
        _,ptr,obj,car,_,_ = next(s for s in snapshots(folder) if s[0]==f)
        d = field(car,'distance')
        require(contains(box,(d,field(car,'lateral'),height(car))) and
                obj[:8]==probe.OBJECT.pack(box.sprite,box.side,box.z,box.local), trial)
        for name,held,timer in product(LAST,SELECTORS,TIMERS):
            mapped = bytearray(car)
            struct.pack_into('<I',mapped,0x24,64+d-64*row)
            # The fixture relocates last_bonus to its own DOS list using header[4].
            struct.pack_into('<Iii',mapped,0x10c,timer,LAST[name],held)
            item = (0,box.side,box.z,box.local)
            blob = probe.fixture(rows={1:(item,),3:(item,)},heights=box.heights,
                                 descriptors={0:box.descriptor},last_bonus=LAST[name])
            blob = blob[:-probe.CAR_SIZE] + mapped
            require(len(blob)==IN,trial)
            yield dict(trial=trial,frame=f,box=box.key,distance=d,relation=name,
                       last_before=LAST[name],held=held,timer_before=timer),blob


def audit(folder,records,source,output):
    info = verify.read_json(folder/'probe-binary.json')
    require(info['reference_sha256']==probe.ROAD_SHA256 and
            info['experiment_sha256']==verify.read_json(PREV.parent/'2026-12-15-road-pair-order'/
            'batches/probe-binary.json')['experiment_sha256'],'DOS probe')
    data,trace,report = read_block(folder/'replay',info)
    require(data==source,'changed inputs')
    result = []
    for i,(case,blob) in enumerate(records):
        row = trace[i*OUT:(i+1)*OUT]
        require(struct.unpack_from('<HH',row,OUT-4)==(0,1),(i,'selection'))
        obs = probe.snapshot(row[:-4])
        award = case['held']==-1 and case['relation']!='SAME'
        expected = (2,40,0,1,(63,0,0)) if award else (
            case['held'],case['last_before'],case['timer_before'],-1,(0,0,0))
        actual = tuple(obs[k] for k in ('bonus','last_bonus','bonus_timer','bonus_index','palette'))
        require(actual==expected,(i,case,actual,expected))
        result.append(dict(case_id=f'REPEAT-{i+1:03}',**case,selector_after=obs['bonus'],
            last_after=obs['last_bonus'],timer_after=obs['bonus_timer'],index_before=-1,
            index_after=obs['bonus_index'],palette_rgb='/'.join(map(str,obs['palette'])),
            result='PICKUP' if award else 'BLOCKED',input_offset=i*IN,output_offset=i*OUT,
            dosbox_status='PASS',native_status='UNTESTED'))
    output.mkdir(parents=True,exist_ok=True)
    write_csv(output/'isolated.csv',result)
    print(len(result),Counter(r['result'] for r in result),digest(trace))
    return trace


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('output',type=lambda x:Path(x).resolve())
    p.add_argument('--record',nargs=2,type=lambda x:Path(x).resolve(),metavar=('GAME','DOSBOX'))
    args = p.parse_args()
    records = list(generate())
    source = b''.join(b for _,b in records)
    folder = HERE/'batches'
    if args.record:
        args.game,args.dosbox = args.record
        execute(args,*prepare(args),'replay',source)
        folder = args.output/'batches'
    trace = audit(folder,records,source,args.output)
    if args.record and (HERE/'batches').exists():
        require(trace==raw(HERE/'batches/replay','OBJTEST.OUT'),'repeat output mismatch')
        print('Matches archived DOS output byte for byte.')


if __name__=='__main__':
    main()
