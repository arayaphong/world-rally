"""Build a scratch recorder and compare ROAD's actual indexed frames and palette."""
import argparse
import hashlib
import json
import os
import re
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
DIRECT = HERE.parent / "2026-12-12-road-driving-speed"
FRAME = 320 * 200
RECORD = FRAME + 256 * 3 + 1


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Expected one exact insertion point: {old[:100]!r}")
    return text.replace(old, new)


def build(runner, output):
    text = (runner / "protected_mode.cpp").read_text()
    device = "std::uint64_t device_tick(const Context& ctx, std::uint64_t cpu_tick)\n{"
    hook = (HERE / "kernel_hook.inc").read_text() + (HERE / "parity_hook.inc").read_text()
    text = replace_once(text, device, hook + "\n" + device)
    text = replace_once(text, "const auto instructions = clock.instructions_without_mixer(cpu_tick);",
                        "const auto instructions = clock.instructions_without_mixer("
                        "capture_pass_start.value_or(cpu_tick)) - capture_pass_ticks;")
    irq = "    if ((x.R_EFLG & 0x200) && (x.R_CR0 & 1) && (!sound || !sound->enter_tick)) {"
    text = replace_once(text, irq, irq.replace("if (", "if (!capture_pass_start && "))
    boundary = "    if (ctx.road && observe_road_progress(emu, ctx)) {\n        return 1;\n    }"
    text = replace_once(text, boundary, boundary + """
    if (capture_sprite_stage(ctx, x)) {
        ctx.road->stop = true;
        return 1;
    }""")
    # Use the same fast RAM callback as untraced --play once the track is ready.
    text = replace_once(text, "        road.ready = true;", """        road.ready = true;
        x86emu_set_memio_handler(emu, handle_road_memory_io);""")
    # Standalone parent invokes the interactive CPU/render path without an X11/ALSA sink.
    source = output / "protected_mode.cpp"
    parent = (DIRECT / "scotland_parent.cpp").read_text()
    parent = replace_once(parent, "RoadCheckpoint::controls, nullptr", "RoadCheckpoint::interactive, nullptr")
    source_parent = output / "scotland_parent.cpp"
    source_parent.write_text(parent)
    text = replace_once(text, "ctx.audio_output = &output;\n    }\n    std::ofstream capture;\n    if (ctx.road->checks_audio()", "ctx.audio_output = nullptr;\n    }\n    std::ofstream capture;\n    if (ctx.road->checks_audio()")
    source.write_text(text)
    binary = output / "capture"
    subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O2", "-pthread", "-Wall", "-Wextra",
                    "-I", runner, source_parent, source,
                    *[runner / f"{s}.cpp" for s in ("real_mode", "dos", "mz", "frontend", "audio_output")],
                    "-lx86emu", "-lX11", "-lasound", "-o", binary], check=True)
    return binary


def isolated_game(root, dest, mode):
    game = dest / "game"
    dos = game / "WorldRal"
    (dos / "SETUP").mkdir(parents=True)
    (game / "wrf").symlink_to(root / "wrf", target_is_directory=True)
    for item in (root / "WorldRal").iterdir():
        if item.name != "SETUP":
            (dos / item.name).symlink_to(item, target_is_directory=item.is_dir())
    cfg = bytearray((root / "WorldRal/SETUP/SETUP.CFG").read_bytes())
    if len(cfg) != 68 or cfg[0] != 0x0b:
        raise ValueError("Expected the 68-byte prepared SETUP.CFG")
    cfg[59] = mode
    (dos / "SETUP/SETUP.CFG").write_bytes(cfg)
    return dos / "ROAD.EXE"


def run(binary, road, mode, engine, root, kernel_fixtures=False):
    dest = root / engine
    dest.mkdir()
    env = dict(os.environ)
    for name in ("WRF_SPRITE_RENDER", "WRF_ROAD_STATS", "WRF_TRACE", "WRF_CAPTURE_KERNELS"):
        env.pop(name, None)
    if kernel_fixtures:
        fixtures = dest / "kernels"
        fixtures.mkdir()
        env["WRF_CAPTURE_KERNELS"] = str(fixtures)
    env["WRF_SPRITE_STATS"] = "1"
    if engine != "threaded":
        env["WRF_SPRITE_RENDER"] = engine
    with (dest / "run.log").open("w") as log:
        subprocess.run([binary, "--profile", road, DIRECT / "scotland-handoff.bin"],
                       stdout=log, stderr=subprocess.STDOUT, env=env, cwd=dest,
                       check=True, timeout=150)
    rows = [s.split() for s in (dest / "frames.tsv").read_text().splitlines()]
    data = (dest / "frames.bin").read_bytes()
    if len(data) != len(rows) * RECORD or not rows or any(int(r[2]) != mode for r in rows):
        raise ValueError(f"Invalid capture for {dest}")
    for frame in range(8):
        expected = ["far-before", "far-after", "near-before", "near-after"]
        if [r[1] for r in rows if int(r[0]) == frame and r[1] != "vga"] != expected:
            raise ValueError(f"Missing sprite pass in frame {frame}, {dest}")
    if sum(r[1] == "vga" for r in rows) < 7:
        raise ValueError(f"Missing presented frames in {dest}")
    lines = [line for line in (dest / "run.log").read_text().splitlines()
             if line.startswith("road_sprite_batches=")]
    counts = dict((key, int(value)) for key, value in re.findall(r"(\w+)=(\d+)", lines[-1])) if lines else {}
    if engine != "guest" and counts.get("road_sprite_batches", 0) == 0:
        raise ValueError(f"No populated sprite batches ran for {dest}")
    if engine == "threaded" and counts.get("parallel", 0) == 0:
        raise ValueError(f"No parallel batch ran for {dest}")
    return rows, data, counts


def compare(oracle, candidate):
    expected, gold, _ = oracle
    actual, data, counts = candidate
    if expected != actual:
        mismatch = next((pair for pair in zip(expected, actual) if pair[0] != pair[1]), None)
        raise ValueError(f"Different checkpoint order or normalized guest clock: {mismatch}")
    if gold != data:
        p = next(i for i, pair in enumerate(zip(gold, data)) if pair[0] != pair[1])
        stage, byte = divmod(p, RECORD)
        raise ValueError(f"Mismatch at {expected[stage]}, byte {byte}, expected {gold[p]}, got {data[p]}")
    changed = 0
    seam_changed = 0
    for stage, row in enumerate(expected):
        if row[1] == "near-after":
            before = gold[(stage-1)*RECORD: (stage-1)*RECORD+FRAME]
            after = gold[stage*RECORD: stage*RECORD+FRAME]
            changed += sum(a != b for a, b in zip(before, after))
            seam = slice(99 * 320, 101 * 320)
            seam_changed += sum(a != b for a, b in zip(before[seam], after[seam]))
    if not changed or not seam_changed:
        raise ValueError("No near-pass coverage of rows 99 and 100")
    return {"renderer_stats": counts, "checkpoints": len(expected), "compared_bytes": len(data),
            "near_pass_changed_pixels_summed": changed, "seam_changed_pixels_summed": seam_changed,
            "sha256": hashlib.sha256(data).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="Prepared directory containing WorldRal and wrf")
    parser.add_argument("output", type=Path, help="A new scratch directory")
    parser.add_argument("--runner", type=Path, default=REPO / "runner", help="Runner source directory")
    parser.add_argument("--oracle-runner", type=Path, help="Optional separate pre-thread source directory")
    parser.add_argument("--kernel-fixtures", action="store_true",
                        help="Dump up to two actual before/after RAM + x86 register pairs per kernel in guest runs")
    parser.add_argument("--modes", nargs="+", type=int, choices=range(4), default=list(range(4)))
    args = parser.parse_args()
    root = args.output.resolve()
    root.mkdir(parents=True, exist_ok=False)
    binary = build(args.runner.resolve(), root)
    oracle_binary = binary
    if args.oracle_runner:
        (root / "oracle").mkdir()
        oracle_binary = build(args.oracle_runner.resolve(), root / "oracle")
    report = {}
    for mode in args.modes:
        dest = root / str(mode)
        road = isolated_game(args.game.resolve(), dest, mode)
        oracle = run(oracle_binary, road, mode, "guest", dest, args.kernel_fixtures)
        report[str(mode)] = {}
        for engine in ("serial", "threaded"):
            sample = run(binary, road, mode, engine, dest)
            report[str(mode)][engine] = compare(oracle, sample)
            print(mode, engine, report[str(mode)][engine], flush=True)
    (root / "parity.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
