#!/usr/bin/env python3
"""Run one A, B, AB, BA quartet per overlapping pair of fixed boxes under DOSBox."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from itertools import islice
import struct
import subprocess

from geometry import HERE, MATRIX, Path, grid, inventory, pairs, probe, inputs, require

LIMIT = 600
IN = len(probe.fixture())
OUT = probe.OUTPUT_BYTES + 4
ORDER = ('A','B','AB','BA')


def digest(data):
    return sha256(data).hexdigest()


def build(road, folder):
    src = road.read_bytes()
    require(digest(src) == probe.ROAD_SHA256, "expected WAV build")
    layout = probe.load_le(src)
    pad = -layout.file_backed_bytes % 4
    path = folder / "pair.S"
    asm = (probe.TESTS / "road_object_contact_probe.S").read_text()
    edits = [
        ("    call object_contact_entry", """    copy_to (SPECIAL_DESCRIPTOR + 36), (normal + 108), 36
    mov dword ptr [edi + pair_first], 0xffff
    call object_contact_entry"""),
        ("    jmp .Lnext", """    lea edx, [edi + pair_first]
    mov ecx, 4
    call .Lwrite
    jmp .Lnext"""),
        ("buffer_end:", "buffer_end:\n" + (HERE / 'pair_hit.S').read_text())]
    for old, new in edits:
        require(asm.count(old)==1, old)
        asm = asm.replace(old, new)
    path.write_text(asm)
    code, symbols = probe.assemble(path.resolve(), 'pair', folder, layout.file_backed_bytes + pad,
        {"object_contact_entry": probe.ENTRY, "object_contact_shutdown": probe.SHUTDOWN})
    hooks = []
    for site, before, label in [(probe.SCENE_CALL,'e8a67bfeff','object_contact_probe'),grid.FIXED_HOOK[:2]+('pair_hit',)]:
        off = layout.data_file_offset + site
        dest = len(src) + pad + symbols[label]
        hooks.append((off, before, probe.branch(b'\xe8',off,dest)+'90'*(len(before)//2-5)))
    patched, changes = probe.patch_road(src, layout, hooks)
    binary, extension = probe.append_payload(patched, bytes(pad) + code)
    shift = probe.load_le(binary).data_file_offset - layout.data_file_offset
    for edit in changes:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, dict(reference_sha256=digest(src), experiment_sha256=digest(binary),
                        hooks=changes, append=extension, source_sha256=digest(path.read_bytes()))


def slot(obj, index):
    return index + (4096 if obj.sprite >= 4096 else 0)


def quartet(a, b, pos, **fields):
    d, x, height = pos
    car = dict(flags=1, lateral=x, height=height<<16, distance=64 + d - 64*a.row)
    car.update(fields)
    objects, descriptors = {}, {}
    for i,p in enumerate((a,b)):
        idx = slot(p,i)
        objects['AB'[i]] = (idx,p.side,p.z,p.local)
        descriptors[3 if idx==4097 else idx] = p.descriptor
    return b''.join(probe.fixture(car=car, descriptors=descriptors, heights=a.heights,
                     rows={1:tuple(objects[key] for key in order)}) for order in ORDER)


def generate(group):
    for index,(a,b,bounds) in enumerate(pairs(group)):
        pos = tuple((l+r)//2 for l,r in bounds)
        yield index, a, b, bounds, pos, quartet(a,b,pos)


def chunks(group, limit=None):
    stream = islice(generate(group),limit)
    while chunk := list(islice(stream,LIMIT)):
        yield chunk


def execute(args, binary, setup, state, name, data):
    work = args.output / name
    status = probe.run_case(args.game, args.dosbox, work, binary, setup, state, False,
                            fixture_files=(("OBJTEST.IN", data),))
    dest = args.output / 'batches' / name
    dest.mkdir()
    path = work / "OBJTEST.OUT"
    trace = path.read_bytes() if path.exists() else b''
    for filename, blob in [('OBJTEST.IN',data),('OBJTEST.OUT',trace),('dosbox.log',(work/'dosbox.log').read_bytes())]:
        (dest / (filename+'.gz')).write_bytes(gzip.compress(blob,compresslevel=6,mtime=0))
    report = dict(status=status, cases=len(data)//IN, input_sha256=digest(data),output_sha256=digest(trace))
    grid.track.write_json(dest/'report.json',report)
    require(status["dos_child_exit"]==status["dosbox_exit"]==0 and not status["illegal_access"]
            and status["road_sha256"]==digest(binary) and len(trace)==len(data)//IN*OUT,name)
    return trace


def prepare(args):
    args.output.mkdir(parents=True)
    archive = args.output/'batches'
    archive.mkdir()
    binary, info = build(args.game/'WorldRal/ROAD.EXE',args.output)
    setup, _ = probe.build([probe.TESTS/'road_replay_probe.c'])
    state = inputs()[2]
    info.update(handoff_sha256=digest(state), dosbox=subprocess.check_output(
        [args.dosbox, '--version'],text=True).splitlines()[0], input_bytes=IN,output_bytes=OUT)
    grid.track.write_json(archive/'probe-binary.json',info)
    return binary, setup, state


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ('game','dosbox','output'):
        parser.add_argument(name,type=lambda v:Path(v).resolve())
    parser.add_argument('--jobs',type=int,default=6)
    parser.add_argument('--limit',type=int)
    parser.add_argument('--courses',nargs='+')
    args=parser.parse_args()
    groups=inventory(MATRIX/'grids')
    config=prepare(args)

    def run(num):
        for count,chunk in enumerate(chunks(groups[num],args.limit)):
            name = f"LEVEL{num}-{count:02}"
            trace=execute(args,*config,name,b''.join(row[-1] for row in chunk))
            stats={}
            for i,(_,a,b,*_) in enumerate(chunk):
                for j,expected in enumerate([slot(a,0),slot(b,1),slot(a,0),slot(b,1)]):
                    first,n=struct.unpack_from('<HH',trace,(4*i+j+1)*OUT-4)
                    if (first,n)!=(expected,1):
                        key=(a.group,b.group,ORDER[j],first,n)
                        stats[key]=stats.get(key,0)+1
            print(name,len(chunk),sum(stats.values()),list(stats.items())[:3],flush=True)
    with ThreadPoolExecutor(args.jobs) as pool:
        list(pool.map(run,args.courses or groups.keys()))


if __name__=='__main__':
    main()
