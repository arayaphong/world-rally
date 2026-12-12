"""Publish the staged modules and data after all compilation and packaging succeeds."""
import hashlib
import json
from pathlib import Path
import sys

SAVES = {"WorldRal/SETUP/SETUP.CFG", "WorldRal/HISCORE/HISCORE.DAT"}


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def publish(stage, target):
    manifest = {}
    files = sorted(path for path in stage.rglob("*") if path.is_file())
    for path in files:
        name = path.relative_to(stage).as_posix()
        with path.open("rb") as source:
            header = source.read(4)
        if path.is_symlink() or path.suffix.casefold() in {".exe", ".com"} or header[:2] == b"MZ":
            raise ValueError(f"unexpected installed file {name}")
        if (name == "wrf-runner" or path.suffix == ".so") and header != b"\x7fELF":
            raise ValueError(f"invalid ELF {name}")
        dest = target / name
        manifest[name] = digest(dest if name in SAVES and dest.is_file() else path)
    (stage / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    if not target.exists():
        stage.rename(target)
        return
    for path in files + [stage / "manifest.json"]:
        name = path.relative_to(stage).as_posix()
        dest = target / name
        if name in SAVES and dest.exists():
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        path.replace(dest)


if __name__ == "__main__":
    publish(*map(Path, sys.argv[1:]))
