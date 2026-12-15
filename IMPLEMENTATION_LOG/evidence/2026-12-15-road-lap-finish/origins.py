"""Extract relevant instructions from the DOS WAV files in object-relative coordinates."""
from run import HASHES, load_le, require, digest
from pathlib import Path
import subprocess
import sys
import tempfile

RANGES = {
    "RALLY":[(0xc87,0xcbe),(0xdec,0xdff),(0xedc,0xef9),(0xfe2,0x1014)],
    "ROAD":[(0x23bb4,0x23bfe),(0x51ac6,0x51bc9),(0x59f84,0x5a07d),(0x64696,0x646eb)],
    "HISORT":[(0x145bb,0x14607),(0x14831,0x14a92)],
    "GOV":[(0x23370,0x233bc),(0x506fc,0x5071b),(0x50822,0x5085f),(0x50c02,0x50c11)]}


def main(game,out):
    out.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        for path,expected in HASHES.items():
            src=(game/"WorldRal"/path).read_bytes()
            require(digest(src)==expected,path)
            name=Path(path).stem
            mz=name=="RALLY"
            image=Path(tmp)/name
            image.write_bytes(src[512:] if mz else load_le(src).image)
            lines=[f"; {path} SHA256 {expected}", "; MZ image after 512 bytes" if mz else "; LE object 1"]
            for begin,end in RANGES[name]:
                code=subprocess.check_output(["objdump","-D","-b","binary","-m","i8086" if mz else "i386",
                    "-M","intel",f"--start-address={begin}",f"--stop-address={end}",name],cwd=tmp,text=True)
                lines.extend(line.rstrip() for line in code.splitlines() if ":" in line and "\t" in line)
            (out/(name+".asm")).write_text("\n".join(lines)+"\n")


if __name__=="__main__":
    main(*map(Path,sys.argv[1:]))
