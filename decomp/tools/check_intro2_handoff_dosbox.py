#!/usr/bin/env python3
"""Compare the selected INTRO2 build with the reference at the BOINK handoff."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import shutil
import struct
import subprocess

from build_road_surface import append_payload
from check_boink_dosbox_handoff import BOINK, RALLY, build_observed_rally, digest, run, save_boink_frame
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le


INTRO2 = "WorldRal/GO/INTRO2.EXE"
INTRO2_MUSIC = "wrf/MUSIC/TRACK12.WAV"
CHECKPOINTS = ("CUP", "DRIVER", "INITIALS", "CONFIRM")
FRAME_BYTES = 768 + 64000


def fixture(game, root, exe):
    root.mkdir(parents=True)
    for directory in ("WorldRal", "wrf"):
        subprocess.run(["cp", "-a", "--reflink=auto", game / directory, root], check=True)
    shutil.copyfile(exe, root / INTRO2)


def instrument(frame_source, output, *, capture_limit=16):
    output.mkdir()
    original = frame_source.read_bytes()
    layout = load_le(original)
    position = layout.file_backed_bytes
    site, present = 0x2f080, 0x2ed87
    code, labels = assemble("intro2_checkpoints.S", "checkpoints", output, position,
                            {"present": present}, defines=(f"INTRO2_CAPTURE_LIMIT={capture_limit}",))
    before = b"\xe8" + struct.pack("<i", present - (site + 5))
    edits = [(layout.data_file_offset + site, before.hex(),
              branch(b"\xe8", site, position + labels["observe_present"]))]
    patched, _ = patch_road(original, layout, edits)
    patched, _ = append_payload(patched, code)
    target = output / "INTRO2.EXE"
    target.write_bytes(patched)
    return target


def compare_snapshots(output):
    snapshots = {}
    for name in CHECKPOINTS:
        runs = {}
        for role in ("reference", "candidate"):
            data = (output / f"{role}-capture" / f"{name}.VGA").read_bytes()
            count, remainder = divmod(len(data), FRAME_BYTES)
            if remainder or not 4 <= count <= 16:
                raise ValueError(f"Incomplete {role} INTRO2 capture at {name}")
            runs[role] = [data[i:i + FRAME_BYTES] for i in range(0, len(data), FRAME_BYTES)]
        # The background scrolls between retraces. Require a matching DAC and
        # all 64000 pixels from both series at a common animation phase.
        left, right = runs["reference"], runs["candidate"]
        common = set(left) & set(right)
        matching = next((frame for frame in reversed(right)
                         if frame in common and len(set(frame[768:])) >= 16), None)
        if matching is None:
            raise ValueError(f"VGA or DAC differs at {name}")
        raw = output / f"{name.lower()}.vga"
        raw.write_bytes(matching)
        ppm = output / f"{name.lower()}.ppm"
        snapshots[name] = {
            "rgb_sha256": save_boink_frame(raw, ppm),
            "sampled_frames": {"reference": len(left), "candidate": len(right)},
            "common_frames": len(common), "reference_sample": left.index(matching),
            "candidate_sample": right.index(matching), "vga_sha256": sha256(matching[768:]).hexdigest(),
            "dac_sha256": sha256(matching[:768]).hexdigest(),
        }
    return snapshots


def compare(game, dosbox, candidate, output, *, captures=False):
    selected_input = output / "selected-input"
    fixture(game, selected_input, candidate)
    rally = build_observed_rally(game / RALLY, output)

    def replay(name, root):
        work = output / name
        result = run(root, dosbox, game / BOINK, rally, work, 90, 0, 60000, road_assets=(INTRO2, INTRO2_MUSIC))
        result["intro2_sha256"] = digest(work / INTRO2)
        result["intro2_music_sha256"] = digest(work / INTRO2_MUSIC)
        opening = result["asset_open_order"]
        if not opening.index(INTRO2) < opening.index(INTRO2_MUSIC) < opening.index(BOINK):
            raise ValueError(f"{work}: INTRO2 music did not open between the two scene launches")
        return result

    if captures:
        # Run captures serially so DOSBox instances don't disturb pacing.
        paths = {"reference": game / INTRO2, "candidate": candidate}
        for name, path in paths.items():
            root = output / f"{name}-capture-input"
            fixture(game, root, instrument(path, output / f"{name}-probe"))
            replay(f"{name}-capture", root)
        snapshots = compare_snapshots(output)
    else:
        snapshots = None

    with ThreadPoolExecutor(2) as pool:
        reference_run = pool.submit(replay, "reference", game)
        candidate_run = pool.submit(replay, "candidate", selected_input)
        reference, selected = reference_run.result(), candidate_run.result()

    report = {"dosbox": subprocess.check_output([dosbox, "--version"], text=True).splitlines()[0],
              "reference": reference, "candidate": selected}
    if snapshots is not None:
        report["snapshots"] = snapshots
    (output / "report.json").write_text(json.dumps(report, indent=2) + "\n")
    if (reference["intro2_sha256"] != digest(game / INTRO2)
            or selected["intro2_sha256"] != digest(candidate)):
        raise ValueError("Mounted INTRO2 differs from the requested reference or candidate")
    for field in ("boink_in_hex", "road_in_hex", "boink_final_rgb_sha256", "intro2_music_sha256", "asset_open_order"):
        if reference[field] != selected[field]:
            raise ValueError(f"INTRO2 handoff differs in {field}")
    if any(result["illegal_reads"] or result["illegal_writes"] for result in (reference, selected)):
        raise ValueError("DOSBox reported illegal memory access")
    print(f"PASS: {selected['handoff_bytes']} handoff bytes and final BOINK frame; Scotland loaded")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "candidate", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--captures", action="store_true", help="compare four native VGA confirmation captures")
    args = parser.parse_args()
    compare(*(path.resolve() for path in (args.game, args.dosbox, args.candidate, args.output)),
            captures=args.captures)


if __name__ == "__main__":
    main()
