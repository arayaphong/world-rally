"""Reassemble the four instrumented DOS modules for each distinct archived setup."""
from run import HERE,build,require
from check import read
from argparse import Namespace
from pathlib import Path
from tempfile import TemporaryDirectory
import sys


def main(game):
    cache={}
    for folder in [HERE/"recorded",HERE/"gov"]:
        for manifest in sorted(folder.glob("*/patch.json")):
            r=read(next(manifest.parent.glob("??/report.json")))
            params=dict(game=game,gov_input=folder.name=="gov",lane=r["lane"],wait=r["wait"],
                        screen="gov" in r["frames"],prepared=r.get("prepared",0),windows="pre1" in r["frames"])
            key=tuple(params.items())
            if key not in cache:
                with TemporaryDirectory() as tmp:
                    _,cache[key]=build(Namespace(**params,output=Path(tmp)))
            expected=read(manifest)
            require(cache[key]==expected,manifest)
    print("patches",len(cache),"PASS")


if __name__=="__main__":
    main(Path(sys.argv[1]))
