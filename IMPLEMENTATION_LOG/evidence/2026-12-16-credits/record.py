"""Launch the controlled Pro result under DOSBox, through credits and back to START."""
from pathlib import Path
import argparse,sys,struct
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-cup-restart"))
import profiles as prof
from profiles import play,race,grid,raw,read,require,digest,events,CRED,GOV,RALLY,START,watch_assets
ART="wrf/CREDITS/ENDINGF.RAW"
MOD="wrf/SPL/EXTRA.MOD"
SOURCE=prof.HERE/"recorded/save-f"
def monitor(w,assets):
    return watch_assets(w,assets+[ART,MOD]+["wrf/MUSIC/"+x.name for x in sorted((w/"wrf/MUSIC").glob("*.WAV"))])

def build(root,out,mode,counters=False):
    out.mkdir(parents=True)
    bins,manifest={},{}
    for key in (RALLY,GOV,CRED,START):
        src=(root/"game/WorldRal"/key).read_bytes()
        require(digest(src)==play.REF[key],key)
        if key==RALLY:
            binary,patch=play.rally(src,out)
            # Continue the dispatcher after GOV and CREDITS, stop after START's picture.
            pos=len(src)+100
            require(binary[pos:pos+5].hex()=="80fa047405","RALLY stage guard")
            binary=binary[:pos+2]+b"\x07"+binary[pos+3:]
            patch.update(observer_change=dict(file=hex(pos+2),before="04",after="07"),append=digest(binary[len(src):]))
        elif key==CRED:
            binary,patch=(src,{}) if mode.startswith("stock") else instrument(src,out,mode,counters)
        else:
            binary,patch=play.le(src,out,key,0)
        bins[key]=binary
        manifest[key]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
    for key in (ART,MOD):
        manifest[key]=dict(reference=digest((root/"game"/key).read_bytes()))
    grid.track.write_json(out/"patch.json",manifest)
    return bins

def batch_for(key):
    batch=play.BATCH
    if key.endswith(("-7s","-9s")):
        batch=("autotype -w "+key[-2]+" -p 0.25 enter , , , , , , , enter\r\n").encode()+batch
    if key.endswith("-mid"):
        batch=b"autotype -w 7 -p 0.25 , enter , , , , , , , enter\r\n"+batch
    return batch

def run(a,key):
    bins=build(a.root,a.root/"builds"/key,key,a.counters)
    cfg=raw(SOURCE,"BEFORE.CFG")
    state=raw(SOURCE,"GOV.IN")
    batch=batch_for(key)
    ok,chain=prof.launch(a.root,a.dosbox,key,bins,cfg,dict(mode=key),batch,a.cycles,state,
                         52 if key.endswith("-mid") else a.timeout,watch=monitor)
    if key in LIMITED:
        require(len(chain)==4 and chain[3][2]==253,key)
    elif key.endswith("-mid"):
        require(len(chain)==3 and read(a.root/"recorded"/key/"report.json")["status"] is None,key)
    else:
        require(ok and [x[4] for x in chain if not x[0]]==[GOV,CRED,START],key)
        print(key,"BIOS ticks",(chain[3][3]-chain[2][3])%0x1800b0,flush=True)

ROW=struct.Struct("<16I")
# phase, first and last update in that phase, keyboard scan code
CASES={
    "keys-mid":[], "keys-7s":[], "keys-9s":[],
    "idle":[],
    "replay":[],
    "last-scroll":[(0,10656,10656,28)],
    "auto-end":[(2,100,100,57)],
    "esc-both":[(0,99,99,1),(0,100,100,28),(2,100,100,1)],
    "enter":[(0,100,100,28)],
    "space":[(0,100,100,57)],
    "escape":[(0,100,100,1)],
    "right":[(0,100,100,77)],
    "twice":[(0,100,100,28),(2,100,100,28)],
    "held":[(0,100,100,28),(1,1,99,28),(2,1,1,28)],
    "both-space":[(0,100,100,57),(2,100,100,57)],
    "gap":[(0,100,100,28),(1,10,10,57)],
    **{"end-"+str(n):[(0,100,100,28),(2,n,n,28)] for n in (1,32,33,699,700)},
    **{"start-"+str(n):[(0,n,n,28)] for n in (2,16,31,32,45,60,61,62,63,64,65)},
    "start-space61":[(0,61,61,57)],
    "start-space62":[(0,62,62,57)],
    "early":[(0,1,1,57),(2,1,1,57)],
}
LIMITED={"early","start-space61",*("start-"+str(n) for n in (2,16,31,32,45,60,61))}
MAIN=["stock","stock-9s","stock-mid",*(k for k in CASES if k!="keys-7s")]

def instrument(src,out,mode,counters):
    layout=race.load_le(src)
    require(layout.file_backed_bytes==len(layout.image),"LE")
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    actions="".join("    .long "+",".join(map(str,x))+"\n" for x in CASES[mode])
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+(HERE/"credits.S").read_text()+
        actions+"    .long -1\n"+lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155","0xd12")+
        lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
        "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    if counters:
        require(mode in ("start-61","start-62"),mode)
        body=body.replace(".equ SIZE,64",".equ SIZE,72").replace(
            "    stosd\n    mov eax,[ebx+log_handle]",
            "    stosd\n    mov eax,[ebx+0x23a87]\n    stosd\n"
            "    movzx eax,byte ptr [ebx+0x23a8c]\n    stosd\n    mov eax,[ebx+log_handle]")
        require("0x23a8c" in body,"extra fade fields")
    if mode.startswith("start-"):
        body=body.replace("LIMIT,16384","LIMIT,1200")
    f=out/"end.S"
    f.write_text(body)
    code,labels=race.assemble(f,"end",out,layout.file_backed_bytes,dict(flip=0x3033f))
    edits=[]
    for pos,old,label in [(0x3065e,"e8dcfcffff","shown")]:
        off=layout.data_file_offset+pos
        edits.append((off,old,race.branch(b"\xe8",off,len(src)+labels[label])))
    data,changes=race.patch_road(src,layout,edits)
    binary,extra=race.append_payload(data,code)
    for change in changes:
        change["output_file_offset"]=hex(race.load_le(binary).data_file_offset+int(change["object_offset"],16))
    return binary,dict(hooks=changes,append=extra,inputs=CASES[mode])

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("root",type=lambda x:Path(x).resolve())
    parser.add_argument("dosbox",type=lambda x:Path(x).resolve())
    parser.add_argument("cases",nargs="+")
    parser.add_argument("--counters",action="store_true")
    parser.add_argument("--jobs",type=int,default=5)
    parser.add_argument("--cycles",type=int,default=41000)
    parser.add_argument("--timeout",type=int,default=480)
    a=parser.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    if a.cases==["all"]:
        long_cases=["early","idle","stock","replay","escape","right","last-scroll","auto-end"]
        a.cases=long_cases+[x for x in MAIN if x not in long_cases]
    require(set(a.cases)<=set(MAIN+["stock-7s","keys-7s"]),"unknown case")
    with ThreadPoolExecutor(a.jobs) as pool:
        list(pool.map(lambda k:run(a,k),a.cases))

if __name__=="__main__":
    main()
