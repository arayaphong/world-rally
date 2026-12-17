#!/usr/bin/env python3
"""Rebuild the ten DOS EXEs twice and compare their hashes with checkpoint 1.3."""

import argparse
from hashlib import file_digest
import json
from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[3]
FIXTURES = ROOT / "tools/decomp/tests/fixtures"
CHECKPOINT = FIXTURES / "build-audit.json"
TARGETS = FIXTURES / "targets.json"
REFERENCE = FIXTURES / "inventory.json"


def sha256(path):
    with path.open("rb") as stream:
        return file_digest(stream, "sha256").hexdigest()


def build(target, game, output):
    filename = Path(target["path"]).name
    directory = output / filename.removesuffix(".EXE").lower()
    destination = directory / filename
    argument = directory if target.get("output_directory") else destination
    argument.parent.mkdir(parents=True, exist_ok=True)
    command = [sys.executable, "-B", f"tools/decomp/tools/{target['builder']}"]
    if "input" in target:
        command.append(str(game / target["input"]))
    command.append(str(argument))
    with (output / f"{directory.name}.build.log").open("wb") as log:
        subprocess.run(command, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, check=True)
    return destination


def audit(game, output):
    targets = json.loads(TARGETS.read_text())
    if len(targets) != 10 or len({target["path"] for target in targets}) != 10:
        raise ValueError("The checkpoint 1.4.1 target list must contain ten unique EXE paths")
    builds = json.loads(CHECKPOINT.read_text())["builds"]
    archived = {row["path"]: row["first"]["sha256"] for row in builds}
    if archived != {target["path"]: target["evidence_sha256"] for target in targets}:
        raise ValueError("Target list differs from the archived DOS build hashes")
    reference = json.loads(REFERENCE.read_text())
    expected = {path: entry["sha256"] for entry in reference["executables"] for path in entry["paths"]}
    paths = {row["path"] for row in targets} | {row["input"] for row in targets if "input" in row}
    references = {path: sha256(game / path) for path in sorted(paths)}
    mismatches = [path for path, digest in references.items() if digest != expected[path]]
    if mismatches:
        raise ValueError(f"Prepared game files differ from the 1.1 inventory: {', '.join(mismatches)}")
    output.mkdir(parents=True)
    tools = {"python": sys.version.split()[0]}
    for tool in ("gcc", "as", "ld", "objcopy", "objdump"):
        tools[tool] = subprocess.check_output([tool, "--version"], text=True).splitlines()[0]

    rows = []
    for target in targets:
        first = build(target, game, output / "first")
        repeat = build(target, game, output / "repeat")
        first_hash, repeat_hash = sha256(first), sha256(repeat)
        row = {
            "path": target["path"],
            "reference_sha256": references[target["path"]],
            "builder": f"tools/decomp/tools/{target['builder']}",
            "input": target.get("input"),
            "input_sha256": references[target["input"]] if "input" in target else None,
            "evidence_sha256": target["evidence_sha256"],
            "evidence": [str(CHECKPOINT.relative_to(ROOT))],
            "first": {"file": first.relative_to(output).as_posix(), "sha256": first_hash},
            "repeat": {"file": repeat.relative_to(output).as_posix(), "sha256": repeat_hash},
            "bytes": first.stat().st_size,
            "reproducible": first_hash == repeat_hash,
            "matches_evidence": first_hash == target["evidence_sha256"],
        }
        rows.append(row)
        status = "PASS" if row["reproducible"] and row["matches_evidence"] else "DIFF"
        print(f"{status} {row['path']} {first_hash}", flush=True)

    report = {"toolchain": tools, "builds": rows}
    path = output / "report.json"
    path.write_text(json.dumps(report, indent=2) + "\n")
    if not all(row["reproducible"] and row["matches_evidence"] for row in rows):
        raise ValueError(f"Review differing binaries in {path}")
    print(path)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path, help="prepared game root with WorldRal/")
    parser.add_argument("output", type=Path, help="new, separate audit output directory")
    args = parser.parse_args()
    audit(args.game.resolve(), args.output.resolve())


if __name__ == "__main__":
    main()
