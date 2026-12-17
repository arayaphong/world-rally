"""Extract the original INTRO2 code and data from the prepared DOS game's LE image."""
import subprocess,sys,tempfile
from pathlib import Path
from profiles import drive,race,INTRO,require,digest

def extract(game,out):
    src=(game/"WorldRal"/INTRO).read_bytes()
    require(digest(src)==drive.REF[INTRO],INTRO)
    le=race.load_le(src)
    lines=[f"; {INTRO} sha256 {digest(src)}, LE file offset {le.data_file_offset:#x}, relocated base 0x10000"]
    for start,size in [(0x2cdf6,23),(0x2e21d,24),(0x2e265,10)]:
        data=le.image[start:start+size]
        lines.append(f"; {start:#x} {data.hex(' ')}")
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)/"LE"
        path.write_bytes(le.image)
        for a,b in [(0x23a37,0x23a64),(0x2d722,0x2d81b),(0x2db86,0x2dd12),
                    (0x2de8a,0x2deb2),(0x2df08,0x2e0be),(0x2f033,0x2f0c5)]:
            text=subprocess.check_output(["objdump","-D","-b","binary","-mi386","-Mintel",
                f"--start-address={a}",f"--stop-address={b}",path],text=True)
            lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    out.write_text("\n".join(lines)+"\n")

if __name__=="__main__":
    extract(*map(Path,sys.argv[1:]))
