#!/usr/bin/env python3
"""Replay with the earlier, uninstrumented contact routine. Change only car+0x13c."""
import argparse
import csv
import gzip
from geometry import HERE, Path, grid, inputs, probe, raw, require, struct, write_csv, verify
from capture_pairs import IN, OUT, ORDER, digest
from drive import field
from verify_matrix import check_log

STRIDE = probe.OUTPUT_BYTES


def fixtures():
    source = raw(HERE/'live-replay','OBJTEST.IN')
    with (HERE/'drives.csv').open() as f:
        for row in csv.DictReader(f):
            offset = int(row['input_offset'])
            for i,order in enumerate(ORDER):
                data = bytearray(source[offset+i*IN:offset+(i+1)*IN])
                yield row, order, 'original', bytes(data)
                if row['eligible']=='AB':
                    for value in (0,1,209):
                        struct.pack_into('<i',data,IN-probe.CAR_SIZE+0x13c,value)
                        yield row, order, str(value), bytes(data)


def collect(output,game,dosbox,src):
    dest = output/'raw'
    dest.mkdir(parents=True)
    road = game/'WorldRal/ROAD.EXE'
    require(digest(road.read_bytes())==probe.ROAD_SHA256,'wrong release')
    binary,edits = probe.build_fixture(road,output)
    setup,_ = probe.build([probe.TESTS/'road_replay_probe.c'])
    status = probe.run_case(game,dosbox,output/'trial',binary,setup,inputs()[2],False,
                            fixture_files=(('OBJTEST.IN',src),))
    trace = (output/'trial/OBJTEST.OUT').read_bytes()
    for name,blob in [('OBJTEST.IN',src),('OBJTEST.OUT',trace),('dosbox.log',(output/'trial/dosbox.log').read_bytes())]:
        (dest/(name+'.gz')).write_bytes(gzip.compress(blob,mtime=0))
    grid.track.write_json(dest/'report.json',dict(status=status,input_sha256=digest(src),
                          output_sha256=digest(trace),patch=edits))
    return dest


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=lambda p:Path(p).resolve())
    parser.add_argument('--record',nargs=2,type=lambda p:Path(p).resolve(),metavar=('GAME','DOSBOX'))
    args=parser.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    cases=list(fixtures())
    source=b''.join(item[-1] for item in cases)
    reference=raw(HERE/'live-replay','OBJTEST.OUT')
    dest=collect(args.output,*args.record,source) if args.record else HERE/'surface-control'
    check_log(dest)
    report=verify.read_json(dest/'report.json')
    status=report['status']
    trace=raw(dest,'OBJTEST.OUT')
    require(status['road_sha256']=='f7d01f16d0f1d09d9756ed38105c0a61a6cbd409c9bda2ceb6d37db045579bf3'
            and status['dosbox_exit']==status['dos_child_exit']==0 and not status['illegal_access']
            and source==raw(dest,'OBJTEST.IN') and digest(source)==report['input_sha256']
            and digest(trace)==report['output_sha256'] and len(trace)==len(cases)*STRIDE,'control report')
    comparisons=[]
    for i,(row,order,mode,blob) in enumerate(cases):
        result=trace[i*STRIDE:(i+1)*STRIDE]
        before=blob[-probe.CAR_SIZE:]
        after=result[-probe.CAR_SIZE:]
        if mode=='original':
            at=int(row['output_offset'])+ORDER.index(order)*OUT
            require(reference[at:at+STRIDE]==result,(row['trial'],order,'observer changed result'))
        else:
            bits = (0x220000 if order[0]=='A' else 0x80000) if mode=='0' else 0
            require(field(before,'flags') ^ field(after,'flags') == bits and
                    field(after,'effect') == (0x30 if mode=='0' else 0xffff),
                    (row['trial'], order, mode, 'unexpected surface response'))
            comparisons.append(dict(trial=row['trial'],order=order,surface_state=mode,
                                    flags_before=hex(field(before,'flags')),flags_after=hex(field(after,'flags')),
                                    changed_bits=hex(field(before,'flags')^field(after,'flags')),
                                    effect=hex(field(after,'effect')),pan=field(after,'pan'),
                                    input_offset=i*IN,output_offset=i*STRIDE))
    write_csv(args.output/'surface.csv',comparisons)
    print(len(cases)-len(comparisons),'stock records match,',len(comparisons),'surface controls')


if __name__=='__main__':
    main()
