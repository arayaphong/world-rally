#!/usr/bin/env python3
"""Replay a complete A/B/AB/BA quartet from its catalog ID, including raw byte comparison."""
import argparse
import csv
import gzip
from geometry import HERE, MATRIX, Path, inventory, require, probe
from capture_pairs import IN, OUT, ORDER, prepare, execute, generate
from verify_pairs import load_quartet, read_block
from geometry import verify
from drive import field


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'dosbox', 'output'):
        parser.add_argument(name, type=lambda v: Path(v).resolve())
    parser.add_argument('case_id', help='e.g. LEVEL22-00141')
    args = parser.parse_args()
    groups = inventory(MATRIX/'grids')
    level, _, suffix = args.case_id.partition('-')
    if level[5:] not in groups or level[:5]!='LEVEL' or not suffix.isdecimal():
        parser.error('expected LEVELxx-nnnnn')
    with gzip.open(HERE/'catalog'/(level+'.csv.gz'), 'rt') as f:
        row = next((r for r in csv.DictReader(f) if r['case_id']==args.case_id), None)
    if row is None:
        parser.error('unknown case ID')
    _, a, b, bounds, pos, blob = next(it for it in generate(groups[level[5:]]) if it[0]==int(suffix))
    folder = HERE/'batches'
    source, trace, _ = read_block(folder/row['batch'], verify.read_json(folder/'probe-binary.json'))
    i, j = int(row['input_offset']), int(row['output_offset'])
    require(source[i:i+4*IN]==blob, 'input mismatch')
    result = execute(args, *prepare(args), args.case_id, blob)
    require(result==trace[j:j+4*OUT], 'output mismatch')
    load_quartet(result, 0, a, b, args.case_id)
    print(args.case_id, a.key, b.key, bounds, pos)
    for k, name in enumerate(ORDER):
        car = result[(k+1)*OUT-4-probe.CAR_SIZE:(k+1)*OUT-4]
        print(name, hex(field(car,'flags')), hex(field(car,'effect')), field(car,'bonus'))
    print('Four cases match byte for byte.')


if __name__=='__main__':
    main()
