#!/usr/bin/env python3
"""Drive the original and rebuilt START through real DOSBox menu selections."""
import argparse
from array import array
from contextlib import ExitStack
from fractions import Fraction
from hashlib import sha256
import json
from math import sqrt
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
from time import monotonic, sleep

from PIL import Image

sys.dont_write_bytecode = True
from build_start import REFERENCE_SHA256
from capture_phase_1_4 import CONFIG, EVENT, INTRO_MUSIC, OPENING, RALLY, START, digest, rally_observer, trace_matches, write_json
from capture_road_dosbox_replay import RunnerWindow, dosbox_window
from check_boink_dosbox_handoff import watch_assets
from check_setup_menu_dosbox import key_pair

INTRO = "WorldRal/GO/INTRO2.EXE"
SETUP = "WorldRal/SETUP/SETUP.EXE"
SCORE = "WorldRal/HISCORE/HISCORE.EXE"
ROLLING = "WorldRal/ROLLING.EXE"
BACKGROUND = "wrf/START/BG_LOGO.RAW"
ART = "wrf/GO/CUPBCK.RAW"
SCORE_MUSIC = "wrf/MUSIC/TRACK16.WAV"
SCENARIOS = {
    "race": (("Up", "quit-wrap"), ("Down", "back-to-start"), ("Down", "setup-row"), ("Up", "start-row"), ("Return", None)),
    "scores": (("Down", "setup-row"), ("Down", "high-scores-row"), ("space", None)),
    "setup": (("Down", "setup-row"), ("Return", None)),
    "quit": (("Up", "quit-row"), ("Return", None)),
    "escape": (("Down", "setup-row"), ("Escape", None)),
    "idle": (),
}
TARGET = {"race": 3, "scores": 12, "setup": 2, "quit": 0xffffffff, "escape": 0xffffffff, "idle": 5}
FOLLOW = {"race": ("intro2.exe",), "scores": ("hiscore.exe", "start.exe"),
          "setup": ("setup.exe",), "quit": (), "escape": (), "idle": ("rolling.exe",)}
EXES = tuple(dict.fromkeys((RALLY, SETUP, "WorldRal/LOGO/FADE.EXE", "WorldRal/LOGO/SPLIT.EXE",
                            "WorldRal/BIGI/BIGI.EXE", START, INTRO, SCORE, ROLLING)))


def events(work):
    path = work / "HANDOFF.BIN"
    if not path.is_file():
        return []
    data = path.read_bytes()
    rows = []
    for kind, stage, status, tick, raw_path, state in EVENT.iter_unpack(data[:len(data) // EVENT.size * EVENT.size]):
        name = raw_path.split(b"\0")[0].decode("ascii").replace("\\", "/")
        rows.append({"event": ("exec", "return")[kind], "path": name, "stage": stage, "bios_tick": tick,
                     "dos_status": status if kind else None, "state_hex": state.hex(), "state_sha256": sha256(state).hexdigest()})
    return rows


def capture(game, dosbox, executable, work, scenario):
    work.mkdir(parents=True)
    subprocess.run(["cp", "-a", "--reflink=auto", "--", game / "WorldRal", game / "wrf", work], check=True)
    shutil.copyfile(executable, work / START)
    hashes = {p: digest(work / p) for p in EXES}
    if hashes[START] != digest(executable):
        raise ValueError("Mounted START differs from selected executable")
    observer = bytearray(rally_observer(work / RALLY, work).read_bytes())
    from_opening = scenario in ("race", "scores")
    if not from_opening:
        # The same original RALLY initialization byte used by check_hiscore_dosbox.
        site = struct.unpack_from("<H", observer, 8)[0] * 16 + 0xfe2
        if observer[site:site + 5] != bytes.fromhex("c606f10402"):
            raise ValueError("Unexpected RALLY initialization")
        observer[site + 4] = 1
    (work / RALLY).write_bytes(observer)
    clips = work / "capture"
    clips.mkdir()
    batch = [r"cd \WorldRal", "config -avistart"]
    if from_opening:
        batch.append("autotype -w 10 -p 0.5 enter")
    batch.extend(["rally.exe", "config -avistop"])
    (work / "PLAY.BAT").write_bytes(("\r\n".join(batch) + "\r\n").encode("ascii"))
    cmd = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for option in (*CONFIG, f"capture_dir={clips}"):
        cmd.extend(("--set", option))
    cmd.extend(("-c", "mount c .", "-c", "c:", "-c", "call play.bat", "-c", "exit"))
    env = dict(os.environ, SDL_AUDIODRIVER="dummy", SDL_VIDEODRIVER="x11")
    watched = (*EXES, BACKGROUND, INTRO_MUSIC, ART, SCORE_MUSIC)
    host_reads, clip_open, clicks, checks = {}, {}, [], {}
    queue, ending, menu_visits, window = [], None, 0, None
    seen_exec = 0
    with ExitStack() as windows, watch_assets(work, watched) as pending, (work / "dosbox.log").open("w") as log:
        epoch = monotonic()
        proc = subprocess.Popen(cmd, cwd=work, env=env, stdout=log, stderr=subprocess.STDOUT)
        try:
            while proc.poll() is None:
                now = monotonic() - epoch
                for clip in clips.glob("*.avi"):
                    clip_open.setdefault(clip.name, now)
                for path, kind in pending():
                    if kind == "read" and path not in host_reads:
                        host_reads[path] = now
                        if path == INTRO_MUSIC and from_opening:
                            queue.extend(key_pair(now + .65, "Return"))
                        if scenario == "scores" and path == SCORE_MUSIC:
                            checks["score-table"] = now + 1.9
                            queue.extend(key_pair(now + 2.6, "Escape"))
                seq = [r for r in events(work) if r["event"] == "exec"]
                for row in seq[seen_exec:]:
                    name = Path(row["path"]).name.lower()
                    if name == "start.exe":
                        menu_visits += 1
                        if menu_visits == 1:
                            checks["initial"] = now + 1.15
                            for i, (key, checkpoint) in enumerate(SCENARIOS[scenario]):
                                queue.extend(key_pair(now + 1.65 + .62 * i, key, checkpoint))
                        else:
                            checks["returned"] = now + 1.05
                            queue.extend(key_pair(now + 1.5, "Down", "returned-down"))
                            queue.extend(key_pair(now + 2.12, "Up", "returned-up"))
                            ending = now + 2.85
                    if menu_visits == 1 and scenario == "race" and name == "intro2.exe":
                        checks["cup-menu"] = now + 1.50
                        ending = now + 2.0
                    if menu_visits == 1 and scenario == "setup" and name == "setup.exe":
                        checks["settings-menu"] = now + 1.45
                        ending = now + 1.9
                    if scenario == "idle" and name == "rolling.exe":
                        ending = now + .8
                seen_exec = len(seq)
                while queue and now >= queue[0][0]:
                    _, key, down, checkpoint = queue.pop(0)
                    if window is None:
                        window = windows.enter_context(RunnerWindow(dosbox_window(proc.pid)))
                    window.key(key, down)
                    clicks.append([now, key, down])
                    if checkpoint:
                        checks[checkpoint] = now + .18
                if ending is not None and now >= ending:
                    break
                if now > 75:
                    break
                sleep(.013)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    trace = events(work)
    wanted = [*(OPENING if from_opening else ("start.exe",)), *FOLLOW[scenario]]
    actual = [Path(r["path"]).name.lower() for r in trace if r["event"] == "exec"]
    returned = next((r for r in trace if r["event"] == "return" and Path(r["path"]).name.lower() == "start.exe"), None)
    status = struct.unpack_from("<II", bytes.fromhex(returned["state_hex"]), 0xcb) if returned else None
    report = {"scenario": scenario, "mounted_exes_before_rally_probe": hashes, "observed_rally": digest(work / RALLY),
              "from_opening": from_opening, "ordered_execs": actual, "start_status_words": status, "handoff": trace,
              "reads": host_reads, "keys": clicks, "checkpoints": checks, "clips": clip_open,
              "dosbox": digest(dosbox), "config": CONFIG, "background_sha256": digest(work / BACKGROUND)}
    write_json(work / "report.json", report)
    if actual != wanted or any(r["dos_status"] != 0 for r in trace if r["event"] == "return") or status != (TARGET[scenario], 0xfffffffe):
        raise ValueError(f"{scenario}: expected {wanted} and {TARGET[scenario]:x}, got {actual} / {status}. See {work}/report.json")
    if scenario == "race" and ART not in host_reads:
        raise ValueError("INTRO2 did not read cup artwork")
    if scenario == "scores" and SCORE_MUSIC not in host_reads:
        raise ValueError("HISCORE did not read its score music")
    print(f"PASS route {scenario}: {actual}, selection {status[0]:x}", flush=True)


ROWS = {
    "initial": 0, "back-to-start": 0, "start-row": 0, "quit-wrap": 3, "setup-row": 1,
    "high-scores-row": 2, "quit-row": 3, "returned": 0, "returned-down": 1, "returned-up": 0,
    "before-race": 0, "before-scores": 2, "before-setup": 1, "before-quit": 3, "before-escape": 1,
    "before-idle": 0,
}
BOXES = ((140, 120, 40, 8), (140, 130, 40, 8), (116, 140, 88, 8), (144, 160, 32, 8))


def inspect_frames(work):
    report = json.loads((work / "report.json").read_text())
    for name in report["clips"]:
        clip = work / "capture" / name
        info = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_streams", "-of", "json", clip]))
        stream = next((v for v in info["streams"] if v.get("codec_type") == "video"), {})
        if (stream.get("width"), stream.get("height"), stream.get("codec_name")) == (320, 200, "zmbv"):
            break
    else:
        raise ValueError(f"{work}: missing DOSBox VGA capture")
    report["video"] = {"file": clip.relative_to(work).as_posix(), "sha256": digest(clip),
                       "rate": stream["r_frame_rate"], "frames": int(stream["nb_frames"])}
    return report


def followup_frames(work, report, runs):
    # Anchor on the native menu observations. Host timestamps include scheduling and
    # copy overhead which is not part of the guest's VGA refresh clock.
    scenario = report["scenario"]
    if scenario not in ("race", "scores", "setup"):
        return {}
    video = report["video"]
    rate = float(Fraction(video["rate"]))
    if scenario == "scores":
        start = runs[2]["last"] + round(.9 * rate)
        end = runs[3]["first"] - round(.5 * rate)
        label = "score-table"
    else:
        end = video["frames"] - 1
        start = max(runs[-1]["last"] + round(.65 * rate), end - round(.88 * rate))
        label = "cup-menu" if scenario == "race" else "settings-menu"
    if not 0 <= start < end < video["frames"]:
        raise ValueError(f"{work}: scene following START is too short to verify")
    pixels = subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", work / video["file"],
                                      "-vf", f"select=between(n\\,{start}\\,{end})", "-fps_mode", "passthrough",
                                      "-pix_fmt", "rgb24", "-f", "rawvideo", "-"])
    stride = 320 * 200 * 3
    if len(pixels) != (end - start + 1) * stride:
        raise ValueError(f"{work}: incomplete VGA video")
    return {label: {start + n: pixels[n * stride:(n + 1) * stride] for n in range(end - start + 1)}}


def selection_count(rgb, marker):
    counts = []
    for x, y, width, height in BOXES:
        count = 0
        for row in range(y, y + height):
            for col in range(x, x + width):
                p = 3 * (row * 320 + col)
                count += rgb[p:p + 3] == marker
        counts.append(count)
    return counts


def native_selections(work, report, background, marker):
    """Recover actual displayed menu changes even when X11 wall time leads the guest AVI."""
    command = ["ffmpeg", "-nostdin", "-v", "error", "-i", work / report["video"]["file"],
               "-map", "0:v:0", "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"]
    runs = []
    with subprocess.Popen(command, stdout=subprocess.PIPE) as proc:
        index = 0
        while frame := proc.stdout.read(320 * 200 * 3):
            if len(frame) != 320 * 200 * 3:
                raise ValueError(f"{work}: short native frame {index}")
            if frame.startswith(background):
                counts = selection_count(frame, marker)
                selected = [row for row, pixels in enumerate(counts) if pixels]
                if len(selected) == 1:
                    row = selected[0]
                    if not runs or row != runs[-1]["row"]:
                        runs.append({"row": row, "first": index, "last": index, "samples": {}})
                    runs[-1]["last"] = index
                    runs[-1]["samples"][sha256(frame).digest()] = (index, frame)
            index += 1
        if proc.wait() != 0:
            raise ValueError(f"{work}: VGA frame decode failed")
    return runs


ORDER = {
    "race": ("initial", "quit-wrap", "back-to-start", "setup-row", "start-row"),
    "scores": ("initial", "setup-row", "high-scores-row", "returned", "returned-down", "returned-up"),
    "setup": ("initial", "setup-row"), "quit": ("initial", "quit-row"),
    "escape": ("initial", "setup-row"), "idle": ("initial",),
}


def menu_sounds(work, report):
    """Sample the first tone after each physical key press in START's own execution."""
    clip = work / report["video"]["file"]
    sample_rate = 12000
    # Sample at 12 kHz to measure waveform+gain of these short mono menu samples.
    pcm = array("h", subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", clip,
                                               "-map", "0:a:0", "-ac", "1", "-ar", str(sample_rate),
                                               "-f", "s16le", "-"]))
    if sys.byteorder != "little":
        pcm.byteswap()
    runs = report["native_menu_sequence"]
    scenario = report["scenario"]
    keys = [key for at, key, down in report["keys"] if down and at > report["reads"][BACKGROUND]
            and not (scenario == "scores" and key == "Escape")]
    if scenario == "scores":
        anchors = [runs[1]["first"], runs[2]["first"], runs[2]["last"], runs[4]["first"], runs[5]["first"]]
    elif scenario == "idle":
        anchors = []
    else:
        anchors = [row["first"] for row in runs[1:]] + [runs[-1]["last"]]
    rate = float(Fraction(report["video"]["rate"]))
    # Audio samples and VGA frames have independent capture clocks. Locate complete
    # bursts in the audio stream, so a long pulse can never count as two keys.
    # A brief initialization transient also occurs before the first key.
    bursts = []
    end_of_burst = -sample_rate
    for sample, value in enumerate(pcm):
        if abs(value) <= 128:
            continue
        if sample - end_of_burst > round(.08 * sample_rate):
            bursts.append([sample, sample])
        bursts[-1][1] = end_of_burst = sample
    clicks = [at for at, key, down in report["keys"] if down and at > report["reads"][BACKGROUND]
              and not (scenario == "scores" and key == "Escape")]
    rows = []
    first_onset = first_click = None
    for index, (key, anchor, at) in enumerate(zip(keys, anchors, clicks, strict=True)):
        # Re-anchor following a fresh EXEC on returning from HISCORE. Between keys
        # their injected timing is a better guide to audio spacing than VGA refresh.
        if index == 0 or (scenario == "scores" and index == 3):
            first_onset = first_click = None
        if first_onset is None:
            low, high = anchor / rate - .15, anchor / rate + 1.25
        else:
            expected = first_onset / sample_rate + (at - first_click)
            low, high = expected - .24, expected + .24
        # At 12 kHz, the reference navigation effect lasts ~0.12 s and confirm
        # ~0.30–0.42 s. Escape has no effect; flag any audible burst in its window.
        limits = (.075, .25) if key in ("Up", "Down") else ((.20, .60) if key != "Escape" else (0., 1.))
        match = next(((i,j) for i,j in bursts if low * sample_rate <= i <= high * sample_rate
                      and limits[0] <= (j - i + 1) / sample_rate <= limits[1]), None)
        if match and first_onset is None:
            first_onset, first_click = match[0], at
        rows.append((key, None if match is None else match[0], pcm))
    return rows


def compare_sounds(reference, candidate):
    results = []
    for (key, i, a), (other, j, b) in zip(reference, candidate, strict=True):
        if key != other:
            raise ValueError("Changed menu-key order")
        if i is None or j is None:
            results.append({"key": key, "reference_tone": i is not None, "candidate_tone": j is not None})
            continue
        # Maximize a 75 ms waveform correlation near the independently detected onsets.
        # The mixer may start a sustained effect partway through a PCM callback.
        length, stride = 900, 2
        left = a[i:i + length:stride]
        power = sum(x * x for x in left)
        def score(shift):
            right = b[j + shift:j + shift + length:stride]
            energy = sum(x * x for x in right)
            if not energy or not power or len(left) != len(right):
                return -1., 0.
            return sum(x * y for x, y in zip(left, right)) / sqrt(energy * power), sqrt(energy / power)
        coarse = max(range(-240, 241, 3), key=lambda delta: score(delta)[0])
        shift = max(range(coarse - 3, coarse + 4), key=lambda delta: score(delta)[0])
        corr, gain = score(shift)
        results.append({"key": key, "reference_tone": True, "candidate_tone": True,
                        "reference_onset_sample_12khz": i, "candidate_onset_sample_12khz": j,
                        "aligned_lag_samples": shift, "correlation": round(corr, 5), "rms_ratio": round(gain, 5)})
    return results


def compare(reference, candidate, out):
    left = inspect_frames(reference)
    right = inspect_frames(candidate)
    if left["checkpoints"].keys() != right["checkpoints"].keys():
        raise ValueError("Menu checks differ")
    common = set(EXES) - {START}
    if any(left["mounted_exes_before_rally_probe"][p] != right["mounted_exes_before_rally_probe"][p] for p in common):
        raise ValueError("Expected identical supporting executables")
    assets = [BACKGROUND, "WorldRal/SETUP/SETUP.CFG", "WorldRal/ROOTS.DIR", "wrf/SPL/EXTRA.MOD"]
    if left["scenario"] == "scores":
        assets.extend(("WorldRal/HISCORE/HISCORE.DAT", SCORE_MUSIC))
    inp = {p: digest(reference / p) for p in assets}
    if any(digest(candidate / p) != h for p, h in inp.items()):
        raise ValueError("Game data differed on paired runs")
    for k in ("scenario", "dosbox", "config", "observed_rally", "ordered_execs", "start_status_words"):
        if left[k] != right[k]:
            raise ValueError(f"Route does not match reference for {k}")
    if [e[1:] for e in left["keys"]] != [e[1:] for e in right["keys"]]:
        raise ValueError("Input sequence differed")
    raw = (reference / BACKGROUND).read_bytes()
    dac = bytes(((n >> 2) * 255 + 31) // 63 for n in raw[32:800])
    marker = dac[235 * 3:236 * 3]
    background = b"".join(dac[p * 3:p * 3 + 3] for p in raw[800:800 + 38400])
    frames, issues = {}, []
    scenario = left["scenario"]
    order = ORDER[scenario]
    screen_runs = [native_selections(work, report, background, marker)
                   for work, report in ((reference, left), (candidate, right))]
    expected_rows = [ROWS[label] for label in order]
    for run, report in zip(screen_runs, (left, right)):
        report["native_menu_sequence"] = [{key: item[key] for key in ("row", "first", "last")} for item in run]
        if [frame["row"] for frame in run] != expected_rows:
            issues.append("native_menu_sequence")
    if "native_menu_sequence" in issues:
        write_json(out / "comparison.json", {"failed": issues, "reference": left, "candidate": right})
        return issues
    a = followup_frames(reference, left, screen_runs[0])
    b = followup_frames(candidate, right, screen_runs[1])
    for name in (*left["checkpoints"], f"before-{scenario}"):
        if name in ROWS:
            if name.startswith("before-"):
                occurrence = order.index("high-scores-row") if scenario == "scores" else len(order) - 1
            else:
                occurrence = order.index(name)
            original, rebuilt = (runs[occurrence]["samples"] for runs in screen_runs)
            common_frames = set(original).intersection(rebuilt)
            if not common_frames:
                issues.append(name)
                continue
            # Use the last fully lit frame of the indicated selection for handoff evidence.
            h = max(common_frames, key=lambda key: rebuilt[key][0])
            i, rgb = original[h]
            j, other_rgb = rebuilt[h]
            Image.frombytes("RGB", (320, 200), other_rgb).save(out / f"{name}.png")
            frames[name] = {"reference_index": i, "candidate_index": j, "rgb_sha256": h.hex(),
                            "selected_row": ROWS[name], "marker_pixel_counts": selection_count(rgb, marker)}
            continue
        window = a[name]
        ac, bc = ((min(w) + max(w)) // 2 for w in (window, b[name]))
        right_hashes = {}
        for j, data in sorted(b[name].items(), key=lambda row: abs(row[0] - bc)):
            right_hashes.setdefault(sha256(data).digest(), j)
        for i, rgb in sorted(window.items(), key=lambda row: abs(row[0] - ac)):
            h = sha256(rgb).digest()
            if h not in right_hashes or not any(rgb):
                continue
            counts = selection_count(rgb, marker)
            j = right_hashes[h]
            Image.frombytes("RGB", (320, 200), b[name][j]).save(out / f"{name}.png")
            frames[name] = {"reference_index": i, "candidate_index": j, "rgb_sha256": h.hex(),
                            "selected_row": ROWS.get(name), "marker_pixel_counts": counts}
            break
        else:
            issues.append(name)
            Image.frombytes("RGB", (320, 200), window[min(window, key=lambda i: abs(i - ac))]).save(out / f"{name}-reference.png")
            Image.frombytes("RGB", (320, 200), b[name][min(b[name], key=lambda j: abs(j - bc))]).save(out / f"{name}-candidate.png")
    handoff = trace_matches(left["handoff"], right["handoff"])
    if any(row["differences"] for row in handoff):
        issues.append("handoff")
    sound = [] if "native_menu_sequence" in issues else compare_sounds(
        menu_sounds(reference, left), menu_sounds(candidate, right))
    for row in sound:
        if row["candidate_tone"] != row["reference_tone"]:
            issues.append(f"missing_menu_sound_{row['key']}")
    summary = {"menu_audio_12khz": sound, "scenario": left["scenario"], "failed": issues, "mounted_inputs": inp, "handoff": handoff,
               "reference": left, "candidate": right, "frames": frames}
    write_json(out / "comparison.json", summary)
    return issues


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "binary", "output"):
        ap.add_argument(field, type=Path)
    ap.add_argument("--record", choices=SCENARIOS, help="only capture a single route")
    ap.add_argument("--references", type=Path, help="reuse a directory of previously recorded named reference routes")
    ap.add_argument("--scenarios", nargs="+", choices=SCENARIOS, default=list(SCENARIOS))
    a = ap.parse_args()
    game, dosbox, binary, out = (p.resolve() for p in (a.game, a.dosbox, a.binary, a.output))
    if digest(game / START) != REFERENCE_SHA256:
        raise ValueError("Expected the prepared START.EXE reference")
    if a.record:
        capture(game, dosbox, binary, out, a.record)
        return
    out.mkdir(parents=True)
    failures = {}
    for scenario in a.scenarios:
        ref = (a.references or out / "reference") / scenario
        if not a.references:
            capture(game, dosbox, game / START, ref, scenario)
        if digest(ref / START) != digest(game / START) or digest(ref / RALLY) != json.loads((ref / "report.json").read_text())["observed_rally"]:
            raise ValueError("Cached mounted reference executables differ from their report")
        run = out / "candidate" / scenario
        capture(game, dosbox, binary, run, scenario)
        evidence = out / scenario
        evidence.mkdir()
        differences = compare(ref, run, evidence)
        if differences:
            failures[scenario] = differences
    if failures:
        raise SystemExit(f"FAIL {failures}")
    print("PASS real START menu routes and native VGA checkpoints")


if __name__ == "__main__":
    main()
