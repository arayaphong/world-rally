#!/usr/bin/env python3
"""Check three 250 ms Escape taps at different guest poll phases through ordinary --play."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import zlib

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "scripts"))
from runner_x11 import RunnerWindow
from verify_runner import HISCORE_FILES, byte_hash, check_image_reads, expected_menu_background


SCORE_EXEC = r"exec_path=C:\WorldRal\hiscore\hiscore.exe"
START_EXEC = r"exec_path=C:\WorldRal\start\start.exe"
POLL = r"hiscore_poll=tick=(\d+) pending=([01]) held=([01])"
PHASES = (0.05, 0.50, 0.90)


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def require(condition, detail):
    if not condition:
        raise ValueError(detail)


def capture_rgb(path):
    # RunnerWindow.save_frame emits a 320x200 RGB PNG with one IDAT and filter 0.
    data = path.read_bytes()
    require(data[37:41] == b"IDAT", "unexpected runner_x11 capture format")
    size = int.from_bytes(data[33:37], "big")
    rows = zlib.decompress(data[41:41 + size])
    require(len(rows) == 961 * 200 and not any(rows[::961]), "unexpected PNG scanlines")
    return b"".join(rows[pos + 1:pos + 961] for pos in range(0, len(rows), 961))


def readable_score(rgb):
    def count(x, y, width, height, color):
        return sum(rgb[pos:pos + 3] == color for row in range(y, y + height)
                   for pos in range((row * 320 + x) * 3, (row * 320 + x + width) * 3, 3))

    # The four tracked 2026-12-08-hiscore-vga-c/*.png difficulty screens have
    # 386–881 gold header pixels and 35 green fourth-place pixels per table.
    header = count(85, 0, 155, 17, bytes((255, 215, 60)))
    return header >= 200 and all(count(x, y, 32, 64, bytes((73, 215, 73))) >= 12
                                 for x in (0, 160) for y in (36, 124))


def run_play(runner, game, out, report):
    expected = expected_menu_background(game)
    clock = time.monotonic
    started = clock()
    with (out / "play.trace").open("w") as log, (out / "play.trace").open() as reader:
        proc = subprocess.Popen(["stdbuf", "-oL", "-eL", runner, "--play", game / "WorldRal/RALLY.EXE"],
                                stdout=log, stderr=subprocess.STDOUT, env=dict(os.environ, WRF_TRACE="1"))

        def wait(pattern, timeout=25):
            regex = re.compile(pattern)
            deadline = clock() + timeout
            while clock() < deadline:
                pos = reader.tell()
                line = reader.readline()
                if line.endswith("\n"):
                    found = regex.fullmatch(line.rstrip("\n"))
                    if found:
                        return found
                    continue
                reader.seek(pos)
                if proc.poll() is not None:
                    raise ValueError(f"runner exited {proc.returncode} before {pattern}")
                time.sleep(0.005)
            raise ValueError(f"timeout waiting for {pattern}")

        def settled(selected):
            for _ in range(2):
                turn = wait(rf"menu_turn=\d+ selected={selected} up=0 down=0 rgb=(\w+)")
            return int(turn[1], 16)

        def move(key, selected):
            window.key(key, True)
            try:
                wait(rf"menu_turn=\d+ selected={selected} up={int(key == 'Up')} down={int(key == 'Down')} rgb=\w+")
            finally:
                window.key(key, False)
            return settled(selected)

        def snapshot(name, check):
            path = out / f"{name}.png"
            deadline = clock() + 3
            while True:
                window.save_frame(path)
                if check(capture_rgb(path)):
                    return sha(path)
                require(clock() < deadline, f"{name} did not reach its expected displayed pixels")
                time.sleep(0.05)

        def menu_snapshot(name, expected_rgb):
            return snapshot(name, lambda rgb: byte_hash(rgb) == expected_rgb)

        try:
            xid = int(wait(r"x11_window=(\w+)", 15)[1], 16)
            with RunnerWindow(xid) as window:
                try:
                    wait(r"x11_menu_presented=1", 120)
                    start_rgb = settled(0)
                    window.check_background(expected)
                    menu = menu_snapshot("menu", start_rgb)
                    first_down = None
                    for i, phase in enumerate(PHASES, 1):
                        down_rgb = move("Down", 1)
                        if i == 1:
                            first_down = menu_snapshot("menu-down", down_rgb)
                            require(first_down != menu, "Down did not change the menu image")
                        high_scores_rgb = move("Down", 2)
                        if i == 1:
                            high_scores = menu_snapshot("menu-high-scores", high_scores_rgb)
                            require(high_scores not in (menu, first_down), "High Scores choice did not change the image")
                        window.key("Return", True)
                        try:
                            wait(r"menu_activate=selected=2")
                        finally:
                            window.key("Return", False)
                        wait(re.escape(SCORE_EXEC))
                        wait(r"hiscore_frame=width=320 height=200 blit_return=150fcb pixels=\w+ rgb=\w+")
                        wait(r"x11_hiscore_presented=1")
                        score = snapshot(f"score-{i}", readable_score)

                        reader.seek(0, os.SEEK_END)
                        first = wait(POLL)
                        first_at = clock()
                        anchor = wait(POLL)
                        anchor_at = clock()
                        interval = anchor_at - first_at
                        require(int(anchor[1]) == int(first[1]) + 1 and anchor.groups()[1:] == ("0", "0"),
                                "missing consecutive idle score polls")
                        time.sleep(interval * phase)
                        window.key("Escape", True)
                        pressed_at = clock()
                        try:
                            time.sleep(0.250)
                        finally:
                            window.key("Escape", False)
                        released_at = clock()
                        trial = {"visit": i, "requested_fraction_of_poll_interval": phase, "anchor_tick": int(anchor[1]),
                                 "previous_poll_interval_s": round(interval, 4),
                                 "press_after_anchor_s": round(pressed_at - anchor_at, 4),
                                 "press_since_launch_s": round(pressed_at - started, 4),
                                 "hold_s": round(released_at - pressed_at, 4), "score_png_sha256": score}
                        report["visits"].append(trial)
                        require(0.245 <= trial["hold_s"] <= 0.270, f"Escape duration outside 250 ms ± scheduler jitter: {trial}")
                        wait(r"hiscore_dismiss=key=escape object_offset=150cd7")
                        wait(r"hiscore_exit_request=\w+:\w+ ax=4c00")
                        wait(r"hiscore_exit_at=\w+:\w+ ah=4c al=0")
                        wait(r"parent_restored_after_hiscore=\w+:\w+")
                        wait(r"parent_hiscore_status=ah=0 al=0 cf=0")
                        wait(re.escape(START_EXEC))
                        wait(r"x11_menu_presented=1")
                        returned_rgb = settled(0)
                        window.check_background(expected)
                        trial["returned_png_sha256"] = menu_snapshot(f"returned-{i}", returned_rgb)
                        trial["down_png_sha256"] = menu_snapshot(f"returned-down-{i}", move("Down", 1))
                        trial["up_png_sha256"] = menu_snapshot(f"returned-up-{i}", move("Up", 0))
                        require((trial["returned_png_sha256"], trial["down_png_sha256"], trial["up_png_sha256"])
                                == (menu, first_down, menu), "returned menu or navigation differed from pre-entry PNGs")
                except Exception:
                    if proc.poll() is None:
                        window.save_frame(out / "failure.png")
                    raise
                finally:
                    if proc.poll() is None:
                        window.close()
            require(proc.wait(timeout=10) == 0, "runner failed to close cleanly")
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
            report["runner_exit"] = proc.returncode


def check_visits(trace, game, report):
    lines = trace.splitlines()
    expected = len(PHASES)
    for line, count in ((SCORE_EXEC, expected), (START_EXEC, expected + 1),
                        ("keyboard_scan=1", expected), ("keyboard_scan=81", expected),
                        ("x11_menu_presented=1", expected + 1), ("x11_hiscore_presented=1", expected),
                        ("hiscore_dismiss=key=escape object_offset=150cd7", expected),
                        ("parent_hiscore_status=ah=0 al=0 cf=0", expected)):
        require(lines.count(line) == count, f"expected {count} occurrences of {line}, got {lines.count(line)}")

    for trial, visit in zip(report["visits"], trace.split(SCORE_EXEC + "\n")[1:]):
        visit = visit.split(START_EXEC + "\n", 1)[0]
        inputs = re.findall(r"^(?:keyboard_scan=(?:1|81)|hiscore_poll=[^\n]+|hiscore_dismiss=[^\n]+)$", visit, re.M)
        require(inputs.count("keyboard_scan=1") == 1 and inputs.count("keyboard_scan=81") == 1,
                f"visit {trial['visit']} did not deliver exactly one Escape make and break")
        make = inputs.index("keyboard_scan=1")
        brk = inputs.index("keyboard_scan=81")
        consume = next((i for i, line in enumerate(inputs) if re.fullmatch(r"hiscore_poll=tick=\d+ pending=1 held=[01]", line)), None)
        require(consume is not None and make < consume and make < brk, "missing consuming guest poll after Escape make")
        require(inputs[consume + 1:].count("hiscore_dismiss=key=escape object_offset=150cd7") == 1,
                "consuming poll did not lead to one guest dismiss")
        trial["input_trace"] = inputs[max(0, make - 1):]
        trial["released_before_consume"] = brk < consume and inputs[consume].endswith(" held=0")
        coverage = {}
        for label in HISCORE_FILES:
            name = re.search(rf"^hiscore_read=path=({re.escape(label)}) ", visit, re.M | re.I)
            require(name, f"missing {label}")
            path = game / name[1]
            coverage[label] = check_image_reads(visit, path.read_bytes(), prefix="hiscore", path=name[1])
            if label.endswith(".WAV"):
                require(coverage[label] > 44, "TRACK16 did not reach the PCM sample data")
            else:
                require(coverage[label] == path.stat().st_size, f"incomplete reads of {name[1]}")
        require(coverage[HISCORE_FILES[0]] == 512, "expected all 512 bytes of the score table")
        trial["verified_asset_bytes"] = coverage
        trial["score_data_sha256"] = sha(game / re.search(r"^hiscore_read=path=(WorldRal/HISCORE/(?i:hiscore\.dat)) ",
                                                          visit, re.M)[1])
    require(any(t["released_before_consume"] for t in report["visits"]),
            "no 250 ms Escape make and break fell entirely before the consuming guest poll")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runner", type=Path)
    parser.add_argument("game_root", type=Path, help="installed LE2C tree containing WorldRal/ and wrf/")
    parser.add_argument("output", type=Path, help="new directory for trace, PNGs and result.json")
    args = parser.parse_args()
    runner, root, out = (p.resolve() for p in (args.runner, args.game_root, args.output))
    out.mkdir(parents=True)
    report = {"pass": False, "runner_sha256": sha(runner), "visits": []}
    try:
        game = out / "game"
        shutil.copytree(root / "WorldRal", game / "WorldRal")
        (game / "wrf").symlink_to(root / "wrf", target_is_directory=True)
        report["executables_sha256"] = {path: sha(game / path) for path in
                                        ("WorldRal/RALLY.EXE", "WorldRal/START/START.EXE", "WorldRal/HISCORE/HISCORE.EXE")}
        run_play(runner, game, out, report)
        check_visits((out / "play.trace").read_text(), game, report)
        report["pass"] = True
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        report["error"] = str(error)
    finally:
        (out / "result.json").write_text(json.dumps(report, indent=2) + "\n")
    if not report["pass"]:
        sys.exit(f"FAIL: {report['error']} (see {out})")
    print(f"PASS: three 250 ms Escape taps, one START return per tap and Down/Up after each return (see {out})")


if __name__ == "__main__":
    main()
