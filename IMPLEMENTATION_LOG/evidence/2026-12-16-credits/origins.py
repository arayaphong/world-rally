"""Extract the scroll layout and the two programs' uninstrumented instructions."""
from pathlib import Path
import subprocess,sys,tempfile
from record import HERE,ART,CRED,RALLY,play,race,require,digest,raw
from check import write

def extract(game,out):
    lines=[]
    art=(game/ART).read_bytes()
    require(art[800:]==raw(HERE/"recorded/idle","F00080.VGA")[:64000],"ENDINGF pixels")
    for key in (CRED,RALLY):
        src=(game/"WorldRal"/key).read_bytes()
        require(digest(src)==play.REF[key],key)
        if key==CRED:
            le=race.load_le(src)
            image,off,cpu=le.image,le.data_file_offset,"i386"
            spans=[(0x23e17,0x24053),(0x24543,0x2458f),(0x3033f,0x3035e),
                   (0x3051b,0x305dc),(0x30654,0x306c9),(0x306d1,0x309a5)]
            lines.append("; LE+0x306c9 inline text "+image[0x306c9:0x306d1].hex(" "))
            items=[]
            pos=0x84
            while pos<0x5ad:
                end=image.index(0,pos+1)
                label=image[pos+1:end]
                items.append((len(items),hex(pos),image[pos],len(label),digest(label)))
                pos=end+1
            require(pos==0x5ad and len(items)==258 and items[222][1]=="0x541","credits table")
            write(out,"lines","row offset style bytes sha256".split(),items)
        else:
            off=int.from_bytes(src[8:10],"little")*16
            require(off==512,off)
            image,cpu=src[off:],"i8086"
            spans=[(0xe55,0xe72)]
        lines.append(f"; {key} sha256 {digest(src)}, file offset {off:#x}, cpu {cpu}")
        with tempfile.TemporaryDirectory() as tmp:
            path=Path(tmp)/"image"
            path.write_bytes(image)
            for a,b in spans:
                text=subprocess.check_output(["objdump","-D","-b","binary","-m"+cpu,"-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",path],text=True)
                lines.extend(x.rstrip() for x in text.splitlines() if ":" in x and "\t" in x)
    (out/"original.asm").write_text("\n".join(lines)+"\n")

if __name__=="__main__":
    extract(*map(Path,sys.argv[1:]))
