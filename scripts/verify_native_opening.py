#!/usr/bin/env python3
"""Move a native installation, launch it from another cwd and compare its X11 frame to the game RAW."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
from tempfile import TemporaryDirectory
import time
import zlib

from runner_x11 import RunnerWindow

ASSET = Path("wrf/START/BG_LOGO.RAW")
WIDTH, HEIGHT = 320, 200


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def expected_rgb(raw):
    require(raw[:6] == b"mhwanh" and len(raw) == 800 + WIDTH * HEIGHT and
            struct.unpack_from(">HHH", raw, 8) == (WIDTH, HEIGHT, 256), "unexpected opening RAW header/size")
    palette = [bytes((v & 252) | (v >> 6) for v in raw[i:i + 3]) for i in range(32, 800, 3)]
    return b"".join(palette[index] for index in raw[800:])


def captured_rgb(path):
    # RunnerWindow.save_frame emits an unfiltered RGB PNG with a single IDAT.
    png = path.read_bytes()
    require(png[37:41] == b"IDAT" and struct.unpack_from(">IIBB", png, 16) == (WIDTH, HEIGHT, 8, 2),
            "unexpected X11 capture encoding")
    size, = struct.unpack_from(">I", png, 33)
    lines = zlib.decompress(png[41:41 + size])
    stride = WIDTH * 3 + 1
    require(len(lines) == stride * HEIGHT and not any(lines[::stride]), "unexpected X11 scanlines")
    return b"".join(lines[i + 1:i + stride] for i in range(0, len(lines), stride))


def inventory(root):
    files = {}
    for path in sorted(root.rglob("*")):
        require(path.resolve().is_relative_to(root), f"installation depends on external path {path}")
        if path.is_file():
            data = path.read_bytes()
            require(path.suffix.lower() not in {".exe", ".com"} and not data.startswith(b"MZ"),
                    f"DOS executable in installation: {path}")
            files[str(path.relative_to(root))] = digest(data)
    for name in ("wrf-runner", "modules/opening.so"):
        require((root / name).read_bytes()[:4] == b"\x7fELF", f"{name} is not ELF")
    return files


def run_once(root, cwd, out, mode, expected):
    launcher, runner, module = root / "play-world-rally.sh", root / "wrf-runner", root / "modules/opening.so"
    trace = out / f"{mode}.log"
    capture = out / f"{mode}.png"
    with trace.open("wb") as log:
        proc = subprocess.Popen([launcher, "--opening"], cwd=cwd, env={**os.environ, "LC_ALL": "C", "WRF_TRACE": "1"},
                                stdout=log, stderr=subprocess.STDOUT)
        try:
            deadline = time.monotonic() + 10
            while True:
                found = re.search(rb"^x11_window=([a-fA-F0-9]+)$", trace.read_bytes(), re.M)
                if found:
                    break
                require(proc.poll() is None and time.monotonic() < deadline, f"no game window (see {trace})")
                time.sleep(0.02)
            process = Path("/proc") / str(proc.pid)
            require((process / "exe").resolve() == runner, "launcher did not exec the relocated runner")
            mapped = {line.split(maxsplit=5)[-1] for line in (process / "maps").read_text().splitlines()}
            require(str(module) in mapped, "opening.so from the moved directory is not mapped")
            with RunnerWindow(int(found[1], 16)) as window:
                window.wait_mapped()
                deadline = time.monotonic() + 8
                while True:
                    window.save_frame(capture)
                    actual = captured_rgb(capture)
                    if actual == expected:
                        break
                    require(time.monotonic() < deadline,
                            f"X11 frame differs from RAW: expected {digest(expected)}, got {digest(actual)}")
                    time.sleep(0.02)
                # Also check the actual drawable geometry, independently of the PNG dimensions.
                window.check_background(expected)
                if mode == "escape":
                    window.key("Escape", True)
                    window.key("Escape", False)
                else:
                    window.close()
            code = proc.wait(timeout=8)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait()

    lines = trace.read_text().splitlines()
    require(code == 0, f"launcher exited {code} (see {trace})")
    require(("keyboard_scan=1" in lines) == (mode == "escape"),
            f"unexpected Escape make on {mode} route (see {trace})")
    lifecycle = [line for line in lines if line.startswith("module_")]
    require(lifecycle == [f"module_{stage}=opening scene=0" for stage in ("load", "leave", "finish")],
            f"unexpected scene lifecycle: {lifecycle}")
    require([line for line in lines if line.startswith("native_library=")] == ["native_library=" + str(module)],
            "native loader did not report the relocated opening.so")
    reads = [line for line in lines if line.startswith("native_asset_read=")]
    covered = bytearray(800 + WIDTH * HEIGHT)
    for line in reads:
        match = re.fullmatch(r"native_asset_read=(.+) offset=(\d+) bytes=(\d+)", line)
        require(match and Path(match[1]) == root / ASSET, f"unexpected native read: {line}")
        offset, count = int(match[2]), int(match[3])
        if count:
            require(offset + count <= len(covered), f"read past the RAW extent: {line}")
            covered[offset:offset + count] = b"\x01" * count
    require(all(covered[32:]), "native resource reads do not cover the palette and pixel data")
    return {"exit": code, "exe": str(runner), "mapped_module": str(module), "lifecycle": lifecycle,
            "reads": reads, "pixels_compared": WIDTH * HEIGHT, "rgb_sha256": digest(actual)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path, help="prepared game containing wrf/START/BG_LOGO.RAW")
    parser.add_argument("install", type=Path, help="native game installation from build_native_game.sh")
    parser.add_argument("output", type=Path, help="new directory for screenshots, traces and report.json")
    args = parser.parse_args()
    source = (args.game_root.resolve() / ASSET).read_bytes()
    expected = expected_rgb(source)
    out = args.output.resolve()
    out.mkdir(parents=True)
    result = {"pass": False, "source_sha256": digest(source), "expected_rgb_sha256": digest(expected), "runs": {}}
    try:
        with TemporaryDirectory(prefix="wrf-opening-") as tmp:
            temporary = Path(tmp)
            staged = temporary / "original"
            shutil.copytree(args.install.resolve(strict=True), staged, symlinks=True)
            installed = staged.rename(temporary / "Relocated World Rally")
            result["installed_files"] = inventory(installed)
            require(result["installed_files"].get(str(ASSET)) == digest(source), "installed RAW differs from source")
            cwd = temporary / "empty working directory"
            cwd.mkdir()
            for mode in ("escape", "window-close"):
                result["runs"][mode] = run_once(installed, cwd, out, mode, expected)
        result["pass"] = True
    finally:
        (out / "report.json").write_text(json.dumps(result, indent=2) + "\n")
    print("PASS: relocated native opening, 64000 matching pixels per run, Escape and window-close")


if __name__ == "__main__":
    main()
