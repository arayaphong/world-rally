#!/usr/bin/env python3
"""Drive the final line crossing in DOSBox and check the result read by RALLY."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
from shutil import copyfile
import struct
import subprocess
from time import monotonic, sleep

from build_road_surface import append_payload
from capture_road_dosbox_replay import dosbox_window, RunnerWindow
from check_boink_dosbox_handoff import BOINK, LEVEL, RALLY, RALLY_SHA256, ROAD, ROAD_MUSIC, SOUND_CONFIG, digest, watch_assets
from check_road_le_c_call import branch
from check_road_le_checkpoints import ROAD_SHA256, TESTS, patch_road
from le_image import load_le


HISORT = "WorldRal/HISCORE/HISORT.EXE"
GOV = "WorldRal/GO/GOV.EXE"
ASSETS = (BOINK, ROAD, LEVEL, ROAD_MUSIC, HISORT, GOV)
ACCELERATE_AFTER = 8
STATE_SIZE = 219
TRANSITION = 0xcb
RESULT_CALL = 0x59583
FINISH_RECORD = struct.Struct("<6I")


def assemble(source, name, output, address, linker_symbols, *, defines=()):
    obj = output / f"{name}.o"
    binary = output / f"{name}.bin"
    subprocess.run(["as", "--32", *[f"--defsym={define}" for define in defines], "-o", obj, TESTS / source], check=True)
    subprocess.run(["ld", "-m", "elf_i386", "-N", "--oformat", "binary", "-Ttext", hex(address), "-e", hex(address),
                    *[f"--defsym={key}={value:#x}" for key, value in linker_symbols.items()],
                    "-o", binary, obj], check=True)
    symbols = {}
    for line in subprocess.check_output(["nm", "-g", "--defined-only", obj], text=True).splitlines():
        offset, _, label = line.split()
        symbols[label] = int(offset, 16)
    return binary.read_bytes(), symbols


def result_writer_call(layout):
    call = layout.image[RESULT_CALL:RESULT_CALL + 5]
    if len(call) != 5 or call[0] != 0xe8:
        raise ValueError("Expected a direct CALL to the ROAD result writer")
    target = RESULT_CALL + len(call) + int.from_bytes(call[1:], "little", signed=True)
    if not 0 <= target < layout.file_backed_bytes:
        raise ValueError("The ROAD result writer lies outside the LE code image")
    return target, call.hex()


def road_probe(road, output, *, at_resume=False):
    original = road.read_bytes()
    layout = load_le(original)
    pad = -layout.file_backed_bytes % 4
    defines = ()
    result_writer, result_call_bytes = result_writer_call(layout)
    linker_symbols = {"original_result_writer": result_writer}
    finish_hook = (0x51bc3, "8986e4000000")
    observation = "original-rank-store"
    if at_resume:
        defines = ("ROAD_FINISH_AT_RESUME=1",)
        finish_hook = (0x51bc9, "8b467403868c000000")
        observation = "lap-continuation"
        if original[layout.data_file_offset + 0x51bc9] == 0xe9:
            # The lateral build uses the lap continuation as its entry hook.
            finish_hook = (0x51dd8, "81a6cc000000ff7ff7ff")
            defines += ("ROAD_FINISH_AFTER_MOTION=1",)
            observation = "height-continuation"
        if original[layout.data_file_offset + 0x51dd8] == 0xe9:
            # A rebuilt flag update now owns the height continuation.
            finish_hook = (0x501c7, "e8af030000")
            defines = ("ROAD_FINISH_AT_RESUME=1", "ROAD_FINISH_AFTER_CAR_UPDATE=1")
            linker_symbols["original_car_update"] = 0x5057b
            observation = "car-update-return"
    payload, symbols = assemble("road_finish_probe.S", "road-finish-probe", output, layout.file_backed_bytes + pad,
                                linker_symbols, defines=defines)
    hooks = (
        (0x59c32, "e990000000", b"\xe9", "seed_final_lap"),
        (*finish_hook, b"\xe8", "observe_car_finish"),
        (RESULT_CALL, result_call_bytes, b"\xe8", "observe_result_write"),
    )
    edits = []
    for offset, before, opcode, symbol in hooks:
        at = layout.data_file_offset + offset
        target = len(original) + pad + symbols[symbol]
        edits.append((at, before, branch(opcode, at, target) + "90" * (len(before) // 2 - 5)))
    patched, before_after = patch_road(original, layout, edits)
    binary, append_report = append_payload(patched, bytes(pad) + payload)
    shift = load_le(binary).data_file_offset - layout.data_file_offset
    for edit in before_after:
        edit["output_file_offset"] = hex(int(edit["file_offset"], 16) + shift)
    return binary, {"original_sha256": sha256(original).hexdigest(), "patched_sha256": sha256(binary).hexdigest(),
                    "observation": observation, "result_writer": hex(result_writer),
                    "append": append_report, "hooks": before_after}


def rally_probe(rally, output):
    if digest(rally) != RALLY_SHA256:
        raise ValueError("Expected the prepared build of RALLY.EXE")
    binary = bytearray(rally.read_bytes())
    mz_header = struct.unpack_from("<H", binary, 8)[0] * 16
    append_offset = len(binary) - mz_header
    payload, symbols = assemble("rally_road_result_probe.S", "rally-result-probe", output, append_offset,
                                {"rally_readback": 0x08fd})
    at = mz_header + 0x0c99
    prior = bytes.fromhex("e861fc")
    if binary[at:at + 3] != prior or len(binary) + len(payload) - mz_header + 0x100 > 0x282 * 16:
        raise ValueError("Unexpected RALLY readback location or retained memory size")
    replacement = b"\xe8" + struct.pack("<h", append_offset + symbols["observe_road_result"] - 0x0c9c)
    binary[at:at + 3] = replacement
    binary.extend(payload)
    struct.pack_into("<HH", binary, 2, len(binary) % 512, (len(binary) + 511) // 512)
    return bytes(binary), {"original_sha256": RALLY_SHA256, "patched_sha256": sha256(binary).hexdigest(),
                           "hook_file_offset": hex(at), "before": prior.hex(), "after": replacement.hex()}


def capture(dosbox, work, verify_gov):
    captures = work / "capture"
    captures.mkdir()
    batch = ("cd \\WorldRal", "config -avistart",
             "autotype -w 4 -p 0.5 " + " ".join(["enter", ",", ","] * 20), "rally.exe", "config -avistop")
    (work / "PLAY.BAT").write_bytes(("\r\n".join(batch) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", f"capture_dir={captures}"]
    for setting in SOUND_CONFIG:
        command.extend(("--set", setting))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_VIDEODRIVER="x11", SDL_AUDIODRIVER="dummy")
    checkpoint = GOV if verify_gov else HISORT
    observed = {}
    throttle_at = None
    window = None
    failure = None
    with watch_assets(work, ASSETS) as pending, (work / "dosbox.log").open("w") as log:
        start = monotonic()
        process = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while process.poll() is None:
                now = monotonic() - start
                for path, event in pending():
                    if event == "read" and path not in observed:
                        observed[path] = now
                        (work / "asset-reads.json").write_text(json.dumps(observed, indent=2) + "\n")
                if throttle_at is None and ROAD_MUSIC in observed and now >= observed[ROAD_MUSIC] + ACCELERATE_AFTER:
                    window = RunnerWindow(dosbox_window(process.pid))
                    window.key("KP_Up", True)
                    throttle_at = now
                if window is not None and ((work / "ROAD.OUT").is_file() or now >= throttle_at + 12):
                    window.key("KP_Up", False)
                    window.__exit__(None, None, None)
                    window = None
                if checkpoint in observed:
                    break
                if now >= 105:
                    failure = f"DOSBox timed out waiting for {checkpoint}"
                    break
                sleep(.02)
            else:
                failure = f"DOSBox exited before {checkpoint} (exit {process.returncode})"
        finally:
            if window is not None:
                if process.poll() is None:
                    window.key("KP_Up", False)
                window.__exit__(None, None, None)
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
    log = (work / "dosbox.log").read_text(errors="replace")
    return {"asset_read_order": list(observed), "reads_seconds": observed, "checkpoint": checkpoint,
            "accelerate_seconds": throttle_at, "failure": failure,
            "illegal_access": any(term in log for term in ("Illegal read", "Illegal write")),
            "captures": [str(p.relative_to(work)) for p in sorted(captures.glob("*.avi"))]}


def read_results(work, *, at_resume=False):
    data = (work / "FINISH.BIN").read_bytes()
    if len(data) != 12 + FINISH_RECORD.size * 8 or data[:4] != b"RDF1":
        raise ValueError("ROAD's finish-event trace is incomplete")
    lap_limit, count = struct.unpack_from("<II", data, 4)
    if lap_limit != 4 or not 3 <= count <= 8:
        raise ValueError(f"Unexpected Scotland lap count or number of recorded finishes: {lap_limit}, {count}")
    fields = ("car_slot", "lap", "rank_at_finish", "flags", "total_ticks", "best_lap_ticks")
    finishes = [dict(zip(fields, FINISH_RECORD.unpack_from(data, 12 + i * FINISH_RECORD.size)))
                for i in range(count)]
    if len({row["car_slot"] for row in finishes}) != count or any(
            row["lap"] != lap_limit + 1 or row["car_slot"] >= 8 or row["rank_at_finish"] >= 8 for row in finishes):
        raise ValueError("The finish branch did not see distinct cars completing the final lap")
    road, rally = ((work / name).read_bytes() for name in ("ROAD.OUT", "RALLY.OUT"))
    if len(road) != STATE_SIZE or road != rally:
        raise ValueError("RALLY did not receive the complete ROAD result block")
    if road[TRANSITION:TRANSITION + 4] != b"\x06\0\0\0" or road[0xc7:0xcb] != b"\xff" * 4:
        raise ValueError("ROAD did not return the Scotland post-race transition 6")
    if road[0xd3:0xd7] != bytes.fromhex("78563412") or road[0xc0:0xc3].lower() != b"aaa":
        raise ValueError("The ROAD result did not preserve the expected driver and state magic")
    results = []
    for rank in range(8):
        start = rank * 24
        car_type, flags, _ = struct.unpack_from("<3I", road, start)
        total, best = struct.unpack_from("<2I", road, start + 0x10)
        results.append({"place": rank + 1, "car_type": car_type, "flags": flags,
                        "total_ticks": total, "best_lap_ticks": best})
    player, = [row for row in finishes if row["flags"] & 2]
    returned, = [row for row in results if row["flags"] & 2]
    if (returned["place"] != player["rank_at_finish"] + 1
            or player["best_lap_ticks"] <= 0 or player["total_ticks"] < player["best_lap_ticks"]
            or (player["total_ticks"], player["best_lap_ticks"]) != (returned["total_ticks"], returned["best_lap_ticks"])):
        raise ValueError("The player's place or nonzero race timing did not carry over to RALLY")
    events = "finish_events" if at_resume else "stock_finish_events"
    return {"skipped_to_lap": lap_limit, events: finishes, "results_received_by_rally": results,
            "player": returned, "transition": road[TRANSITION], "state_sha256": sha256(road).hexdigest(),
            "state_bytes": len(road), "state_hex": road.hex()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "boink", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--verify-gov", action="store_true", help="also wait for the program after HISORT")
    parser.add_argument("--road", type=Path, help="verify the race finish with a rebuilt ROAD.EXE")
    args = parser.parse_args()
    game, dosbox, boink, output = map(Path.resolve, (args.game, args.dosbox, args.boink, args.output))
    if digest(game / ROAD) != ROAD_SHA256:
        raise ValueError("Expected the prepared WAV build of ROAD.EXE in the game directory")
    output.mkdir()
    subprocess.run(["cp", "-a", "--reflink=auto", game / "WorldRal", game / "wrf", output], check=True)
    rebuilt = args.road is not None
    patched_road, road_report = road_probe(args.road or game / ROAD, output, at_resume=rebuilt)
    patched_rally, rally_report = rally_probe(game / RALLY, output)
    for name, data in ((BOINK, boink.read_bytes()), (ROAD, patched_road), (RALLY, patched_rally)):
        (output / name).unlink()
        (output / name).write_bytes(data)
    report = {
        "dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
        "boink_sha256": digest(boink), "road_probe": road_report, "rally_probe": rally_report,
        "capture": capture(dosbox, output, args.verify_gov),
    }
    destination = output / "finish-report.json"
    destination.write_text(json.dumps(report, indent=2) + "\n")
    race = report["capture"]
    report["finish"] = read_results(output, at_resume=rebuilt)
    destination.write_text(json.dumps(report, indent=2) + "\n")
    expected = ASSETS if args.verify_gov else ASSETS[:-1]
    if race["failure"] or race["illegal_access"] or tuple(race["asset_read_order"][:len(expected)]) != expected:
        raise SystemExit(f"Unexpected DOSBox execution or asset order; see {destination}")
    print(destination)


if __name__ == "__main__":
    main()
