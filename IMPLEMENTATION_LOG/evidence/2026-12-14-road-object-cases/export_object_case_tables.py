#!/usr/bin/env python3
"""Export the DOSBox case catalog and map course placements to candidate cases."""

import argparse
from collections import Counter
import csv
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys


HERE = Path(__file__).resolve().parent
LOG = HERE.parents[1]
EVIDENCE = LOG / "evidence"
WAV_ROAD_SHA = "3991acf05faca49bad627f7b64817d74924eba5485baf5e579a8bee165d0f31a"
sys.path.insert(0, str(LOG.parent / "tools/decomp/tools"))
import check_road_object_contact_dosbox as contact


def archived(family):
    return EVIDENCE / f"2026-12-07-road-{family}-c"


# The raw car-pair output was identical for the original LE and C probes.
SUITES = (
    ("OBJ", "object-contact", archived("object-contact"), "object-contact-le-report.json",
     "object-contact.in", "object-contact.out", "object_contact", "OBJTEST"),
    ("EDGE", "object-contact", HERE, "edges-report.json", "edges.in.gz", "edges.out.gz", "edges", "OBJTEST"),
    ("REAL", "object-contact", HERE, "course-contacts-report.json", "course-contacts.in.gz",
     "course-contacts.out.gz", "real", "OBJTEST"),
    ("CHAIN", "object-contact", HERE, "spawned-contacts-report.json", "spawned-contacts.in.gz",
     "spawned-contacts.out.gz", "spawned/contact", "OBJTEST"),
    ("RULE", "object-contact", HERE, "rules-report.json", "rules.in.gz", "rules.out.gz", "rules", "OBJTEST"),
    ("IMPACT", "impact", archived("impact"), "impact-le-report.json",
     "impact.in", "impact.out", "impact", "IMPACT"),
    ("MOVE", "moving", archived("moving"), "moving-le-report.json",
     "moving.in.gz", "moving.out.gz", "moving", "MOVING"),
    ("PAIR", "car-pair", archived("car-contact"), "car-contact-le-report.json",
     "car-contact.in", "car-contact-c.out", "car_contact", "CARPAIR"),
)

# These cases exercise descriptor rules in isolated fixtures. Course data are
# verified by a separate loader probe. Actual placement behaviour stays open.
KIND_CASES = {
    "0": "OBJ-018 OBJ-019 RULE-001 RULE-002 RULE-003",
    "1": ("OBJ-001 OBJ-002 OBJ-003 OBJ-004 OBJ-005 OBJ-006 OBJ-007 OBJ-008 "
          "OBJ-009 OBJ-010 OBJ-011 OBJ-012 OBJ-014 OBJ-015 OBJ-016 OBJ-021 RULE-004"),
    "2": "OBJ-022 OBJ-023 EDGE-001 EDGE-002 EDGE-003 EDGE-004 EDGE-005 EDGE-006",
    "3": "OBJ-034 OBJ-035 OBJ-036 OBJ-037 OBJ-050 RULE-009 RULE-010",
    "4": "OBJ-038 OBJ-039 OBJ-049 RULE-005 RULE-006 RULE-009 RULE-011 RULE-012",
    "5": "OBJ-040 OBJ-046 OBJ-047 OBJ-048 RULE-007 RULE-011 RULE-012",
    "6": "OBJ-026 OBJ-027 RULE-008",
    "7": "OBJ-041 OBJ-042 OBJ-043 OBJ-044 OBJ-045 CHAIN-001 CHAIN-002 CHAIN-003 CHAIN-004 CHAIN-005",
    "8": "OBJ-028 OBJ-029 OBJ-030 OBJ-031 OBJ-032 OBJ-033",
    "9": "OBJ-024 OBJ-025",
    "wall": "OBJ-017 EDGE-007 EDGE-008",
}

COURSE_CASES = {
    ("00", "2"): "REAL-001 REAL-002 REAL-011",
    ("21", "3"): "REAL-003 REAL-004",
    ("12", "9"): "REAL-005 REAL-006",
    ("01", "4"): "REAL-007 REAL-008",
    ("32", "5"): "REAL-009 REAL-010",
}
NATIVE_REAL_LATERAL = {"REAL-001": 475, "REAL-002": 476, "REAL-011": 474}
NATIVE_BUMP_SPEED = {"EDGE-001": 0x27FFF, "OBJ-023": 0x28000, "EDGE-002": 0x28001}


def load(path):
    return json.loads(path.read_text())


def payload(path):
    if path.suffix == ".gz":
        return gzip.decompress(path.read_bytes())
    return path.read_bytes()


def json_field(data):
    return json.dumps(data, sort_keys=True, separators=(",", ":"))


def observed_fields(expected, actual):
    if not isinstance(expected, dict):
        return actual
    return {key: observed_fields(value, actual[int(key)] if isinstance(actual, list) else actual[key])
            for key, value in expected.items() if value is not None}


def summarize_contact_state(data):
    header_fields = ("bonus_index", "seed", "mode", "gate_lap", "last_bonus", "palette_entry")
    header = dict(zip(header_fields, struct.unpack_from("<6i", data)))
    row_start = struct.calcsize("<6i")
    heights = [contact.ROW.unpack_from(data, row_start + row * contact.ROW.size)[1] for row in range(5)]
    descriptor_start = row_start + len(heights) * contact.ROW.size
    descriptor_size = 4 + 4 * contact.BOX.size
    descriptors = {sprite: struct.unpack_from("<HH", data, descriptor_start + index * descriptor_size)
                   for index, sprite in enumerate((0, 1, 2, 3, 0x1000))}
    moving_start = descriptor_start + len(descriptors) * descriptor_size
    moving = []
    for slot in range(6):
        obj = contact.MOVING.unpack_from(data, moving_start + slot * contact.MOVING.size)
        if obj[0] != 0xFFFF:
            moving.append({"slot": slot, "kind": descriptors[obj[0]][0] >> 12, "fields": obj})
    objects = []
    object_start = moving_start + 6 * contact.MOVING.size
    for row in range(4):
        for slot in range(5):
            obj = contact.OBJECT.unpack_from(data, object_start + (row * 5 + slot) * contact.OBJECT.size)
            if obj[0] == 0xFFFF:
                break
            tag, depth = descriptors[obj[0]]
            objects.append({"row": row, "id": hex(obj[0]), "tag": hex(tag), "depth": depth,
                            "lateral": obj[1], "height": obj[2] if obj[2] < 0x8000 else obj[2] - 0x10000,
                            "row_distance": obj[3]})
    car_start = len(data) - contact.CAR_SIZE
    fields = ("distance", "speed", "rate", "lateral", "steering", "height", "lap", "contact_ticks",
              "flags", "previous", "bonus_timer", "last_bonus", "bonus", "protected_ticks", "surface_state")
    car = {}
    for field in fields:
        offset, value_type = contact.FIELDS[field]
        car[field] = struct.unpack_from("<" + value_type, data, car_start + offset)[0]
    return {"game": header, "row_heights": heights, "target_car": car, "objects": objects, "moving": moving}


def write_cases(directory, rerun):
    case_ids = set()
    observations = {}
    native_report = HERE / "native-course-contact.csv"
    speed_report = HERE / "native-contact-speed.csv"
    with native_report.open(newline="") as source:
        native_by_lateral = {int(row["lateral"]): row for row in csv.DictReader(source)}
    with speed_report.open(newline="") as source:
        native_by_speed = {int(row["speed_at_contact"]): row for row in csv.DictReader(source)}
    with (directory / "case-catalog.csv").open("x", newline="") as dest:
        writer = csv.writer(dest, lineterminator="\n")
        writer.writerow(("case_id", "component", "scenario", "input_summary_json", "fixture_file", "in_offset", "in_bytes",
                         "result_file", "out_offset", "out_bytes", "dos_report", "expected_json",
                         "observed_checked_fields_json", "dos_status", "native_behavior_status", "native_observed_json"))
        for prefix, layer, archive, report_name, input_name, output_name, run_dir, guest in SUITES:
            report_path, input_path, output_path = (archive / name for name in (report_name, input_name, output_name))
            report = load(report_path)
            inputs, outputs = payload(input_path), payload(output_path)
            cases = report["cases"]
            input_size, input_tail = divmod(len(inputs), len(cases))
            output_size, output_tail = divmod(len(outputs), len(cases))
            if input_tail or output_tail or len(outputs) != report["trace_bytes"]:
                raise ValueError(f"invalid fixture stride in {report_path}")
            if report["implementation"] != "le" or report["reference_sha256"] != WAV_ROAD_SHA or not report["passed"]:
                raise ValueError(f"incorrect or failed reference in {report_path}")
            if rerun:
                rerun_report = "object-contact-report.json" if layer == "object-contact" else report_name.replace("-le-", "-")
                active = rerun / run_dir
                if ((active / rerun_report).read_bytes() != report_path.read_bytes()
                        or (active / "dosbox" / f"{guest}.IN").read_bytes() != inputs
                        or (active / "dosbox" / f"{guest}.OUT").read_bytes() != outputs):
                    raise ValueError(f"{run_dir} differs from retained DOSBox evidence")
            observations[prefix] = {"cases": len(cases), "input_sha256": sha256(inputs).hexdigest(),
                                    "output_sha256": sha256(outputs).hexdigest(),
                                    "report_sha256": sha256(report_path.read_bytes()).hexdigest()}
            for index, (name, case) in enumerate(cases.items()):
                case_id = f"{prefix}-{index + 1:03d}"
                expected = case["expected"]
                if not case["passed"]:
                    raise ValueError(f"reference case failed: {name}")
                start = index * input_size
                if layer == "object-contact":
                    state = summarize_contact_state(inputs[start:start + input_size])
                else:
                    state = {key: case[key] for key in ("header", "car", "cars", "corrections", "seed_count", "seed_slots")
                             if key in case}
                native_position = NATIVE_REAL_LATERAL.get(case_id)
                native_speed = NATIVE_BUMP_SPEED.get(case_id)
                native = native_by_speed.get(native_speed) if native_speed is not None else native_by_lateral.get(native_position)
                native_status = "UNTESTED"
                if native is not None:
                    if native_position is not None and int(native["lateral"]) != state["target_car"]["lateral"]:
                        raise ValueError(f"native lateral coordinate differs for {case_id}")
                    if native_speed is not None and int(native["clear_speed"]) != state["target_car"]["speed"]:
                        raise ValueError(f"native speed at contact differs for {case_id}")
                    dos_bump = bool(case["actual"]["flags"] & 0x80000)
                    native_bump = int(native["with_bump_speed"]) < int(native["clear_speed"])
                    native_status = "PASS" if native_bump == dos_bump else "FAIL"
                case_ids.add(case_id)
                writer.writerow((case_id, layer, name, json_field(state), input_path.relative_to(LOG), start,
                                 input_size, output_path.relative_to(LOG), index * output_size, output_size,
                                 report_path.relative_to(LOG), json_field(expected),
                                 json_field(observed_fields(expected, case["actual"])),
                                 "PASS", native_status, json_field(native) if native is not None else ""))
    native_hashes = {path.name: sha256(path.read_bytes()).hexdigest() for path in (native_report, speed_report)}
    return case_ids, observations, native_hashes


def write_placements(directory, case_ids, rerun):
    sources = EVIDENCE / "2026-12-13-native-coverage-audit/summary.json"
    report_path = archived("track-tables") / "track-tables-le-report.json"
    summary, report = load(sources), load(report_path)
    if rerun and (rerun / "track_tables/track-tables-report.json").read_bytes() != report_path.read_bytes():
        raise ValueError("DOSBox course loader rerun differs from retained evidence")
    total = Counter()
    with (directory / "placement-coverage.csv").open("x", newline="") as dest:
        writer = csv.writer(dest, lineterminator="\n")
        writer.writerow(("course", "descriptor_kind", "placements", "dos_loader", "candidate_dos_cases",
                         "selected_dos_course_fixtures", "native_course"))
        for course, record in summary["courses"].items():
            name = f"LEVEL{course}"
            result = report["cases"][name]
            if not result["passed"] or not all(result["checks"][check] for check in
                                               ("map_rows", "object_groups", "static_objects", "moving_pool")):
                raise ValueError(f"missing loader coverage for {name}")
            for kind, count in record["placements_by_type"].items():
                candidates = KIND_CASES[kind]
                course_cases = COURSE_CASES.get((course, kind), "")
                if not set((candidates + " " + course_cases).split()) <= case_ids:
                    raise ValueError(f"{name} type {kind} links to unknown cases")
                total[kind] += count
                writer.writerow((name, kind, count, "PASS", candidates, course_cases,
                                 "AVAILABLE" if course == "00" else "UNSUPPORTED"))
    if dict(total) != summary["placements_by_type"] or sum(total.values()) != summary["placements"]:
        raise ValueError("placement totals disagree with the retail CD inventory")
    return {"courses": len(summary["courses"]), "placements": summary["placements"],
            "by_type": dict(sorted(total.items())), "loader_report_sha256": sha256(report_path.read_bytes()).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="directory for the two CSV tables")
    parser.add_argument("--rerun", type=Path, help="also compare a fresh DOSBox run with the retained evidence")
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    ids, suites, native_hashes = write_cases(args.output, args.rerun)
    placements = write_placements(args.output, ids, args.rerun)
    print(json.dumps({"reference_sha256": WAV_ROAD_SHA, "cases": len(ids), "suites": suites,
                      "native_sha256": native_hashes,
                      "course_loader": placements}, indent=2))


if __name__ == "__main__":
    main()
