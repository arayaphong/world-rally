#!/usr/bin/env python3
"""Start the shipped launcher in a private, image-free copy and verify race audio.

Requires Linux, Python 3 and NumPy (for waveform matching). The test changes
only its private DOSBox config to inject the menu/drive keys before RALLY.EXE.
"""
import argparse
from contextlib import contextmanager
import ctypes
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
import wave

try:
    import numpy as np
except ModuleNotFoundError:
    raise SystemExit("The audio verification script needs a Python interpreter with NumPy.") from None

ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "tools/dosbox/dosbox-world-rally.conf"
RATE = 48000   # SDL disk backend of the shipped build: little-endian f32 stereo.
MARKERS = ("WorldRal/ROAD.EXE", "wrf/MAP/LEVEL00.MAP",
           "wrf/SPL/ENGLAND.MOD", "wrf/MUSIC/TRACK05.WAV")
ENTER_DRIVE = "autotype -w 4 -p 0.5 " + " ".join(
    ["enter", ",", ","] * 20 + ["up"] * 100)


def prepare(root, work):
    config = root / CONFIG.name
    shutil.copy2(config if config.is_file() else CONFIG, work / CONFIG.name)
    # A real, private runtime (including its relative resource folder).
    for bundle in (root/"runtime").glob("dosbox-staging-*/dosbox"):
        shutil.copytree(bundle.parent, work/"runtime"/bundle.parent.name)
    for name in ("WorldRal", "wrf"):
        shutil.copytree(root/name, work/name, ignore=shutil.ignore_patterns(
            "WRF.bin", "WRF.BIN", "*.cue", "*.CUE", "DOSBOX", "IMPLEMENTATION_LOG"))
    if any(p.suffix.lower() == ".cue" or p.name.lower() == "wrf.bin" for p in work.rglob("*")):
        raise ValueError("Disc BIN/CUE present in test tree")
    cfg = work / CONFIG.name
    content = cfg.read_text()
    if re.search(r"^\s*(?:img)?mount\s+d\b", content, re.I | re.M):
        raise ValueError("Public config still mounts a CD drive")
    config, count = re.subn(r"(?im)^\s*rally\.exe\s*$", ENTER_DRIVE + "\nrally.exe", content)
    if count != 1:
        raise ValueError("Could not attach keystrokes before RALLY.EXE")
    cfg.write_text(config)


@contextmanager
def watch_assets(work, markers):
    """Record real IN_OPEN events, including files opened and closed in one frame."""
    libc = ctypes.CDLL(None, use_errno=True)
    fd = libc.inotify_init1(os.O_NONBLOCK | os.O_CLOEXEC)
    if fd < 0:
        raise OSError(ctypes.get_errno(), "inotify_init1")
    try:
        names = {}
        for name in markers:
            wd = libc.inotify_add_watch(fd, os.fsencode(work/name), 0x20)
            if wd < 0:
                raise OSError(ctypes.get_errno(), name)
            names[wd] = name

        def pending():
            try:
                data = os.read(fd, 64*1024)
            except BlockingIOError:
                return []
            # Watches are on individual files, so len is normally zero.
            found = []
            i = 0
            while i < len(data):
                wd, mask, _, length = struct.unpack_from("iIII", data, i)
                if mask & 0x20 and wd in names:
                    found.append(names[wd])
                i += 16 + length
            return found
        yield pending
    finally:
        os.close(fd)


def record(work, seconds=22, timeout=140, markers=MARKERS):
    dosbox, = (work / "runtime").glob("dosbox-staging-*/dosbox")
    command = [dosbox, "--noprimaryconf", "--nolocalconf",
               "--working-dir", work / "WorldRal", "--conf", work / CONFIG.name]
    raw = work/"sdl.f32le"
    env = dict(os.environ, SDL_AUDIODRIVER="disk", SDL_VIDEODRIVER="offscreen",
               SDL_DISKAUDIOFILE=str(raw))
    seen = {}
    with watch_assets(work, markers) as pending, (work/"dosbox.log").open("w") as log:
        proc = subprocess.Popen(command, cwd=work, env=env, stdout=log, stderr=log)
        try:
            deadline = time.monotonic() + timeout
            while proc.poll() is None and time.monotonic() < deadline:
                nframes = raw.stat().st_size // 8 if raw.exists() else 0
                for name in pending():
                    if name not in seen:
                        seen[name] = nframes
                        print(f"{work.name}: {name} opened at SDL frame {nframes}", flush=True)
                if len(seen) == len(markers) and nframes >= max(seen.values()) + seconds*RATE:
                    break
                time.sleep(.035)
            else:
                raise RuntimeError(f"Race capture incomplete: {seen}\n" +
                                   (work/"dosbox.log").read_text(errors="replace")[-1500:])
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
    if "48000 Hz" not in (work/"dosbox.log").read_text():
        raise ValueError("Unexpected audio sample rate")
    return seen


def blank_music(work):
    path = work/"wrf/MUSIC/TRACK05.WAV"
    with path.open("r+b") as f:
        header = f.read(44)
        if header[:4] != b"RIFF" or header[36:40] != b"data":
            raise ValueError("Expected rip's canonical WAV")
        size = path.stat().st_size
        f.truncate(44)
        f.truncate(size)  # sparse, signed PCM zero represents silence.


def mono_3khz(stereo, rate):
    """Box-average real frames; returns one analysis sample per 1/3000 second."""
    mono = stereo.mean(axis=1, dtype="f8")
    ends = np.arange(len(mono)*3000//rate + 1, dtype="i8") * rate // 3000
    return np.diff(np.r_[0, mono.cumsum()][ends]) / np.diff(ends)


def read_capture(work, seen):
    raw = np.memmap(work/"sdl.f32le", dtype="<f4", mode="r").reshape(-1, 2)
    start = max(seen.values())
    return raw, start, mono_3khz(raw[start:start + 21*RATE], RATE)


def _asset_file(root, relative):
    candidate = root / "assets" / relative
    return candidate if candidate.is_file() else root / "wrf" / relative


def wave_reference(root, seconds=35):
    ogg = root / "assets/MUSIC/TRACK05.ogg"
    if ogg.is_file():
        from audio_convert import decode_ogg_pcm16
        channels, sample_rate, raw = decode_ogg_pcm16(ogg, max_frames=seconds * 44100)
        if (channels, sample_rate) != (2, 44100):
            raise ValueError(f"Expected 44.1 kHz stereo Ogg Vorbis audio in {ogg}")
        pcm = np.frombuffer(raw, dtype="<i2").reshape(-1, 2)
        return mono_3khz(pcm, 44100) / 32768
    with wave.open(str(_asset_file(root, "MUSIC/TRACK05.WAV")), "rb") as f:
        pcm = np.frombuffer(f.readframes(seconds * 44100), dtype="<i2").reshape(-1, 2)
    return mono_3khz(pcm, 44100) / 32768


def engine_sample(root):
    wav = root / "assets/SFX/engine.wav"
    if wav.is_file():
        with wave.open(str(wav), "rb") as f:
            if (f.getnchannels(), f.getsampwidth()) != (1, 1):
                raise ValueError(f"Expected 8-bit mono WAV in {wav}")
            return np.frombuffer(f.readframes(f.getnframes()), dtype="u1").astype("f8") - 128.0
    bank = _asset_file(root, "SPL/ENGLAND.MOD").read_bytes()
    headers = bank[20:950]
    header = headers[30:60]
    if bank[1080:1084] != b"M.K." or header[:22].strip(b"\0 ") != b"Engine":
        raise ValueError("Unexpected sample bank")
    pattern_bytes = 1024 * (1 + max(bank[952:952 + bank[950]]))
    first_size = int.from_bytes(headers[22:24], "big")*2
    size = int.from_bytes(header[22:24], "big")*2
    start = 1084 + pattern_bytes + first_size
    return np.frombuffer(bank[start:start+size], dtype="i1").astype("f8")


class TemplateSearch:
    """Normalized cross-correlation of a waveform against all equal-length windows."""
    def __init__(self, signal, length):
        self.n = length
        self.end = len(signal)
        self.size = 1 << (len(signal) + length - 1).bit_length()
        self.fft = np.fft.rfft(signal, self.size)
        summed = np.r_[0., signal.cumsum()]
        squares = np.r_[0., (signal*signal).cumsum()]
        energy = squares[length:] - squares[:-length]
        energy -= (summed[length:] - summed[:-length])**2 / length
        self.scale = np.sqrt(np.maximum(energy, 1e-12))

    def scores(self, pattern):
        pattern = pattern - pattern.mean()
        out = np.fft.irfft(self.fft*np.fft.rfft(pattern[::-1], self.size), self.size)
        return out[self.n-1:self.end] / (np.linalg.norm(pattern)*self.scale)


def align_music(mix, reference):
    # Locate independent ~200ms excerpts. A real identification requires votes
    # for the same track timeline, not one isolated match to a musical beat.
    length = 900
    matches = []
    for t in range(2400, len(mix)-length, 750):
        # TRACK05 was opened at race entry; restrict the search to a 2 s band.
        # This removes false global peaks on repeated beats elsewhere in the song.
        lo, hi = max(0, t-5100), min(len(reference), t+900+length)
        matcher = TemplateSearch(reference[lo:hi], length)
        pattern = mix[t:t+length]
        if np.linalg.norm(pattern) < .01:
            continue
        scores = matcher.scores(pattern)
        peak = int(np.argmax(scores))
        matches.append((t, peak+lo, float(scores[peak])))
    arr = np.asarray(matches)
    if len(arr) < 10:
        raise ValueError("Insufficient race audio")
    anchors = arr[arr[:, 2] > .27]
    # Require a majority consensus among separated windows (actual audio clocks
    # and SDL capture buffering introduce small local steps in the offsets).
    best = []
    for i, (ta, ra, _) in enumerate(anchors):
        for tb, rb, _ in anchors[i+1:]:
            if tb-ta < 6000:
                continue
            rate = (rb-ra)/(tb-ta)
            if not .97 < rate < 1.03:
                continue
            same = anchors[abs(anchors[:, 1] - (ra + (anchors[:, 0]-ta)*rate)) < 65]
            if len(same) > len(best):
                best = same
    if len(best) < 10 or np.ptp(best[:, 0]) < 6*3000:
        raise ValueError(f"TRACK05 timeline not established ({len(best)} aligned windows)")
    return best


def fit_sources(mix, ref, anchors):
    # Use only the mutually consistent music windows to isolate effects. Short
    # hardware filter fit on every third sample; the others remain held out.
    residual = np.zeros(len(mix))
    music = np.zeros(len(mix))
    for t, r, _ in sorted(anchors, key=lambda row: row[2]):
        t, r = int(t), int(r)
        if r < 8 or r+908 > len(ref):
            continue
        design = np.lib.stride_tricks.sliding_window_view(ref[r-8:r+908], 17)
        window = mix[t:t+900]
        coeff, *_ = np.linalg.lstsq(design[::3], window[::3], rcond=.03)
        predicted = design @ coeff
        music[t:t+900] = predicted
        residual[t:t+900] = window - predicted
    return residual, music


def find_engine(residual, bank, music=None, mixture=None):
    length = 220
    matcher = TemplateSearch(residual, length)
    sequence = np.arange(len(bank))
    # The original CD/SB control exhibits pitch near 8–14 kHz while starting
    # and accelerating. Search independent portions of the named Engine sample.
    pitches = np.geomspace(7600, 18000, 60)
    best = None
    for first in (600, 1800, 5200, 9000):
        for hz in pitches:
            template = np.interp(first + np.arange(length)*hz/3000, sequence, bank)
            cc = matcher.scores(template)
            for at in np.argpartition(cc, -3)[-3:]:
                at = int(at)
                region = slice(at, at + length)
                if music is not None:
                    if np.sqrt(np.mean(music[region]**2)) < .002:
                        continue
                    # Require the simultaneously observed clip to contain
                    # measurable contributions from each independently known source.
                    engine_level = np.std(residual[region]) * cc[at]
                    mix_level = np.std(mixture[region])
                    if min(engine_level, np.std(music[region])) < .08*mix_level:
                        continue
                candidate = (float(cc[at]), at, first, float(hz))
                if best is None or candidate[0] > best[0]:
                    best = candidate
    if best is None or best[0] < .77:
        raise ValueError(f"No independent engine waveform match: {best}")
    return best


def sha256(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def inspect_mix(work, seen, output):
    raw, start, mix = read_capture(work, seen)
    reference = wave_reference(work)
    anchors = align_music(mix, reference)
    residual, music = fit_sources(mix, reference, anchors)
    score, pos, first, pitch = find_engine(residual, engine_sample(work), music, mix)
    region = slice(pos, pos+220)
    engine_rms = np.std(residual[region])*score
    clip_begin = max(0, start + pos*16 - 4*RATE)
    clip_end = min(len(raw), clip_begin + 10*RATE)
    clip = np.clip(raw[clip_begin:clip_end], -1, 1)
    with wave.open(str(output), "wb") as f:
        f.setparams((2, 2, RATE, 0, "NONE", ""))
        f.writeframes(np.rint(clip*32767).astype("<i2").tobytes())
    return {
        "race_asset_open_sdl_frames": seen,
        "compared_seconds_after_race_open": len(mix)/3000,
        "track05_matching_windows": len(anchors),
        "track05_match_span_seconds": float(np.ptp(anchors[:,0])/3000),
        "track05_window_ncc_median": round(float(np.median(anchors[:,2])), 4),
        "track05_window_ncc_peak": round(float(np.max(anchors[:,2])), 4),
        "engine_sample": "ENGLAND.MOD / Engine",
        "engine_sample_source_offset": first,
        "engine_pitch_hz": round(pitch, 1),
        "engine_window_ncc_after_music_subtraction": round(score, 4),
        "joint_window_seconds_after_race_open": round(pos/3000, 4),
        "joint_window_duration_ms": round(220/3, 2),
        "joint_window_fitted_music_rms": round(float(np.std(music[region])), 6),
        "joint_window_matched_engine_rms": round(float(engine_rms), 6),
        "excerpt_file": output.name,
        "joint_window_seconds_into_excerpt": round((start+pos*16-clip_begin)/RATE, 4),
        "road_exe_sha256": sha256(work/MARKERS[0]),
        "track05_sha256": sha256(work/MARKERS[-1]),
        "engine_bank_sha256": sha256(work/MARKERS[2]),
    }


def inspect_control(work, seen, reference):
    _, _, engine_only = read_capture(work, seen)
    score, *_ = find_engine(engine_only, engine_sample(work))
    # The same timeline detector must reject a silent-TRACK05 control, while
    # Engine must remain positively identifiable and the race must still load.
    try:
        align_music(engine_only, reference)
    except ValueError:
        return {"silent_track05_timeline_found": False,
                "silent_track05_engine_ncc": round(score, 4),
                "race_asset_open_sdl_frames": seen}
    raise ValueError("Silenced music control falsely identified TRACK05")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root", type=Path, default=ROOT / "game", help="prepared DOSBox game to copy")
    p.add_argument("--output", type=Path, default=ROOT / "IMPLEMENTATION_LOG/logs", help="results directory")
    args = p.parse_args()
    root = args.root.resolve()
    args.output.mkdir(parents=True, exist_ok=True)
    # Independent copies prevent in-place modification of shared WAVs which
    # can be hard-linked from an implementation staging directory.
    with TemporaryDirectory(prefix="wrf-verify-") as tmp:
        work = Path(tmp)
        prepare(root, work)
        reference = wave_reference(work)
        seen = record(work)
        proof = inspect_mix(work, seen, work/"no-cd-race.wav")
        with TemporaryDirectory(prefix="wrf-verify-control-") as other:
            control = Path(other)
            prepare(root, control)
            blank_music(control)
            proof["control"] = inspect_control(control, record(control), reference)
        shutil.copy2(work/"no-cd-race.wav", args.output/"no-cd-race.wav")
        text = json.dumps(proof, indent=2)
        (args.output/"no-cd-race.json").write_text(text+"\n")
        print(text)


if __name__ == "__main__":
    main()
