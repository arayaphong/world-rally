"""Drive ROAD from grid to GOV without injecting item, timer or opponent state."""
import argparse
import sys
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from types import SimpleNamespace

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-15-road-lap-finish"))
import run as race
from run import require, digest
ROUTES = "00-21000 11-19500 11-24000 20-22500 21-22500 30-22500 30-25500 31-22500 32-23000 32-25000 33-22500".split()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game","dosbox","output"):
        parser.add_argument(name,type=lambda x:Path(x).resolve())
    parser.add_argument("--routes",nargs="+",default=ROUTES)
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    binaries, manifest = {}, {}
    for name, sha in race.HASHES.items():
        raw = (args.game/"WorldRal"/name).read_bytes()
        require(digest(raw)==sha,name)
        if name=="RALLY.EXE":
            binary, edits = race.rally(raw,args.output)
        else:
            binary, edits = race.le_binary(raw,args.output,Path(name).stem,0,0,screen=True,ai_probe=HERE/"grid.S")
        binaries[name] = binary
        manifest[name] = dict(reference=sha,experiment=digest(binary),patch=edits)
    dest = args.output/"grids"
    dest.mkdir()
    race.grid.track.write_json(dest/"patch.json",manifest)
    state = race.inputs()[2]

    def drive(route):
        _,cycles = route.split("-")
        opts = SimpleNamespace(**vars(args),option=1,lane=0,wait=0,gov_input=None,prepared=0,
                               screen=True,cycles=int(cycles),timeout=640)
        return race.run(opts,binaries,dest,route,state) and (dest/route/"GATE.OUT.gz").exists()

    with ThreadPoolExecutor(8) as pool:
        require(all(list(pool.map(drive,args.routes))),"check incomplete routes")


if __name__=="__main__":
    main()
