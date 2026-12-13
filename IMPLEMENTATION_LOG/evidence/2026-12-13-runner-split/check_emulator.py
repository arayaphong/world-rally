"""Check that an emulator launcher uses its DOS-only rally and reaches START."""

import argparse
from hashlib import file_digest
import json
from pathlib import Path
import subprocess
import sys


ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "scripts"))
from verify_runner import verify_x11


def check_emulator(game, executable, output, launcher=None):
    launcher = launcher or game / "run.sh"
    runner = launcher.parent / executable
    version = subprocess.check_output([launcher, "--version"], text=True).strip()
    roots = subprocess.check_output([launcher, "--step", "1.2"], text=True)
    if version != "rally 1" or "roots_read_bytes=22" not in roots.splitlines():
        raise ValueError(f"Unexpected emulator startup: {version}\n{roots}")

    exit_codes = []
    for arguments in ([], [game, "probe"]):
        rejected = subprocess.run([runner, "--module", *arguments], capture_output=True, text=True)
        if rejected.returncode != 2 or not rejected.stderr.startswith("Usage: rally "):
            raise ValueError(f"Emulator did not reject --module: {rejected}")
        exit_codes.append(rejected.returncode)

    symbols = subprocess.check_output(["nm", "-C", runner], text=True)
    for name in ("run_native_module", "NativeFrontend", "NativeMixer", "NativeServices", "dlopen", "dlsym"):
        if name in symbols:
            raise ValueError(f"Unexpected loader symbol in emulator: {name}")
    libraries = subprocess.check_output(["readelf", "-d", runner], text=True)
    if "Shared library: [libx86emu.so.3]" not in libraries:
        raise ValueError("Missing emulator dependency")

    def check_process(pid):
        proc = Path(f"/proc/{pid}")
        command = (proc / "cmdline").read_bytes().rstrip(b"\0").decode().split("\0")
        if (proc / "exe").readlink() != runner or command != [str(runner), "--play", str(game / "WorldRal/RALLY.EXE")]:
            raise ValueError(f"Unexpected launcher command: {command}")
        library = game / "runtime/lib/libx86emu.so.3" if executable == "runtime/rally" else "libx86emu.so.3"
        if str(library) not in (proc / "maps").read_text():
            raise ValueError(f"Emulator did not load {library}")

    output.mkdir(parents=True, exist_ok=True)
    verify_x11(None, game, "3.2", installed_command=[launcher], inspect_process=check_process,
               menu_frame=output / "menu.png", extra_env={"WRF_TRACE": "1"})
    with runner.open("rb") as stream:
        digest = file_digest(stream, "sha256").hexdigest()
    report = {"runner": executable, "sha256": digest, "version": version, "root_bytes_read": 22,
              "native_option_exit_codes": exit_codes, "native_loader_symbols": [],
              "bundled_libx86emu": executable == "runtime/rally", "menu_rgb_match": True, "close_exit": 0}
    (output / "emulator.json").write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path)
    parser.add_argument("executable", choices=("build/rally", "runtime/rally"))
    parser.add_argument("output", type=Path)
    parser.add_argument("--launcher", type=Path, help="checkout launcher when the game data is in a subdirectory")
    args = parser.parse_args()
    launcher = args.launcher.resolve() if args.launcher else None
    check_emulator(args.game.resolve(), args.executable, args.output.resolve(), launcher)
