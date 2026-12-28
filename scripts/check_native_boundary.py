"""Build the native install in a source tree and resource tree without DOS components.

It also checks that the race and the renderers of its world know each other only through WorldView and
WorldRenderer. scripts/run_native_tests.py runs that part alone as renderer_boundary.
"""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from compiler import cxx
from exception_tables import require_tables

ROOT = Path(__file__).resolve().parents[1]
BUILD_FILES = (
    "build_native_game.sh", "build_native_host.sh", "find_cxx.sh", "exception_tables.py", "install_native_game.py",
    "package_front.py", "package_selection.py", "package_road.py", "course_catalog.py",
)
DOS_SYMBOL = re.compile(r"x86emu|\bRealMode\b|\bVideoBios\b|\bSoundBlaster\b|\bvga_rgb\b|\bDos::")


# Each folder in src/scenes/road is a renderer. It may use these headers of the race and no others.
RENDERER_HEADERS = {"world_renderer.h", "world_view.h", "road_units.h", "road_math.h", "road_walls.h", "driver_labels.h",
                    "road_sky.h"}


def check_renderers(road):
    """Follow the includes between the files of the race."""
    def includes(path):
        for name in re.findall(r'^\s*#\s*include\s*"(.+?)"', path.read_text(encoding="utf-8"), re.M):
            for folder in (path.parent, road):
                if (folder / name).is_file():
                    yield (folder / name).resolve()
                    break

    road = road.resolve()
    count = 0
    for path in sorted(road.rglob("*")):
        for target in includes(path) if path.suffix in (".cpp", ".h", ".inc") else ():
            count += 1
            if path.parent != road or path.name in RENDERER_HEADERS:
                if target.parent != path.parent and target.name not in RENDERER_HEADERS or target.name == "road.h":
                    raise ValueError(f"{path.relative_to(road)} belongs to the renderers and includes {target.name}")
                if path.parent == road and target.name not in RENDERER_HEADERS:
                    raise ValueError(f"{path.name} is for the renderers and includes {target.name}")
            elif target.parent != road and path.name != "world_renderer.cpp":
                raise ValueError(f"{path.name} belongs to the race and includes {target.relative_to(road)}")
    print(f"  followed {count} includes: the race and its renderers share only {len(RENDERER_HEADERS)} headers")


def without_dos_executables(root):
    count = 0
    for path in root.rglob("*"):
        if path.is_file():
            with path.open("rb") as f:
                if path.suffix.lower() in (".exe", ".com") or f.read(2) == b"MZ":
                    raise ValueError(f"guest executable in {root}: {path}")
            count += 1
    return count


def audit(install):
    data = {"file_count": without_dos_executables(install), "elf": {}}
    for path in (install / "rally", *sorted((install / "modules").glob("*.so"))):
        header = subprocess.check_output(["readelf", "-h", path], text=True)
        if "ELF64" not in header or "X86-64" not in header:
            raise ValueError(f"unexpected native ELF header: {path}")
        dynamic = subprocess.check_output(["readelf", "-d", path], text=True)
        symbols = subprocess.check_output(["nm", "-a", "-C", path], text=True)
        if DOS_SYMBOL.search(dynamic) or DOS_SYMBOL.search(symbols):
            raise ValueError(f"guest library or symbol in native binary: {path}")
        require_tables(path)
        data["elf"][path.relative_to(install).as_posix()] = {
            "sha256": sha256(path.read_bytes()).hexdigest(),
            "needed": re.findall(r"Shared library: \[(.*?)\]", dynamic),
        }
    return data


def check(install):
    check_renderers(ROOT / "src/scenes/road")
    current = audit(install)
    with tempfile.TemporaryDirectory(prefix="wrf-native-only-") as tmp:
        work = Path(tmp)
        source = work / "source"
        (source / "scripts").mkdir(parents=True)
        for file in BUILD_FILES:
            shutil.copy2(ROOT / "scripts" / file, source / "scripts")
        shutil.copytree(ROOT / "src", source / "src")
        resources = work / "resources"
        for folder in ("assets", "data"):
            shutil.copytree(install / folder, resources / folder)
        resource_count = without_dos_executables(resources)
        target = work / "install"
        subprocess.run(["bash", source / "scripts/build_native_game.sh", resources, target],
                       cwd=source, env={**os.environ, "CXX": cxx()}, check=True)
        isolated = audit(target)
        if current != isolated:
            raise ValueError("the isolated build differs from the installed ELF files")
    return {"data_only_input_files": resource_count, "isolated_build_matches_install": True, **current}


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("install", type=Path)
    options = p.parse_args()
    print(json.dumps(check(options.install.resolve()), indent=2))
