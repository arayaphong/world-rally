"""Exercise SETUP from a real START menu with DOSBox AUTOTYPE."""
import argparse,sys,tempfile,struct
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-rolling"))
import record as roll
from record import prof,play,CFG,START,RALLY,grid,race,read,raw,events,digest,require,watch_assets
SETUP="SETUP/SETUP.EXE"
REF={RALLY:play.REF[RALLY],START:play.REF[START],SETUP:prof.BOOT[SETUP]}
U=struct.Struct("<7I68s")
NAMES=dict(d="down",u="up",e="enter",x="esc",c="c",s="space")
G="dde"+"ede"+"deue"*2+"de"*3
A="e"+"d"*6+"eue"+"deue"
K="deee"+"c"
L="ddde"
T="dddde"
GS=G+"de"
KS=K+"d"*6+"e"
CASES={
    "language":L+"dedde","language-back":L+"dxdde","language-esc":L+"dex","language-quit":L+"deddde",
    "graphics":GS+"ddde","graphics-back":G+"xddde","graphics-esc":GS+"x",
    "audio":A+"de"+"ddddde","audio-back":A+"xddddde",
    "keyboard":KS+"uuedddde","keyboard-back":K+"xuuedddde","controls-back":KS+"xdddde",
    "layout":T+"dede","layout-back":T+"dxde",
    "combined":GS+"dede"+"dede"+"de","mixed":L+"de"+"dedx"+"de",
    "save":"ddddde","exit":"x","no-joystick":"dede"+"xdddde",
    "warning":"ededeuuuesxddddde",
}
for label in ("language","language-esc","graphics","audio","keyboard","combined"):
    CASES["stock-"+label]=CASES[label]

def revisit(k):
    name=k.removeprefix("stock-")
    if name.startswith("graphics") or name=="combined":return "ddexx"
    if name.startswith("audio") or name=="warning":return "exx"
    if name.startswith(("keyboard","controls")):return "deexxx"
    return "x"

def schedule(seq):
    return ("autotype -w 15 -p 0.18 down enter , , , , "+" ".join(NAMES[c] for c in seq)+"\r\n").encode()+play.BATCH

def watch(w,assets):
    return watch_assets(w,assets+["wrf/SETUP/"+s for s in ("ENGLISH.LNG","FRENCH.LNG","UK.KB","BE.KB")])
def observe(src,out,key):
    if key==START:
        seg,hooks=play.HOOKS[START]
    else:
        seg="0x100c5"
        hooks=[(0x33204,"f3a55f5e59","shown",0,"unused"),
               (0x387da,"e80ea2ffff","loaded",0x329ed,"read_cfg"),
               (0x38b4e,"e8ff9effff","automatic",0x32a52,"write_cfg"),
               (0x32aa0,"e8adffffff","manual",0x32a52,"write_cfg")]
    lib=(grid.live.HERE/"live_bonus_probe.S").read_text()
    body=(lib[lib.index(".macro base"):lib.index(".macro emit")]+
          (HERE/("menu.S" if key==START else "settings.S")).read_text()+
          lib[lib.index(".Lpicture:"):lib.index(".Lread_options:")].replace("0x155",seg)+
          lib[lib.index(".Lopen_output:"):lib.index(".balign 4\nmode:")]+
          "\n.balign 4\nhandle: .long 0\npalette_bytes: .space 768\n")
    name=Path(key).stem
    f=out/(name+".S")
    f.write_text(body)
    layout=race.load_le(src)
    require(layout.file_backed_bytes==len(layout.image),key)
    pad=(-layout.file_backed_bytes)%4
    code,labels=race.assemble(f,name,out,layout.file_backed_bytes+pad,{v:k for _,_,_,k,v in hooks})
    require(key!=SETUP or code[labels["loaded"]]==0xe8,"unaligned entry")
    code=b"\x90"*pad+code
    edits=[]
    for pos,old,label,_,_ in hooks:
        off=layout.data_file_offset+pos
        edits.append((off,old,race.branch(b"\xe9" if label=="shown" else b"\xe8",off,len(src)+pad+labels[label])))
    data,changes=race.patch_road(src,layout,edits)
    binary,extra=race.append_payload(data,code)
    shift=race.load_le(binary).data_file_offset-layout.data_file_offset
    for change in changes:
        change["output_file_offset"]=hex(int(change["file_offset"],16)+shift)
    return binary,dict(hooks=changes,append=extra)

def build(root,control):
    out=root/"builds"/("control" if control else "trace")
    out.mkdir(parents=True)
    bins,manifest={},{}
    for name in REF:
        src=(root/"game/WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:binary,patch=roll.parent(src,out,0,"boot")
        elif control:binary,patch=src,{}
        else:binary,patch=observe(src,out,name)
        bins[name]=binary
        manifest[name]=dict(reference=digest(src),experiment=digest(binary),patch=patch)
    grid.track.write_json(out/"patch.json",manifest)
    return bins

def run(a,k,bins):
    with tempfile.TemporaryDirectory(dir=a.root) as tmp:
        folder=Path(tmp)
        (folder/"installed").mkdir()
        (folder/"game").symlink_to(a.root/"game")
        cfg=prof.profile(a.root,"0")
        for visit,seq in enumerate((CASES[k],revisit(k)),1):
            key=k+str(visit)
            ok,ch=prof.launch(folder,a.dosbox,key,bins,cfg,dict(case=k,visit=visit,keys=seq),
                              schedule(seq),41000,timeout=a.timeout,installed=folder/"installed",watch=watch)
            d=a.root/"recorded"/key
            (folder/"recorded"/key).rename(d)
            require(ok and [x[4] for x in ch if x[0]==0]==[*prof.BOOT,START,SETUP,START],key)
            cfg=raw(d,"AFTER.CFG")

def main():
    p=argparse.ArgumentParser()
    p.add_argument("root",type=lambda x:Path(x).resolve())
    p.add_argument("dosbox",type=lambda x:Path(x).resolve())
    p.add_argument("cases",nargs="+")
    p.add_argument("--jobs",type=int,default=7)
    p.add_argument("--timeout",type=int,default=49)
    a=p.parse_args()
    require(digest(a.dosbox.read_bytes())==prof.DOS,"DOSBox")
    (a.root/"recorded").mkdir(exist_ok=True)
    bins={c:build(a.root,c) for c in (False,True)}
    cases=list(CASES) if a.cases==["all"] else a.cases
    with ThreadPoolExecutor(a.jobs) as pool:
        tasks=[pool.submit(run,a,k,bins[k.startswith("stock")]) for k in cases]
        for r in tasks:r.result()
if __name__=="__main__":main()
