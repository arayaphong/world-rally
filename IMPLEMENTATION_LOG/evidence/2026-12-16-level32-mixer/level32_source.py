"""Rebuild focused disassembly and pin the old diagnostic archive."""
from session import *
from road_history import warnings,write
def source(game,out):
    src=(game/"WorldRal"/ROAD).read_bytes()
    le=race.load_le(src)
    require(digest(src)==race.HASHES[ROAD] and le.data_file_offset==0xde00,"ROAD")
    lines=[f"; ROAD.EXE SHA256 {digest(src)} data {le.data_file_offset:#x}"]
    with tempfile.TemporaryDirectory() as tmp:
        f=Path(tmp)/"image"
        f.write_bytes(le.image)
        for a,b in [(0x88df6,0x88e35),(0x89c08,0x89cf9),(0x8bd6a,0x8bd86),
                    (0x8ceb2,0x8cf7f),(0x900aa,0x90259),(0x9346c,0x934ee),(0x94a38,0x94a59)]:
            block=subprocess.check_output(["objdump","-D","-b","binary","-mi386","-Mintel",
                    f"--start-address={a}",f"--stop-address={b}",f],text=True)
            lines.extend(x.rstrip() for x in block.splitlines() if ":" in x and "\t" in x)
    (out/"ROAD.asm").write_text("\n".join(lines)+"\n")
    log=EXTRA["log"]
    report=EXTRA["report"]
    hashes=report["sha256"]
    require(hashes["STAGES.OUT"]==digest(bytes([32,0,255])) and hashes["STATUS.TXT"]==digest(b"43\r\n")
            and digest(log.encode())==hashes["dosbox.log"] and report["course"]=="32","old evidence")
    require(ARCHIVE["patches"]["extra"][ROAD]["reference"]==digest(src),"old ROAD")
    details={"report":report,"road":ARCHIVE["patches"]["extra"][ROAD]["experiment"],
        "source":digest((race.HERE/"diagnostics/runs.json.gz").read_bytes()),
        "assets":{s:digest((game/s).read_bytes()) for s in ("wrf/MAP/LEVEL32.MAP","wrf/SPL/NEWYORK.MOD","wrf/MUSIC/TRACK04.WAV")}}
    grid.track.write_json(out/"reference.json",details)
if __name__=="__main__":source(*map(Path,sys.argv[1:]))
