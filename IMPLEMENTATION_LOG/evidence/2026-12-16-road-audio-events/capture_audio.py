"""Record DOSBox's stereo output and the actual calls to ROAD's sound player."""
import argparse
import json
import struct
import sys
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"2026-12-16-road-hud-events"))
import capture_hud as hud
from observe import require, digest
obs = hud.obs
CALLS = [(0x239ba,"e8c2570600","start_sample","original_start",0x89181),
         (0x23a55,"e8d3560600","adjust_sample","original_adjust",0x8912d)]
ALL = set(range(0x21,0x40))
# Keep the original music PCM, selected MOD samples, SETUP.CFG volume.
CASES = {"mix":(True,ALL,100), "music":(True,set(),100), "engine":(False,{33,34},100),
         "lights":(False,{62,63},100), "pickup":(False,{55},100), "use":(False,{51},100),
         "contact":(False,{37,44,45,46,47,48,49},100), "silent":(False,set(),100),
         "half":(True,ALL,50), "zero":(True,ALL,0)}
CASES.update({"long-"+c:CASES[c] for c in ("music","engine","mix")})
CD = {"cd-half":128,"cd-zero":0,"both-zero":0}
CASES.update({c:(True,ALL,0 if c=="both-zero" else 100) for c in CD})
CD["cd-half-only"] = 128
CASES["cd-half-only"] = (True,ALL,0)
MOD = "wrf/SPL/ENGLAND.MOD"
WAV = "wrf/MUSIC/TRACK05.WAV"
CFG = "WorldRal/SETUP/SETUP.CFG"


def program(case):
    keys = hud.plan("boost")
    if not case.startswith("long-"):
        return keys
    # Insert 120 frames of rest after the first pause and shorten the final drive.
    return keys[:8+52*2] + bytes(240) + keys[8+52*2:8+160*2] + keys[8+280*2:]


def instrument(body):
    body = hud.instrument(body)
    return body.replace("    lea edx,[ebx+trace_name]", "    call .Lsave_audio\n    lea edx,[ebx+trace_name]") + (HERE/"sound.S").read_text()


def samples(data):
    require(data[1080:1084] == b"M.K.", "bank format")
    offset = 1084 + (1+max(data[952:952+data[950]]))*1024
    for cmd in sorted(ALL):
        pos = 20+(cmd-33)*30
        size = struct.unpack_from(">H",data,pos+22)[0]*2
        yield cmd,offset,size,data[pos:pos+22].strip(b"\0 ").decode("ascii")
        offset += size
    require(offset == len(data), "bank size")


def prepare(work,case):
    song, keep, level = CASES[case]
    meta = {}
    for key in (MOD,WAV,CFG):
        path = work/key
        data = bytearray(path.read_bytes())
        before = digest(data)
        if key == MOD:
            for cmd,at,length,_ in samples(data):
                if cmd not in keep:
                    data[at:at+length] = bytes(length)
        elif key == WAV:
            require(data[36:40] == b"data" and len(data)==44+int.from_bytes(data[40:44],"little"),"track")
            if not song:
                data[44:] = bytes(len(data)-44)
        else:
            require(data[12]==100 and len(data)==68,"config")
            data[12] = level
            data[10] = CD.get(case,255)
        after = digest(data)
        if after != before:
            path.write_bytes(data)
        meta[key] = dict(before=before,after=after)
    (work/"SOURCES.JSN").write_text(json.dumps(dict(sources=meta,song=song,keep=sorted(keep),level=level),indent=2)+"\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game","dosbox","output"):
        parser.add_argument(name,type=lambda x:Path(x).resolve())
    parser.add_argument("--cases",nargs="+",choices=CASES,default=list(CASES))
    parser.add_argument("--timeout",type=int,default=125)
    parser.add_argument("--jobs",type=int,default=5)
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    archive = args.output/"recorded"
    archive.mkdir()
    binaries, manifest = obs.build(args.game,args.output,instrument,CALLS)
    obs.grid.track.write_json(archive/"patch.json",manifest)
    state = obs.inputs()[2]

    def run(case):
        for attempt in range(1,4):
            if obs.simulate(args,binaries,state,"00",case,38500,program(case),prepare):
                return True
            rejected = args.output/"rejected"/f"{case}-{attempt}"
            rejected.mkdir(parents=True)
            for root, name in ((archive,"recorded"),(args.output,"work")):
                (root/("00-"+case)).rename(rejected/name)
        return False

    with ThreadPoolExecutor(args.jobs) as pool:
        require(all(list(pool.map(run,args.cases))),"incomplete audio captures")


if __name__=="__main__":
    main()
