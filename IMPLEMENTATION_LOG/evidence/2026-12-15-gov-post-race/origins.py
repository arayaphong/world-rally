"""Re-extract decision points using LE and MZ image-relative offsets."""
import subprocess,sys,tempfile
from pathlib import Path
from play import race,GOV,CRED,REF,digest,require
RANGES={
    "RALLY.EXE":[(0xcbe,0xcc9),(0xdec,0xe55)],
    GOV:[(0x23370,0x233bc),(0x34fbf,0x3514d),(0x35314,0x35394),(0x3576d,0x359a0),
         (0x35a83,0x35b15),(0x362f2,0x36365),(0x3a552,0x3a5e8),(0x3a5e8,0x3a713),
         (0x3a774,0x3a94b),(0x4fc75,0x4fd05),(0x506fc,0x5071b),(0x50822,0x50fb4)],
    CRED:[(0x3033f,0x3035e),(0x3065e,0x30663)]
}

def extract(game,output):
    lines=[]
    with tempfile.TemporaryDirectory() as tmp:
        code=Path(tmp)/"image"
        for name,ranges in RANGES.items():
            src=(game/"WorldRal"/name).read_bytes()
            require(digest(src)==REF[name],name)
            if name=="RALLY.EXE":
                offset,arch=0x200,"-mi8086"
                code.write_bytes(src[offset:])
            else:
                le=race.load_le(src)
                offset,arch=le.data_file_offset,"-mi386"
                code.write_bytes(le.image)
            lines.append(f"; {name} {digest(src)} file +{offset:#x}")
            for a,b in ranges:
                text=subprocess.check_output(["objdump","-D","-b","binary",arch,"-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",code],text=True)
                lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    output.write_text("\n".join(lines)+"\n")

if __name__=="__main__":
    extract(*map(Path,sys.argv[1:]))
