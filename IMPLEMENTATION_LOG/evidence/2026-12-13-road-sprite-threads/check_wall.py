"""Drive the original LE code headless, testing the native sampler at each actual wall call."""
import argparse
from pathlib import Path
import json
import os
import subprocess

here = Path(__file__).resolve().parent
repo = here.parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("road", type=Path, help="ROAD.EXE in a prepared game")
parser.add_argument("output", type=Path, help="A fresh scratch directory")
args = parser.parse_args()
args.output.mkdir(parents=True, exist_ok=False)
source = (repo/"runner/protected_mode.cpp").read_text()

def insert_once(old, new):
    global source
    if source.count(old) != 1:
        raise ValueError(f"Expected one insertion point {old[:80]!r}")
    source = source.replace(old,new)

point = "bool observe_road_progress(x86emu_t* emu, Context& ctx)"
insert_once(point, (here/"check_wall_hook.inc").read_text() + "\n" + point)
point = "    if (offset == 0x64683 && road.ready) {"
insert_once(point, """    if (road.ready && wall_check(ctx, x, offset)) {
        road.stop = true;
        return true;
    }
""" + point)
point = "unsigned handle_road_memory_io(x86emu_t* emu, std::uint32_t addr, std::uint32_t* value, unsigned type)\n{"
insert_once(point, point+"\n    wall_access(emu, addr, type);")
point = "        road.ready_samples = ctx.audio->presented_samples();"
insert_once(point, """        if (road.checkpoint == RoadCheckpoint::controls) {
            ctx.sound_clock->road_drive.emplace(road.ready_tick);
            x86emu_set_memio_handler(emu, handle_road_memory_io);
        }
""" + point)
point = "road.stop = road.checkpoint == RoadCheckpoint::controls;"
insert_once(point, "road.stop = false;")
point = "ctx.road->checkpoint == RoadCheckpoint::interactive &&\n        x.R_CS"
insert_once(point, "(ctx.road->checkpoint == RoadCheckpoint::controls || "
            "ctx.road->checkpoint == RoadCheckpoint::interactive) &&\n        x.R_CS")
instrumented = args.output/"protected_mode.cpp"
instrumented.write_text("#include <map>\n#include <tuple>\n" + source)
runner = repo/"runner"
direct = here.parent/"2026-12-12-road-driving-speed"
binary = args.output/"wall-check"
subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O2", "-pthread", "-I", runner,
                direct/"scotland_parent.cpp", instrumented,
                *[runner/(s+".cpp") for s in ("real_mode","dos","mz","frontend","audio_output")],
                "-lx86emu", "-lX11", "-lasound", "-o", binary], check=True)
with (args.output/"game.log").open("w") as log, (args.output/"access.log").open("w") as report:
    subprocess.run([binary,"--profile",args.road.resolve(),direct/"scotland-handoff.bin"],
                   env=dict(os.environ, WRF_SPRITE_RENDER="guest"),
                   stdout=log,stderr=report,check=True)
summary = {"samples": {}, "access": [], "method": "14 Scotland frames to the 15th presenter CALL, observed in guest, per-call RAM/GPR/flags comparison."}
for line in (args.output/"access.log").read_text().splitlines():
    fields = line.split()
    if fields and fields[0] == "kernel":
        seen,matched,verified = map(int, fields[2:])
        assert matched == verified
        summary["samples"][fields[1]] = {"calls":seen, "accepted":matched,"matched_guest":verified}
    if fields and fields[0] == "access":
        p,leaf,kind,count,n = fields[1:]
        summary["access"].append({"pass":int(p),"leaf":leaf,"access":kind,"count":int(count),"bytes":int(n)})
    if fields and fields[0] == "address":
        summary["addresses"] = dict(field.split("=") for field in fields[1:])
assert sum(r["accepted"] for r in summary["samples"].values()) > 0
(args.output/"wall-check.json").write_text(json.dumps(summary,indent=2)+"\n")
print((args.output/"wall-check.json").read_text())
