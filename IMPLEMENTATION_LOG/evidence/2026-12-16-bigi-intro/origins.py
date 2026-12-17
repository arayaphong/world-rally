"""Recover BIGI input, phase dispatch and RALLY return gates from the source archive."""
import subprocess,sys,tempfile
from record import Path,REF,BIGI,START,RALLY,digest,race,require

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xaa7,0xaf8)],START:[(0x4fe62,0x4fe75)],
           BIGI:[(0x6baa0,0x6bc31),(0x6c5f1,0x6c617),(0x6c684,0x6c689)]}
    for name,sections in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:
            off,cpu,image=512,"i8086",src[512:]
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
    for f in [*sorted((game/"wrf/BIGI").glob("*")),game/"wrf/MUSIC/TRACK19.WAV"]:
        if f.suffix not in (".RAW",".PAR",".WAV"):continue
        data=f.read_bytes()
        lines.append(f"; {f.relative_to(game)} bytes {len(data)} SHA256 {digest(data)}")
    out.write_text("\n".join(lines)+"\n")

if __name__=="__main__":extract(*map(Path,sys.argv[1:]))
