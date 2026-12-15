"""Replay all eight DOS cars and compare turn correction with a zeroed curve table."""
from common import (HERE,grid,inputs,verify,pair,new_cli,digest,require,gzip,struct,pairs,PIN,POUT)
from concurrent.futures import ThreadPoolExecutor

RECORDED=HERE/'recorded'


def clean_runs():
    for file in sorted(RECORDED.glob('*/*/report.json')):
        report=verify.read_json(file)
        if report['valid']:
            yield file.parent,report


def cases(tracks):
    for i,(name,header,curve,cars,checks,scratch,impact) in enumerate(pair.CASES):
        yield 'legacy',name,'',pair.fixture(header,curve,cars),None
    for n,track in tracks.items():
        for ai in range(1,8):
            for direction in (1,-1):
                for tag,delta,x,h,curve,shield,prior in [
                    ('edge',19,82,46,0,0,0),('beyond_d',20,82,46,0,0,0),
                    ('beyond_x',19,83,46,0,0,0),('beyond_h',19,82,47,0,0,0),
                    ('correct_in',19,83,46,-1,0,0),('correct_out',19,82,46,1,0,0),
                    ('ai_shield',19,82,46,0,1,0),('human_shield',19,82,46,0,2,0),
                    ('both_shield',19,82,46,0,3,0),('ai_recover',19,82,46,0,0,1),
                    ('human_recover',19,82,46,0,0,2),('tie',0,0,0,0,0,0)]:
                    length=len(track)*64
                    d=length-9 if direction==1 else 9
                    gap=direction*delta
                    a=dict(pair.CAR_A,flags=3,distance=d,contact_timer=int(bool(shield&2)),
                           previous_flags=pair.RECOVER if prior&2 else 0)
                    b=dict(pair.CAR_B,distance=(d+gap)%length,lateral=direction*x,height=direction*h<<16,
                           contact_timer=shield&1,previous_flags=pair.RECOVER if prior&1 else 0)
                    header=(len(track),100,200,*pair.IMPACT_INITIAL,*pair.PAIR_INITIAL)
                    yield 'seam',tag,f'{n}/{ai}/{direction}',pair.fixture(
                        header,{gap:direction*curve},{0:a,ai:b}),None
    for folder,report in clean_runs():
        path=folder.parent.name+'/'+folder.name
        for f,blob,expected in pairs(folder):
            yield 'grid',path,str(f),blob,expected
            if any(c['flags']&0x4000 for c in pair.snapshot(expected)['cars']):
                yield 'zero_curve',path,str(f),blob[:40]+bytes(78)+blob[118:],None
                a,b=(118,118+7*pair.CAR_SIZE)
                gap=struct.unpack_from('<i',blob,b+0x24)[0]-struct.unpack_from('<i',blob,a+0x24)[0]
                dx=struct.unpack_from('<i',blob,b+0x44)[0]-struct.unpack_from('<i',blob,a+0x44)[0]
                require(abs(gap)<20,(path,f,gap))
                for target in (-83,-82,82,83):
                    changed=bytearray(blob)
                    struct.pack_into('<h',changed,40+2*(19+gap),target-dx)
                    yield 'curve'+str(target),path,str(f),bytes(changed),None


def batches(tracks):
    groups={}
    for row in cases(tracks):
        groups.setdefault(row[0],[]).append(row)
    for kind,rows in groups.items():
        for i in range(0,len(rows),1400):
            yield f'{kind}-{i//1400}',rows[i:i+1400]


def capture(args,stream=None):
    args.output.mkdir(parents=True)
    archive=args.output/'batches'
    archive.mkdir()
    src=args.game/'WorldRal/ROAD.EXE'
    require(digest(src.read_bytes())==pair.ROAD_SHA256,'ROAD source')
    binary,patch=pair.build_fixture(src,args.output)
    setup,_=pair.build([pair.TESTS/'road_replay_probe.c'])
    tracks,_,state=inputs()
    patch.update(reference_sha256=pair.ROAD_SHA256,experiment_sha256=digest(binary),handoff_sha256=digest(state),
                 source_sha256=digest((pair.TESTS/'road_car_contact_probe.S').read_bytes()))
    grid.track.write_json(archive/'probe-binary.json',patch)

    def run(item):
        name,chunk=item
        work=args.output/name
        data=b''.join(row[3] for row in chunk)
        status=pair.run_case(args.game,args.dosbox,work,binary,setup,state,False,fixture_files=(('CARPAIR.IN',data),))
        dest=archive/name
        dest.mkdir()
        trace=(work/'CARPAIR.OUT').read_bytes()
        for file,blob in [('CARPAIR.IN',data),('CARPAIR.OUT',trace),('dosbox.log',(work/'dosbox.log').read_bytes())]:
            (dest/(file+'.gz')).write_bytes(gzip.compress(blob,mtime=0))
        report=dict(status=status,cases=len(chunk),input_sha256=digest(data),output_sha256=digest(trace))
        grid.track.write_json(dest/'report.json',report)
        require(status['dos_child_exit']==status['dosbox_exit']==0 and not status['illegal_access'] and
                len(trace)==len(chunk)*POUT and len(data)==len(chunk)*PIN,name)
        mismatches=[]
        for i,(_,ref,frame,_,expected) in enumerate(chunk):
            out=trace[i*POUT:(i+1)*POUT]
            if expected and expected!=out:
                mismatches.append((ref,frame,[j for j,(a,b) in enumerate(zip(expected,out)) if a!=b][:8]))
        print(name,len(chunk),'replay differences',len(mismatches),mismatches[:2],flush=True)
        return not mismatches

    with ThreadPoolExecutor(5) as pool:
        require(all(list(pool.map(run,batches(tracks) if stream is None else stream))),'replay mismatch')


if __name__=='__main__':
    capture(new_cli(__doc__).parse_args())
