#!/usr/bin/env python3
"""Compare the SETUP configuration update under RALLY in DOSBox."""

import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


def run_case(dosbox, prepared, executable, work, profile):
    game = work / "WorldRal"
    setup = game / "SETUP"
    setup.mkdir(parents=True)
    work.joinpath("wrf").mkdir()
    for name in ("RALLY.EXE", "ROOTS.DIR"):
        shutil.copyfile(prepared / name, game / name)
    shutil.copyfile(executable, setup / "SETUP.EXE")
    if profile is not None:
        setup.joinpath("SETUP.CFG").write_bytes(profile)
    # An absent FADE is an observable stop after a successful SETUP handoff.
    # ERRORLEVEL 7 is the loader's diagnostic, 12 is child status 1 plus 11.
    work.joinpath("RUN.BAT").write_bytes(
        b"@echo off\r\ncd \\WorldRal\r\nRALLY.EXE > C:\\OUT.TXT\r\n"
        b"if errorlevel 13 goto other\r\nif errorlevel 12 goto invalid\r\n"
        b"if errorlevel 8 goto other\r\nif errorlevel 7 goto handoff\r\n"
        b":other\r\necho other > C:\\STATUS.TXT\r\ngoto done\r\n"
        b":invalid\r\necho 12 > C:\\STATUS.TXT\r\ngoto done\r\n"
        b":handoff\r\necho 7 > C:\\STATUS.TXT\r\n:done\r\n"
    )
    result = subprocess.run(
        [dosbox, "--noprimaryconf", "--nolocalconf", "--set", "core=normal",
         "--set", "cpu_cycles=30000", "-c", "mount c .", "-c", "c:",
         "-c", "call run.bat", "-c", "exit"], cwd=work, check=True, timeout=45,
        capture_output=True, env={**os.environ, "SDL_AUDIODRIVER": "dummy", "SDL_VIDEODRIVER": "offscreen"},
    )
    cfg = next((p for p in setup.iterdir() if p.name.lower() == "setup.cfg"), None)
    status = work / "STATUS.TXT"
    if not status.is_file() or not status.read_text().strip().isdigit():
        raise ValueError(f"DOSBox did not reach the expected DOS exit in {work.name}: {result.stdout!r}")
    return {
        "rally_exit": int(status.read_text()),
        "console": (work / "OUT.TXT").read_bytes().decode("ascii").splitlines(),
        "config_hex": cfg.read_bytes().hex() if cfg else None,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("dosbox", "prepared_game", "replacement", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    game = args.prepared_game.resolve() / "WorldRal"
    reference = game / "SETUP/SETUP.EXE"
    source = (game / "SETUP/SETUP.CFG").read_bytes()
    cases = {"installed": source, "oversized": source + b"unused", "short": source[:12],
             "empty": b"", "missing": None, "bad_version": b"\x0c" + source[1:]}
    results = {}
    with TemporaryDirectory(prefix="wrf-setup-dosbox-") as directory:
        for name, profile in cases.items():
            expected = run_case(args.dosbox.resolve(), game, reference, Path(directory) / (name + "-ref"), profile)
            actual = run_case(args.dosbox.resolve(), game, args.replacement.resolve(),
                              Path(directory) / (name + "-new"), profile)
            if actual != expected:
                raise ValueError(f"{name} differs under DOSBox\nreference={expected}\nrebuilt={actual}")
            status = 12 if name == "bad_version" else 7
            if actual["rally_exit"] != status or actual["config_hex"] is None or len(actual["config_hex"]) != 136:
                raise ValueError(f"{name} returned an unexpected status or configuration: {actual}")
            if status == 7 and "WRF loader error #7: int 21,4b - undefined error." not in actual["console"]:
                raise ValueError(f"{name} did not reach the absent FADE child: {actual}")
            results[name] = actual
    with args.output.open("x") as output:
        json.dump({"reference_sha256": sha256(reference.read_bytes()).hexdigest(),
                   "rebuilt_sha256": sha256(args.replacement.read_bytes()).hexdigest(),
                   "cases": results}, output, indent=2)
        output.write("\n")
    print(f"PASS {len(cases)} paired RALLY runs under DOSBox")


if __name__ == "__main__":
    main()
