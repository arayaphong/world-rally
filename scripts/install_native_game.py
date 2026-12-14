"""Publish the staged modules and data after all compilation and packaging succeeds."""
import hashlib
import json
from pathlib import Path
import sys

SAVES = {"WorldRal/SETUP/SETUP.CFG", "WorldRal/HISCORE/HISCORE.DAT"}


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def superseded_entrypoints(target, manifest):
    previous_manifest = target / "manifest.json"
    if not previous_manifest.is_file():
        return []
    previous = json.loads(previous_manifest.read_text())
    entries = []
    for name in previous.keys() - manifest.keys():
        # Migrate managed root entrypoints and native modules only. Preserve
        # local files, saves, and paths outside this installation.
        if not name:
            continue
        rel = Path(name)
        is_root_entry = rel.parent == Path(".")
        is_module = rel.parent == Path("modules") and rel.suffix == ".so"
        if not (is_root_entry or is_module):
            continue
        path = target / rel
        if path.is_symlink() or not path.is_file():
            continue
        if is_root_entry and not (path.stat().st_mode & 0o111):
            continue
        with path.open("rb") as source:
            header = source.read(4)
        if is_module:
            valid = header == b"\x7fELF"
        else:
            valid = header == b"\x7fELF" or (path.suffix == ".sh" and header.startswith(b"#!"))
        if valid and digest(path) == previous[name]:
            entries.append(path)
    return entries


def publish(stage, target):
    manifest = {}
    files = sorted(path for path in stage.rglob("*") if path.is_file())
    for path in files:
        name = path.relative_to(stage).as_posix()
        with path.open("rb") as source:
            header = source.read(4)
        if path.is_symlink() or path.suffix.casefold() in {".exe", ".com"} or header[:2] == b"MZ":
            raise ValueError(f"unexpected installed file {name}")
        if (name == "rally" or path.suffix == ".so") and header != b"\x7fELF":
            raise ValueError(f"invalid ELF {name}")
        dest = target / name
        manifest[name] = digest(dest if name in SAVES and dest.is_file() else path)
    (stage / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    if not target.exists():
        stage.rename(target)
        return
    superseded = superseded_entrypoints(target, manifest)
    for path in files + [stage / "manifest.json"]:
        name = path.relative_to(stage).as_posix()
        dest = target / name
        if name in SAVES and dest.exists():
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        path.replace(dest)
    for path in superseded:
        path.unlink(missing_ok=True)


if __name__ == "__main__":
    publish(*map(Path, sys.argv[1:]))
