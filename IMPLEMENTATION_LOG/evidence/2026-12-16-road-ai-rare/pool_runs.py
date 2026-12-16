"""Invoke the original ROAD dispatcher in DOS, stopping before subsequent timer updates."""
import argparse
import gzip
from pathlib import Path
from grid_runs import race,require,digest
import check_road_powerup_dosbox as power
from check_road_le_checkpoints import SOUND_CONFIG

GROUPS={
    "single":[(sel,n,0) for sel in (0,1,3) for n in (252,253,254)],
    "other":[(sel,254,cd) for sel in (2,4,5,7,6) for cd in (1,0) if sel!=6 or cd],
    **{f"burst{n}":[(6,n,0)] for n in range(247,255)}
}


def make(selector,n,cd):
    pool=tuple(power.thing(j) for j in range(n))+power.EMPTY
    return power.scenario(f"s{selector}-n{n}-cd{cd}",selector,{},live=0,seat=1,pool=pool,cooldown=cd)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    for name in ("game","dosbox","output"):
        parser.add_argument(name,type=lambda x:Path(x).resolve())
    args=parser.parse_args()
    out=args.output
    dest=out/"pool"
    dest.mkdir(parents=True)
    road=args.game/"WorldRal/ROAD.EXE"
    require(digest(road.read_bytes())==power.ROAD_SHA256,"ROAD hash")
    probe,_=power.build([power.TESTS/"road_replay_probe.c"])
    binary,patch=power.build_fixture(road,out)
    state=race.inputs()[2]
    race.grid.track.write_json(dest/"patch.json",dict(reference=power.ROAD_SHA256,road=digest(binary),
                               probe=digest(probe),patch=patch,settings=SOUND_CONFIG))
    for group,cases in GROUPS.items():
        data=b"".join(power.fixture(*make(*c)[1:4]) for c in cases)
        work=out/group
        result=power.run_case(args.game,args.dosbox,work,binary,probe,state,False,fixture_files=(("POWERUP.IN",data),))
        folder=dest/group
        folder.mkdir()
        hashes={}
        for key in "STATE.BIN POWERUP.IN POWERUP.OUT STATUS.TXT GUEST.LOG dosbox.log".split():
            if (work/key).exists():
                raw=(work/key).read_bytes()
                hashes[key]=digest(raw)
                (folder/(key+".gz")).write_bytes(gzip.compress(raw,mtime=0))
        race.grid.track.write_json(folder/"report.json",dict(**result,sha256=hashes))
        print(group,result["dos_child_exit"],result["illegal_access"],(work/"POWERUP.OUT").stat().st_size,flush=True)


if __name__=="__main__":
    main()
