"""Emit only the branches needed to follow the sample cursor."""
from measure import *
import subprocess,tempfile
def disassemble(game,out):
    src=(game/"WorldRal"/ROLL).read_bytes()
    require(digest(src)==REF[ROLL],ROLL)
    layout=race.load_le(src)
    lines=[f"; {ROLL} SHA256 {digest(src)} data {layout.data_file_offset:#x}"]
    with tempfile.TemporaryDirectory() as folder:
        f=Path(folder)/"image"
        f.write_bytes(layout.image)
        for a,b in [(0x89c08,0x89cb3),(0x89ce4,0x89cf9),(0x8cf0e,0x8cf7f),
                    (0x90136,0x90259),(0x922ca,0x922e6),(0x93412,0x93479),(0x94a44,0x94a59)]:
            block=subprocess.check_output(["objdump","-D","-b","binary","-mi386","-Mintel",
                f"--start-address={a}",f"--stop-address={b}",f],text=True)
            lines.extend(x.rstrip() for x in block.splitlines() if ":" in x and "\t" in x)
    (out/"mixer.asm").write_text("\n".join(lines)+"\n")
if __name__=="__main__":disassemble(*map(Path,sys.argv[1:]))
