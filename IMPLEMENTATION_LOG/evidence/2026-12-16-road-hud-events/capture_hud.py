"""Scotland HUD and effects. Use the DOS pause driver for a clean return to START."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "2026-12-15-road-pause-resume-quit"))
import observe as obs
from observe import ESC, UP, ENTER, USE, require

LEFT = 32
CASES = {"straight": -1, "turn": -1, "boost": 2, "shield": 5}


def plan(case):
    commands = bytearray(1024)

    def key(step, code, duration=1):
        for t in range(step, step + duration):
            commands[t * 2] |= code
    if case == "turn":
        key(12, LEFT, 100)
    if CASES[case] >= 0:
        key(12, USE)
    key(32, ESC)
    key(54, ENTER, 5)
    key(422, ESC)
    key(435, UP, 3)
    key(444, ENTER, 4)
    for label, t in zip("ABCDEFGHIJKLMNOPQRSUV",
                        [0, 7, 11, 12, 13, 14, 19, 26, 31, 32, 36, 50, 59, 63, 76,
                         97, 117, 140, 248, 411, 440], strict=True):
        commands[t * 2 + 1] = ord(label)
    return struct.pack("<ii", 120, CASES[case]) + commands


def instrument(text):
    for old, new in [
        (".equ ROW,2944", ".equ ROW,2988"),
        (".Lbuttons:\n", """.Lbuttons:
    test byte ptr [ebx+command],32
    jz .Lno_turn
    or eax,4
.Lno_turn:
"""),
        ("    inc dword ptr [ebx+count]", (HERE / "hud.S").read_text() + "    inc dword ptr [ebx+count]"),
    ]:
        require(text.count(old) == 1, old)
        text = text.replace(old, new)
    return text


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("game", "dosbox", "output"):
        parser.add_argument(arg, type=lambda x: Path(x).resolve())
    parser.add_argument("--cycles", type=int, default=38500)
    parser.add_argument("--timeout", type=int, default=110)
    args = parser.parse_args()
    args.output.mkdir(parents=True)
    archive = args.output / "recorded"
    archive.mkdir()
    binaries, manifest = obs.build(args.game, args.output, instrument)
    obs.grid.track.write_json(archive / "patch.json", manifest)
    state = obs.inputs()[2]

    def run(case):
        for attempt in range(1, 4):
            if obs.simulate(args, binaries, state, "00", case, args.cycles, plan(case)):
                return True
            # Do not mix failed logs, partial frames or stale output into the next run.
            rejected = args.output / "rejected" / f"{case}-{attempt}"
            rejected.mkdir(parents=True)
            for root, name in ((archive, "recorded"), (args.output, "work")):
                (root / ("00-" + case)).rename(rejected / name)
        return False

    with ThreadPoolExecutor(4) as pool:
        require(all(list(pool.map(run, CASES))), "incomplete capture")


if __name__ == "__main__":
    main()
