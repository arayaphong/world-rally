"""Build a probe from a scratch copy of the current runner."""
import argparse
from pathlib import Path
import shutil
import subprocess


EVIDENCE = Path(__file__).resolve().parent
ROOT = EVIDENCE.parents[2]


def replace(path, edits):
    source = path.read_text()
    for old, new in edits:
        if source.count(old) != 1:
            raise ValueError(f"{path.name}: expected one occurrence of {old!r}")
        source = source.replace(old, new)
    path.write_text(source)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="new scratch directory")
    parser.add_argument("--direct-driver", action="store_true")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True)
    runner = output / "runner"
    shutil.copytree(ROOT / "runner", runner)
    scripts = output / "scripts"
    scripts.mkdir()
    shutil.copy2(EVIDENCE / "road_timing.h", runner)
    shutil.copy2(ROOT / "scripts/build_runner.sh", scripts)

    replace(runner / "protected_mode.cpp", [
        ('#include "road_render_fast.h"', '#include "road_render_fast.h"\n#include "road_timing.h"'),
        ("                drain_audio(ctx, cpu_tick);",
         "                road_timing::HostScope timing{road_timing::audio};\n"
         "                drain_audio(ctx, cpu_tick);"),
        ("                clock.road_drive->observe_refresh(clock.instructions_without_mixer(cpu_tick), late);",
         "                auto& probe = road_timing::probe;\n"
         "                if (probe.active) probe.refresh(clock.road_drive->rate(), late);\n"
         "                if (!probe.fixed_rate) {\n"
         "                    clock.road_drive->observe_refresh(clock.instructions_without_mixer(cpu_tick), late);\n"
         "                }"),
        ("        const auto stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);\n        emu->max_instr = deadline;",
         "        road_timing::probe.guest(true);\n"
         "        const auto stop = x86emu_run(emu, X86EMU_RUN_MAX_INSTR);\n"
         "        road_timing::probe.guest(false);\n        emu->max_instr = deadline;"),
        ("        if (wall_ms >= road.next_report_ms) {",
         "        if (wall_ms >= road.next_report_ms) {\n"
         "            if (road_timing::probe.active) road_timing::probe.report(wall_ms);"),
        ("            ctx.sound_clock->road_drive.emplace(road.ready_tick);",
         "            ctx.sound_clock->road_drive.emplace(road.ready_tick);\n"
         "            road_timing::probe.start(ctx.sound_clock->enter_tick.has_value());"),
        ("                if (port == 0x3da && operation == X86EMU_MEMIO_I) {",
         "                if (port == 0x3da && operation == X86EMU_MEMIO_I) {\n"
         "                    if (road_timing::probe.active) ++road_timing::probe.retrace_reads;"),
        ("        if (offset == road_render::sample_loop_offset) {",
         "        road_timing::probe.mark(offset);\n"
         "        if (offset == road_render::sample_loop_offset) {"),
        ("        sound->enter_tick.reset();",
         "        sound->enter_tick.reset();\n        road_timing::probe.mixing(false);"),
        ("        sound.enter_tick = emu->x86.R_TSC;",
         "        sound.enter_tick = emu->x86.R_TSC;\n        road_timing::probe.mixing(true);"),
    ])
    replace(runner / "frontend.cpp", [
        ('#include "frontend.h"', '#include "frontend.h"\n#include "road_timing.h"'),
        ("        if (!painted || rgb != last_frame) {",
         "        if (!painted || rgb != last_frame) {\n"
         "            road_timing::HostScope timing{road_timing::pack};"),
        ("        if (redraw) {\n            auto* x = display.get();",
         "        if (redraw) {\n"
         "            road_timing::HostScope timing{road_timing::x11};\n"
         "            if (road_timing::probe.active) ++road_timing::probe.puts;\n"
         "            auto* x = display.get();"),
        ("    window->events(input_enabled);",
         "    {\n        road_timing::HostScope timing{road_timing::events};\n"
         "        window->events(input_enabled);\n    }"),
        ("    window->present(vga_rgb(machine, video));",
         "    const auto frame = [&] {\n        road_timing::HostScope timing{road_timing::rgb};\n"
         "        return vga_rgb(machine, video);\n    }();\n    window->present(frame);"),
        ("        std::this_thread::sleep_until(window->next_refresh);",
         "        road_timing::HostScope timing{road_timing::sleep};\n"
         "        std::this_thread::sleep_until(window->next_refresh);"),
    ])
    subprocess.run(["bash", scripts / "build_runner.sh", output / "rally"], check=True)
    if args.direct_driver:
        fixtures = EVIDENCE.parent / "2026-12-12-road-driving-speed"
        subprocess.run(
            ["c++", "-std=c++17", "-O2", "-march=x86-64", "-mtune=generic", "-I", runner,
             fixtures / "scotland_parent.cpp",
             *(runner / f"{name}.cpp" for name in
               ("real_mode", "dos", "mz", "protected_mode", "frontend", "audio_output")),
             "-static-libstdc++", "-static-libgcc", "-lx86emu", "-lX11", "-lasound",
             "-o", output / "scotland-parent"],
            check=True,
        )


if __name__ == "__main__":
    main()
