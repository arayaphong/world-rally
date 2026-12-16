"""Recreate the decision sites and asset hashes from the WAV installation."""
import subprocess,tempfile
from options import Path,sys,SETUP,RALLY,START,REF,require,digest,race,struct,CFG

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xbdf,0xc24)],START:[(0x4fe62,0x4fe75)],
           SETUP:[(0x329ed,0x32ab1),(0x32f4e,0x32f84),(0x331e5,0x3320b),
                  (0x387b4,0x387ec),(0x38b37,0x38b68)]}
    for name,sections in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==RALLY:
            off,cpu=struct.unpack_from("<H",src,8)[0]*16,"i8086"
            image=src[off:]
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
    for asset in [CFG,*["wrf/SETUP/"+n for n in ("UK.KB","BE.KB","ENGLISH.LNG","FRENCH.LNG")]]:
        data=(game/asset).read_bytes()
        lines.append(f"; {asset} bytes {len(data)} SHA256 {digest(data)}")
    out.write_text("\n".join(lines)+"\n")
if __name__=="__main__":extract(*map(Path,sys.argv[1:]))
