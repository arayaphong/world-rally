"""Archive complete DOS outputs left after an interrupted host collector."""
from session import *
import re,shutil
def collect(root,db):
    require(digest(db.read_bytes())==prof.DOS,"DOSBox")
    for w in root.glob("tmp*"):
        if not (w/"PROBE.BIN").exists():continue
        key={0:"plain-340",2:"guard-340"}[struct.unpack_from("<I",(w/"PROBE.BIN").read_bytes(),8)[0]]
        dest=root/"recorded"/key
        require(not (dest/"report.json").exists(),key)
        meta=read(root/"builds"/key/"patch.json")
        for name in (ROAD,PARENT):
            require(digest((w/"WorldRal"/name).read_bytes())==meta[name]["experiment"],key)
        files={f.name:f.read_bytes() for f in sorted(w.iterdir()) if f.is_file() and f.suffix!=".TMP"}
        log=files["dosbox.log"].decode(errors="replace")
        require("exited normally]" in log and files["STATUS.TXT"]==b"0\r\n" and
                files["STAGES.OUT"]==bytes([0,0,11]) and files["STATE.BIN"]==STATE and "END.VGA" in files,key)
        settings=re.findall(r"--set ([^\s]+)",next(x for x in log.splitlines() if "| arguments:" in x))
        for f in w.glob("*.TMP"):shutil.copyfile(f,root/(key+"-"+f.name))
        for n,data in files.items():(dest/(n+".gz")).write_bytes(gzip.compress(data,mtime=0))
        frames=grid.live.save_frames(w,dest,[f.stem for f in sorted(w.glob("*.VGA")) if f.stat().st_size==64768])
        r=dict(key=key,status=None,collector="interrupted",settings=settings,dosbox=digest(db.read_bytes()),
               reads=None,frames=frames,sha256={n:digest(data) for n,data in files.items()},
               mounted={name:digest((w/"WorldRal"/name).read_bytes()) for name in (ROAD,PARENT)})
        grid.track.write_json(dest/"report.json",r)
        print(key,"retrieved",len(frames),"VGA images")
if __name__=="__main__":collect(*map(Path,sys.argv[1:]))
