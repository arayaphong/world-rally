"""Print the DOS instructions governing pause and return, at image-relative offsets."""
from observe import HASHES, START, race, require, digest
from pathlib import Path
import subprocess
import tempfile
import sys

RANGES={"ROAD.EXE":[(0x6464c,0x6473c),(0x59ceb,0x59e77),(0x59e79,0x59f77),
                    (0x59554,0x5958e),(0x683db,0x683f4),(0x246b1,0x246e7),
                    (0x2471d,0x24726),(0x59bde,0x59c14),(0x2373b,0x2374e)],
        "RALLY.EXE":[(0xc87,0xcbe),(0xedc,0xef9),(0xfe2,0x1014)],START:[(0x4fe62,0x4fe75)]}


def main(root,out):
    out.mkdir(exist_ok=True,parents=True)
    with tempfile.TemporaryDirectory() as scratch:
        for key,spans in RANGES.items():
            raw=(root/"WorldRal"/key).read_bytes()
            require(digest(raw)==HASHES[key],key)
            mz=key=="RALLY.EXE"
            image=raw[512:] if mz else race.load_le(raw).image
            file=Path(scratch)/Path(key).stem
            file.write_bytes(image)
            lines=[f"; {key} {digest(raw)}"]
            if key=="ROAD.EXE":
                lines.append("; menu entries LE 0x5a0b9..0x5a0e1  "+image[0x5a0b9:0x5a0e2].hex())
            for a,b in spans:
                text=subprocess.check_output(["objdump","-D","-b","binary","-m","i8086" if mz else "i386",
                        "-M","intel",f"--start-address={a}",f"--stop-address={b}",file.name],cwd=scratch,text=True)
                lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
            (out/(file.name+".asm")).write_text("\n".join(lines)+"\n")


if __name__=="__main__":
    main(*map(Path,sys.argv[1:]))
