"""Replay each complete pre-update pool through the original DOS moving-object routine."""
from trace_life import HERE,unpack,grid,require,inputs,verify,struct,digest,raw
from capture_life import new_cli,gzip,ThreadPoolExecutor,build
import check_road_moving_dosbox as m


def fixtures(folder,tracks,handoff):
    n=folder.name[:2]
    state=bytearray(handoff)
    struct.pack_into('<I',state,0xc7,~(int(n[0])*256+int(n[1]))&0xffffffff)
    start,_,_,_,rows=unpack(folder)
    require(start>=0 and all(o.state in (255,0,1,2) for _,_,entries,_ in rows for o in entries),folder)
    data=b''.join(m.INPUT_HEADER.pack(dt,len(tracks[n]),80,40,0,1,0,0,0)+previous[3]
                  for previous,(_,dt,_,_) in zip(rows,rows[1:]))
    return bytes(state),data


def main():
    args=new_cli(__doc__).parse_args()
    tracks,_,handoff=inputs()
    args.output.mkdir(parents=True)
    road=args.game/'WorldRal/ROAD.EXE'
    require(m.digest(road)==m.ROAD_SHA256 and
            road.read_bytes()[0x64334:0x64394]==(HERE/'diagnostics/patterns.bin').read_bytes(),road)
    grid_binary,manifest=build(args)
    require(digest(grid_binary)==manifest['experiment_sha256'] and
            manifest==verify.read_json(HERE/'recorded/player/probe-binary.json'),'grid rebuild')
    print('Verified grid probe',digest(grid_binary),flush=True)
    setup,_=m.build([m.TESTS/'road_replay_probe.c'])
    binary,patch=m.build_fixture(road,args.output)
    require(int(patch['moving_target'],16)==m.ENTRY,patch)
    archive=args.output/'archive'
    archive.mkdir()
    grid.track.write_json(archive/'patch.json',dict(patch=patch,reference=m.ROAD_SHA256,
                          experiment=digest(binary),dosbox=m.digest(args.dosbox),setup=digest(setup)))
    def run(folder):
        state,data=fixtures(folder,tracks,handoff)
        work=args.output/folder.name
        status=m.run_case(args.game,args.dosbox,work,binary,setup,state,False,fixture_files=(('MOVING.IN',data),))
        require(status['road_sha256']==digest(binary) and not status['illegal_access'] and
                status['dosbox_exit']==status['dos_child_exit']==0,(folder,status))
        dest=archive/folder.parent.name/folder.name
        dest.mkdir(parents=True)
        sha={}
        for name in ('MOVING.OUT','dosbox.log','MOVING.IN'):
            blob=(work/name).read_bytes()
            (dest/(name+'.gz')).write_bytes(gzip.compress(blob,mtime=0))
            sha[name]=digest(blob)
        grid.track.write_json(dest/'report.json',dict(status=status,sha=sha,state=digest(state)))
        print(folder.name,len(data)//8224,'updates',flush=True)
    folders=[f.parent for f in sorted((HERE/'recorded').glob('*/*/LIFE.OUT.gz'))
             if struct.unpack_from('<i',raw(f.parent,'LIFE.OUT'))[0]>=0]
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(run,folders))


if __name__=='__main__':
    main()
