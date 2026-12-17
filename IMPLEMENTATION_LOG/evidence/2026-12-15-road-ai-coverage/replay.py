"""Repeat DOS drives with recorded clocks and compare files, without replaying game state."""
from argparse import Namespace
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from drive import options, HERE, grid, build, verify


def raw(folder, key):
    return gzip.decompress((folder / (key+".gz")).read_bytes())


def clocked(game, folder, output, sync_ai):
    rows = grid.live.parse(raw(folder, "BONUS.OUT"))
    ticks = bytes(r["delta"] for r in rows)
    elapsed = [str(r["random"]) for r in rows]
    original = grid.live.make_experiment

    def attach(*args, **kw):
        src = output / "live_bonus_probe.S"
        code = src.read_text()
        if code.count("    call original_contact") != 1:
            raise ValueError(src)
        code = code.replace("    call original_contact", "    call .Lsync_elapsed\n    call original_contact")
        clock = (HERE.parent / "2026-12-15-road-same-frame/clock.S").read_text()
        src.write_text(code + "\n.equ RECORDED_FRAMES," + str(len(ticks)) + "\n"
                       + clock.replace("tick_values:", "tick_values: .byte "+",".join(map(str,ticks)))
                       + "\n.balign 4\nelapsed_values: .long "+",".join(elapsed)+"\n")
        kw["extra_hooks"] += ((0x64664, "e8eb4effff", "replay_ticks"),)
        kw["extra_targets"]["original_start"] = 0x59554
        if sync_ai:
            with src.open("a") as stream:
                stream.write("""
.global sync_opponents
.extern original_opponents
sync_opponents:
    pushfd
    cli
    call .Lsync_elapsed
    call original_opponents
    popfd
    ret
""")
            kw["extra_hooks"] += ((0x646af, "e8e67effff", "sync_opponents"),)
            kw["extra_targets"]["original_opponents"] = 0x5c59a
        return original(*args, **kw)

    grid.live.make_experiment = attach
    try:
        return build(Namespace(output=output, game=game))
    finally:
        grid.live.make_experiment = original


def main():
    parser = options()
    parser.add_argument("--selected", action="store_true")
    parser.add_argument("--source", type=Path, default=HERE / "grids")
    parser.add_argument("--sync-ai", action="store_true")
    args = parser.parse_args()
    setup, _ = grid.live.build([grid.live.TESTS / "road_replay_probe.c"])
    jobs = []
    missing_sources = []
    folders = sorted(args.source.iterdir())
    if args.selected:
        folders = [HERE / r["source"] / r["course"] for r in verify.read_json(HERE / "selected.json")]
    for f in folders:
        if not f.is_dir() or (args.courses and f.name not in args.courses):
            continue
        if not (f / "BONUS.OUT.gz").is_file():
            print("Missing source trace", f.name, flush=True)
            missing_sources.append(f.name)
            continue
        out = args.output / f.name
        out.mkdir(parents=True)
        binary, manifest = clocked(args.game, f, out, args.sync_ai)
        jobs.append((f, out, binary, manifest))

    def run(job):
        f, out, binary, manifest = job
        work = out / "dosbox"
        status = grid.live.run(args.game, args.dosbox, work, binary, setup, raw(f, "STATE.BIN"),
            grid.live.CONFIG.unpack(raw(f, "DRIVE.IN")), timeout=300, memory=32,
            fixture_files=(("ROUTE.IN", raw(f, "ROUTE.IN")),), protected_cycles=args.cycles)
        dest = args.output / "replayed" / f.name
        dest.mkdir(parents=True)
        checks = {}
        for key in [*verify.read_json(f / "report.json")["trace"], "AUDIT.OUT", "dosbox.log"]:
            if not (work / key).exists():
                continue
            data = (work / key).read_bytes()
            if key == "dosbox.log":
                (dest / (key+".gz")).write_bytes(gzip.compress(data, mtime=0))
            else:
                checks[key] = sha256(data).hexdigest()
        missing = [key for key in (*verify.read_json(f / "report.json")["trace"], "AUDIT.OUT")
                   if checks.get(key) != sha256(raw(f, key)).hexdigest()]
        grid.track.write_json(dest / "report.json", dict(status=status, binary=manifest, checks=checks,
                                                        cycles=args.cycles, differences=missing, sync_ai=args.sync_ai))
        print(f.name, status, missing, flush=True)
        return not missing and status == grid.CLEAN_EXIT

    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(run, jobs))
    if missing_sources or not results or not all(results):
        raise SystemExit("review replay results")


if __name__ == "__main__":
    main()
