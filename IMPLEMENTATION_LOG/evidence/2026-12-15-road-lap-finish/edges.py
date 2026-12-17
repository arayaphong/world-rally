"""Reference fixtures for boundary conditions inside the DOS lap, ranking and result routines."""
from run import HERE, grid, inputs, digest, require, HASHES, gzip, argparse, Path
import check_road_lap_dosbox as lap
import check_road_result_dosbox as result
from check_road_le_checkpoints import run_case
import csv


def limit(n, option):
    if n == "00":
        return 4 if option else 3
    if n == "01" or (n=="10" and option):
        return 4
    return 5


def boundaries():
    yield from lap.CASES
    tracks, _, _ = inputs()
    for n, track in sorted(tracks.items()):
        length = len(track)*64
        for option in (0,1):
            final = limit(n,option)
            for initial in range(final+1):
                for offset in (-1,0,1):
                    for player in (0,1):
                        crossing = offset>=0
                        current = initial+int(crossing)
                        running = 0<current<=final
                        place = (initial+player+option+offset)%8
                        order = list(range(1,8))
                        order.insert(place,0)
                        best = [0,14,15,17][(initial+player+offset+option)%4]
                        improved = crossing and initial>0 and (best==0 or best>15)
                        sound = lap.SOUND if player and crossing and initial not in (0,final) else {"effect":0xbeef}
                        delta = 3
                        expected = dict(distance=offset if crossing else length-1,lap=current,
                            total=100+delta*running,ticks=(0 if crossing else 15)+delta*running,
                            best=15 if improved else best,best_notice=350 if improved and player else 0x111,
                            final_notice=140 if player and crossing and current==final else 0x222,
                            finish=place if current>final else -1,bonus=0xffffffff if crossing else 0x1234,
                            fraction=0x80000000,**sound)
                        case = f"LEVEL{n}-opt{option}-lap{initial}-{offset:+d}-"+("player" if player else "AI")
                        yield lap.lap(case, expected,flags=2*player,delta=delta,track_bytes=len(track)*14,limit=final,
                                      distance=length+offset,lap=initial,best=best,ranking=tuple((j,-1) for j in order))


    # again/32 slot 1 crossed the line four more times after its result latched.
    for offset in (-1,0,1):
        for player in (0,1):
            crossing=offset>=0
            expected=dict(distance=offset if crossing else 15999,lap=6+crossing,total=12761,ticks=0,
                          best=0 if crossing else 2159,finish=0,best_notice=350 if crossing and player else 0x111,
                          final_notice=0x222)
            yield lap.lap(f"LEVEL32-after-finish-{offset:+d}-"+("player" if player else "AI"),
                          expected,flags=2*player,delta=3,track_bytes=250*14,limit=5,distance=16000+offset,
                          lap=6,finish=0,total=12761,ticks=0,best=2159)


def writers():
    yield from result.CASES
    tracks,_,_ = inputs()
    for n in sorted(tracks):
        for rank in range(8):
            order = list(range(1,8))
            order.insert(rank,0)
            ranks = tuple(order.index(i) for i in range(8))
            course = ~(256*int(n[0])+int(n[1])) & 0xffffffff
            yield result.scenario(f"LEVEL{n}-place{rank+1}",ranks=ranks,order=tuple(order),course=course,
                                  times={slot:11000+17*ranks[slot] for slot in range(8)},options=rank%2)


def pack(kind):
    if kind=="lap":
        cases = list(boundaries())
        return cases,b"".join(lap.fixture(header,order,cars) for _,header,order,cars,_ in cases)
    cases = list(writers())
    return cases,b"".join(item[1] for item in cases)


def compare(kind, cases, data):
    size = lap.RECORD_SIZE if kind=="lap" else result.OUTPUT_SIZE
    require(len(data)==len(cases)*size,(kind,len(data),size*len(cases)))
    rows = []
    for i,case in enumerate(cases):
        chunk = data[i*size:(i+1)*size]
        if kind=="lap":
            seen = lap.snapshot(chunk)
            diff = {k:(v,seen[k]) for k,v in case[-1].items() if seen[k]!=v}
            require(not diff,(case[0],diff))
            _,flags,delta,width,final,status = case[1]
            car = case[3][0]
            fields = [width//14*64,final,flags,delta,status,car.get("distance"),car.get("lap",0),
                      *[seen[k] for k in ("distance","lap","total","ticks","best","finish","effect",
                                         "final_notice","best_notice","hud")]]
        else:
            require(chunk==case[2],(case[0],next((j for j,(a,b) in enumerate(zip(chunk,case[2])) if a!=b),None)))
            seen=result.snapshot(chunk)
            fields=[seen["transition"],seen["hud_rank"]]
        rows.append([case[0],i*size,*fields,digest(chunk),"PASS","UNTESTED"])
    return rows


def table(kind, rows, path):
    fields = ("length limit flags delta status in_distance in_lap distance lap total ticks best rank0 sound "
              "final_notice best_notice hud0") if kind=="lap" else "transition hud0"
    with path.open("w") as stream:
        writer=csv.writer(stream,lineterminator="\n")
        writer.writerow(("case offset "+fields+" sha256 dosbox native").split())
        writer.writerows(rows)


def main():
    parser=argparse.ArgumentParser()
    for k in ("game","dosbox","output"):
        parser.add_argument(k,type=lambda s:Path(s).resolve())
    args=parser.parse_args()
    road=args.game/"WorldRal/ROAD.EXE"
    require(digest(road.read_bytes())==HASHES["ROAD.EXE"],road)
    _,_,state=inputs()
    launcher,_=grid.live.build([grid.live.TESTS/"road_replay_probe.c"])
    for kind,module,key in [("lap",lap,"LAPTEST"),("writer",result,"RESULT")]:
        out=args.output/kind
        out.mkdir(parents=True)
        binary,patch=module.build_fixture(road,out)
        cases,batch=pack(kind)
        work=out/"dosbox"
        run=run_case(args.game,args.dosbox,work,binary,launcher,state,False,fixture_files=((key+".IN",batch),))
        save=args.output/"fixtures"/kind
        save.mkdir(parents=True)
        hashes={}
        for file in (key+".IN",key+".OUT","STATE.BIN","dosbox.log"):
            if (work/file).is_file():
                data=(work/file).read_bytes()
                hashes[file]=digest(data)
                (save/(file+".gz")).write_bytes(gzip.compress(data,mtime=0))
        grid.track.write_json(save/"report.json",dict(reference=HASHES["ROAD.EXE"],binary=digest(binary),
              patch=patch,run=run,sha256=hashes,count=len(cases)))
        require(run["dosbox_exit"]==run["dos_child_exit"]==0 and not run["illegal_access"],run)
        rows=compare(kind,cases,(work/(key+".OUT")).read_bytes())
        table(kind,rows,save/"cases.csv")
        print(kind,len(cases),"PASS",flush=True)


if __name__=="__main__":
    main()
