"""Create a single-file zipapp with prelinked WAV patches and Linux launchers."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path, PurePosixPath
import re
import stat
import subprocess
from tempfile import NamedTemporaryFile, TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from apply_wav_patch import MODULES, apply_linked_patch, compile_c, link_patch
from bundle_config import BUNDLE_FORMAT, LAUNCH_FILES, RUNNER_VERSION, ZIP_SHA, checkout_archive, digest
from unpack_fade import FADE_PATH, PACKED_SHA256, unpack_fade


SOURCE = Path(__file__).parent


def license_bytes(override, candidates):
    paths = (override,) if override else tuple(Path(name) for name in candidates)
    for path in paths:
        if path.is_file():
            return path.read_bytes()
    raise ValueError(f"License file not found: {', '.join(map(str, paths))}")


def pack_runtime(root, files, args):
    with TemporaryDirectory(prefix="wrf-runtime-") as directory:
        runtime = Path(directory)
        binary = runtime / "rally"
        library = runtime / "lib/libx86emu.so.3"
        library.parent.mkdir()
        cxx = os.environ.get("CXX", "c++")
        resolved = Path(subprocess.check_output([cxx, "-print-file-name=libx86emu.so.3"], text=True).strip())
        library.write_bytes(resolved.read_bytes())
        subprocess.run([root / "scripts/build_runner.sh", binary], check=True)
        version = subprocess.check_output([binary, "--version"], text=True, timeout=10).strip()
        if version != RUNNER_VERSION:
            raise ValueError(f"Unexpected bundled runner version: {version}")

        elf_versions = subprocess.check_output(["readelf", "--version-info", binary, library], text=True)
        versions = [tuple(map(int, match)) for match in re.findall(r"\bGLIBC_(\d+)\.(\d+)\b", elf_versions)]
        if "GLIBC_ABI_DT_RELR" in elf_versions:
            versions.append((2, 36))
        minimum = ".".join(map(str, max(versions)))
        notes = subprocess.check_output(["readelf", "--notes", binary, library], text=True)
        levels = [int(level) for level in re.findall(r"\bx86-64-v([234])\b", notes)]
        isa_level = f"x86-64-v{max(levels)}" if levels else "x86-64"
        payload = {
            "runtime/rally": binary.read_bytes(),
            "runtime/lib/libx86emu.so.3": library.read_bytes(),
            "runtime/licenses/libx86emu.txt": license_bytes(args.x86emu_license, (
                "/usr/share/licenses/libx86emu/LICENSE", "/usr/share/doc/libx86emu3/copyright")),
            "runtime/licenses/GPL-3.0.txt": license_bytes(args.gpl_license, (
                "/usr/share/licenses/spdx/GPL-3.0-only.txt", "/usr/share/common-licenses/GPL-3")),
            "runtime/licenses/GCC-Runtime-Library-Exception.txt": license_bytes(args.gcc_exception, (
                "/usr/share/licenses/gcc/RUNTIME.LIBRARY.EXCEPTION",
                "/usr/share/doc/gcc-12-base/C++/copyright")),
        }
        files.update(payload)
    return {"runner_version": version, "glibc_minimum": minimum, "cpu": isa_level,
            "sha256": {name: sha256(data).hexdigest() for name, data in sorted(payload.items())}}


def build(root, output, args):
    source_zip = checkout_archive(root)
    if digest(source_zip) != ZIP_SHA:
        raise ValueError(f"Unsupported or damaged ZIP: {source_zip}")

    files = {name: (SOURCE / name).read_bytes()
             for name in ("__main__.py", "bundle_config.py", "disc.py", "unpack_fade.py")}
    for name in ("apply_wav_patch.py", "rip_wrf_audio.py"):
        files[name] = (root / "scripts" / name).read_bytes()
    for name in LAUNCH_FILES:
        files[f"launcher/{name}"] = (SOURCE / "launcher" / name).read_bytes()

    toolchain = {}
    for tool in ("gcc", "ld", "nm", "objcopy"):
        toolchain[tool] = subprocess.check_output([tool, "--version"], text=True).splitlines()[0]
    manifest = {"format": BUNDLE_FORMAT, "original_zip_sha256": ZIP_SHA, "toolchain": toolchain,
                "installed": [], "patches": {}}
    manifest["runtime"] = pack_runtime(root, files, args)
    with ZipFile(source_zip) as game, TemporaryDirectory(prefix="wrf-link-") as work:
        work = Path(work)
        fade = unpack_fade(game.read(f"WorldRal/{FADE_PATH}"))
        manifest["fade"] = {"packed_sha256": PACKED_SHA256, "unpacked_sha256": sha256(fade).hexdigest()}
        for entry in game.infolist():
            name = PurePosixPath(entry.filename)
            if (entry.is_dir() or name.is_relative_to("WorldRal/DOSBOX")
                    or name.suffix == ".ba1" or name.name in ("WRF.DAT", "WRF.GOG")):
                continue
            if not name.is_relative_to("WorldRal") or ".." in name.parts:
                raise ValueError(f"Unexpected ZIP member: {entry.filename}")
            manifest["installed"].append(name.as_posix())
        manifest["installed"].sort()
        compile_c(work)
        for name, expected in MODULES.items():
            original = game.read(f"WorldRal/{name}")
            if sha256(original).hexdigest() != expected:
                raise ValueError(f"Unknown original game module: {name}")
            payload, hooks = link_patch(original, work)
            _, report = apply_linked_patch(original, payload, hooks)
            report["payload"] = f"patches/{name}.bin"
            files[report["payload"]] = payload
            manifest["patches"][name] = report
    files["manifest.json"] = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()

    with NamedTemporaryFile(dir=output.parent, prefix=".wrf-build-", delete=False) as temp:
        temporary = Path(temp.name)
    try:
        with ZipFile(temporary, "w", compression=ZIP_DEFLATED) as bundle:
            for name, data in sorted(files.items()):
                entry = ZipInfo(name)  # Fixed ZIP epoch and modes for reproducible archives.
                entry.create_system = 3
                entry.external_attr = (stat.S_IFREG | 0o644) << 16
                bundle.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=9)
        temporary.chmod(0o644)
        os.replace(temporary, output)
    finally:
        temporary.unlink(missing_ok=True)
    print(f"Built {output} ({output.stat().st_size:,} bytes)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    parser.add_argument("output", nargs="?", type=Path)
    parser.add_argument("--x86emu-license", type=Path)
    parser.add_argument("--gpl-license", type=Path)
    parser.add_argument("--gcc-exception", type=Path)
    args = parser.parse_args()
    default_output = args.root / "tools/prepare-world-rally/prepare-world-rally.pyz"
    build(args.root, (args.output or default_output).absolute(), args)
