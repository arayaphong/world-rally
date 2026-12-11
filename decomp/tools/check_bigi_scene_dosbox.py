#!/usr/bin/env python3
"""Compare all seven BIGI stages in DOSBox at matching elapsed-tick inputs."""

import argparse
from hashlib import file_digest, sha256
import json
from pathlib import Path
import struct
from concurrent.futures import ThreadPoolExecutor

from PIL import Image
from build_rally import build
from build_road_surface import append_payload
from check_bigi_dosbox import CHILD_SOURCE, run_case
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from le_image import load_le

SITE = 0x6c684
HEADER = struct.Struct("<4I2B2x")
RECORD_SIZE = HEADER.size + 768 + 2 * 64000
NAMES = ("elapsed_state", "vga_dac", "vga_pixels", "composed_pixels")
RANGES = ((0, 20), (20, 788), (788, 64788), (64788, RECORD_SIZE))


def instrument(binary, work):
    layout = load_le(binary)
    before = layout.image[SITE:SITE + 5]
    if before[0] != 0xe9:
        raise ValueError("Missing jump after the WAV poll")
    dispatch = SITE + 5 + int.from_bytes(before[1:], "little", signed=True)
    position = layout.file_backed_bytes
    probe, symbols = assemble("bigi_scene_probe.S", "scene", work, position, {"run_scene": dispatch})
    binary, edits = patch_road(binary, layout, [
        (layout.data_file_offset + SITE, before.hex(),
         branch(b"\xe9", SITE, position + symbols["observe_frame"]))])
    result, growth = append_payload(binary, probe)
    return result, {"dispatch": hex(dispatch), "object_position": hex(position), "edits": edits,
                    "growth": growth, "probe_sha256": sha256(result).hexdigest()}


def png(frame, where):
    palette = frame[20:788]
    image = Image.frombytes("P", (320, 200), frame[788:64788])
    image.putpalette(bytes((v << 2) | (v >> 4) for v in palette))
    image.convert("RGB").save(where)


def compare(roots, output):
    phases, first_mismatch, last_frame, n = [], None, None, 0
    with roots[0].open("rb") as ref, roots[1].open("rb") as new:
        while True:
            left, right = ref.read(RECORD_SIZE), new.read(RECORD_SIZE)
            if not left and not right:
                break
            n += 1
            if min(len(left), len(right)) != RECORD_SIZE:
                first_mismatch = first_mismatch or {"frame": n, "left_bytes": len(left), "right_bytes": len(right)}
                break
            frame, elapsed, phase_before, phase, running, exited = HEADER.unpack_from(left)
            if frame != n or elapsed != (4, 9, 6, 5)[(n - 1) % 4]:
                raise ValueError(f"Invalid reference header on frame {n}")
            if not phases or phases[-1]["phase"] != phase_before:
                phases.append({"phase": phase_before, "first": n, "frames": 0, "equal_frames": 0})
            entry = phases[-1]
            entry["frames"] += 1
            if left != right and first_mismatch is None:
                differences = {}
                for name, (start, end) in zip(NAMES, RANGES):
                    delta = [(i, v, w) for i, (v, w) in enumerate(zip(left[start:end], right[start:end])) if v != w]
                    if delta:
                        differences[name] = {"count": len(delta), "first": delta[:4]}
                first_mismatch = {"frame": n, "reference_header": HEADER.unpack_from(left),
                                  "candidate_header": HEADER.unpack_from(right), "differences": differences}
                png(left, output / "first-reference.png")
                png(right, output / "first-candidate.png")
            entry["equal_frames"] += int(left == right)
            if phase_before != phase or exited:
                png(right, output / f"phase-{phase_before}.png")
            last_frame = {"phase": phase, "running": running, "exit": exited}
    completed = ([p["phase"] for p in phases] == list(range(7)) and
                 last_frame == {"phase": 6, "running": 0, "exit": 1})
    return {"passed": completed and first_mismatch is None, "frames": n, "phases": phases,
            "first_mismatch": first_mismatch, "last_reference": last_frame}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("root", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    root, output = args.root.resolve(), args.output.resolve()
    output.mkdir(parents=True)
    source = output / "start_fixture.c"
    source.write_text(CHILD_SOURCE)
    start, _ = build([source])
    records, report = [], {}
    with ThreadPoolExecutor(2) as pool:
        jobs = {}
        for name, path in (("reference", root / "WorldRal/BIGI/BIGI.EXE"), ("candidate", args.candidate)):
            work = output / name
            work.mkdir()
            binary = path.read_bytes()
            probe, meta = instrument(binary, work)
            report[name] = {"sha256": sha256(binary).hexdigest(), **meta}
            jobs[name] = pool.submit(run_case, work / "run", args.dosbox.resolve(), root, probe, start)
            records.append(work / "run/SCENE.BIN")
        for name, job in jobs.items():
            result = job.result()
            if "(completed)" not in result["handoff"]:
                raise ValueError(f"{name} did not finish the animation")
            report[name]["handoff"] = result
    key_states = [path.with_name("SCENE.KEY").read_bytes() for path in records]
    expected = [1, 1, 0, 1, 0, 0, 1, 0]
    flags = [struct.unpack_from("<I", key_states[0], 221*i + 2 + 0xcb)[0] for i in range(len(expected))]
    keys_pass = (key_states[0] == key_states[1] and len(key_states[0]) == 221 * len(expected)
                 and flags == expected and all(key_states[0][i:i + 2] == b"\0\1"
                                               for i in range(0, len(key_states[0]), 221)))
    report["input_boundaries"] = {"keys_grip_joystick_skip": flags, "expected": expected,
                                  "paired_flags_and_219_byte_handoffs_equal": keys_pass}
    report.update(compare(records, output))
    report["passed"] = report["passed"] and keys_pass
    for name, path in zip(("reference", "candidate"), records):
        with path.open("rb") as stream:
            report[name]["capture_sha256"] = file_digest(stream, "sha256").hexdigest()
    (output / "scene.json").write_text(json.dumps(report, indent=2) + "\n")
    if not report["passed"]:
        raise ValueError(f"BIGI scene difference: {report['first_mismatch']}, see {output}")
    print(f"PASS: {report['frames']} complete frames across all seven stages")


if __name__ == "__main__":
    main()
