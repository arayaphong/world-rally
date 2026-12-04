"""Turn the supported World Rally Fever archive into an offline game using wrf-runner."""

import argparse
import ctypes
from hashlib import file_digest, sha256
import json
import os
from pathlib import Path, PurePosixPath
import platform
import shlex
from shutil import copyfileobj, disk_usage
import stat
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import BadZipFile, ZipFile

from apply_wav_patch import MODULES, apply_linked_patch
from bundle_config import BUNDLE_FORMAT, LAUNCH_FILES, RUNTIME_FILES, RUNNER_VERSION, ZIP_NAME, ZIP_SHA
from disc import extract as extract_track_one
from rip_wrf_audio import CUE_SHA, rip
from unpack_fade import FADE_PATH, PACKED_SHA256, unpack_fade


GAME_TITLE = "World Rally Fever"
MIN_FREE_BYTES = 1_550_000_000
ROOTS = b"C:\\WorldRal\r\nC:\\wrf\\\r\n"

# Standalone CD installer, boot disk tools and support text. RALLY.EXE runs
# the installed modules listed in the original ZIP, using wrf/ for game data.
DISC_PREPARATION_FILES = {
    "BOOT/BOOTDISK.EXE", "BOOT/DOS4GW.EXE", "BOOTDISK.EXE", "INSTALL.EXE",
    "LOADER.EXE", "README.TXT", "TROUBLE.TXT",
}


def extract_installation(archive, installed, game, image, cue):
    for name in [*installed, "WorldRal/WRF.GOG"]:
        path = image if name == "WorldRal/WRF.GOG" else game / name
        path.parent.mkdir(parents=True, exist_ok=True)
        with archive.open(name) as source, path.open("xb") as dest:
            copyfileobj(source, dest, length=1024 * 1024)
    old_cue = archive.read("WorldRal/WRF.DAT")
    new_cue = old_cue.replace(b'FILE "WRF.GOG" BINARY\r\n', b'FILE "WRF.bin" BINARY\r\n', 1)
    if new_cue == old_cue or sha256(new_cue).hexdigest() != CUE_SHA:
        raise ValueError("Unexpected CUE layout in ZIP")
    cue.write_bytes(new_cue)


def install_music_patch(bundle, recipes, game):
    for name, original_sha in MODULES.items():
        recipe = recipes[name]
        installed = game / "WorldRal" / name
        disc_copy = game / "wrf" / name
        original = installed.read_bytes()
        if sha256(original).hexdigest() != original_sha or disc_copy.read_bytes() != original:
            raise ValueError(f"Unknown original game module: {name}")
        payload = bundle.read(recipe["payload"])
        result, _ = apply_linked_patch(original, payload, recipe["hooks"])
        if sha256(result).hexdigest() != recipe["patched_sha256"]:
            raise ValueError(f"Patched module failed SHA-256 verification: {name}")
        installed.write_bytes(result)
        disc_copy.write_bytes(result)
    (game / "WorldRal/ROOTS.DIR").write_bytes(ROOTS)


def install_unpacked_fade(game, recipe):
    copies = [game / directory / FADE_PATH for directory in ("WorldRal", "wrf")]
    packed = copies[0].read_bytes()
    if recipe["packed_sha256"] != PACKED_SHA256 or copies[1].read_bytes() != packed:
        raise ValueError("Unexpected packed FADE copies")
    executable = unpack_fade(packed)
    if sha256(executable).hexdigest() != recipe["unpacked_sha256"]:
        raise ValueError("Unpacked FADE failed SHA-256 verification")
    for path in copies:
        path.write_bytes(executable)


def install_runtime(bundle, runtime, game):
    if runtime["runner_version"] != RUNNER_VERSION or set(runtime["sha256"]) != set(RUNTIME_FILES):
        raise ValueError("Unexpected runner inventory in this bundle")
    minimum = tuple(map(int, runtime["glibc_minimum"].split(".")))
    libc = os.confstr("CS_GNU_LIBC_VERSION") or ""
    if not libc.startswith("glibc ") or tuple(map(int, libc.split()[1].split("."))) < minimum:
        raise ValueError(f"Bundled runner requires glibc {runtime['glibc_minimum']} or newer")
    for name, mode in RUNTIME_FILES.items():
        data = bundle.read(name)
        if sha256(data).hexdigest() != runtime["sha256"][name]:
            raise ValueError(f"Bundled runner file failed SHA-256 verification: {name}")
        path = game / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
        path.chmod(mode)
    result = subprocess.run([game / "runtime/wrf-runner", "--version"], capture_output=True,
                            text=True, timeout=15)
    if result.returncode or result.stdout.strip() != RUNNER_VERSION:
        detail = result.stderr.strip() or result.stdout.strip() or f"exit {result.returncode}"
        raise ValueError(f"Bundled wrf-runner could not start: {detail}")


def install_launcher(bundle, game):
    for name, mode in LAUNCH_FILES.items():
        path = game / name
        path.write_bytes(bundle.read(f"launcher/{name}"))
        path.chmod(mode)


def publish(source, output):
    # A competing process may have filled the destination after preflight.
    # RENAME_NOREPLACE also refuses to replace an empty directory or symlink.
    renameat2 = ctypes.CDLL(None, use_errno=True).renameat2
    renameat2.argtypes = [ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p,
                         ctypes.c_uint]
    renameat2.restype = ctypes.c_int
    if renameat2(-100, os.fsencode(source), -100, os.fsencode(output), 1) != 0:
        error = ctypes.get_errno()
        raise OSError(error, os.strerror(error), output)


def step(message):
    print(message, flush=True)


def prepare(bundle, archive, output):
    manifest = json.loads(bundle.read("manifest.json"))
    if manifest["format"] != BUNDLE_FORMAT or manifest["original_zip_sha256"] != ZIP_SHA:
        raise ValueError("Unsupported preparation bundle manifest")
    with TemporaryDirectory(prefix=".wrf-prepare-", dir=output.parent) as work:
        work = Path(work)
        game = work / GAME_TITLE
        step("Installing and checking bundled wrf-runner…")
        install_runtime(bundle, manifest["runtime"], game)

        step("Extracting the installation and disc data…")
        image = work / "WRF.bin"
        cue = work / "WRF.cue"
        extract_installation(archive, manifest["installed"], game, image, cue)
        disc_files = extract_track_one(image, game / "wrf")

        step(f"Verified {len(disc_files)} data files. Extracting WAV tracks…")
        tracks = rip(cue, image, game / "wrf/MUSIC")
        if [row[0] for row in tracks] != list(range(2, 20)):
            raise ValueError("Expected WAV tracks 02 through 19")

        step("Installing the WAV patch and unpacked FADE.EXE…")
        install_music_patch(bundle, manifest["patches"], game)
        install_unpacked_fade(game, manifest["fade"])
        install_launcher(bundle, game)
        for name in sorted(DISC_PREPARATION_FILES):
            (game / "wrf" / name).unlink()
        (game / "wrf/BOOT").rmdir()

        allowed = (set(manifest["installed"]) | set(LAUNCH_FILES) | set(RUNTIME_FILES)
                   | {f"wrf/{name}" for name in disc_files.keys() - DISC_PREPARATION_FILES}
                   | {f"wrf/MUSIC/{row[1]}" for row in tracks})
        found = {p.relative_to(game).as_posix() for p in game.rglob("*") if p.is_file()}
        if found != allowed:
            raise ValueError(f"Unexpected playable inventory: {sorted(found ^ allowed)}")
        publish(game, output)
    # The archive, source image, cue and all other preparation files are gone.


def main():
    parser = argparse.ArgumentParser(description=__doc__, epilog=(
        f"Run a copy of this tool beside {ZIP_NAME}. The copy is removed after a successful run."))
    parser.add_argument("--output", type=Path, help="destination (default: beside the source ZIP)")
    args = parser.parse_args()
    try:
        if sys.version_info < (3, 11) or platform.system() != "Linux" or platform.machine() != "x86_64":
            raise ValueError("This bundle requires Python 3.11 or newer on Linux x86-64")
        invoked = Path(sys.argv[0]).absolute()
        tool = invoked.parent.resolve(strict=True) / invoked.name
        initial = tool.lstat()
        if not stat.S_ISREG(initial.st_mode):
            raise ValueError("Run a regular copy of the .pyz file")
        requested = args.output or tool.with_name(GAME_TITLE)
        output = requested.parent.resolve(strict=True) / requested.name
        if os.path.lexists(output):
            raise FileExistsError(f"Destination already exists: {output}")
        with tool.with_name(ZIP_NAME).open("rb") as game_zip:
            step("Checking the source ZIP…")
            if file_digest(game_zip, "sha256").hexdigest() != ZIP_SHA:
                raise ValueError(f"Unsupported or damaged ZIP: {ZIP_NAME}")
            if disk_usage(output.parent).free < MIN_FREE_BYTES:
                raise ValueError(f"Need at least 1.55 GB of free space in {output.parent}")
            with ZipFile(game_zip) as archive, ZipFile(tool) as bundle:
                prepare(bundle, archive, output)
    except (OSError, ValueError, KeyError, AttributeError, BadZipFile,
            subprocess.TimeoutExpired, KeyboardInterrupt) as error:
        print(f"Preparation failed: {error or 'interrupted'}", file=sys.stderr)
        return 1

    try:
        if not os.path.samestat(initial, tool.lstat()):
            raise OSError(f"The file at {tool} changed during preparation")
        tool.unlink()
    except OSError as error:
        print(f"Game ready at {output}, but could not remove the tool: {error}", file=sys.stderr)
        return 1
    print(f"Game ready at {output}\nRun: {shlex.quote(str(output / 'run.sh'))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
