"""Build a standalone Scotland driver and measure nine post-ready intervals in x86emu.

From the repo root:
  python3 IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed/profile_rows.py \
      build/phase-1-final/assembly/candidate/WorldRal/ROAD.EXE build/row-profile

For a direct Scotland window using the live interactive runner:
  python3 IMPLEMENTATION_LOG/evidence/2026-12-12-road-driving-speed/profile_rows.py --play
"""
import argparse
import os
from pathlib import Path
import subprocess


PROFILE = r"""
    static std::array<unsigned, 0x200000 / 256> profile_counts{};
    static unsigned profile_calls, profile_hits, profile_frames;
    if (ctx.road && ctx.road->ready && ctx.road->checkpoint == RoadCheckpoint::controls &&
        x.R_CS == ctx.road->code_segment) {
        const auto offset = x.R_CS_BASE + x.R_EIP - ctx.road->object_base;
        if (offset < 0x200000 && x.R_TSC % 251 == 0) ++profile_counts[offset >> 8];
        if (offset == road_render::sample_loop_offset && x.R_ECX == 0) {
            ++profile_calls;
            if (!std::getenv("WRF_PROFILE_INTERPRET_ROW") &&
                road_render::sample_row(x, ctx.machine.memory)) ++profile_hits;
        }
        if (offset == 0x64683) {
            std::cerr << std::dec << "profile_frame=" << ++profile_frames << " calls=" << profile_calls
                      << " hits=" << profile_hits << " tsc=" << x.R_TSC << std::endl;
            if (profile_frames == 10) {
                for (unsigned i = 0; i < profile_counts.size(); ++i) {
                    if (profile_counts[i])
                        std::cerr << "bucket=" << std::hex << i * 256 << " samples=" << std::dec << profile_counts[i] << '\n';
                }
                ctx.road->stop = true;
                return 1;
            }
        }
    }
"""


def main():
    evidence = Path(__file__).resolve().parent
    repo = evidence.parents[2]
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("road", type=Path, nargs="?", default=repo / "build/phase-1-final/assembly/candidate/WorldRal/ROAD.EXE")
    parser.add_argument("output", type=Path, nargs="?", default=repo / "build/scotland-profile")
    parser.add_argument("--play", action="store_true", help="build and open the interactive Scotland drive")
    args = parser.parse_args()
    if not args.road.is_file():
        parser.error("supply the path to WorldRal/ROAD.EXE in a prepared game directory")
    runner = repo / "runner"
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    # Inject only a controls-checkpoint performance probe in a disposable source copy.
    source = runner / "protected_mode.cpp"
    if not args.play:
        text = source.read_text()
        function = text.index("int check_protected_progress(x86emu_t* emu)\n{")
        marker = "    auto& x = emu->x86;\n"
        pos = text.index(marker, function) + len(marker)
        source = out / "protected_mode.cpp"
        source.write_text(text[:pos] + PROFILE + text[pos:])
    binary = out / "scotland-parent"
    others = ("real_mode", "dos", "mz", "frontend", "audio_output")
    subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O2", "-Wall", "-Wextra", "-Wpedantic",
                    "-I", runner, evidence / "scotland_parent.cpp", source,
                    *[runner / (name + ".cpp") for name in others],
                    "-lx86emu", "-lX11", "-lasound", "-o", binary], check=True)
    if args.play:
        os.execv(binary, [binary, "--play", args.road.resolve(), evidence / "scotland-handoff.bin"])
    env = os.environ.copy()
    for label in ["fast", "slow"]:
        env.pop("WRF_PROFILE_INTERPRET_ROW", None)
        if label == "slow":
            env["WRF_PROFILE_INTERPRET_ROW"] = "1"
        with (out / (label + ".trace")).open("w") as handle:
            subprocess.run([binary, "--profile", args.road.resolve(), evidence / "scotland-handoff.bin"],
                           env=env, stdout=handle, stderr=subprocess.STDOUT, check=True)
    for label in ("fast", "slow"):
        lines = (out / (label + ".trace")).read_text().splitlines()
        frames = [line for line in lines if line.startswith("profile_frame=")]
        if len(frames) != 10:
            raise RuntimeError(f"{label} stopped before the tenth presenter call")
        print(label, frames[0], frames[-1])


if __name__ == "__main__":
    main()
