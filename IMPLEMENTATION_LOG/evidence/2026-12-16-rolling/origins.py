"""Extract the dispatcher, menu timeout and demo gates from the three DOS images."""
import subprocess,sys,tempfile
from record import Path,REF,ROLL,START,RALLY,LEVELS,digest,race,require

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xb59,0xbcc),(0xf25,0xf51)],
           START:[(0x24c38,0x24c8a),(0x24cd4,0x24cde),(0x24d65,0x24d6f),
                  (0x24f54,0x24ff6),(0x4fe62,0x4fe75)],
           ROLL:[(0x4e1,0x505),(0x22cd6,0x22cf9),(0x246c5,0x247e2),
                 (0x50024,0x500ac),(0x51a32,0x51a6f),(0x594c4,0x594f8),
                 (0x59b48,0x59ba1),(0x645d0,0x646c0)]}
    for name,sections in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:
            off,cpu,image=512,"i8086",src[512:]
            lines.append("; 0xbcc attract stages, stage pointer, circuits and circuit pointer "+image[0xbcc:0xbdf].hex(" "))
        else:
            le=race.load_le(src)
            off,cpu,image=le.data_file_offset,"i386",le.image
        lines.append(f"; {name} SHA256 {digest(src)} base file offset {off:#x}")
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/"module"
            path.write_bytes(image)
            for a,b in sections:
                text=subprocess.check_output(["objdump","-D","-b","binary","-m"+cpu,"-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",path],text=True)
                lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    for level,track in zip(LEVELS,("03","04","06")):
        for asset in (f"MAP/LEVEL{level}.MAP",f"MUSIC/TRACK{track}.WAV"):
            data=(game/"wrf"/asset).read_bytes()
            lines.append(f"; {asset} bytes {len(data)} SHA256 {digest(data)}")
    out.write_text("\n".join(lines)+"\n")

if __name__=="__main__":extract(*map(Path,sys.argv[1:]))
