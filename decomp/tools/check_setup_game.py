#!/usr/bin/env python3
"""Compare SETUP config handling and handoff through a prepared game's run.sh."""

import argparse
from dataclasses import dataclass
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory


sys.dont_write_bytecode = True
from check_fade_game import SETUP_CFG, prepare_game
from verify_runner import check_event_order, copy_setup_fixture


SETUP = Path("WorldRal/SETUP/SETUP.EXE")
CONFIG_SIZE = 68
SETUP_EXEC = r"C:\WorldRal\setup\setup.exe"
FADE_EXEC = r"C:\WorldRal\logo\fade.exe"
CFG_EVENT = re.compile(r"^cfg_event=(\w+) handle=\d+ bytes=(\d+) cf=0 path=(.+)$", re.MULTILINE)


@dataclass(frozen=True)
class ConfigCase:
    name: str
    content: bytes | None
    directory: bool = False
    child_exit: int = 0


def config_cases(default):
    if len(default) != CONFIG_SIZE or default[0] != 0x0b:
        raise ValueError("expected the prepared 68-byte SETUP.CFG with version 0Bh")
    changed = bytearray(default)
    for offset, value in ((0x1d, 0x66), (0x20, 0x11), (0x2d, 8), (0x2f, 2),
                          (0x31, 0x80), (0x3f, 0), (0x42, 7), (0x43, 0x5a)):
        changed[offset] = value
    calibration = bytearray(changed)
    calibration[0x13:0x15] = b"\xaa\x55"
    return (
        ConfigCase("default", default),
        ConfigCase("existing", bytes(changed)),
        ConfigCase("calibration", bytes(calibration)),
        ConfigCase("tail", bytes(changed) + b"OLD-TAIL-" * 32),
        ConfigCase("short-16", default[:16]),
        ConfigCase("short-67", default[:67]),
        ConfigCase("empty", b""),
        ConfigCase("missing", None),
        ConfigCase("blocked", None, directory=True),
        ConfigCase("invalid-version", b"\x0c" + default[1:], child_exit=1),
    )


def config_path(game):
    directory = game / SETUP_CFG.parent
    matches = [path for path in directory.iterdir() if path.name.casefold() == SETUP_CFG.name.casefold()]
    if len(matches) > 1:
        raise ValueError("multiple host files match the DOS SETUP.CFG path")
    return matches[0] if matches else None


def make_config(game, case):
    path = config_path(game)
    if path is not None:
        if path.is_dir():
            path.rmdir()
        else:
            path.unlink()
    if case.directory:
        (game / SETUP_CFG).mkdir()
    elif case.content is not None:
        (game / SETUP_CFG).write_bytes(case.content)


def read_config(game, case):
    path = config_path(game)
    if case.directory:
        if path is None or not path.is_dir() or any(path.iterdir()):
            raise ValueError("SETUP changed the directory obstructing SETUP.CFG")
        return None
    if path is None or not path.is_file():
        raise ValueError("SETUP.CFG is absent after SETUP returned")
    after = path.read_bytes()
    if len(after) != CONFIG_SIZE:
        raise ValueError(f"SETUP.CFG has {len(after)} bytes after SETUP returned")
    if case.child_exit and after != case.content:
        raise ValueError("SETUP rewrote the invalid-version config")
    return after.hex()


def value(pattern, trace):
    matches = re.findall(pattern, trace, re.MULTILINE)
    if len(matches) != 1:
        raise ValueError(f"expected one trace match for {pattern}, got {len(matches)}")
    return matches[0]


def check_trace(trace, process_exit, case):
    parent_exit = 11 + case.child_exit if case.child_exit else 0
    if process_exit != parent_exit:
        raise ValueError(f"RALLY exit {process_exit}, expected {parent_exit}")
    expected_exec = [SETUP_EXEC] if case.child_exit else [SETUP_EXEC, FADE_EXEC]
    exec_paths = re.findall(r"^exec_path=(.+)$", trace, re.MULTILINE)
    expected_stages = ["2"] if case.child_exit else ["2", "a"]
    if exec_paths != expected_exec or re.findall(r"^exec_state=(\w+)$", trace, re.MULTILINE) != expected_stages:
        raise ValueError(f"unexpected DOS EXEC sequence {exec_paths}")

    stages = [r"exec_ax=4b00", r"exec_state=2", re.escape(f"exec_path={SETUP_EXEC}"),
              rf"setup_exit_at=\w+:\w+ ah=4c al={case.child_exit:x}", r"setup_state_vga=[0-9a-f]{438}",
              r"parent_exec_cf=0", r"parent_state_readback=[0-9a-f]{438}",
              rf"parent_child_status=ah=0 al={case.child_exit:x} cf=0"]
    if not case.child_exit:
        stages.extend((r"exec_ax=4b00", r"exec_state=a", re.escape(f"exec_path={FADE_EXEC}")))
    check_event_order(trace, *stages)

    shared = value(r"^setup_state_vga=([0-9a-f]{438})$", trace)
    if (value(r"^parent_state_readback=([0-9a-f]{438})$", trace) != shared
            or bytes.fromhex(shared)[0xcb:0xcf] != b"\x01\0\0\0"):
        raise ValueError("RALLY did not copy back the 219-byte shared VGA state with setup control 1")

    events = [(name, int(size)) for name, size, path in CFG_EVENT.findall(trace)
              if path.casefold() == SETUP_CFG.as_posix().casefold()]
    read_size = sum(size for event, size in events if event == "read")
    wrote_size = sum(size for event, size in events if event == "write")
    expected_read = min(len(case.content or b""), CONFIG_SIZE)
    expected_write = 0 if case.child_exit or case.directory else CONFIG_SIZE
    if (read_size, wrote_size) != (expected_read, expected_write):
        raise ValueError(f"unexpected SETUP.CFG read/write byte counts {read_size}/{wrote_size}")
    if expected_write:
        operations = iter(name for name, _ in events)
        if not all(operation in operations for operation in ("truncate", "write", "close")):
            raise ValueError("SETUP.CFG did not complete its truncate/write/close sequence")
    return {
        "rally_exit": process_exit, "setup_exit": case.child_exit, "exec_paths": exec_paths,
        "shared_vga_state_hex": shared, "read_bytes": read_size, "written_bytes": wrote_size,
    }, events


def run_cases(game, runner, output, cases):
    output.mkdir()
    observations = {}
    for case in cases:
        make_config(game, case)
        path = output / f"{case.name}.trace"
        process = subprocess.run([runner, "--step", "1.9", game / "WorldRal/RALLY.EXE"], stdout=subprocess.PIPE,
                                 stderr=subprocess.STDOUT, text=True, timeout=30)
        path.write_text(process.stdout)
        try:
            contract, events = check_trace(process.stdout, process.returncode, case)
            contract["output_config_hex"] = read_config(game, case)
        except ValueError as error:
            raise ValueError(f"{path}: {error}") from error
        observations[case.name] = {"contract": contract, "dos_config_events": events, "trace": path.name}
    return observations


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("bundle", type=Path, help="prepare-world-rally.pyz")
    parser.add_argument("source_zip", type=Path, help="local original archive")
    parser.add_argument("candidate", type=Path, help="replacement DOS SETUP.EXE")
    parser.add_argument("output", type=Path, help="new directory for execution traces and comparison")
    parser.add_argument("--prepared-game", type=Path, help="copy only the SETUP startup fixture from this game")
    parser.add_argument("--runner", type=Path, help="test with this runner instead of the bundled one")
    args = parser.parse_args()
    candidate = args.candidate.read_bytes()
    if candidate[:2] != b"MZ":
        parser.error(f"{args.candidate}: expected a DOS MZ executable")

    output = args.output.resolve()
    output.mkdir(parents=True)
    with TemporaryDirectory(prefix="wrf-setup-game-") as scratch:
        if args.prepared_game:
            game = Path(scratch) / "game"
            copy_setup_fixture(args.prepared_game, game)
            (game / "wrf").mkdir()
            runner = args.prepared_game / "runtime/wrf-runner"
            bundle_hash = sha256(args.bundle.read_bytes()).hexdigest()
        else:
            game, bundle_hash = prepare_game(Path(scratch), args.bundle.resolve(strict=True),
                                            args.source_zip.resolve(strict=True), output)
            runner = game / "runtime/wrf-runner"
        if args.runner:
            runner = args.runner.resolve(strict=True)
        runner_hash = sha256(runner.read_bytes()).hexdigest()
        reference_hash = sha256((game / SETUP).read_bytes()).hexdigest()
        cases = config_cases((game / SETUP_CFG).read_bytes())
        reference = run_cases(game, runner, output / "reference", cases)
        (game / SETUP).write_bytes(candidate)
        replacement = run_cases(game, runner, output / "candidate", cases)

    report = {
        "bundle_sha256": bundle_hash,
        "runner_sha256": runner_hash,
        "reference_setup_sha256": reference_hash,
        "candidate_setup_sha256": sha256(candidate).hexdigest(),
        "inputs": {case.name: {"directory": case.directory,
                               "config_hex": None if case.content is None else case.content.hex()} for case in cases},
        "reference": reference,
        "candidate": replacement,
    }
    (output / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    for case in cases:
        if reference[case.name]["contract"] != replacement[case.name]["contract"]:
            raise ValueError(f"{case.name} differs; see {output / 'comparison.json'}")
    print(f"PASS: {len(cases)} SETUP config cases, DOS exit, VGA readback, and FADE dispatch")


if __name__ == "__main__":
    main()
