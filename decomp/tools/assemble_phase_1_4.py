#!/usr/bin/env python3
"""Assemble and verify the reference and rebuilt DOSBox roots for checkpoint 1.4."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import shutil
import subprocess
import sys

from audit_phase_1_4_builds import TARGETS, audit, sha256 as hash_file


SOURCE_ZIP = "World_Rally_Fever_-_Born_on_the_Road_1996.zip"
ROOTS = b"C:\\WorldRal\r\nC:\\wrf\\\r\n"
CHECKPOINT = TARGETS.with_name("build-report.json")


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


def manifest(name, files, expected):
    rows = []
    for path, digest in expected.items():
        entry = files.get(path)
        if entry is None or entry["sha256"] != digest:
            raise ValueError(f"{name}/{path} does not match checkpoint 1.4.1")
        dos_path = "C:\\" + path.replace("/", "\\")
        rows.append({"path": path, "dos_path": dos_path, **entry})
    return {"mount_root": name, "drive": "C:", "launch_directory": r"C:\WorldRal",
            "program": "RALLY.EXE", "executables": rows}


def assemble(bundle, archive, output):
    provenance = {"prepare_bundle_sha256": hash_file(bundle), "source_zip_sha256": hash_file(archive)}
    output.mkdir(parents=True)
    reference = prepare(bundle, archive, output)
    if (reference / "WorldRal/ROOTS.DIR").read_bytes() != ROOTS:
        raise ValueError("Prepared ROOTS.DIR does not map C:\\WorldRal and C:\\wrf")

    builds = output / "build"
    audit(reference, builds)
    built = {row["path"]: row for row in json.loads((builds / "report.json").read_text())["builds"]}
    checkpoint = {row["path"]: row for row in json.loads(CHECKPOINT.read_text())["builds"]}
    if built.keys() != checkpoint.keys():
        raise ValueError("Build paths differ from checkpoint 1.4.1")

    candidate = output / "candidate"
    subprocess.run(["cp", "-a", "--reflink=auto", "--", reference, candidate], check=True)
    for path, build in built.items():
        shutil.copyfile(builds / build["first"]["file"], candidate / path)

    reference_files = scan(reference)
    candidate_files = scan(candidate)
    if reference_files.keys() != candidate_files.keys():
        raise ValueError("The two DOSBox roots contain different file paths")
    changed = sorted(path for path in reference_files if reference_files[path] != candidate_files[path])
    if changed != sorted(checkpoint):
        raise ValueError(f"Unexpected differences between the DOSBox roots: {changed}")

    reference_manifest = manifest("reference", reference_files, {
        path: row["reference_sha256"] for path, row in checkpoint.items()})
    candidate_manifest = manifest("candidate", candidate_files, {
        path: row["first"]["sha256"] for path, row in checkpoint.items()})
    write_json(output / "reference.manifest.json", reference_manifest)
    write_json(output / "candidate.manifest.json", candidate_manifest)
    shared = {path: entry for path, entry in reference_files.items() if path not in checkpoint}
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
