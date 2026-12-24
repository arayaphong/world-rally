"""Publish the staged modules and data after all compilation and packaging succeeds."""
import argparse
import hashlib
import json
from pathlib import Path

SAVES = {"data/SETUP/SETUP.CFG", "data/HISCORE/HISCORE.DAT", "data/profile.ini"}
LEGACY_SAVES = {
    "WorldRal/SETUP/SETUP.CFG": "data/SETUP/SETUP.CFG",
    "WorldRal/HISCORE/HISCORE.DAT": "data/HISCORE/HISCORE.DAT",
}


def _prune_empty_parents(path, stop):
    parent = path.parent
    while parent != stop:
        try:
            parent.rmdir()
        except OSError:
            break
        parent = parent.parent


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def superseded_entrypoints(target, previous, manifest):
    entries = []
    for name in previous.keys() - manifest.keys():
        # Migrate managed root entrypoints, native modules, and managed assets only.
        # Preserve local files, saves, and paths outside this installation.
        if not name:
            continue
        rel = Path(name)
        is_root_entry = rel.parent == Path(".")
        is_module = rel.parent == Path("modules") and rel.suffix == ".so"
        is_managed_asset = rel.parts[0] in ("assets", "data", "wrf", "WorldRal") and name not in SAVES
        if not (is_root_entry or is_module or is_managed_asset):
            continue
        path = target / rel
        if path.is_symlink() or not path.is_file():
            continue
        if is_root_entry and not (path.stat().st_mode & 0o111):
            continue
        if is_managed_asset:
            valid = True
        else:
            with path.open("rb") as source:
                header = source.read(4)
            if is_module:
                valid = header == b"\x7fELF"
            else:
                valid = header == b"\x7fELF" or (path.suffix == ".sh" and header.startswith(b"#!"))
        if valid and digest(path) == previous[name]:
            entries.append(path)
    return entries


def publish(stage, target, mode="all"):
    previous_manifest = target / "manifest.json"
    previous = {}
    if mode != "all" or previous_manifest.is_file():
        previous = json.loads(previous_manifest.read_text())

    if target.exists() and mode != "code":
        for old_name, new_name in LEGACY_SAVES.items():
            old_path, new_path = target / old_name, target / new_name
            if old_path.is_file() and not old_path.is_symlink() and not new_path.exists():
                new_path.parent.mkdir(parents=True, exist_ok=True)
                old_path.replace(new_path)
                _prune_empty_parents(old_path, target)
    manifest = {}
    if mode != "all":
        # Retain the untouched half so it cannot be pruned as superseded.
        for name, sha in previous.items():
            component = "assets" if name.startswith(("assets/", "data/")) else "code"
            if component != mode:
                manifest[name] = sha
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
    (stage / "manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    if not target.exists():
        stage.rename(target)
        return
    superseded = superseded_entrypoints(target, previous, manifest)
    for path in files + [stage / "manifest.json"]:
        name = path.relative_to(stage).as_posix()
        dest = target / name
        if name in SAVES and dest.exists():
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        path.replace(dest)
    for path in superseded:
        path.unlink(missing_ok=True)
        _prune_empty_parents(path, target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("stage", type=Path)
    parser.add_argument("target", type=Path)
    parser.add_argument("mode", choices=("code", "assets", "all"), nargs="?", default="all")
    args = parser.parse_args()
    publish(args.stage, args.target, args.mode)
