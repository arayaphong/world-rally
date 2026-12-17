#!/usr/bin/env python3
"""Combine the original and follow-up reachability tables and retain the source of each claim."""

import argparse
from collections import Counter, defaultdict
import csv
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / "2026-12-15-road-grid-reachability"
sys.path.insert(0, str(BASE))
from verify_grid import RANK, write_table

IDENTITY = ("id", "course", "kind", "lane", "first_row", "last_row")


def read_cases(folder):
    with (folder / "case-reachability.csv").open(newline="") as stream:
        cases = list(csv.DictReader(stream))
    result = {}
    for case in cases:
        if case["id"] in result:
            raise ValueError(f"duplicate case {case['id']} in {folder}")
        result[case["id"]] = case
        if case["report"] and not (folder / case["report"]).is_file():
            raise ValueError(f"missing report {case['report']} in {folder}")
    return result


def merge(baseline, followup, *additional):
    folders = (baseline, followup, *additional)
    tables = [read_cases(folder) for folder in folders]
    original = tables[0]
    if any(original.keys() != table.keys() for table in tables[1:]):
        raise ValueError("baseline and follow-up target lists differ")
    rows = []
    statuses = Counter()
    kinds = defaultdict(Counter)
    promotions = []
    latest_promotions = []
    for name, old in original.items():
        identity = tuple(old[field] for field in IDENTITY)
        candidates = [table[name] for table in tables]
        if any(identity != tuple(case[field] for field in IDENTITY) for case in candidates[1:]):
            raise ValueError(f"target identity changed for {name}")
        rank = [RANK[case["status"]] for case in candidates]
        best = rank.index(max(rank))
        best_followup = 1 + rank[1:].index(max(rank[1:]))
        source, witness = folders[best], candidates[best]
        status = witness["status"]
        statuses[status] += 1
        kinds[witness["kind"]][status] += 1
        if status == "PASS" and old["status"] != "PASS":
            promotions.append(name)
        if status == "PASS" and best == len(candidates) - 1:
            latest_promotions.append(name)
        rows.append((*identity, old["status"], candidates[best_followup]["status"], status,
                     sum(int(case["pass_runs"]) for case in candidates),
                     source.name if witness["report"] else "", witness["report"], witness["observed"]))
    count = sum(json.loads((folder / "coverage-summary.json").read_text())["clean_runs"]
                for folder in folders)
    summary = {"targets": len(rows), "clean_runs": count, "best_status": dict(statuses),
               "new_passes": promotions, "by_kind": {kind: dict(totals) for kind, totals in kinds.items()}}
    if additional:
        summary["new_passes_in_latest"] = latest_promotions
    return rows, summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baseline", type=Path, default=BASE)
    parser.add_argument("--followup", type=Path, default=HERE)
    parser.add_argument("--additional", type=Path, action="append", default=[],
                        help="add a later follow-up directory in chronological order")
    parser.add_argument("--output", type=Path, default=HERE)
    args = parser.parse_args()
    rows, summary = merge(args.baseline, args.followup, *args.additional)
    args.output.mkdir(parents=True, exist_ok=True)
    columns = (*IDENTITY, "baseline_status", "followup_status", "status", "pass_runs",
               "evidence_dir", "report", "observed")
    write_table(args.output / "combined-reachability.csv", columns, rows)
    (args.output / "combined-summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(f"Verified {summary['best_status'].get('PASS', 0)} of {summary['targets']} target conditions after merging")


if __name__ == "__main__":
    main()
