#!/usr/bin/env python3
"""Pack only the reference reports, probe inputs, and probe results from a completed run."""

import argparse
import gzip
from hashlib import sha256
import io
import json
from pathlib import Path
import shutil
import tarfile

from export_control_cases import REFERENCE_SUITES


def archive_reference(source, target):
    target.mkdir(parents=True)
    report = source / f"{source.name.replace('_', '-')}-report.json"
    shutil.copy2(report, target / "report.json")
    candidates = sorted(path for path in source.glob("*/*") if path.is_file()
                        and (path.suffix.upper() in (".IN", ".OUT") or path.name == "STATE.BIN"))
    if not candidates:
        raise ValueError(f"Could not find fixture files in {source}")
    manifest = {}
    tar_path = target / "fixtures.tar.gz"
    with tar_path.open("wb") as output, gzip.GzipFile(fileobj=output, filename="", mode="wb", mtime=0) as compressed:
        with tarfile.open(fileobj=compressed, mode="w") as archive:
            for path in candidates:
                name = path.relative_to(source).as_posix()
                raw = path.read_bytes()
                record = tarfile.TarInfo(name)
                record.size = len(raw)
                archive.addfile(record, io.BytesIO(raw))
                manifest[name] = {"bytes": len(raw), "sha256": sha256(raw).hexdigest()}
    (target / "fixtures.json").write_text(json.dumps(manifest, indent=2) + "\n")


def archive_live(source, target):
    target.mkdir(parents=True)
    shutil.copy2(source / "report.json", target / "report.json")
    report = json.loads((source / "report.json").read_text())
    trace = target / "trace"
    trace.mkdir()
    names = set(report["trace_sha256"])
    for label, metadata in report.get("images", {}).items():
        shutil.copy2(source / metadata["file"], target / metadata["file"])
        names.add(f"{label.upper()}.VGA")
    for name in sorted(names):
        raw = (source / "dosbox" / name).read_bytes()
        (trace / f"{name}.gz").write_bytes(gzip.compress(raw, mtime=0))
    log = (source / "dosbox/dosbox.log").read_text(errors="replace")
    (target / "dosbox.log").write_text("".join(line.rstrip() + "\n" for line in log.splitlines()))


def archive_loaded_surfaces(source, target):
    target.mkdir(parents=True)
    shutil.copy2(source / "report.json", target / "report.json")
    report = json.loads((source / "report.json").read_text())
    for course in report["courses_probed"]:
        name = f"LEVEL{course}"
        output = target / name
        output.mkdir()
        for filename in report["runs"][course]["trace_sha256"]:
            data = (source / name / filename).read_bytes()
            (output / f"{filename}.gz").write_bytes(gzip.compress(data, mtime=0))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for field in ("reference", "key_truth", "wait", "early", "loaded_surfaces", "output"):
        parser.add_argument(field, type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    for name in REFERENCE_SUITES:
        archive_reference(args.reference / name, args.output / "reference" / name)
    key_truth = args.output / "key-truth"
    key_truth.mkdir()
    for name in ("report.json", "KEYS.IN.gz", "KEYS.OUT.gz"):
        shutil.copy2(args.key_truth / name, key_truth / name)
    archive_live(args.wait, args.output / "live-wait")
    archive_live(args.early, args.output / "live-early")
    archive_loaded_surfaces(args.loaded_surfaces, args.output / "loaded-surfaces")


if __name__ == "__main__":
    main()
