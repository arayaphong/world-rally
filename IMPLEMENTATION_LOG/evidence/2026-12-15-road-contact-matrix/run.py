#!/usr/bin/env python3
"""Run the stock DOS object-contact code, storing raw input/output per batch."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import gzip
from hashlib import sha256
from itertools import islice
import json
from pathlib import Path
import subprocess
import sys

from matrix import HERE, cases, grid, inputs, inventory, probe

BATCH = 2400


def chunks(iterator):
    while rows := list(islice(iterator, BATCH)):
        yield rows


def digest(raw):
    return sha256(raw).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "dosbox", "output"):
        parser.add_argument(name, type=lambda p: Path(p).resolve())
    parser.add_argument("--grids", type=Path, default=HERE / "grids")
    select = parser.add_mutually_exclusive_group()
    select.add_argument("--courses", nargs="+")
    select.add_argument("--case", help="replay one isolated case_id and compare its raw bytes")
    parser.add_argument("--jobs", type=int, default=6)
    args = parser.parse_args()
    road = args.game / "WorldRal/ROAD.EXE"
    if digest(road.read_bytes()) != probe.ROAD_SHA256:
        raise ValueError("expected WAV release of ROAD.EXE")
    groups = inventory(args.grids)
    selected = None
    if args.case:
        number = args.case[5:7]
        for pos, item in enumerate(cases(groups.get(number, []))):
            if item[0].key + "-" + item[1] == args.case:
                selected = item
                batch, row = divmod(pos, BATCH)
                original = HERE / "batches" / f"LEVEL{number}-{batch:02}"
                groups = {number: groups[number]}
                break
        if selected is None:
            parser.error("unknown case_id " + args.case)
    state = inputs()[2]
    args.output.mkdir(parents=True)
    archive = args.output / "batches"
    archive.mkdir()
    binary, patch = probe.build_fixture(road, args.output)
    setup, _ = probe.build([probe.TESTS / "road_replay_probe.c"])
    manifest = dict(reference_sha256=probe.ROAD_SHA256, experiment_sha256=digest(binary),
                    handoff_sha256=digest(state), dosbox=subprocess.check_output(
                        [args.dosbox, "--version"], text=True).splitlines()[0],
                    patch=patch, implementation="le", batch_size=BATCH)
    grid.track.write_json(archive / "probe-binary.json", manifest)

    def run(number):
        passed = True
        tests = iter([selected]) if selected else cases(groups[number])
        for index, rows in enumerate(chunks(tests)):
            name = f"LEVEL{number}-{index:02}"
            work = args.output / name
            source = b"".join(case[2] for case in rows)
            status = probe.run_case(args.game, args.dosbox, work, binary, setup, state, False,
                                    fixture_files=(("OBJTEST.IN", source),))
            dest = archive / name
            dest.mkdir()
            path = work / "OBJTEST.OUT"
            raw = path.read_bytes() if path.exists() else b""
            for file, data in (("OBJTEST.IN", source), ("OBJTEST.OUT", raw),
                               ("dosbox.log", (work / "dosbox.log").read_bytes())):
                (dest / (file + ".gz")).write_bytes(gzip.compress(data, compresslevel=6, mtime=0))
            errors = []
            for i, (p, variant, blob, expected) in enumerate(rows):
                record = raw[i * probe.OUTPUT_BYTES:(i + 1) * probe.OUTPUT_BYTES]
                if len(record) != probe.OUTPUT_BYTES:
                    errors.append({"short_read": i})
                    break
                actual = probe.snapshot(record)
                mismatch = {k: (v, actual[k]) for k, v in expected.items() if v != actual[k] and
                            not (isinstance(v, list) and tuple(v) == actual[k])}
                if mismatch:
                    errors.append(dict(id=p.key, variant=variant, differences=mismatch))
            valid = (status["dosbox_exit"] == status["dos_child_exit"] == 0 and not status["illegal_access"]
                     and status["road_sha256"] == digest(binary) and len(raw) == len(rows) * probe.OUTPUT_BYTES)
            report = dict(status=status, cases=len(rows), input_sha256=digest(source), output_sha256=digest(raw),
                          input_stride=len(rows[0][2]), output_stride=probe.OUTPUT_BYTES,
                          valid=valid, mismatches=errors)
            if selected:
                report.update(case_id=args.case, original_batch=original.name, original_row=row)
                for filename, data, stride in (("OBJTEST.IN", source, len(selected[2])),
                                                ("OBJTEST.OUT", raw, probe.OUTPUT_BYTES)):
                    archived = gzip.decompress((original / (filename + ".gz")).read_bytes())
                    if data != archived[row * stride:(row + 1) * stride]:
                        errors.append(dict(id=args.case, differing_record=filename))
            grid.track.write_json(dest / "report.json", report)
            print(name, len(rows), valid, len(errors), errors[:1], flush=True)
            passed &= valid and not errors
        return passed

    with ThreadPoolExecutor(args.jobs) as pool:
        results = list(pool.map(run, args.courses or groups.keys()))
    if not all(results):
        sys.exit("Review the failing batches before accepting results")


if __name__ == "__main__":
    main()
