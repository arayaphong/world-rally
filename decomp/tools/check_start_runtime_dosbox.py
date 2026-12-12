#!/usr/bin/env python3
"""Exercise START's DPMI allocation, startup, GrIP and exit paths in DOSBox."""

import argparse
import json
import os
from shutil import copyfile
import subprocess
from hashlib import sha256
from pathlib import Path

from build_start import REFERENCE_SHA256
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from check_bigi_irq_dosbox import call_site
from check_road_le_c_call import branch
from check_road_le_checkpoints import TESTS, patch_road
from le_image import load_le
from check_hiscore_runtime_dosbox import (CASES, CANDIDATE_ROOT_CASES, COD_ASSETS, ROOTS_FILE, SETUP_CFG,
                                         SOUND_CONFIG, configure_roots, runtime_probe_sites, startup_matrix, status_batch)

START = Path("WorldRal/START/START.EXE")


def observed_fonts(program, output, link):
    site = call_site(link, "start_run_scene", "hiscore_load_fonts") if link else 0x22fc2
    le = load_le(program)
    before = le.image[site:site+5]
    if before[0] != 0xe8:
        raise ValueError("Expected CALL to fonts")
    entry = site + 5 + int.from_bytes(before[1:], "little", signed=True)
    obj = output / "fonts.o"
    defines = ["--defsym", "C_FONTS=1"] if link else []
    subprocess.run(["as", "--32", *defines, TESTS / "start_fonts_probe.S", "-o", obj], check=True)
    payload, symbols = link_payload(output, [obj], le.file_backed_bytes, "measure_fonts", {"original_fonts": entry})
    patch = branch(b"\xe8", site, symbols["measure_fonts"])
    changed, _ = patch_road(program, le, [(le.data_file_offset + site, before.hex(), patch)])
    return append_payload(changed, payload)[0]


def font_boundary(work, variant):
    font = work / "wrf/DATA/FONT8X82.COD"
    raw = font.read_bytes()
    if variant == "font-missing":
        font.unlink()
    elif variant == "font-empty":
        font.write_bytes(b"")
    elif variant == "font-short":
        font.write_bytes(raw[:-1])
    elif variant == "font-overlong":
        font.write_bytes(raw + b"X")
    elif variant == "font-overlap":
        # The next slot starts one byte after FONT8X82's end. The following
        # short font must replace only the first eight of these 32 bytes.
        font.write_bytes(raw + b"X" + bytes(range(32)))
        following = work / "wrf/DATA/FONT8X16.COD"
        following.write_bytes(following.read_bytes()[:8])


def raw_input_boundaries(game, dosbox, builds, output, link):
    """Observe the original unbounded parser's DOS status without dereferencing its output."""
    report = {}
    guest = str(START.relative_to("WorldRal")).replace("/", "\\")
    fonts = {"font-stock", "font-missing", "font-empty", "font-short", "font-overlong", "font-overlap"}
    output.mkdir(parents=True)
    observed = {}
    for role, (binary, *_) in builds.items():
        folder = output / (role + "-fonts")
        folder.mkdir()
        observed[role] = observed_fonts(binary, folder, link if role == "candidate" else None)
    for config in sorted(CANDIDATE_ROOT_CASES | {"empty-roots"} | fonts):
        results = {}
        for role, (binary, *_) in builds.items():
            work = output / config / role
            work.mkdir(parents=True)
            for path in [SETUP_CFG, *(Path("wrf/DATA") / name for name in COD_ASSETS)]:
                (work / path).parent.mkdir(parents=True, exist_ok=True)
                copyfile(game / path, work / path)
            configure_roots(game, work, config)
            if config == "empty-roots":
                (work / ROOTS_FILE).write_bytes(b"")
            (work / START).parent.mkdir()
            if config in fonts:
                font_boundary(work, config)
            (work / START).write_bytes(observed[role] if config in fonts else binary)
            (work / "RUN.BAT").write_bytes(status_batch(guest))
            with (work / "dosbox.log").open("w") as log:
                subprocess.run([dosbox, "--noprimaryconf", "--nolocalconf",
                                *(a for value in SOUND_CONFIG for a in ("--set", value)),
                                "-c", "mount c .", "-c", "c:", "-c", r"cd \WorldRal",
                                "-c", r"call C:\RUN.BAT", "-c", "exit"], cwd=work,
                               env=dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy"),
                               stdout=log, stderr=subprocess.STDOUT, timeout=20, check=True)
            results[role] = {"exit": int((work / "STATUS.TXT").read_text()),
                             "console": (work / "GUEST.LOG").read_text(encoding="cp437").strip()}
            if config in fonts:
                snapshot = work / "FONT.BIN"
                if config == "font-missing":
                    if snapshot.exists() or results[role]["exit"] != 2:
                        raise ValueError(f"{work}: missing font should exit 2 during load")
                else:
                    if snapshot.stat().st_size != 0x21354 - 0x14d04 or results[role]["exit"] != 7:
                        raise ValueError(f"{work}: font load or VGA mode check failed")
                    results[role]["font_bank_sha256"] = sha256(snapshot.read_bytes()).hexdigest()
        if results["reference"] != results["candidate"]:
            raise ValueError(f"{config}: {results}")
        report[config] = results
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "link_dir", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    reference = (args.game / START).read_bytes()
    if sha256(reference).hexdigest() != REFERENCE_SHA256:
        raise ValueError("Expected the prepared START reference")
    rebuilt = args.candidate.read_bytes()
    linked_image = args.link_dir.resolve() / args.candidate.name
    sites = runtime_probe_sites(linked_image, rebuilt, "start_sha256")
    builds = {"reference": (reference, (0x76b, 0x77e, 0x791), None, 0xcb1, 0x2328e),
              "candidate": (rebuilt, *sites)}
    cases = CASES | {
        "roots-incomplete": (0, "incomplete-roots", 0, ""),
        "roots-full-without-delimiter": (0, "unterminated-roots", 0, ""),
    }
    startup_matrix(args.game.resolve(), args.dosbox.resolve(), builds, args.output.resolve(),
                   cases=cases, no_setup_snapshot={"missing-roots"}, module=START, setup_site=0x22f99, poll_site=0x233e4,
                   probe_defines=("--defsym", "START_RUNTIME=1"))
    raw_input_boundaries(args.game.resolve(), args.dosbox.resolve(), builds, args.output.resolve() / "raw-inputs",
                         args.link_dir.resolve())


if __name__ == "__main__":
    main()
