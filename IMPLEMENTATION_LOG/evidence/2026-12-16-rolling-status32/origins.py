"""Rebuild the exact disassembly and match the DOS error text bytes to the installed WAV tracks."""
import sys,subprocess,tempfile
from record import Path,HERE,ROLL,RALLY,race,REF,digest,require,cycle,raw,grid

def origins(game,out):
    spans={ROLL:[(0x88df6,0x88ec0),(0x89c08,0x89d0a),(0x8ceb2,0x8cf0e),
                (0x8cf21,0x8cf7f),(0x901fb,0x90259),(0x93412,0x934f0),(0x94a38,0x94a66),
                (0x98c75,0x98c7a)],RALLY:[(0x1009,0x1025),(0x1056,0x105d)]}
    lines=[]
    for name,parts in spans.items():
        src=(game/"WorldRal"/name).read_bytes()
        require(digest(src)==REF[name],name)
        if name==ROLL:
            le=race.load_le(src)
            off,cpu,image=le.data_file_offset,"i386",le.image
        else:off,cpu,image=512,"i8086",src[512:]
        lines.append(f"; {name} SHA256 {digest(src)} data {off:#x}")
        with tempfile.TemporaryDirectory() as tmp:
            f=Path(tmp)/"module"
            f.write_bytes(image)
            for a,b in parts:
                asm=subprocess.check_output(["objdump","-D","-b","binary","-m"+cpu,"-Mintel",
                     f"--start-address={a}",f"--stop-address={b}",f],text=True)
                lines.extend(x.rstrip() for x in asm.splitlines() if ":" in x and "\t" in x)
    (out/"original.asm").write_text("\n".join(lines)+"\n")
    data={}
    for folder in sorted((cycle.HERE/"diagnostics").glob("illegal*")):
        guest=raw(folder,"GUEST.LOG")
        track="TRACK04.WAV" if folder.name=="illegal-5" else "TRACK03.WAV"
        wav=(game/"wrf/MUSIC"/track).read_bytes()
        at=wav.find(guest+b"$")
        require(guest and at>=0 and at%16384==0x325e,folder)
        data[folder.name]=dict(track=track,wav_sha256=digest(wav),offset=hex(at),
            guest_sha256=digest(guest),length=len(guest),following_byte=hex(wav[at+len(guest)]))
    grid.track.write_json(out/"audio.json",data)

if __name__=="__main__":origins(*map(Path,sys.argv[1:]))
