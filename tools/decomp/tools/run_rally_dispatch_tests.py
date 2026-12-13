#!/usr/bin/env python3
"""Compare the C dispatcher with the 16 handlers in the prepared RALLY.EXE."""

import argparse
from hashlib import sha256
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


ROOT = Path(__file__).resolve().parents[3]
SOURCE = ROOT / "tools/decomp/src/dos"
BASELINE_SHA256 = "e6614aa36cd89bed24987dfe447ebcea744e5c6d7fa2463d992797cc16795b8b"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rally", type=Path, help="RALLY.EXE from the prepared game")
    parser.add_argument("output", type=Path, help="new text report path")
    args = parser.parse_args()

    reference = args.rally.read_bytes()
    digest = sha256(reference).hexdigest()
    if digest != BASELINE_SHA256:
        parser.error(f"{args.rally}: expected SHA-256 {BASELINE_SHA256}, got {digest}")

    with TemporaryDirectory(prefix="wrf-rally-dispatch-") as scratch:
        work = Path(scratch)
        executable = work / "rally-dispatch-test"
        baseline = work / "RALLY.EXE"
        baseline.write_bytes(reference)
        subprocess.run(["gcc", "-std=c11", "-Wall", "-Wextra", "-Werror", "-O2", "-I", SOURCE,
                        ROOT / "tools/decomp/tests/rally_dispatch.c", SOURCE / "rally_dispatch.c",
                        "-lx86emu", "-o", executable], check=True)
        result = subprocess.run([executable, baseline], check=True, timeout=10,
                                text=True, stdout=subprocess.PIPE)

    report = (f"Baseline RALLY.EXE SHA-256 {digest}\n"
              "RALLY dispatch table image offset 0x04f3, file offset 0x06f3\n"
              "REA dispatch table evidence ev_09a157e968f065024f876078cd29968cd1df6f8e9fdff21cf070bb3f76520f6c\n"
              f"{result.stdout}")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("x") as output:
        output.write(report)
    print(report, end="")


if __name__ == "__main__":
    main()
