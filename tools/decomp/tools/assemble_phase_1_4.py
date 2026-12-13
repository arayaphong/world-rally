#!/usr/bin/env python3
"""Assemble and verify the reference and rebuilt DOSBox roots for checkpoint 1.4."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import shutil
import subprocess
import sys

from audit_phase_1_4_builds import REFERENCE, TARGETS, audit, sha256 as hash_file


SOURCE_ZIP = "World_Rally_Fever_-_Born_on_the_Road_1996.zip"
ROOTS = b"C:\\WorldRal\r\nC:\\wrf\\\r\n"
CHECKPOINT = TARGETS.with_name("build-audit.json")


def write_json(path, data):
    path.write_text(json.dumps(data, indent=2) + "\n")


def prepare(bundle, archive, output):
    inbox = output / "inbox"
    inbox.mkdir()
    tool = inbox / "prepare-world-rally.pyz"
    shutil.copyfile(bundle, tool)
    (inbox / SOURCE_ZIP).symlink_to(archive)
    reference = output / "reference"
    with (output / "prepare.log").open("wb") as log:
        subprocess.run([sys.executable, "-B", tool, "--output", reference], stdout=log,
                       stderr=subprocess.STDOUT, check=True)
    return reference


def scan(root):
    return {path.relative_to(root).as_posix(): {"bytes": path.stat().st_size, "sha256": hash_file(path)}
            for path in sorted(root.rglob("*")) if path.is_file()}


def manifest(name, files):
    rows = []
    for path, entry in files.items():
        dos_path = "C:\\" + path.replace("/", "\\")
        rows.append({"path": path, "dos_path": dos_path, **entry})
    return {"mount_root": name, "drive": "C:", "launch_directory": r"C:\WorldRal",
            "program": "RALLY.EXE", "executables": rows}


def checkpoint_manifests():
    targets = {row["path"]: row["evidence_sha256"] for row in json.loads(TARGETS.read_text())}
    stock = {path: {"bytes": row["bytes"], "sha256": row["sha256"]}
             for row in json.loads(REFERENCE.read_text())["executables"] for path in row["paths"]}
    audit_rows = json.loads(CHECKPOINT.read_text())["builds"]
    archived = {row["path"]: row for row in audit_rows}
    if len(targets) != 10 or len(audit_rows) != 10 or archived.keys() != targets.keys():
        raise ValueError("Build audit paths differ from the ten approved EXEs")
    reference = {}
    candidate = {}
    for path, digest in targets.items():
        row = archived[path]
        if (row["reference_sha256"] != stock[path]["sha256"]
                or any(value != digest for value in
                       (row["evidence_sha256"], row["first"]["sha256"], row["repeat"]["sha256"]))):
            raise ValueError(f"Build audit disagrees with approved hashes for {path}")
        reference[path] = stock[path]
        candidate[path] = {"bytes": row["bytes"], "sha256": digest}
    return {"reference": manifest("reference", reference), "candidate": manifest("candidate", candidate)}


def assemble(bundle, archive, output):
    provenance = {"prepare_bundle_sha256": hash_file(bundle), "source_zip_sha256": hash_file(archive)}
    output.mkdir(parents=True)
    reference = prepare(bundle, archive, output)
    if (reference / "WorldRal/ROOTS.DIR").read_bytes() != ROOTS:
        raise ValueError("Prepared ROOTS.DIR does not map C:\\WorldRal and C:\\wrf")

    builds = output / "build"
    audit(reference, builds)
    built = {row["path"]: row for row in json.loads((builds / "report.json").read_text())["builds"]}
    expected = checkpoint_manifests()

    candidate = output / "candidate"
    subprocess.run(["cp", "-a", "--reflink=auto", "--", reference, candidate], check=True)
    for path, build in built.items():
        shutil.copyfile(builds / build["first"]["file"], candidate / path)

    reference_files = scan(reference)
    candidate_files = scan(candidate)
    if reference_files.keys() != candidate_files.keys():
        raise ValueError("The two DOSBox roots contain different file paths")
    changed = sorted(path for path in reference_files if reference_files[path] != candidate_files[path])
    if changed != sorted(built):
        raise ValueError(f"Unexpected differences between the DOSBox roots: {changed}")

    for role, files in (("reference", reference_files), ("candidate", candidate_files)):
        actual = manifest(role, {path: files[path] for path in built})
        if actual != expected[role]:
            raise ValueError(f"{role} manifest does not match checkpoint 1.4.1")
        write_json(output / f"{role}.manifest.json", actual)
    shared = {path: entry for path, entry in reference_files.items() if path not in built}
    summary = {**provenance, "manifests": ["reference.manifest.json", "candidate.manifest.json"],
               "files_per_root": len(reference_files), "identical_files": len(shared),
               "shared_inventory_sha256": sha256(json.dumps(shared, sort_keys=True).encode()).hexdigest(),
               "changed_paths": changed}
    write_json(output / "assembly.json", summary)
    print(f"Verified both DOSBox roots: {len(changed)} EXEs, {len(shared)} identical files")
    print(output / "assembly.json")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="prepare-world-rally.pyz")
    parser.add_argument("archive", type=Path, help="supported original game ZIP")
    parser.add_argument("output", type=Path, help="new directory for both DOSBox roots")
    args = parser.parse_args()
    assemble(args.bundle.resolve(strict=True), args.archive.resolve(strict=True), args.output.resolve())


if __name__ == "__main__":
    main()
