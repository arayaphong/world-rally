#!/usr/bin/env python3
"""Measure START's menu-art and sound-bank input boundaries in DOSBox."""
import argparse
from array import array
from collections import Counter
from fractions import Fraction
from hashlib import sha256
from concurrent.futures import ThreadPoolExecutor
import json
from math import sqrt
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
import wave

sys.dont_write_bytecode = True
from build_rally import build
from capture_phase_1_4 import CONFIG, START, digest, write_json
from check_boink_dosbox_errors import snapshot

TESTS = Path(__file__).resolve().parents[1] / "tests"
BACKGROUND = "wrf/START/BG_LOGO.RAW"
MODULE = "wrf/SPL/EXTRA.MOD"
CFG = "WorldRal/SETUP/SETUP.CFG"
CASES = {
    "baseline": None, "missing-background": (BACKGROUND, None),
    "short-background-header": (BACKGROUND, 32), "first-logo-row-only": (BACKGROUND, 1120),
    "missing-sample-bank": (MODULE, None), "short-sample-bank": (MODULE, 1084),
    "no-device": None, "fx-muted": None, "fx-fewer-voices": None,
}
FILES = (BACKGROUND, MODULE, CFG, "WorldRal/ROOTS.DIR", *(
    f"wrf/DATA/{name}.COD" for name in ("FONT8X82", "FONT8X16", "FON16X16", "SPD16X16", "FNT32X32")))


CAPTURE_MENU = {"baseline", "short-background-header", "first-logo-row-only", "short-sample-bank",
                "fx-muted", "fx-fewer-voices"}


def menu_clip(work):
    for clip in sorted((work / "capture").glob("*.avi")):
        details = json.loads(subprocess.check_output(
            ["ffprobe", "-v", "error", "-show_streams", "-of", "json", clip]))
        video = next((row for row in details["streams"] if row["codec_type"] == "video"), {})
        if (video.get("width"), video.get("height"), video.get("codec_name")) == (320, 200, "zmbv"):
            break
    else:
        raise ValueError(f"{work}: missing native menu capture")
    return clip, video


def media(work):
    clip, video = menu_clip(work)
    ffmpeg = ["ffmpeg", "-nostdin", "-v", "error", "-i", clip]
    # The probe sets 13h and starts START immediately. Before the first key, find
    # the stationary, fully faded-in menu over ~0.7 s of refreshes.
    rate = float(Fraction(video["r_frame_rate"]))
    first, last = round(.8 * rate), round(1.5 * rate)
    rgb = subprocess.check_output([*ffmpeg, "-vf", f"select=between(n\\,{first}\\,{last})",
                                   "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-"])
    stride = 320 * 200 * 3
    if len(rgb) != (last - first + 1) * stride:
        raise ValueError(f"{work}: incomplete pre-key frame interval")
    counts = Counter(sha256(rgb[i:i + stride]).hexdigest() for i in range(0, len(rgb), stride))
    header, duration = counts.most_common(1)[0]
    pcm = array("h", subprocess.check_output([*ffmpeg, "-map", "0:a", "-ac", "1", "-ar", "12000", "-f", "s16le", "-"]))
    if sys.byteorder != "little":
        pcm.byteswap()
    peak = max(map(abs, pcm), default=0)
    # The SB initialization transient is audible even with volume 0. Inspect
    # the confirm action separately from the initial transient and Down action.
    key_peaks = {name: max(map(abs, pcm[round(lo * 12000):round(hi * 12000)]), default=0)
                 for name, lo, hi in (("down", 1.8, 2.32), ("confirm", 2.32, 3.0))}
    return {"menu_rgb_sha256": header, "frames_at_menu": duration, "pcm_peak": peak,
            "key_peaks": key_peaks, "key_tones": {k: v > 128 for k, v in key_peaks.items()},
            "signal_over_128": peak > 128, "avi_sha256": digest(clip)}


def compare_key_audio(original, rebuilt, *, save_wav=False):
    def decode(work):
        clip, _ = menu_clip(work)
        pcm = array("h", subprocess.check_output(["ffmpeg", "-v", "error", "-i", clip, "-map", "0:a",
                                                  "-ac", "1", "-ar", "12000", "-f", "s16le", "-"]))
        if sys.byteorder != "little":
            pcm.byteswap()
        stereo = subprocess.check_output(["ffmpeg", "-v", "error", "-i", clip, "-map", "0:a",
                                          "-ac", "2", "-ar", "48000", "-f", "s16le", "-"])
        return pcm, stereo

    (a, stereo_a), (b, stereo_b) = decode(original), decode(rebuilt)
    result = {}
    for label, lo, hi in (("down", 1.8, 2.32), ("confirm", 2.32, 3.0)):
        first, end = round(lo * 12000), round(hi * 12000)
        onsets = [next((n for n in range(first, min(end, len(raw))) if abs(raw[n]) > 160), None)
                  for raw in (a, b)]
        present = [n is not None for n in onsets]
        entry = {"audible": present, "onset_samples_12khz": onsets}
        if all(present):
            i, j = onsets
            left = a[i:i + 900:2]
            norm = sum(x*x for x in left)
            def score(lag):
                right = b[j + lag:j + lag + 900:2]
                other = sum(x*x for x in right)
                if not other or len(left) != len(right):
                    return -1., 0.
                return sum(x*y for x,y in zip(left,right)) / sqrt(norm * other), sqrt(other / norm)
            lag = max(range(-128, 129), key=lambda lag: score(lag)[0])
            corr, gain = score(lag)
            entry.update(correlation=round(corr, 5), rms_ratio=round(gain, 5), lag_samples=lag)
            # Test exact native stereo PCM in addition to correlation of the resampled mono signal.
            # Resampler delay is common to both runs. Search one decimated sample on either side.
            nbytes = min(3600 * 4, len(stereo_a) - i * 16, len(stereo_b) - (j + lag + 2) * 16)
            if nbytes < 3600 * 4:
                raise ValueError(f"{rebuilt}: short {label} stereo PCM recording")
            left_native = stereo_a[i * 16:i * 16 + nbytes]
            exact = next((offset for offset in range(-6, 7)
                          if stereo_b[(j + lag) * 16 + offset * 4:
                                      (j + lag) * 16 + offset * 4 + nbytes] == left_native), None)
            if save_wav:
                for role, source, sample in (("reference", stereo_a, i * 4), ("candidate", stereo_b, (j + lag) * 4 + (exact or 0))):
                    with wave.open(str(rebuilt / f"{role}-{label}.wav"), "wb") as wav:
                        wav.setparams((2, 2, 48000, 0, "NONE", "not compressed"))
                        wav.writeframes(source[sample * 4:sample * 4 + nbytes])
            entry.update(native_sample_frames=nbytes // 4, exact_native_pcm=exact is not None,
                         native_pcm_sha256=sha256(left_native).hexdigest(), exact_alignment_samples=exact)
        result[label] = entry
    return result


def run(game, dosbox, binary, probe, name, work):
    work.mkdir(parents=True)
    for p in FILES:
        dest = work / p
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(game / p, dest)
    exe = work / START
    exe.parent.mkdir(parents=True)
    shutil.copyfile(binary, exe)
    edit = CASES[name]
    if edit:
        file, size = edit
        path = work / file
        if size is None:
            path.unlink()
        else:
            with path.open("r+b") as handle:
                handle.truncate(size)
    if name in ("fx-muted", "fx-fewer-voices"):
        cfg = bytearray((work / CFG).read_bytes())
        if name == "fx-muted":
            cfg[0x0c] = 0
        else:
            cfg[0x0b] = 4
        (work / CFG).write_bytes(cfg)
    state = bytearray(219)
    struct.pack_into("<II", state, 0xcb, 1, 0xffffffff)
    (work / "STATE.BIN").write_bytes(state)
    (work / "CHECK.EXE").write_bytes(probe)
    # Send two input actions that normally trigger slot SFX 2 and confirmation SFX 1.
    commands = ["@echo off"]
    if name in CAPTURE_MENU:
        (work / "capture").mkdir()
        commands.append("config -avistart")
    commands.extend(("autotype -w 2 -p 0.4 down enter", r"CHECK.EXE > C:\CONSOLE.TXT"))
    if name in CAPTURE_MENU:
        commands.append("config -avistop")
    (work / "RUN.BAT").write_bytes(("\r\n".join(commands) + "\r\n").encode("ascii"))
    command = [dosbox, "--noprimaryconf", "--nolocalconf"]
    for option in CONFIG:
        if name == "no-device" and option.startswith("sbtype="):
            option = "sbtype=none"
        command.extend(("--set", option))
    if name in CAPTURE_MENU:
        command.extend(("--set", f"capture_dir={work / 'capture'}"))
    command.extend(("-c", "mount c .", "-c", "c:", "-c", "call run.bat", "-c", "exit"))
    with (work / "dosbox.log").open("w") as log:
        try:
            proc = subprocess.run(command, cwd=work, stdout=log, stderr=subprocess.STDOUT,
                                  env=dict(os.environ, SDL_AUDIODRIVER="dummy", SDL_VIDEODRIVER="offscreen"),
                                  timeout=18)
        except subprocess.TimeoutExpired:
            return {"result": "timeout"}
    result = {"result": "returned" if (work / "RETURN.BIN").is_file() else "no-snapshot", "dosbox_exit": proc.returncode,
              "console": (work / "CONSOLE.TXT").read_bytes().decode("cp437").strip()}
    for side in ("before", "after"):
        file = f"{side.upper()}.BIN"
        if (work / file).is_file():
            result[side] = snapshot(work, file)
    if (work / "RETURN.BIN").is_file():
        result["dos_status"], = struct.unpack("<H", (work / "RETURN.BIN").read_bytes())
    if name in CAPTURE_MENU and result.get("dos_status") == 0:
        result["media"] = media(work)
    return result


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    for field in ("game", "dosbox", "binary", "output"):
        ap.add_argument(field, type=Path)
    ap.add_argument("--reference-only", action="store_true")
    ap.add_argument("--reference", type=Path, help="reuse report.json from a reference-only run")
    args = ap.parse_args()
    game, dosbox, binary, out = (p.resolve() for p in (args.game, args.dosbox, args.binary, args.output))
    out.mkdir(parents=True)
    exe = game / START if args.reference_only else binary
    probe, _ = build([TESTS / "start_media_error_probe.c"])
    inputs = {**{p: digest(game / p) for p in FILES}, "dosbox": digest(dosbox)}
    report = {"inputs": inputs, "reference_sha256": digest(game / START), "candidate_sha256": digest(exe),
              "cases": {}, "differences": []}
    prior = None
    if args.reference:
        prior = json.loads(args.reference.read_text())
        if prior["inputs"] != inputs or prior["reference_sha256"] != report["reference_sha256"]:
            raise ValueError("Game inputs differ from cached reference")
    with ThreadPoolExecutor(max_workers=2) as pool:
        for name in CASES:
            if prior:
                left = prior["cases"][name]["reference"]
                if "media" in left:
                    left["media"] = media(args.reference.parent / name / "reference")
            else:
                job = pool.submit(run, game, dosbox, game / START, probe, name, out / name / "reference")
            if not args.reference_only:
                right = run(game, dosbox, exe, probe, name, out / name / "candidate")
            if not prior:
                left = job.result()
            row = {"reference": left}
            if not args.reference_only:
                row["candidate"] = right
                common = set(left) | set(right)
                status_diff = any(left.get(key) != right.get(key) for key in common if key != "media")
                media_diff = any(left.get("media", {}).get(key) != right.get("media", {}).get(key)
                                 for key in ("menu_rgb_sha256", "signal_over_128", "key_tones"))
                if name in CAPTURE_MENU and "media" in left and "media" in right:
                    ref_dir = (args.reference.parent if prior else out) / name / "reference"
                    pcm = compare_key_audio(ref_dir, out / name / "candidate", save_wav=name == "baseline")
                    row["audio_comparison"] = pcm
                    media_diff |= any(ch["audible"][0] != ch["audible"][1] for ch in pcm.values())
                    if name in ("baseline", "fx-fewer-voices"):
                        # Callback phase varies between runs. Reject a changed or missing
                        # sample even when the peak detector finds two audible clicks.
                        media_diff |= any(ch.get("correlation", 0) < .75 or
                                          not .7 <= ch.get("rms_ratio", 0) <= 1.3
                                          for ch in pcm.values())
                if left["result"] != "returned" or status_diff or media_diff:
                    report["differences"].append(name)
            report["cases"][name] = row
            write_json(out / "report.json", report)
            print(name, left["result"], left.get("dos_status"), flush=True)
    if report["differences"]:
        raise SystemExit(f"FAIL {report['differences']}")


if __name__ == "__main__":
    main()
