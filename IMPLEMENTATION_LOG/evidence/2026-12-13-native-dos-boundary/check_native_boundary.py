"""Build the native install in a source tree and resource tree without DOS components."""
import argparse
import ctypes
from hashlib import sha256
import json
from pathlib import Path
import re
import random
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
HOST_FILES = (
    "native_main.cpp", "module_loader.cpp", "module_loader.h", "module_services.cpp",
    "module_services.h", "module_abi.h", "native_frontend.cpp", "native_frontend.h",
    "native_mixer.cpp", "native_mixer.h", "audio_output.cpp", "audio_output.h", "scotland_checkpoint.h",
)
BUILD_FILES = (
    "build_native_game.sh", "build_native_host.sh", "install_native_game.py",
    "package_front.py", "package_selection.py", "package_road.py",
)
DOS_SYMBOL = re.compile(r"x86emu|\bRealMode\b|\bVideoBios\b|\bSoundBlaster\b|\bvga_rgb\b|\bDos::")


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
        data["elf"][path.relative_to(install).as_posix()] = {
            "sha256": sha256(path.read_bytes()).hexdigest(),
            "needed": re.findall(r"Shared library: \[(.*?)\]", dynamic),
        }
    return data


def check(install):
    current = audit(install)
    with tempfile.TemporaryDirectory(prefix="wrf-native-only-") as tmp:
        work = Path(tmp)
        source = work / "source"
        for folder, files in (("runner", HOST_FILES), ("scripts", BUILD_FILES)):
            (source / folder).mkdir(parents=True)
            for file in files:
                shutil.copy2(ROOT / folder / file, source / folder)
        for folder in ("modules", "shared"):
            shutil.copytree(ROOT / folder, source / folder)
        resources = work / "resources"
        for folder in ("wrf", "WorldRal"):
            shutil.copytree(install / folder, resources / folder)
        resource_count = without_dos_executables(resources)
        target = work / "install"
        subprocess.run(["bash", source / "scripts/build_native_game.sh", resources, target],
                       cwd=source, check=True)
        isolated = audit(target)
        if current != isolated:
            raise ValueError("the isolated build differs from the installed ELF files")
    return {"data_only_input_files": resource_count, "isolated_build_matches_install": True, **current}


def compare_road(reference, install):
    old, new = (ctypes.CDLL(str(root / "modules/road.so")) for root in (reference, install))
    word = ctypes.c_uint32
    byte = ctypes.c_uint8
    for module, version in ((old, 1), (new, 2)):
        module.wrf_get_scene.restype = ctypes.POINTER(word)
        if module.wrf_get_scene()[0] != version:
            raise ValueError(f"expected ABI {version} in {module._name}")
        module.road_next_speed.restype = word
        module.road_next_speed.argtypes = [word] * 4
        module.road_input.restype = word
        module.road_input.argtypes = [ctypes.POINTER(byte)] * 2
    rng = random.Random(219)
    speeds, rates, limits = ([0, 1, 65535, 65536, 532480, 0x7fffffff, 0x80000000, 0xffffffff]
                            for _ in range(3))
    cases = [(s, r, limit, flags) for s in speeds for r in rates for limit in limits
             for flags in (0, 0x10000000, 0x20000000, 0x30000000)]
    cases.extend(tuple(rng.getrandbits(32) for _ in range(4)) for _ in range(10000))
    for case in cases:
        if old.road_next_speed(*case) != new.road_next_speed(*case):
            raise ValueError(f"speed differs at {case}")
    input_cases = 0
    for last_scan, last_key in ((57, 6), (54, 0)):
        old_bindings = (byte * 6)(72, 80, 75, 77, 28, last_scan)
        new_bindings = (byte * 6)(1, 2, 3, 4, 5, last_key)
        for bits in range(64 if last_key else 32):
            old_keys = (byte * 256)()
            new_keys = (byte * 8)()
            for i, (scan, key) in enumerate(zip(old_bindings, new_bindings)):
                old_keys[scan] = new_keys[key] = (bits >> i) & 1
            if old.road_input(old_bindings, old_keys) != new.road_input(new_bindings, new_keys):
                raise ValueError(f"input differs for binding {last_scan} at {bits}")
            input_cases += 1
    return {"speed_cases": len(cases), "input_combinations": input_cases, "differences": 0}


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("install", type=Path)
    p.add_argument("--reference", type=Path, help="an earlier native install with scene ABI 1")
    options = p.parse_args()
    result = check(options.install.resolve())
    if options.reference:
        result["comparison_to_legacy_adapters"] = compare_road(options.reference.resolve(), options.install.resolve())
    print(json.dumps(result, indent=2))
