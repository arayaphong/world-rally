"""Recreate the dispatcher excerpts at memory offsets of the uninstrumented DOS program."""
from pathlib import Path
import subprocess,sys,tempfile
from drive import REF,digest,require

def extract(game,output):
    source=(game/"WorldRal/RALLY.EXE").read_bytes()
    require(digest(source)==REF["RALLY.EXE"],"RALLY")
    lines=["; RALLY.EXE "+digest(source)+" MZ header 0x200"]
    with tempfile.TemporaryDirectory() as tmp:
        code=Path(tmp)/"image"
        code.write_bytes(source[0x200:])
        for a,b in [(0xa14,0xa19),(0xc87,0xcbe),(0xdec,0xe55),(0xedc,0xef9),(0xfe2,0x1014)]:
            text=subprocess.check_output(["objdump","-D","-b","binary","-mi8086","-Mintel",
                     f"--start-address={a}",f"--stop-address={b}",code],text=True)
            lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    output.write_text("\n".join(lines)+"\n")

if __name__=="__main__":
    extract(*map(Path,sys.argv[1:]))
