#!/usr/bin/env python3
"""Replay RALLY through BOINK into Scotland on DOSBox Staging."""

import argparse
from contextlib import contextmanager
import ctypes
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile
import struct
import subprocess
from time import monotonic, sleep


DECOMP = Path(__file__).resolve().parents[1]
BOINK = "WorldRal/GO/BOINK.EXE"
RALLY = "WorldRal/RALLY.EXE"
ROAD = "WorldRal/ROAD.EXE"
ROAD_ENGINE = "WorldRal/ROADREF.EXE"
LEVEL = "wrf/MAP/LEVEL00.MAP"
ROAD_MUSIC = "wrf/MUSIC/TRACK05.WAV"
ASSETS = (BOINK, ROAD, LEVEL, ROAD_MUSIC)
STATE_BYTES = 219
RALLY_SHA256 = "e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b"
EXEC_AT = 0x0a14
EXEC_CODE = bytes.fromhex("b8004bcd21")
READ, OPEN = 0x01, 0x20
EVENT = struct.Struct("iIII")
SOUND_CONFIG = (
    "memsize=16", "core=normal", "cpu_cycles=30000", "cpu_cycles_protected=60000",
    "sbtype=sbpro2", "sbbase=220", "irq=7", "dma=1", "mididevice=none",
    "joysticktype=none", "output=surface",
)


class HandoffTimeout(RuntimeError):
    pass


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def build_observed_rally(reference, output):
    if digest(reference) != RALLY_SHA256:
        raise ValueError("Expected the prepared reference RALLY.EXE")
    image = bytearray(reference.read_bytes())
    header_bytes = struct.unpack_from("<H", image, 8)[0] * 16
    at = header_bytes + EXEC_AT
    if image[at:at + len(EXEC_CODE)] != EXEC_CODE:
        raise ValueError("Unexpected RALLY EXEC instructions")
    overlay_offset = len(image) - header_bytes
    resume_offset = EXEC_AT + len(EXEC_CODE)
    obj = output / "observer.o"
    overlay = output / "observer.bin"
    source = DECOMP / "tests/boink_dosbox_handoff_observer.S"
    subprocess.run(["as", "--32", "-o", obj, source], check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-N", "-e", "observe_exec", "--oformat", "binary",
                    f"--defsym=resume_exec={resume_offset:#x}", "-Ttext", hex(overlay_offset),
                    "-o", overlay, obj], check=True)
    # RALLY preserves 0x282 paragraphs including the PSP before EXEC.
    if overlay_offset + overlay.stat().st_size + 0x100 > 0x282 * 16:
        raise ValueError("Observer does not fit RALLY's retained allocation")
    image[at:at + len(EXEC_CODE)] = b"\xe9" + struct.pack("<h", overlay_offset - EXEC_AT - 3) + b"\x90\x90"
    image.extend(overlay.read_bytes())
    struct.pack_into("<HH", image, 2, len(image) % 512, (len(image) + 511) // 512)
    binary = output / "RALLY-observed.EXE"
    binary.write_bytes(image)
    return binary


@contextmanager
def watch_assets(work, assets):
    """Observe DOSBox opening and reading the private fixture's actual files."""
    libc = ctypes.CDLL(None, use_errno=True)
    fd = libc.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
    if fd < 0:
        raise OSError(ctypes.get_errno(), "inotify_init1")
    try:
        watches = {}
        for name in assets:
            watch = libc.inotify_add_watch(fd, os.fsencode(work / name), OPEN | READ)
            if watch < 0:
                raise OSError(ctypes.get_errno(), name)
            watches[watch] = name

        def events():
            try:
                raw = os.read(fd, 65536)
            except BlockingIOError:
                return
            position = 0
            while position < len(raw):
                watch, mask, _, name_length = EVENT.unpack_from(raw, position)
                position += EVENT.size + name_length
                if watch in watches:
                    for flag, event in ((OPEN, "open"), (READ, "read")):
                        if mask & flag:
                            yield watches[watch], event
        yield events
    finally:
        os.close(fd)


def save_boink_frame(path, output):
    data = path.read_bytes()
    if len(data) != 768 + 64000:
        raise ValueError(f"Incomplete VGA capture at {path}")
    palette = bytes(channel << 2 | channel >> 4 for channel in data[:768])
    colors = [palette[i:i + 3] for i in range(0, len(palette), 3)]
    rgb = b"".join(colors[pixel] for pixel in data[768:])
    output.write_bytes(b"P6\n320 200\n255\n" + rgb)
    return sha256(rgb).hexdigest()


def run(game, dosbox, boink, observed_rally, work, timeout, capture_seconds, protected_cycles,
        *, road_assets=(), road_input=None, road_entry=None):
    work.mkdir()
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", work], check=True)
    copyfile(boink, work / BOINK)
    if road_entry is not None:
        (work / ROAD).rename(work / ROAD_ENGINE)
        copyfile(road_entry, work / ROAD)
    if observed_rally is not None:
        copyfile(observed_rally, work / RALLY)
    captures = work / "capture"
    captures.mkdir()
    conf = work / "fixture.conf"
    conf.write_text(f"[capture]\ncapture_dir = {captures}\n")
    batch = [r"cd \WorldRal"]
    if capture_seconds:
        batch.append("config -avistart")
    batch.extend(("autotype -w 4 -p 0.5 " + " ".join(["enter", ",", ","] * 20), "rally.exe"))
    if capture_seconds:
        batch.append("config -avistop")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(batch) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "-conf", conf]
    settings = [f"cpu_cycles_protected={protected_cycles}" if option.startswith("cpu_cycles_protected=") else option
                for option in SOUND_CONFIG]
    for option in settings:
        command.extend(("--set", option))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    environment = dict(os.environ, SDL_VIDEODRIVER="x11" if road_input else "offscreen",
                       SDL_AUDIODRIVER="dummy")
    exec_assets = (BOINK, ROAD, ROAD_ENGINE, LEVEL, ROAD_MUSIC) if road_entry is not None else ASSETS
    assets = exec_assets + tuple(road_assets)
    seen = {name: {} for name in assets}
    open_order = []
    with watch_assets(work, assets) as pending, (work / "dosbox.log").open("w") as log:
        process = subprocess.Popen(command, cwd=work, env=environment, stdout=log, stderr=subprocess.STDOUT)
        try:
            start = monotonic()
            while True:
                elapsed = monotonic() - start
                for name, event in pending():
                    if event == "open" and event not in seen[name]:
                        open_order.append(name)
                    seen[name].setdefault(event, round(elapsed, 3))
                if all("read" in seen[name] for name in assets):
                    if road_input is not None:
                        road_input(process.pid)
                        road_input = None
                    if elapsed >= seen[ROAD_MUSIC]["read"] + capture_seconds:
                        break
                if process.poll() is not None:
                    raise RuntimeError(f"{work.name}: Scotland did not load; observed {seen}, see dosbox.log")
                if elapsed > timeout:
                    raise HandoffTimeout(f"{work.name}: Scotland timed out; observed {seen}, see dosbox.log")
                sleep(.025)
        finally:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()

    if tuple(name for name in open_order if name in exec_assets) != exec_assets:
        raise ValueError(f"{work.name}: Wrong asset-open order {open_order}")
    diagnostic = (work / "dosbox.log").read_text(errors="replace")
    result = {
        "boink_sha256": digest(work / BOINK), "rally_sha256": digest(work / RALLY),
        "road_sha256": digest(work / ROAD), "map_sha256": digest(work / LEVEL),
        "asset_events_elapsed_seconds": seen,
        "asset_open_order": open_order,
        "illegal_reads": diagnostic.count("Illegal read"),
        "illegal_writes": diagnostic.count("Illegal write"),
        "dosbox_avi": [str(path.relative_to(work)) for path in sorted(captures.glob("*.avi"))],
        "dosbox_config_overrides": settings,
    }
    if road_entry is not None:
        result["road_engine_sha256"] = digest(work / ROAD_ENGINE)
    if observed_rally is not None:
        boink_state = (work / "BOINK.IN").read_bytes()
        road_state = (work / "ROAD.IN").read_bytes()
        if len(boink_state) != STATE_BYTES or len(road_state) != STATE_BYTES:
            raise ValueError(f"{work.name}: Incomplete DOS VGA handoff capture")
        if (boink_state != road_state or road_state[0xc0:0xc3].lower() != b"aaa" or
                road_state[0xc7:0xcb] != b"\xff" * 4):
            raise ValueError(f"{work.name}: BOINK did not preserve the Rookie driver and Scotland selection")
        result.update(boink_in_hex=boink_state.hex(), road_in_hex=road_state.hex(),
                      handoff_bytes=len(road_state), scotland_selector_hex=road_state[0xc7:0xcb].hex(),
                      boink_final_rgb_sha256=save_boink_frame(work / "BOINK.VGA", work / "boink-final.ppm"))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(field, type=Path)
    parser.add_argument("--timeout", type=float, default=75)
    parser.add_argument("--protected-cycles", type=int, default=60000)
    parser.add_argument("--video-seconds", type=float, default=0,
                        help="also capture DOSBox AVI through this many seconds after ROAD reads music")
    parser.add_argument("--unmodified-rally", action="store_true",
                        help="observe asset reads without adding a test overlay to RALLY")
    parser.add_argument("--retry-reference", action="store_true",
                        help="make one more reference attempt if the original times out")
    args = parser.parse_args()
    game, dosbox, rebuilt, output = (getattr(args, field).resolve()
                                    for field in ("game", "dosbox", "candidate", "output"))
    output.mkdir()
    observed_rally = None if args.unmodified_rally else build_observed_rally(game / RALLY, output)
    results = {}
    for name, boink in (("reference", game / BOINK), ("rebuilt", rebuilt)):
        designations = (name, name + "-retry") if name == "reference" and args.retry_reference else (name,)
        prior_timeouts = []
        for designation in designations:
            try:
                results[name] = run(game, dosbox, boink, observed_rally, output / designation, args.timeout,
                                    args.video_seconds, args.protected_cycles)
            except HandoffTimeout as failure:
                prior_timeouts.append({"directory": designation, "error": str(failure)})
                results[name] = {"error": str(failure)}
                continue
            except (OSError, RuntimeError, ValueError) as failure:
                results[name] = {"error": str(failure)}
            break
        results[name].update(directory=designation, prior_timeouts=prior_timeouts)
    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "rally_observer": observed_rally is not None, **results}
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    if any("error" in result for result in results.values()):
        raise SystemExit(f"DOSBox handoff check did not finish; see {output / 'comparison.json'}")
    if results["rebuilt"]["illegal_reads"] or results["rebuilt"]["illegal_writes"]:
        raise SystemExit(f"Rebuilt BOINK path caused illegal DOSBox memory access; see {output / 'comparison.json'}")
    fields = ("road_sha256", "map_sha256")
    if observed_rally is not None:
        fields += ("road_in_hex", "boink_final_rgb_sha256")
    for field in fields:
        if results["reference"][field] != results["rebuilt"][field]:
            raise ValueError(f"DOSBox BOINK/ROAD handoff differs in {field}")
    print("PASS: RALLY reached Scotland in DOSBox" +
          (" with identical BOINK VGA and 219-byte ROAD handoff" if observed_rally is not None else ""))


if __name__ == "__main__":
    main()
