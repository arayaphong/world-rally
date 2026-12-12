#!/usr/bin/env python3
"""Replay exact START menu ticks, input priorities and exit cases in DOSBox."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import file_digest, sha256
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess

from build_rally import build, CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_start import REFERENCE_SHA256
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, status_batch, TESTS
from le_image import load_le

FRAME_JUMP = 0x4fe70
SIZE = 13 * 4 + 2 * 219 + 768 + 2 * 64000
HEADER = struct.Struct("<13I")
SEED = struct.Struct("<15I")
FIELDS = ("row", "idle", "up", "down", "accept", "leaving", "delay", "state", "fade",
          "choice", "finished", "repeat", "done")
KEEP = 0xffffffff
DEFAULT = dict(keys=0, grip_mode=0, grip=0, joystick=0, ticks=1, row=0, idle=100, up=0,
               down=0, accept=0, leaving=0, delay=10, state=0, fade=0, choice=0)
FILES = ("WorldRal/ROOTS.DIR", "WorldRal/SETUP/SETUP.CFG",
         "wrf/START/BG_LOGO.RAW", "wrf/SPL/EXTRA.MOD",
         *(f"wrf/DATA/{name}.COD" for name in ("FONT8X82", "FONT8X16", "FON16X16", "SPD16X16", "FNT32X32")))


def cases():
    rows = []
    def case(name, seed, **expected):
        rows.append((name, DEFAULT | seed, expected))
    # First feed opening fade and the background/text pipeline without replacing the initial fade.
    for i in range(18):
        case(f"opening_{i:02}", {"fade": KEEP, "ticks": 1, "idle": KEEP}, row=0)
    case("up_wrap", {"keys": 1}, row=3, up=1, idle=700)
    case("down_wrap", {"keys": 2, "row": 3}, row=0, down=1, idle=700)
    case("held_up_masks_down_and_enter", {"keys": 7, "row": 2, "up": 1, "down": 1}, row=2, down=1, idle=99, leaving=0)
    case("held_down_masks_enter", {"keys": 6, "row": 2, "up": 1, "down": 1}, row=2, up=0, idle=99, leaving=0)
    case("unlatch_all", {"up": 1, "down": 1, "accept": 1}, up=0, down=0, accept=0)
    case("held_enter_masks_escape", {"keys": 20, "accept": 1}, leaving=0)
    for index, dst in enumerate((3, 2, 12, 0xffffffff)):
        case(f"accept_row_{index}", {"keys": (4, 8)[index % 2], "row": index}, row=index, choice=dst, leaving=1)
    case("escape", {"keys": 16, "row": 2}, choice=0xffffffff, leaving=1)
    case("enter_precedes_escape", {"keys": 20, "row": 1}, choice=2, leaving=1)
    case("grip_up", {"grip_mode": 1, "grip": 0x400}, row=3, up=1)
    case("grip_down", {"grip_mode": 1, "grip": 0x800}, row=1, down=1)
    case("grip_low_button", {"grip_mode": 1, "grip": 0x80, "row": 2}, leaving=1, choice=12)
    case("grip_control_ignored", {"grip_mode": 1, "grip": 0x100}, leaving=0, row=0)
    case("grip_disabled_ignored", {"grip_mode": 0, "grip": 0xfff}, leaving=0, row=0)
    case("grip_unsupported_mode", {"grip_mode": 2, "grip": 0xfff}, leaving=0, row=0)
    case("grip_vs_key_priority", {"keys": 2, "grip_mode": 1, "grip": 0x480}, row=3, up=1, leaving=0)
    case("joystick_up", {"joystick": 4}, row=3, up=1)
    case("joystick_down", {"joystick": 8}, row=1, down=1)
    case("joystick_button", {"joystick": 0x80, "row": 3}, choice=0xffffffff, leaving=1)
    case("joystick_ignored", {"joystick": 0x100}, row=0, leaving=0)
    case("timeout_wins_over_key", {"idle": 1, "keys": 4}, leaving=1, choice=5, idle=700)
    case("timeout_overshoot", {"idle": 3, "ticks": 7}, leaving=1, choice=5, delay=3)
    case("already_leaving", {"keys": 2, "leaving": 1}, row=0, choice=0, delay=9)
    case("fade_out_delay_last", {"leaving": 1, "delay": 1}, state=1, fade=2, delay=0)
    case("waiting_for_fade", {"leaving": 1, "delay": 0, "state": 1, "fade": 2}, state=1, finished=0)
    case("fade_completed", {"leaving": 1, "delay": 0, "state": 1, "fade": 0}, state=2, finished=0)
    for name, destination in (("play", 3), ("setup", 2), ("scores", 12), ("quit", 0xffffffff), ("demo", 5)):
        # KEEP is also the unsigned QUIT value, seed it via ESC on the previous tick.
        if name == "quit":
            case("seed_quit", {"keys": 16}, choice=destination)
        case("handoff_" + name, {"leaving": 1, "delay": 0, "state": 2, "choice": destination},
             finished=1, done=1, repeat=0, choice=destination)
    return rows


def instrument(binary, out):
    le = load_le(binary)
    at = le.data_file_offset + FRAME_JUMP
    old = binary[at:at + 5]
    if old[0] != 0xe9:
        raise ValueError("Expected the WAV poller's tail jump")
    target = FRAME_JUMP + 5 + struct.unpack_from("<i", old, 1)[0]
    code, glue = out / "test.o", out / "abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-c", TESTS / "start_menu_probe.c", "-I", SOURCE, "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", glue, TESTS / "start_menu_probe.S"], check=True)
    payload, symbols = link_payload(out, [glue, code], le.file_backed_bytes, "start_menu_probe", {"game_frame": target})
    edited, edits = patch_road(binary, le, [(at, old.hex(), branch(b"\xe9", FRAME_JUMP, symbols["start_menu_probe"]))])
    probe, growth = append_payload(edited, payload)
    return probe, {"input_sha256": sha256(binary).hexdigest(), "probe_sha256": sha256(probe).hexdigest(),
                   "game_frame": hex(target), "edits": edits, "growth": growth}


def run(root, folder, program, launcher, dosbox, seed_bytes, startup, missing=False):
    folder.mkdir()
    for path in FILES:
        if missing and path.endswith("BG_LOGO.RAW"):
            continue
        dst = folder / path
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(root / path, dst)
    game = folder / "WorldRal/START"
    game.mkdir()
    (game / "START.EXE").write_bytes(program)
    (folder / "PROBE.EXE").write_bytes(launcher)
    (folder / "NAV.IN").write_bytes(seed_bytes)
    state = bytearray(((x * 29 + 7) & 255) for x in range(219))
    struct.pack_into("<I", state, 0xcb, startup)
    (folder / "STATE.BIN").write_bytes(state)
    (folder / "RUN.BAT").write_bytes(status_batch())
    command = [dosbox, "--noprimaryconf", "--nolocalconf", "--set", "cpu_cycles=30000",
               "--set", "sbtype=sbpro2", "--set", "sbbase=220", "--set", "irq=7", "--set", "dma=1",
               "-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"]
    with (folder / "dosbox.log").open("w") as log:
        subprocess.run(command, cwd=folder, stdout=log, stderr=subprocess.STDOUT,
                       env={**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"},
                       timeout=45, check=True)
    status = int((folder / "STATUS.TXT").read_text())
    if status != (2 if missing else 0):
        raise ValueError(f"{folder}: expected START exit {2 if missing else 0}, got {status}")
    return {"exit": status, "console": (folder / "GUEST.LOG").read_text(encoding="cp437").strip()}


def compare(left, right, rows, startup):
    checks = []
    with left.open("rb") as ref, right.open("rb") as new:
        for name, _, expected in [("initialization", {}, {"row": 0, "idle": 700, "delay": 10, "fade": startup}), *rows]:
            a, b = ref.read(SIZE), new.read(SIZE)
            if len(a) != SIZE or len(b) != SIZE:
                raise ValueError(f"{name}: incomplete DOS record {len(a)}, {len(b)}")
            fields = dict(zip(FIELDS, HEADER.unpack_from(a)))
            mismatches = {field: [value, fields[field]] for field, value in expected.items() if fields[field] != value}
            if "handoff_" in name:
                shared = a[HEADER.size:HEADER.size + 219]
                vga_shared = a[HEADER.size + 219:HEADER.size + 438]
                if shared != vga_shared or struct.unpack_from("<2I", shared, 0xcb) != (fields["choice"], 0xfffffffe):
                    mismatches["handoff"] = "invalid shared block"
            equal = a == b
            first = None if equal else next(i for i, (x, y) in enumerate(zip(a, b)) if x != y)
            checks.append({"case": name, "equal": equal, "first_difference_offset": first, "reference_errors": mismatches,
                           "sample_sha256": sha256(a).hexdigest(), "reference_state": fields})
        if ref.read(1) or new.read(1):
            raise ValueError("Unexpected trailing START records")
    return checks


def save_checkpoint(path, checks, output):
    from PIL import Image
    # Present precedes drawing, so the VGA at accept_row_3 contains the
    # HIGH SCORES selection composed on the preceding tick at accept_row_2.
    index = next(i for i, check in enumerate(checks) if check["case"] == "accept_row_3")
    with path.open("rb") as stream:
        stream.seek(index * SIZE + HEADER.size + 2 * 219)
        palette = stream.read(768)
        image = Image.frombytes("P", (320, 200), stream.read(64000))
    image.putpalette([(x << 2) | (x >> 4) for x in palette])
    image.save(output / "high-scores-visible.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("root", "candidate", "dosbox", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    root, candidate, dosbox, output = (getattr(args, x).resolve() for x in ("root", "candidate", "dosbox", "output"))
    source_exe = root / "WorldRal/START/START.EXE"
    if sha256(source_exe.read_bytes()).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared reference START.EXE")
    output.mkdir(parents=True)
    launcher, _ = build([TESTS / "start_scene_launcher.c"])
    rows = cases()
    seeds = b"".join(SEED.pack(*seed.values()) for _, seed, _ in rows)
    report = {"seed_sha256": sha256(seeds).hexdigest(), "runs": {}, "startup": {}}
    with ThreadPoolExecutor(4) as pool:
        jobs = {}
        for kind, source in (("reference", source_exe), ("candidate", candidate)):
            work = output / kind
            work.mkdir()
            probe, meta = instrument(source.read_bytes(), work)
            report["runs"][kind] = meta
            for profile in ("natural", "skipped", "missing"):
                jobs[kind, profile] = pool.submit(run, root, work / profile, probe, launcher, dosbox, seeds,
                                                  int(profile != "natural"), profile == "missing")
        for (kind, profile), job in jobs.items():
            report["runs"][kind][profile] = job.result()
    for profile in ("natural", "skipped"):
        paths = [output / kind / profile / "NAV.OUT" for kind in ("reference", "candidate")]
        checks = compare(*paths, rows, int(profile == "skipped"))
        with paths[0].open("rb") as stream:
            digest = file_digest(stream, "sha256").hexdigest()
        report["startup"][profile] = {"reference_sha256": digest, "cases": checks}
        if profile == "skipped":
            save_checkpoint(paths[1], checks, output)
    missing = report["runs"]["reference"]["missing"]
    report["missing_background_equal"] = (missing == report["runs"]["candidate"]["missing"] and
                                            "bg_logo.raw" in missing["console"].lower())
    report["passed"] = report["missing_background_equal"] and all(
        c["equal"] and not c["reference_errors"] for p in report["startup"].values() for c in p["cases"])
    (output / "contracts.json").write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise ValueError(f"START contract differences, see {output / 'contracts.json'}")
    print(f"PASS: {len(rows) + 1} paired ticks in each startup mode and missing-background error")


if __name__ == "__main__":
    main()
