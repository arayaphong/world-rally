"""Replay nine presenter intervals at the interactive ROAD clock rate without opening a window."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess


PROBE = r"""
    static unsigned frames, entries, hits, samples, irq, wav, terrain;
    static std::uint64_t first;
    if (ctx.road && ctx.road->ready && x.R_CS == ctx.road->code_segment) {
        const auto offset = x.R_CS_BASE + x.R_EIP - ctx.road->object_base;
        if (offset == 0x64683 && ++frames == 1) first = x.R_TSC;
        if (frames && x.R_TSC % 251 == 0) {
            ++samples;
            irq += ctx.sound_clock->enter_tick.has_value();
            wav += offset >= 0x98f00 && offset < 0x99000;
            terrain += offset >= road_render::terrain_pixels_offset &&
                       offset < road_render::terrain_pixels_offset + road_render::terrain_code.size();
        }
        if (offset == road_render::sample_loop_offset) {
            road_render::sample_row(x, ctx.machine.memory);
        } else if (offset == road_render::terrain_jump_offset) {
            ++entries;
            if (!std::getenv("WRF_PROFILE_INTERPRET_TERRAIN"))
                hits += road_render::terrain_span(x, ctx.machine.memory, ctx.road->object_base);
        }
        if (frames == 10) {
            std::cerr << std::dec << "terrain_profile instructions=" << x.R_TSC - first
                      << " spans=" << entries << " native=" << hits << " samples=" << samples
                      << " irq7=" << irq << " wav=" << wav << " terrain=" << terrain << '\n';
            ctx.road->stop = true;
            return 1;
        }
    }
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path, help="WorldRal/ROAD.EXE inside the prepared game tree")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    evidence = Path(__file__).resolve().parent
    runner = evidence.parents[2] / "runner"
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    source = (runner / "protected_mode.cpp").read_text()
    gate = "if (road.checkpoint == RoadCheckpoint::interactive && ctx.frontend && ctx.frontend->has_window())"
    assert source.count(gate) == 1
    headless_clock = ("if (road.checkpoint == RoadCheckpoint::controls) "
                      "ctx.sound_clock->road_drive.emplace(road.ready_tick);")
    source = source.replace(gate, headless_clock + "\n        " + gate)
    function = source.index("int check_protected_progress(x86emu_t* emu)\n{")
    marker = "    auto& x = emu->x86;\n"
    pos = source.index(marker, function) + len(marker)
    instrumented = out / "protected_mode.cpp"
    instrumented.write_text(source[:pos] + PROBE + source[pos:])
    binary = out / "scotland-terrain"
    subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic",
                    "-I", runner, evidence / "scotland_parent.cpp", instrumented,
                    *[runner / (name + ".cpp") for name in ("real_mode", "dos", "mz", "frontend", "audio_output")],
                    "-lx86emu", "-lX11", "-lasound", "-o", binary], check=True)
    handoff = evidence / "scotland-handoff.bin"
    results = {"road_sha256": hashlib.sha256(args.road.read_bytes()).hexdigest(),
               "handoff_sha256": hashlib.sha256(handoff.read_bytes()).hexdigest(),
               "presenter_intervals": 9, "sample_period_instructions": 251}
    for label in ("interpreted", "accelerated"):
        env = os.environ.copy()
        if label == "interpreted":
            env["WRF_PROFILE_INTERPRET_TERRAIN"] = "1"
        else:
            env.pop("WRF_PROFILE_INTERPRET_TERRAIN", None)
        trace = out / (label + ".trace")
        with trace.open("w") as handle:
            subprocess.run([binary, "--profile", args.road.resolve(), handoff],
                           env=env, stdout=handle, stderr=subprocess.STDOUT, check=True)
        line = next(line for line in trace.read_text().splitlines() if line.startswith("terrain_profile "))
        results[label] = {key: int(value) for key, value in re.findall(r"(\w+)=(\d+)", line)}
    assert results["interpreted"]["native"] == 0 and results["accelerated"]["native"] > 0
    assert results["accelerated"]["instructions"] < results["interpreted"]["instructions"]
    report = json.dumps(results, indent=2) + "\n"
    (out / "terrain-profile.json").write_text(report)
    print(report, end="")


if __name__ == "__main__":
    main()
