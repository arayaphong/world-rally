"""Observe FADE, SPLIT, BIGI and the first START menu in one RALLY process."""
from pathlib import Path
import sys,struct,subprocess,argparse
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-bigi-intro"))
import record
from record import (prof,CFG,grid,play,race,RALLY,START,BIGI,read,events,require,raw,digest)
from unpack_fade import unpack_fade
sys.path.insert(0,str(HERE.parents[2]/"tools/fade-dos-probe"))
import build as mz
FADE="LOGO/FADE.EXE"
SPLIT="LOGO/SPLIT.EXE"
REF={**record.REF,FADE:prof.BOOT[FADE],SPLIT:prof.BOOT[SPLIT]}
LOGO="WorldRal/LOGO/LOGO.DAT"
RAW="wrf/LOGO/SPLIT.RAW"
watch=record.monitor
def monitor(w,assets):
    return watch(w,assets+[LOGO,RAW])
record.monitor=monitor

PREFIX="-w 4 -p 0.25 enter "
BUTTONS={"enter":28,"space":57,"esc":1,"a":30,"right":77}
AUTO={"cold":"","micro":"-w 3 enter","team":"-w 7 esc","prime":"-w 4 enter",
      **{"split-"+button:PREFIX+", "*15+button for button in BUTTONS},
      "after":PREFIX+", "*26+"space","both":PREFIX+", "*15+"esc "+", "*10+"space"}
CONTROL=["control-"+x for x in ("cold","micro","team","split-esc","after","both")]
INJECT={f"at{n}":(n,28) for n in (1,2,31,62,63,64,125,209,210,211)}
INJECT["release"]=(31,0x81)
CASES=[*AUTO,*CONTROL,*INJECT]
def schedule(k):
    cmd=AUTO.get(k.removeprefix("control-"),AUTO["prime"])
    return (("autotype "+cmd+"\r\n").encode() if cmd else b"")+play.BATCH

def fade(src,out):
    original=unpack_fade(src)
    require(digest(original)==mz.SOURCE_SHA,"FADE MZ")
    code,_=race.assemble(HERE/"fade.S","fade",out,0,{})
    mz.PAYLOAD_CAPACITY=2048
    require(len(code)<=2048,"FADE prefix")
    data=mz.patch_executable(original,code)
    pos=0x240+2048
    data[pos+0x26d:pos+0x272]=original[0x4ad:0x4b2]
    before=data[pos+0x240:pos+0x246]
    require(before.hex()=="83c408ff46f6","palette return")
    data[pos+0x240:pos+0x246]=bytes.fromhex("ea0000000090")
    struct.pack_into("<H",data,0x23c,0x243)
    return bytes(data),dict(unpacked=mz.SOURCE_SHA,offset=hex(pos+0x240),before=before.hex(),
                            after="ea0000000090",prefix=2048,payload=digest(code),relocation="0243:0080")

def split(src,out,k):
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    at,scan=INJECT.get(k,(0,0))
    body=(f".equ AT,{at}\n.equ SCAN,{scan}\n"+
          lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/"split.S").read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155","0x7d0")+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    f=out/"split.S"
    f.write_text(body)
    layout=race.load_le(src)
    require(layout.file_backed_bytes==len(layout.image),k)
    code,labels=race.assemble(f,"split",out,len(layout.image),{})
    off=layout.data_file_offset+0x239c2
    patch=race.branch(b"\xe8",off,len(src)+labels["sample"])
    data,changes=race.patch_road(src,layout,[(off,"e4600fbae007",patch+"90")])
    binary,extra=race.append_payload(data,code)
    return binary,dict(hooks=changes,append=extra)

def build(root,key):
    out=root/"builds"/key
    out.mkdir(parents=True)
    bins,manifest={},{}
    for name in REF:
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=record.parent(src,out)
        elif key in CONTROL:binary,patch=src,{}
        elif name==START:binary,patch=play.le(src,out,START,0)
        elif name==BIGI:binary,patch=record.observe(src,out,"logo")
        elif name==FADE:binary,patch=fade(src,out)
        elif name==SPLIT:binary,patch=split(src,out,key)
        bins[name]=binary
        manifest[name]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    return bins

def run(a,key):
    bins=build(a.root,key)
    batch=schedule(key)
    for attempt in range(3):
        ok,chain=record.launch(a.root,a.dosbox,key,bins,prof.profile(a.root,"0"),batch,a.timeout,a.ram)
        if ok or attempt==2:break
        folder=a.root/"recorded"/key
        if not read(folder/"report.json")["illegal"]:break
        keep=a.root/"diagnostics"/(key+"-"+str(attempt+1))
        keep.parent.mkdir(exist_ok=True)
        folder.rename(keep)
        print("Retained memory warning at",keep,flush=True)
    print(key,[x[:4] for x in chain],flush=True)
    route=[x[4] for x in chain if not x[0]]
    require(ok and route==[*prof.BOOT,START],key)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda x:Path(x).resolve())
    parser.add_argument("dosbox",type=lambda x:Path(x).resolve())
    parser.add_argument("cases",nargs="+")
    parser.add_argument("--jobs",type=int,default=4)
    parser.add_argument("--timeout",type=int,default=280)
    parser.add_argument("--ram",type=int,default=64)
    a=parser.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    if a.cases==["all"]:a.cases=CASES
    with ThreadPoolExecutor(a.jobs) as pool:
        results=[pool.submit(run,a,k) for k in a.cases]
        for r in results:r.result()

if __name__=="__main__":main()
