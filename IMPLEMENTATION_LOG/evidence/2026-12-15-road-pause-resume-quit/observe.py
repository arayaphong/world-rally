"""Collect DOSBox pause, continue, lose and quit checkpoints on an isolated DOS WAV copy."""
import argparse
import gzip
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-15-road-lap-finish"))
import run as race
from run import require, digest, grid, inputs
START="START/START.EXE"
HASHES={**race.HASHES,START:"3b2648f67274d6ae5d551869c3db0b2a5ae24877bf7d4f56e449c4939acea52a"}
HOOKS=[(0x64664,"e8eb4effff","menu"),(0x64696,"e83dbafeff","drive"),
       (0x6472b,"e80bf0fbff","present"),(0x59583,"e895b1fcff","result")]
TARGETS=dict(begin_frame=0x59554,cars=0x500d8,flip=0x2373b,writer=0x2471d)
ESC,UP,DOWN,ENTER,USE=1,2,4,8,16


def plan(case):
    commands=bytearray(1024)
    def key(t,code,duration=1):
        for j in range(t,t+duration):
            commands[2*j]|=code
    def photo(t,label):
        commands[2*t+1]=ord(label)
    def quit_at(t):
        key(t,UP,3)
        photo(t+4,"Q")
        key(t+7,ENTER,4)
    def pause(t):
        key(t,ESC)
        photo(t+3,"D" if t>50 else "P")
    def resume(t):
        key(t,ENTER,5)
        photo(t+10,"R")
    threshold={"early":-1,"minus69":-69,"minus70":-70,"minus71":-71,"pickup":120}.get(case,60)
    item={"boost":2,"shield":5,"held":2,"queued":-2}.get(case,-1)
    if case in ("boost","shield"):
        key(0,USE)
    if case=="held":
        key(10,USE,5)
        key(64,USE)
    if threshold>=0:
        photo(2,"B")
    if case=="minus69":
        key(0,ESC)
        photo(3,"N")
        pause(8)
        quit_at(18)
    elif case in ("early","minus70","minus71"):
        pause(0)
        quit_at(12)
    elif case=="quit":
        pause(4)
        quit_at(18)
    elif case=="lose":
        pause(4)
        key(12,DOWN)
        photo(16,"L")
        key(20,ENTER,5)
        key(30,ESC,3)
        photo(37,"F")
    elif case=="bounce":
        pause(4)
        key(14,ENTER)
        key(15,ESC,3)
        photo(19,"S")
        resume(24)
        pause(56)
        quit_at(68)
    elif case=="navigation":
        pause(4)
        key(9,UP,5)
        photo(13,"U")
        key(15,DOWN,3)
        key(19,DOWN)
        photo(22,"L")
        key(24,DOWN)
        key(29,DOWN)
        key(35,UP|DOWN,2)
        key(40,DOWN)
        key(45,ESC,3)
        resume(50)
        pause(72)
        quit_at(83)
    elif case=="twice":
        pause(4)
        resume(18)
        key(36,ESC|ENTER)
        photo(40,"S")
        key(46,ENTER,3)
        photo(55,"T")
        pause(68)
        quit_at(78)
    elif case=="visual":
        pause(4)
        # Time labels use single-letter DOS file stems. P at 7 is retained.
        for tick,label in zip((4,5,6,8,9,10,11,12,13,14,15,20,26,32,40,48,64,80,100,140),
                              "ACEFGIJKMNOTVWXYZ123",strict=True):
            photo(tick,label)
        photo(160,"H")
        resume(175)
        pause(200)
        quit_at(212)
    elif case=="long":
        pause(4)
        photo(160,"H")
        resume(300)
        pause(325)
        quit_at(335)
    else:
        pause(4)
        photo(31,"H")
        resume(50)
        photo(70,"A")
        pause(77)
        quit_at(86)
    return struct.pack("<ii",threshold,item)+commands


CASES="continue visual long twice navigation quit lose boost shield held pickup queued bounce early minus69 minus70 minus71".split()


def instrument(src,folder,name,road_source=None,road_calls=()):
    start=name=="START"
    live=(grid.live.HERE/"live_bonus_probe.S").read_text()
    macro=live[live.index(".macro base"):live.index(".macro emit")]
    io=live[live.index(".Lopen_output:"):live.index(".balign 4\nmode:")]
    picture=live[live.index(".Lpicture:"):live.index(".Lread_options:")]
    if start:
        picture=picture.replace("0x155","0x85d")
    source=folder/(name+".S")
    body=(HERE/("start.S" if start else "pause.S")).read_text()
    if not start and road_source is not None:
        body=road_source(body)
    source.write_text(macro+body+picture+io+
                      "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    layout=race.load_le(src)
    targets={"original_frame":0x24c38} if start else TARGETS
    hooks=[(0x4fe70,"e9c34dfdff","shown")] if start else HOOKS
    if not start and road_calls:
        hooks=hooks+[entry[:3] for entry in road_calls]
        targets={**targets,**{entry[3]:entry[4] for entry in road_calls}}
    code,labels=race.assemble(source,name,folder,layout.file_backed_bytes,targets)
    edits=[]
    for pos,before,hook in hooks:
        at=layout.data_file_offset+pos
        after=race.branch(bytes.fromhex(before[:2]),at,len(src)+labels[hook])
        edits.append((at,before,after))
    patched,changes=race.patch_road(src,layout,edits)
    binary,extra=race.append_payload(patched,code)
    shift=race.load_le(binary).data_file_offset-layout.data_file_offset
    for edit in changes:
        edit["output_file_offset"]=hex(int(edit["file_offset"],16)+shift)
    return binary,dict(hooks=changes,append=extra)


def build(game,folder,road_source=None,road_calls=()):
    manifest={}
    binaries={}
    for key,expected in HASHES.items():
        src=(game/"WorldRal"/key).read_bytes()
        require(digest(src)==expected,key)
        if key=="RALLY.EXE":
            binary,details=race.rally(src,folder)
            # Stop the observer after two child statuses on the path back to START.
            symbol=subprocess.check_output(["nm","--defined-only",folder/"rally.o"],text=True)
            offset=int(next(line.split()[0] for line in symbol.splitlines() if line.endswith(" index")),16)
            old=b"\x83\x3e"+struct.pack("<H",len(src)-512+offset)+b"\x09"
            at=binary.index(old,len(src))+4
            quit_binary=binary[:at]+b"\x06"+binary[at+1:]
            binaries["quit"]=quit_binary
            manifest["quit"]=dict(experiment=digest(quit_binary),file=hex(at),before="09",after="06",
                                   append=digest(quit_binary[len(src):]))
        elif key in (START,"ROAD.EXE"):
            binary,details=instrument(src,folder,Path(key).stem,road_source,road_calls)
        else:
            binary,details=race.le_binary(src,folder,Path(key).stem,0,0,screen=True)
        binaries[key]=binary
        manifest[key]=dict(reference=expected,experiment=digest(binary),patch=details)
    return binaries,manifest


def simulate(args,binaries,state,n,case,cycles,program=None,audio_setup=None):
    work=args.output/(n+"-"+case)
    work.mkdir()
    subprocess.run(["cp","-a","--reflink=auto",args.game/"WorldRal",args.game/"wrf",work],check=True)
    for key in HASHES:
        dest=work/"WorldRal"/key
        dest.unlink()
        dest.write_bytes(binaries["quit" if key=="RALLY.EXE" and case!="lose" else key])
    state=bytearray(state)
    struct.pack_into("<I",state,0xc7,~(int(n[0])*256+int(n[1]))&0xffffffff)
    (work/"STATE.BIN").write_bytes(state)
    (work/"PLAN.BIN").write_bytes(plan(case) if program is None else program)
    (work/"CHECK.BAT").write_bytes(b"@cd \\WorldRal\r\n"+race.status_batch("RALLY.EXE"))
    settings=[{"cpu_cycles_protected":f"cpu_cycles_protected={cycles}","memsize":"memsize=32"}.get(
             setting.split("=")[0],setting) for setting in race.SOUND_CONFIG]
    cmd=[args.dosbox,"--noprimaryconf","--nolocalconf"]
    for setting in settings:
        cmd+=["--set",setting]
    cmd+=["-c","mount c .","-c","c:"]
    if audio_setup:
        audio_setup(work,case)
        cmd+=["--set",f"capture_dir={work/'capture'}","-c","config -avistart"]
    cmd+=["-c","call check.bat"]
    if audio_setup:
        cmd+=["-c","config -avistop"]
    cmd+=["-c","exit"]
    with (work/"dosbox.log").open("w") as log:
        try:
            status=subprocess.run(cmd,cwd=work,stdout=log,stderr=subprocess.STDOUT,timeout=args.timeout,
                  env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy")).returncode
        except subprocess.TimeoutExpired:
            status=None
    folder=args.output/"recorded"/work.name
    folder.mkdir()
    names="STATE.BIN PLAN.BIN PRIOR.BIN PAUSE.OUT ROAD.OUT RALLY.OUT STAGES.OUT STATUS.TXT GUEST.LOG dosbox.log".split()
    names+=("HISORT.IN HISORT.OUT AFTER.OUT GOV.IN GOV.VGA".split() if case=="lose" else ["START.VGA"])
    hashes={}
    if audio_setup:
        names+=["SOUND.OUT","SOURCES.JSN"]
    photos=sorted(work.glob("*.VGA"))
    for file in sorted(set(names+[f.name for f in photos])):
        if (work/file).is_file():
            data=(work/file).read_bytes()
            hashes[file]=digest(data)
            (folder/(file+".gz")).write_bytes(gzip.compress(data,mtime=0))
    log=(work/"dosbox.log").read_bytes()
    illegal=b"Illegal read" in log or b"Illegal write" in log
    missing=sorted(set(names)-hashes.keys())
    ok=status==0 and not illegal and not missing and (work/"STATUS.TXT").read_text().strip()=="0"
    frames=grid.live.save_frames(work,folder,[x.stem for x in photos if x.stat().st_size==64768])
    grid.track.write_json(folder/"report.json",dict(course=n,case=case,settings=settings,cycles=cycles,
                          status=status,illegal=illegal,missing=missing,complete=ok,sha256=hashes,frames=frames))
    print(work.name,status,illegal,missing,list(frames),flush=True)
    return ok


def all_pairs(tracks):
    return ({("00",c) for c in CASES}|{(n,c) for n in tracks for c in ("continue","lose")}
            |{(n,"visual") for n in ("11","31","32")})


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for key in ("game","dosbox","output"):
        parser.add_argument(key,type=lambda s:Path(s).resolve())
    parser.add_argument("--courses",nargs="+",default=["00"])
    parser.add_argument("--cases",nargs="+",choices=CASES,default=CASES)
    parser.add_argument("--cycles",type=int,default=41000)
    parser.add_argument("--all",action="store_true",help="use the complete course/case list with reference cycles")
    parser.add_argument("--jobs",type=int,default=6)
    parser.add_argument("--timeout",type=int,default=85)
    args=parser.parse_args()
    tracks,_,state=inputs()
    require(set(args.courses)<=tracks.keys(),"unknown course")
    args.output.mkdir(parents=True)
    binaries,manifest=build(args.game,args.output)
    archive=args.output/"recorded"
    archive.mkdir()
    grid.track.write_json(archive/"patch.json",manifest)
    tasks=[(n,c,args.cycles) for n in args.courses for c in args.cases]
    if args.all:
        retries={("03","continue"),("21","lose")}
        tasks=[(n,c,45500 if (n,c) in retries else 41000) for n,c in sorted(all_pairs(tracks))]
    with ThreadPoolExecutor(args.jobs) as pool:
        results=list(pool.map(lambda x:simulate(args,binaries,state,*x),tasks))
    if not all(results):
        raise SystemExit("incomplete captures")


if __name__=="__main__":
    main()
