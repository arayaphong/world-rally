"""Archive a single completed menu-to-result execution. Never splice separate DOSBox runs."""
from pathlib import Path
import gzip, json, shutil, struct, sys
from drive import EVENT, grid, digest, require, BATCH

MENUS=("CUP","DRIVER","INITIALS","CONFIRM")
FILES="PLAY.BAT HANDOFF.BIN RACE.OUT CARS.OUT ROAD.OUT RALLY.OUT HISORT.IN HISORT.OUT AFTER.OUT GOV.IN GUEST.LOG STATUS.TXT dosbox.log".split()

def events(binary):
    return [(k,s,rc,t,name.split(b"\0")[0].decode("ascii").replace("\\","/").upper(),block)
            for k,s,rc,t,name,block in EVENT.iter_unpack(binary)]

def stage_bytes(chain):
    return b"".join(struct.pack("<HB",rc,stage) for k,stage,rc,_,_,_ in chain[7:] if k)

def menu_frame(data):
    count,rem=divmod(len(data),64768)
    require(1<=count<=12 and rem==0,"menu VGA length")
    last=data[-64768:]
    return last[768:]+last[:768]

def archive(root,out):
    w=root/"work"
    runtime=json.loads((root/"runtime.json").read_text())
    require(runtime["status"]==0 and (w/"STATUS.TXT").is_file() and (w/"STATUS.TXT").read_bytes().strip()==b"0","exit")
    log=(w/"dosbox.log").read_bytes()
    require(b"Illegal read" not in log and b"Illegal write" not in log,"illegal access")
    require(not (w/"STATE.BIN").exists() and (w/"PLAY.BAT").read_bytes()==BATCH,"input")
    chain=events((w/"HANDOFF.BIN").read_bytes())
    require(len(chain)==12 and chain[6][4]=="ROAD.EXE","incomplete chain")
    out.mkdir(parents=True)
    hashes={}
    def save(name,data):
        hashes[name]=digest(data)
        (out/(name+".gz")).write_bytes(gzip.compress(data,mtime=0))
    for name in FILES:
        save(name,(w/name).read_bytes())
    # These are projections of the completed event log for the lap verifier.
    # Neither file is supplied to the game.
    save("STATE.BIN",chain[6][-1])
    save("STAGES.OUT",stage_bytes(chain))
    samples={}
    views=root/"normalized"
    views.mkdir(exist_ok=True)
    names=[]
    for f in sorted(w.glob("*.VGA")):
        data=f.read_bytes()
        if f.stem in MENUS:
            save(f.stem+".SER",data)
            samples[f.stem]=len(data)//64768
            data=menu_frame(data)
        save(f.name,data)
        names.append(f.stem)
        (views/f.name).write_bytes(data)
    images=grid.live.save_frames(views,out,names)
    shutil.copyfile(root/"patch.json",out/"patch.json")
    grid.track.write_json(out/"report.json",dict(runtime=runtime,sha256=hashes,frames=images,samples=samples))
    print(out.name,len(chain),"events",len(images),"images")

if __name__=="__main__":
    archive(*map(Path,sys.argv[1:]))
