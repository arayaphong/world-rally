"""Extract the dispatcher, menu timeout and demo gates from the five WAV executables."""
import subprocess,sys,tempfile
from cycle import BIGI,HIGH, Path,REF,ROLL,START,RALLY,LEVELS,digest,race,require

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xaa7,0xaf8),(0xaf8,0xbcc),(0xef9,0xf51)],
           START:[(0x24a14,0x24c8a),(0x24f54,0x24ffe),(0x4fe62,0x4fe75)],
           ROLL:[(0x50024,0x500ac),(0x594c4,0x594f8),(0x645d0,0x646c0)],
           HIGH:[(0x22cc8,0x22cef),(0x45a4a,0x45bca),(0x4e701,0x4e733)],
           BIGI:[(0x6baa0,0x6bc31),(0x6c684,0x6c689)]}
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
