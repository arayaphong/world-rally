#!/usr/bin/env python3
"""Rebuild both DOSBox roots and rerun the phase 1.4 acceptance checks."""

import argparse
import json
import os
from pathlib import Path
import subprocess
import sys

from assemble_phase_1_4 import CHECKPOINT, hash_file, write_json
from capture_phase_1_4 import recorded_route


TOOLS = Path(__file__).resolve().parent
ASSEMBLY_EVIDENCE = CHECKPOINT.parent.with_name("2026-12-11-modern-os-port-1-4-2")


def run(output, stage, script, *arguments):
    log = output / f"{stage}.log"
    print(f"Running {stage}: {log}", flush=True)
    command = [sys.executable, "-B", TOOLS / script, *arguments]
    with log.open("wb") as stream:
        process = subprocess.run(command, stdout=stream, stderr=subprocess.STDOUT, check=False)
    return {"exit": process.returncode, "log": log.name}


def verify_mounts(assembly, dosbox, destination):
    destination.mkdir()
    results = {}
    for role in ("reference", "candidate"):
        manifest_path = assembly / f"{role}.manifest.json"
        matches_checkpoint = manifest_path.read_bytes() == (ASSEMBLY_EVIDENCE / manifest_path.name).read_bytes()
        manifest = json.loads(manifest_path.read_text())
        rows = manifest["executables"]
        work = destination / role
        work.mkdir()
        lines = [f"copy {row['dos_path']} D:\\{Path(row['path']).name}" for row in rows]
        (work / "CHECK.BAT").write_bytes(("\r\n".join(lines) + "\r\n").encode("ascii"))
        command = [dosbox, "--noprimaryconf", "--nolocalconf",
                   "-c", f'mount c "{assembly / role}" -ro', "-c", f'mount d "{work}"',
                   "-c", "d:", "-c", "call check.bat", "-c", "exit"]
        env = dict(os.environ, SDL_VIDEODRIVER="offscreen", SDL_AUDIODRIVER="dummy")
        with (work / "dosbox.log").open("wb") as stream:
            process = subprocess.run(command, env=env, stdout=stream, stderr=subprocess.STDOUT, check=False)
        files = []
        for row in rows:
            actual = work / Path(row["path"]).name
            digest = hash_file(actual) if actual.is_file() else None
            files.append({"path": row["path"], "dos_sha256": digest, "expected_sha256": row["sha256"]})
        results[role] = {"manifest_sha256": hash_file(manifest_path), "manifest_matches_checkpoint": matches_checkpoint,
                         "dosbox_exit": process.returncode, "files": files}
    write_json(destination / "report.json", results)
    return all(row["manifest_matches_checkpoint"] and row["dosbox_exit"] == 0 and len(row["files"]) == 10
               and all(item["dos_sha256"] == item["expected_sha256"] for item in row["files"]) for row in results.values())


def verify(bundle, archive, dosbox, output):
    output.mkdir(parents=True)
    assembly, baseline = output / "assembly", output / "baseline"
    summary_path = output / "summary.json"
    summary = {"inputs": {"bundle_sha256": hash_file(bundle), "archive_sha256": hash_file(archive),
                          "dosbox_sha256": hash_file(dosbox)}, "stages": {}}
    stages = summary["stages"]
    stages["assembly"] = run(output, "assembly", "assemble_phase_1_4.py", bundle, archive, assembly)
    write_json(summary_path, summary)
    if stages["assembly"]["exit"]:
        return 2

    stages["mounts"] = {"checks_passed": verify_mounts(assembly, dosbox, output / "mounts"), "report": "mounts/report.json"}
    if not stages["mounts"]["checks_passed"]:
        write_json(summary_path, summary)
        return 2
    stages["baseline"] = run(output, "baseline", "capture_phase_1_4.py", assembly / "reference",
                            assembly / "reference.manifest.json", dosbox, baseline, "--anchor-high-scores")
    write_json(summary_path, summary)

    for route, script, mismatch in (
        ("scotland", "check_phase_1_4_scotland.py", "Scotland comparison differs;"),
        ("high-scores", "check_phase_1_4_high_scores.py", "High Scores comparison differs;"),
    ):
        try:
            recorded_route(baseline, route, "release", "media")
            recorded_route(baseline, route, "observed", "handoff")
        except ValueError as failure:
            stages[route] = {"result": "incomplete", "reason": str(failure)}
            continue
        step = run(output, route, script, assembly, baseline, dosbox, output / route)
        report = output / route / "comparison.json"
        logged = (output / step["log"]).read_text(errors="replace")
        if report.is_file():
            step["report"] = str(report.relative_to(output))
        if report.is_file() and step["exit"] == 0:
            step["result"] = "pass"
        elif report.is_file() and step["exit"] == 1 and mismatch in logged:
            step["result"] = "differs"
        else:
            step["result"] = "incomplete"
        stages[route] = step
        write_json(summary_path, summary)

    statuses = [stages[name]["result"] for name in ("scotland", "high-scores")]
    summary["verification_complete"] = stages["baseline"]["exit"] == 0 and "incomplete" not in statuses
    summary["both_routes_pass"] = summary["verification_complete"] and statuses == ["pass", "pass"]
    write_json(summary_path, summary)
    print(summary_path)
    if not summary["verification_complete"]:
        return 2
    return 0 if summary["both_routes_pass"] else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("bundle", "archive", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    result = verify(*(path.resolve(strict=True) for path in (args.bundle, args.archive, args.dosbox)),
                    args.output.resolve())
    raise SystemExit(result)


if __name__ == "__main__":
    main()
