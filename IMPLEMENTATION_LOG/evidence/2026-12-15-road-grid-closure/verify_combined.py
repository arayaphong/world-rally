#!/usr/bin/env python3
"""Recheck each winning DOSBox trace, including the ones retained from earlier batches."""
import argparse
from collections import Counter
import csv
import gzip
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
GRID = HERE.parent / "2026-12-15-road-grid-reachability"
OLD = HERE.parent / "2026-12-15-road-grid-final-cases"
sys.path.insert(0, str(GRID))
import verify_grid as verify

PAIR = {"crest-12-236", "ramp-31-right-180"}


def read_rows(path):
    with path.open() as stream:
        return list(csv.DictReader(stream))


def verify_table(output):
    grid, _, inventory = verify.track.loaded_tracks()
    handoff = bytes.fromhex(verify.read_json(verify.HANDOFF_PATH)["rebuilt"]["road_in_hex"])
    targets = verify.targets(grid, inventory)
    rows = read_rows(OLD / "combined-reachability.csv")
    prior = verify.read_json(OLD / "combined-summary.json")
    if [row["id"] for row in rows] != [item["id"] for item in targets] or len(rows) != 56:
        raise ValueError("target inventory changed")
    if {r["id"] for r in rows if r["status"] != "PASS"} != PAIR:
        raise ValueError("unexpected baseline")
    trials = verify.read_json(HERE / "trials.json")
    new_runs = {name for name, trial in trials.items() if trial.get("valid")}
    if new_runs != {p.name for p in (HERE / "recorded").iterdir() if p.is_dir()}:
        raise ValueError("trial index and archive disagree")
    verify.write_catalog(HERE / "recorded", output, grid, targets, handoff)
    passing = {name: [] for name in PAIR}
    for name in sorted(new_runs):
        trial = trials[name]
        cfg = trial["case"]
        log = gzip.decompress((HERE / "logs" / (name + ".log.gz")).read_bytes()).decode(errors="replace")
        report = verify.read_json(HERE / "recorded" / name / cfg["name"] / "report.json")
        for case_id in PAIR:
            if report["result"]["targets"].get(case_id, {}).get("status") == "PASS":
                passing[case_id].append(HERE / "recorded" / name / cfg["name"] / "report.json")
        if (cfg != report["case"] or "core=" + trial["core"] + " " not in log or
                "cpu_cycles_protected=" + str(cfg.get("protected_cycles") or 60000) + " " not in log or
                "Illegal read" in log or "Illegal write" in log):
            raise ValueError(f"invalid configuration or log in {name}")
    cache = {}
    for row in rows:
        name = row["id"]
        if name in PAIR:
            choices = passing[name]
            if not choices:
                raise ValueError(f"no passing run for {name}")
            preferred = "ds12-14669" if name == "crest-12-236" else "c31-5500"
            choices.sort(key=lambda p: p.parent.parent.name != preferred)
            row.update(evidence_dir=HERE.name, report=choices[0].relative_to(HERE).as_posix(),
                       pass_runs=len(choices), status="PASS", followup_status="PASS")
        directory = HERE.parent / row["evidence_dir"] / Path(row["report"]).parent
        if directory not in cache:
            cfg = verify.read_json(directory / "report.json")["case"]
            verify.verify_binary(directory.parent, cfg.get("fixed_contacts"), cfg.get("pace_trace"))
            course = cfg["course"]
            items = [t for t in targets if t["course"] == course]
            cache[directory] = verify.read_report(directory, handoff, grid[course], items)
        result = cache[directory]["result"]["targets"][name]
        if result["status"] != "PASS" or (name not in PAIR and result != json.loads(row["observed"])):
            raise ValueError(f"unexpected trace for {name}")
        row["observed"] = json.dumps(result, separators=(",", ":"))
    output.mkdir(parents=True, exist_ok=True)
    with (output / "combined-reachability.csv").open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    summary = dict(targets=len(rows), courses=len({r["course"] for r in rows}),
                   verified_reports=len(cache), best_status=dict(Counter(r["status"] for r in rows)),
                   previous_clean_runs=prior["clean_runs"], new_clean_runs=len(new_runs),
                   clean_runs=prior["clean_runs"] + len(new_runs), new_passes_in_latest=sorted(PAIR),
                   pass_runs_in_latest={r["id"]: r["pass_runs"] for r in rows if r["id"] in PAIR},
                   verified_cases_by_kind=dict(Counter(t["kind"] for t in targets)))
    verify.track.write_json(output / "combined-summary.json", summary)
    verify.track.write_json(output / "targets.json", targets)
    verify.track.write_json(output / "rejected-runs.json",
                            {k: v for k, v in trials.items() if not v.get("valid")})
    print(summary)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    verify_table(parser.parse_args().output)
