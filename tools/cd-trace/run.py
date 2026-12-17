#!/usr/bin/env python3
"""Trace CD track lookups and play/stop requests from an isolated WRF session."""
import argparse
import csv
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
import time
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
RECORD = struct.Struct("<8sBBHII")


def cue_tracks():
    cue = ROOT / "game/WorldRal/WRF.cue"
    starts = {}
    for line in cue.read_text().splitlines():
        if match := re.fullmatch(r"\s*TRACK (\d+) (\S+)\s*", line):
            track = int(match[1])
        elif match := re.fullmatch(r"\s*INDEX 0?1 (\d+):(\d+):(\d+)\s*", line):
            m, s, f = map(int, match.groups())
            starts[track] = (m * 60 + s) * 75 + f
    sectors, remainder = divmod((cue.parent / "WRF.bin").stat().st_size, 2352)
    if remainder:
        raise ValueError("Truncated BIN")
    return {n: (start, starts.get(n + 1, sectors) - start) for n, start in starts.items() if n > 1}


def frame(packed):
    return (packed >> 16) * 4500 + ((packed >> 8) & 255) * 75 + (packed & 255) - 150


def decode(data, tracks):
    if len(data) % RECORD.size:
        raise ValueError("Partial trace record")
    queries = {}
    rows = []
    for name, cmd, mode, status, first, second in RECORD.iter_unpack(data):
        owner = name.split(b"\0")[0].decode("ascii")
        if cmd == 3:
            start = frame(second)
            if status != 7 or tracks.get(first, (None,))[0] != start:
                raise ValueError(f"{owner}: unexpected track lookup {first} / {start}")
            queries.setdefault(owner, {})[first] = start
            row = ("lookup", first, start, "", "")
        elif cmd == 0x84:
            start = frame(first) if mode == 1 else first
            matches = [n for n, (s, size) in tracks.items() if s == start and 0 < second <= size]
            if len(matches) != 1 or queries.get(owner, {}).get(matches[0]) != start or status & 0x8000:
                raise ValueError(f"{owner}: play range does not match a successful track lookup")
            row = ("play", matches[0], start, second, tracks[matches[0]][1] - second)
            queries[owner] = {}
        else:
            row = ("stop" if cmd == 0x85 else "resume", "", "", "", "")
        rows.append((owner, *row, f"0x{status:04x}"))
    return rows


def capture(work, seconds, demo):
    shutil.copytree(ROOT / "game/WorldRal", work / "WorldRal", ignore=shutil.ignore_patterns(
        "*.bin", "*.cue", "DOSBOX"))
    shutil.copytree(ROOT / "game/wrf", work / "wrf", ignore=shutil.ignore_patterns("MUSIC"))
    # The baseline must run the CD edition even after installing the WAV patch.
    patched = [p for p in (work / "WorldRal").rglob("*.EXE")
               if p.read_bytes().endswith(b"WRF-WAV-LE-1\0")]
    if patched:
        with ZipFile(next(ROOT.glob("World_Rally_Fever*.zip"))) as original:
            for path in patched:
                path.write_bytes(original.read(path.relative_to(work).as_posix()))
    config = (ROOT / "tools/dosbox/dosbox-world-rally.conf").read_text().split("[autoexec]")[0]
    (work / "trace.conf").write_text(config)
    obj = work / "trace.o"
    subprocess.run(["as", "--32", "-o", obj, Path(__file__).with_name("trace.s")], check=True)
    subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "-Ttext=0x100", "--oformat=binary",
                    "-o", work / "TRACE.COM", obj], check=True)
    dosbox, = (ROOT / "game/runtime").glob("dosbox-staging-*/dosbox")
    cue = ROOT / "game/WorldRal/WRF.cue"
    commands = ["mount c .", f'mount d "{cue}"', "c:", "trace.com", "cd WorldRal"]
    if not demo:
        commands.append("autotype -w 4 -p 1.5 " + " ".join(["enter"] * 20))
    commands.extend(["rally.exe", "exit"])
    args = [dosbox, "--noprimaryconf", "--nolocalconf", "--conf", "trace.conf"]
    for command in commands:
        args += ["-c", command]
    target = b"ROLLING" if demo else b"ROAD"
    raw = work / "CDTRACE.LOG"
    env = dict(os.environ, SDL_AUDIODRIVER="dummy", SDL_VIDEODRIVER="offscreen")
    with (work / "host.log").open("w") as log, subprocess.Popen(
            args, cwd=work, env=env, stdout=log, stderr=log) as proc:
        try:
            deadline = time.monotonic() + seconds
            while proc.poll() is None and time.monotonic() < deadline:
                data = raw.read_bytes() if raw.exists() else b""
                complete = data[:len(data) // RECORD.size * RECORD.size]
                if any(n.rstrip(b"\0") == target and cmd == 0x84
                       for n, cmd, *_ in RECORD.iter_unpack(complete)):
                    break
                time.sleep(0.25)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    return raw.read_bytes()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--demo", action="store_true", help="wait for attract mode without key input")
    parser.add_argument("--seconds", type=int, default=120)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    target = "ROLLING" if args.demo else "ROAD"
    output = args.output or ROOT / f"build/logs/cd-trace-{target.lower()}.csv"
    with TemporaryDirectory(prefix="wrf-track-") as tmp:
        data = capture(Path(tmp), args.seconds, args.demo)
    rows = decode(data, cue_tracks())
    if not any(owner == target and event == "play" for owner, event, *_ in rows):
        raise SystemExit(f"Missing {target} playback after {args.seconds}s: {rows}")
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("w", newline="") as out:
        writer = csv.writer(out)
        writer.writerow(("exe", "event", "track", "bin_sector", "length_sectors", "trailing_sectors", "return_ax_or_status"))
        writer.writerows(rows)
    for row in rows:
        if row[1] == "play":
            print(*row)
    print(output)


if __name__ == "__main__":
    main()
