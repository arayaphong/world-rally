"""Recover START input, fade and RALLY exit from the source archive."""
import subprocess,sys,tempfile
from quit import Path,REF,START,RALLY,digest,race,require

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xaa2,0xaa7),(0xaf8,0xb59),(0xfc7,0xfe7),(0xfe7,0x105d)],
           START:[(0x24c38,0x24c8a),(0x24c8a,0x24e6d),(0x24f54,0x24ffe),(0x4fe62,0x4fe75)]}
    for name,sections in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:
            off,cpu,image=512,"i8086",src[512:]
        else:
            le=race.load_le(src)
            off,cpu,image=le.data_file_offset,"i386",le.image
        lines.append(f"; {name} SHA256 {digest(src)} base file offset {off:#x}")
        if name==START:lines.append("; table 0x6f8 "+image[0x6f8:0x708].hex())
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/"module"
            path.write_bytes(image)
            for a,b in sections:
                text=subprocess.check_output(["objdump","-D","-b","binary","-m"+cpu,"-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",path],text=True)
                lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    for f in [*sorted((game/"wrf/START").glob("*")),game/"wrf/MUSIC/TRACK19.WAV"]:
        if f.suffix not in (".RAW",".PAR",".WAV"):continue
        data=f.read_bytes()
        lines.append(f"; {f.relative_to(game)} bytes {len(data)} SHA256 {digest(data)}")
    out.write_text("\n".join(lines)+"\n")

if __name__=="__main__":extract(*map(Path,sys.argv[1:]))
