#!/usr/bin/env python3
"""Verify recorded DOSBox outputs and export the ROAD control case catalog."""

import argparse
from collections import Counter
import csv
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import tarfile

from PIL import Image

from check_control_input import CLEAN, read_observations
from check_key_truth_table import ROAD_SHA256, decode, inputs
from check_loaded_surfaces import TABLE_BYTES, from_loaded_table, ground_cases, surface

HERE = Path(__file__).resolve().parent
REFERENCE_SUITES = {
    "speed": ("SPD", "speed", "routine"),
    "surface": ("SUR", "surface", "routine"),
    "ground": ("GND", "height", "routine"),
    "height": ("HGT", "height", "routine"),
    "steering": ("STR", "steering", "routine"),
    "distance": ("DST", "motion", "routine"),
    "lateral": ("LAT", "motion", "routine"),
    "timers": ("TMR", "timers", "routine"),
    "car_init": ("CAR", "car setup", "scene setup"),
    "opponent_init": ("AIN", "opponent setup", "scene setup"),
    "opponent_update": ("AIU", "opponent update", "routine"),
    "powerup": ("PWR", "item dispatch", "routine"),
    "moving": ("MOV", "moving objects", "routine"),
}
LAYERED = {
    "car_init": "LE car initialization with the C track loader",
    "opponent_init": "LE opponent initialization with C track and car setup",
    "opponent_update": "LE opponent update with C track, car and opponent setup",
}
FIELDS = ("case_id", "system", "suite", "original_case", "stage", "test_scope", "runtime",
          "setup_and_input", "expected", "observed", "status", "evidence", "trace")
RUN_FIELDS = {"passed", "checks", "road_sha256", "dosbox_exit", "dos_child_exit", "illegal_access", "console",
              "expected", "actual", "expected_exit", "fixture", "snapshot_sha256"}


def digest(data):
    return sha256(data).hexdigest()


def load_json(path):
    return json.loads(path.read_text())


def json_cell(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"))


def row(code, index, system, suite, name, stage, scope, runtime, setup, expected, actual, evidence, trace):
    return dict(zip(FIELDS, (f"{code}-{index:03}", system, suite, name, stage, scope, runtime, json_cell(setup),
                             json_cell(expected), json_cell(actual), "PASS", evidence, trace), strict=True))


def check_archive(folder, report):
    manifest = load_json(folder / "fixtures.json")
    with tarfile.open(folder / "fixtures.tar.gz", mode="r:gz") as archive:
        assert {member.name for member in archive.getmembers()} == set(manifest), folder.name
        for member in archive.getmembers():
            data = archive.extractfile(member).read()
            assert manifest[member.name] == {"bytes": len(data), "sha256": digest(data)}, member.name

    if "trace_bytes" in report:
        observed = [entry["bytes"] for name, entry in manifest.items() if name.endswith(".OUT")]
        assert observed == [report["trace_bytes"]], folder.name
    if folder.name in ("car_init", "opponent_init", "opponent_update"):
        cases = report.get("cases", report.get("tests"))
        for name, case in cases.items():
            snapshots = [entry["sha256"] for file, entry in manifest.items()
                         if file.startswith(name + "/") and file.endswith(".OUT")]
            assert snapshots == ([case["snapshot_sha256"]] if "snapshot_sha256" in case else []), name
    return manifest


def control_cases(root):
    for suite, (code, system, scope) in REFERENCE_SUITES.items():
        folder = root / "reference" / suite
        report = load_json(folder / "report.json")
        assert report["implementation"] == "le" and report["passed"], suite
        assert report.get("reference_sha256", report.get("source_road_sha256")) == ROAD_SHA256
        manifest = check_archive(folder, report)
        runtime = LAYERED.get(suite, "original ROAD LE program with observation fixture")
        trace = f"reference/{suite}/fixtures.tar.gz"
        evidence = f"reference/{suite}/report.json"
        if suite == "opponent_update":
            tests = report["tests"]
            batch = tests["scenarios"]["cases"]
            fields = ("delay", "pending", "index", "timer", "target", "command", "pace_checked")
            raw_name = "scenarios/OPPTEST.OUT"
            with tarfile.open(folder / "fixtures.tar.gz", mode="r:gz") as archive:
                raw = archive.extractfile(raw_name).read()
            stride, remainder = divmod(len(raw), sum(case["steps"] for case in batch.values()))
            assert not remainder
            offset = 0
            for index, (name, case) in enumerate(batch.items(), 1):
                assert case["passed"] and case["expected_state"] == case["observed_state"], name
                count = case["steps"] * stride
                assert digest(raw[offset:offset + count]) == case["snapshot_sha256"], name
                decoded = [list(struct.unpack_from("<7I", raw, part)) for part in range(offset, offset + count, stride)]
                assert decoded == case["observed_state"], name
                yield row(code, index, system, suite, name, "event and pace", scope, runtime,
                          {"scenario": name, "steps": case["steps"], "fixture": "scenarios/OPPTEST.IN"},
                          [dict(zip(fields, state, strict=True)) for state in case["expected_state"]],
                          [dict(zip(fields, state, strict=True)) for state in case["observed_state"]],
                          f"{evidence}#/tests/scenarios/cases/{name}", f"{trace}:{raw_name}@{offset}+{count}")
                offset += count
            for index, name in enumerate(("live_event", "live_start"), len(batch) + 1):
                case = tests[name]
                assert case["passed"] and all(case["checks"].values()), name
                actual = {k: case[k] for k in ("before", "after", "queued", "issued", "consumed", "target_car")
                          if k in case}
                yield row(code, index, system, suite, name, "original update during race", "scene", runtime,
                          {"scene": "Scotland", "fixture": name}, {"checks": list(case["checks"])}, actual,
                          f"{evidence}#/tests/{name}", f"{trace}:{name}")
            continue

        if "trace_bytes" in report:
            output_name, = (name for name in manifest if name.endswith(".OUT"))
            output_stride, remainder = divmod(report["trace_bytes"], len(report["cases"]))
            assert not remainder
        for index, (name, case) in enumerate(report["cases"].items(), 1):
            assert case["passed"], (suite, name)
            stage = case.get("stage", "")
            if "expected" in case:
                expected = case["expected"]
                actual = case["actual"]
                setup = {k: v for k, v in case.items() if k not in RUN_FIELDS}
                reference = f"{trace}:{output_name}@{(index - 1) * output_stride}+{output_stride}"
            else:
                expected = {"checks": list(case["checks"]), "expected_exit": case.get("expected_exit", 0)}
                actual = {k: v for k, v in case.items() if k not in RUN_FIELDS}
                actual.update(dos_child_exit=case["dos_child_exit"], checks=case["checks"])
                setup = {k: case[k] for k in ("course", "options", "player_type", "fixture", "expected_exit") if k in case}
                setup.update(case=name, handoff=f"{name}/STATE.BIN")
                reference = f"{trace}:{name}"
            yield row(code, index, system, suite, name, stage, scope, runtime, setup, expected, actual,
                      f"{evidence}#/cases/{name}", reference)


def key_cases(root):
    folder = root / "key-truth"
    report = load_json(folder / "report.json")
    assert report["passed"] and report["reference_sha256"] == ROAD_SHA256
    sources = {name: gzip.decompress((folder / f"{name}.gz").read_bytes()) for name in ("KEYS.IN", "KEYS.OUT")}
    assert {name: digest(data) for name, data in sources.items()} == report["trace_sha256"]
    assert sources["KEYS.IN"] == inputs()
    decoded = list(decode(sources["KEYS.OUT"]))
    assert decoded == report["cases"]
    for index, case in enumerate(decoded, 1):
        assert case["passed"]
        yield row("KEY", index, "input", "key-truth", case["group"], "decode six mapped keys", "routine",
                  "original ROAD LE program with observation fixture",
                  {k: case[k] for k in ("keys", "reverse", "lock", "initial_flags", "bindings")},
                  case["expected"], case["actual"], f"key-truth/report.json#/cases/{index - 1}",
              f"key-truth/KEYS.OUT.gz@{(index - 1) * 16}+16")


def check_image(raw, png, metadata):
    assert len(raw) == 64000 + 768 and max(raw[64000:]) <= 63
    assert digest(raw[:64000]) == metadata["indexed_sha256"]
    frame = Image.frombytes("P", (320, 200), raw[:64000])
    frame.putpalette([(channel << 2) | (channel >> 4) for channel in raw[64000:]])
    rgb = frame.convert("RGB").tobytes()
    assert digest(rgb) == metadata["rgb_sha256"]
    with Image.open(png) as saved:
        assert saved.size == (320, 200) and saved.convert("RGB").tobytes() == rgb


LIVE_EXPECTED = {
    "before-green": "Vehicle speed remains zero while the start timer runs",
    "throttle": "Throttle accelerates the player car after green",
    "both-pedals": "Original decoder sets both pedal bits and the car can still accelerate",
    "release-pedals": "Both pedal bits clear when both keys are released",
    "brake": "Braking lowers speed",
    "both-steering": "The decoder sees both directions and the steering update clears both direction flags",
    "left": "Left input moves the car left",
    "release-left": "Left bit clears while throttle remains pressed",
    "right": "The decoder returns the right direction flag immediately",
    "right-held": "The car moves right after the previous leftward motion",
    "brake-again": "Braking lowers speed again",
    "action-five": "Only the fifth action bit is set with the action lock open",
    "action-six": "Only the sixth action request bit is set",
    "release-actions": "Both action bits clear after release",
}


def live_cases(root):
    index = 0
    for suite in ("live-wait", "live-early"):
        early = suite == "live-early"
        folder = root / suite
        report = load_json(folder / "report.json")
        assert report["status"] == CLEAN and report["early_throttle"] == early
        assert report["binary"]["reference_sha256"] == ROAD_SHA256
        raw = {name: gzip.decompress((folder / "trace" / f"{name}.gz").read_bytes())
               for name in ("CTRL.OUT", "BONUS.OUT", "HITS.OUT")}
        assert {name: digest(data) for name, data in raw.items()} == report["trace_sha256"]
        phases = read_observations(raw["CTRL.OUT"], raw["BONUS.OUT"])
        assert phases == report["observations"]
        assert phases["before-green"]["speed_peak"] == 0
        assert (phases["before-green"]["preview_peak"] > 0) == early
        assert phases["throttle"]["final_speed"] > phases["throttle"]["first"]["speed"]
        assert phases["brake-again"]["final_speed"] < phases["brake-again"]["first"]["speed"]
        for label, metadata in report["images"].items():
            pixels = gzip.decompress((folder / "trace" / f"{label.upper()}.VGA.gz").read_bytes())
            check_image(pixels, folder / metadata["file"], metadata)
        for name, case in phases.items():
            index += 1
            expectation = LIVE_EXPECTED[name]
            if name == "before-green":
                expectation += " and the preview speed rises under early throttle" if early else " and preview speed stays zero"
            yield row("INR", index, "input and motion", suite, name, "race update", "scene",
                      "original ROAD LE program with observation fixture",
                      {"keys": case["input_keys"], "before": case["first"], "frames": case["frames"]},
                      {"behaviour": expectation}, case, f"{suite}/report.json#/observations/{name}",
                      f"{suite}/trace/CTRL.OUT.gz and {suite}/trace/BONUS.OUT.gz")


def loaded_surface_cases(root):
    folder = root / "loaded-surfaces"
    report = load_json(folder / "report.json")
    assert report["passed"] and report["reference_sha256"] == ROAD_SHA256
    reference_inventory, selected = ground_cases()
    assert json.loads(json.dumps(reference_inventory)) == report["inventory"]
    raw = {}
    for course, run in report["runs"].items():
        assert run["run"]["dosbox_exit"] == run["run"]["dos_child_exit"] == 0
        assert not run["run"]["illegal_access"]
        place = folder / f"LEVEL{course}"
        files = {name: gzip.decompress((place / f"{name}.gz").read_bytes()) for name in run["trace_sha256"]}
        assert {name: digest(data) for name, data in files.items()} == run["trace_sha256"]
        assert len(files["SURFTAB.OUT"]) == TABLE_BYTES
        assert len(files["SURFACE.OUT"]) == run["record_count"] * surface.OUTPUT.size
        assert len(files["SURFACE.IN"]) == run["record_count"] * surface.INPUT.size
        raw[course] = files
    for index, (case, seed) in enumerate(zip(report["cases"], selected, strict=True), 1):
        course, track_row, height, codes, lateral, above = seed
        assert (case["course"], case["track_row"], case["lane_codes"], case["input"]["lateral"]) == (
            course, track_row, list(codes), lateral)
        assert case["input"]["distance"] == track_row * 64 and case["input"]["height"] == 65536 * height + above
        expected, factor = from_loaded_table(case, raw[course]["SURFTAB.OUT"])
        assert expected == case["expected"] and factor == case["loaded_factor"]
        values = surface.OUTPUT.unpack_from(raw[course]["SURFACE.OUT"], case["offset"])
        actual = dict(zip(surface.OUTPUT_FIELDS, values, strict=True))
        assert actual == case["actual"] and all(actual[key] == value for key, value in expected.items())
        input_offset = case["offset"] // surface.OUTPUT.size * surface.INPUT.size
        inputs_on_disk = surface.INPUT.unpack_from(raw[course]["SURFACE.IN"], input_offset)
        assert inputs_on_disk == tuple(surface.bits(case["input"][field]) for field in surface.INPUT_FIELDS)
        reference = f"loaded-surfaces/LEVEL{course}/SURFACE.OUT.gz@{case['offset']}+{surface.OUTPUT.size}"
        setup = {key: case[key] for key in ("course", "track_row", "lane", "selected_code", "lane_codes", "input")}
        yield row("LDS", index, "surface", "loaded-surfaces", f"LEVEL{course} row {track_row} lateral {lateral}",
                  case["lane"], "routine over loaded terrain", "original ROAD LE program with observation fixture",
                  setup, expected, actual, f"loaded-surfaces/report.json#/cases/{index - 1}", reference)


def write_surface_inventory(root, output):
    report = load_json(root / "loaded-surfaces/report.json")
    rows = {(case["course"], case["lane"], str(case["selected_code"])): (index, case)
            for index, case in reversed(tuple(enumerate(report["cases"], 1))) if not case["height_above_ground"]}
    with output.open("w", newline="") as file:
        writer = csv.writer(file, lineterminator="\n")
        writer.writerow(("course", "track_rows", "lane", "code", "rows_using_code", "reference_case", "surface_id", "factor"))
        for profile in report["inventory"]:
            for lane, counts in profile["lane_codes"].items():
                assert sum(counts.values()) == profile["rows"]
                for code, count in counts.items():
                    index, case = rows[(profile["course"], lane, code)]
                    writer.writerow((profile["course"], profile["rows"], lane, code, count, f"LDS-{index:03}",
                                     case["actual"]["surface_id"], case["loaded_factor"]))


def compare_replay(rows, reference):
    with reference.open(newline="") as file:
        prior = list(csv.DictReader(file))
    stable = ("case_id", "system", "suite", "original_case", "test_scope", "status", "expected")
    assert [tuple(row[field] for field in stable) for row in prior] == [
        tuple(row[field] for field in stable) for row in rows]
    differences = [current["case_id"] for recorded, current in zip(prior, rows, strict=True)
                   if recorded["observed"] != current["observed"]]
    return {"reference_catalog_sha256": digest(reference.read_bytes()), "case_definitions_and_statuses_matched": len(rows),
            "identical_observed_values": len(rows) - len(differences), "changed_observations": differences}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--evidence", type=Path, default=HERE)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--compare-to", type=Path, help="compare replay case definitions, statuses and observations")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    rows = [*control_cases(args.evidence), *key_cases(args.evidence), *live_cases(args.evidence),
            *loaded_surface_cases(args.evidence)]
    assert len({r["case_id"] for r in rows}) == len(rows)
    with (args.output / "case-catalog.csv").open("w", newline="") as file:
        writer = csv.DictWriter(file, fieldnames=FIELDS, lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    result = {"reference_road_sha256": ROAD_SHA256, "listed_cases": len(rows),
              "by_suite": dict(Counter(r["suite"] for r in rows)),
              "by_scope": dict(Counter(r["test_scope"] for r in rows))}
    (args.output / "catalog-summary.json").write_text(json.dumps(result, indent=2) + "\n")
    write_surface_inventory(args.evidence, args.output / "loaded-surface-inventory.csv")
    if args.compare_to:
        comparison = compare_replay(rows, args.compare_to)
        (args.output / "replay-comparison.json").write_text(json.dumps(comparison, indent=2) + "\n")
    print(f"Verified and exported {len(rows)} ROAD control cases")


if __name__ == "__main__":
    main()
