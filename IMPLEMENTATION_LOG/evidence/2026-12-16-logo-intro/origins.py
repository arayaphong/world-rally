"""Extract the exact DOS decision sites and check the pixels against both input assets."""
import subprocess,tempfile
from logos import (Path,sys,FADE,SPLIT,RALLY,BIGI,LOGO,RAW,REF,require,digest,race,
                   unpack_fade,struct,raw,HERE,mz)

def extract(game,out):
    lines=[]
    spans={RALLY:[(0xe72,0xe9e),(0xec0,0xedc)],
           FADE:[(0x55,0x83),(0xaa,0xd8),(0x227,0x259),(0x26d,0x2a0)],
           SPLIT:[(0x22ff5,0x230d7),(0x23721,0x2378c),(0x23976,0x23a5e)],
           BIGI:[(0x6baa0,0x6bb11),(0x6c5f1,0x6c617)]}
    for name,sections in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==FADE:
            lines.append("; archive FADE SHA256 "+digest(src))
            src=unpack_fade(src)
            require(digest(src)==mz.SOURCE_SHA,name)
        if name in (FADE,RALLY):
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
    for asset in (LOGO,RAW):
        data=(game/asset).read_bytes()
        lines.append(f"; {asset} bytes {len(data)} SHA256 {digest(data)}")
        for tag,offset in ([("F101",0),("F301",17732)] if asset==LOGO else [("S070",0)]):
            w,h=struct.unpack_from("<HH" if asset==LOGO else ">HH",data,offset+(0 if asset==LOGO else 8))
            pal=offset+(4 if asset==LOGO else 32)
            colors=bytes(c>>2 for c in data[pal:pal+768])
            pad=bytes(320*((200-h)//2))
            image=(pad+data[pal+768:pal+768+w*h]).ljust(64000,b"\0")
            require(image+colors==raw(HERE/"recorded/prime",tag+".VGA"),tag)
            lines.append(f"; {tag} {w}x{h} y={len(pad)//320} VGA SHA256 {digest(image+colors)}")
    out.write_text("\n".join(lines)+"\n")
if __name__=="__main__":extract(*map(Path,sys.argv[1:]))
