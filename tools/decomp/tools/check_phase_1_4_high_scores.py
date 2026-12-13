#!/usr/bin/env python3
"""Verify the assembled High Scores route, VGA, score data and music in DOSBox."""

import argparse
from array import array
from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys

from PIL import Image

from capture_phase_1_4 import (
    RGB_BYTES, ROUTES, SCORE_MUSIC, capture, checked_inputs, extract_media, frame_report,
    game_paths, read_handoff, rebuilt_rally_observer, recorded_route, trace_matches, write_json,
)
from check_boink_dosbox_handoff import RALLY, digest
from check_boink_dosbox_timeline import AUDIO_THRESHOLD, Timeline, compare_audio, ffmpeg
from check_hiscore_dosbox import (
    COPY_RECORD, DAC, HISCORE, PAGE, SCORE, guest_probe, palette_trace, read_scene_symbols,
)


ROUTE = "high-scores"


def play(assembly, role, dosbox, work, inputs, observer=None, hiscore_observer=None):
    result = capture(assembly / role, dosbox, work, ROUTE, game_paths(assembly, role), inputs, observer,
                     anchor_menu_keys=True, hiscore_observer=hiscore_observer)
    if observer:
        result["handoff"] = read_handoff(work, ROUTES[ROUTE]["scenes"])
    elif hiscore_observer is None:
        result["media"] = extract_media(work, ROUTE, result, include_opening=False)
    write_json(work / "report.json", result)
    return result


def unpack_frames(clip, first, last):
    data = ffmpeg(clip, "-map", "0:v:0", "-vf", f"select=between(n\\,{first}\\,{last})",
                  "-fps_mode", "passthrough", "-pix_fmt", "rgb24", "-f", "rawvideo", "-")
    if len(data) != (last - first + 1) * RGB_BYTES:
        raise ValueError(f"{clip}: incomplete High Scores frame interval")
    return [data[i:i + RGB_BYTES] for i in range(0, len(data), RGB_BYTES)]


def pcm_timeline(clip, rate, first_frame, visible, dark, track_at, returned_at):
    sample_rate = 48000
    start_at = float(first_frame / rate)
    pcm = array("h", ffmpeg(clip, "-ss", f"{start_at:.9f}", "-t", f"{returned_at + .85 - start_at:.6f}",
                            "-map", "0:a:0", "-ac", "2", "-ar", str(sample_rate), "-f", "s16le", "-"))
    if sys.byteorder != "little":
        pcm.byteswap()
    start = round((track_at - .08 - start_at) * sample_rate)
    active = [i for i, (a, b) in enumerate(zip(pcm[::2], pcm[1::2]))
              if i >= start and max(abs(a), abs(b)) > AUDIO_THRESHOLD]
    if not active or len(pcm) % 2:
        raise ValueError(f"{clip}: no complete stereo score signal")
    # A menu-confirmation transient may occur before the score track. Use the
    # longest early quiet gap to measure the following sustained PCM separately.
    gaps = [(b - a, b) for a, b in zip(active, active[1:])
            if b - a > .15 * sample_rate and b - start < sample_rate]
    first_sample = max(gaps)[1] if gaps else active[0]
    last_sample = active[-1]
    mono = [(left + right) * .5 for left, right in zip(pcm[::2], pcm[1::2])]
    return Timeline(rate, visible - first_frame, visible - first_frame, dark - first_frame,
                    [], [], sample_rate, first_sample, last_sample,
                    sha256(pcm[2 * first_sample:2 * (last_sample + 1)].tobytes()).hexdigest(), mono)


def release_checks(work, report, fixture):
    media = report["media"]
    clip = work / media["avi"]
    if digest(clip) != media["avi_sha256"]:
        raise ValueError(f"{clip}: capture differs from the saved report")
    if (media["audio"]["channels"], media["audio"]["rate_hz"]) != (2, 48000):
        raise ValueError(f"{clip}: expected stereo PCM at 48 kHz")
    rate = Fraction(media["video_rate"])
    opened = report["capture_files"][media["avi"]]
    reads = report["reads_seconds_after_launch"]
    track_at, returned_at = reads[SCORE_MUSIC] - opened, report["returned_to_menu_seconds"] - opened
    escape, down, up = [row["seconds_after_launch"] for row in report["host_keys"] if row["pressed"]][-3:]
    pressed_keys = [row["key"] for row in report["host_keys"] if row["pressed"]]
    if pressed_keys not in (["Escape", "Down", "Up"], ["Return", "Down", "Down", "Return", "Escape", "Down", "Up"]):
        raise ValueError(f"{work}: unexpected input sequence {pressed_keys}")

    first_frame = round((track_at - .65) * rate)
    last_frame = round((up - opened + .40) * rate)
    frames = unpack_frames(clip, first_frame, last_frame)
    scores = {}
    for i in range(round((track_at + 1.4) * rate), round((escape - opened - .3) * rate)):
        scores.setdefault(sha256(frames[i - first_frame]).hexdigest(), i)
    black = bytes(RGB_BYTES)
    visible = next((i for i in range(round((track_at - .08) * rate), round((track_at + 1) * rate))
                    if frames[i - first_frame - 1] == black and frames[i - first_frame] != black), None)
    dark = next((i for i in range(round((escape - opened - .15) * rate), round((returned_at + .22) * rate))
                 if frames[i - first_frame] == black), None)
    if visible is None or dark is None:
        raise ValueError(f"{clip}: missing High Scores fade-in or fade-out landmark")
    menu_frames = {}
    for name, at in (("before-down", down - .35), ("after-down", down + .35), ("after-up", up + .33)):
        index = round((at - opened) * rate)
        raw = frames[index - first_frame]
        path = work / f"{name}.png"
        Image.frombytes("RGB", (320, 200), raw).save(path)
        menu_frames[name] = frame_report(path, index)
    score = work / SCORE
    metrics = {"avi_sha256": media["avi_sha256"], "clock_hz": str(rate),
               "score_file_bytes": score.stat().st_size, "score_file_sha256": digest(score),
               "score_file_read_and_unchanged": SCORE in reads and score.read_bytes() == fixture,
               "track16_sha256": digest(work / SCORE_MUSIC), "menu_frames": menu_frames,
               "first_score_visible_frame": visible, "first_black_before_start": dark,
               "scene_order": report["scene_order"], "memory_diagnostics": report["memory_diagnostics"]}
    return metrics, scores, frames, first_frame, pcm_timeline(clip, rate, first_frame, visible, dark, track_at, returned_at)


def vga_checks(work, fixture, published, report):
    loaded = (work / "LOAD.IN").read_bytes()
    composed = (work / "SCORE.IN").read_bytes()
    span = int.from_bytes((work / "LOAD.OUT").read_bytes(), "little")
    pages = (work / "PAGES.OUT").read_bytes()
    page = (work / "PAGE0.VGA").read_bytes()
    escape = (work / "PAGE6.VGA").read_bytes()
    copy = COPY_RECORD.unpack((work / "COPY0.OUT").read_bytes())
    shared_in = (work / "SHARED.IN").read_bytes()
    shared_out = (work / "SHARED.OUT").read_bytes()
    if len(pages) != 4 * PAGE or len(page) != DAC + PAGE or len(escape) != DAC + PAGE:
        raise ValueError(f"{work}: incomplete VGA or composed pages")
    return {"hiscore_probe_sha256": report["hiscore_in_guest"],
            "score_in_expected": span == len(fixture) and loaded == composed == fixture,
            "score_arena_bytes": span, "score_loaded_sha256": sha256(loaded).hexdigest(),
            "score_composed_sha256": sha256(composed).hexdigest(),
            "pages_sha256": [sha256(pages[i:i + PAGE]).hexdigest() for i in range(0, len(pages), PAGE)],
            "guest_frame": copy[0], "vga_copy_matches": copy[0] == 40 and copy[2:] == (1, 1),
            "frame40_index_sha256": sha256(page[DAC:]).hexdigest(), "frame40_dac_sha256": sha256(page[:DAC]).hexdigest(),
            "escape_index_sha256": sha256(escape[DAC:]).hexdigest(), "escape_dac_sha256": sha256(escape[:DAC]).hexdigest(),
            "palette_trace": palette_trace(work / "PALTRACE.OUT"),
            "preserves_shared_state": len(shared_in) == 219 and shared_in == shared_out == published,
            "memory_diagnostics": report["memory_diagnostics"]}


def compare(baseline, output, roles, runs, audio_result):
    original = recorded_route(baseline, ROUTE, "release", "media")
    original_report = json.loads((original / "report.json").read_text())
    reference_trace = recorded_route(baseline, ROUTE, "observed", "handoff")
    reference_handoff = json.loads((reference_trace / "report.json").read_text())["handoff"]
    trace = trace_matches(reference_handoff, runs["observed"]["handoff"])
    fixture = (baseline / "inputs" / Path(SCORE).name).read_bytes()
    state = bytes.fromhex(reference_handoff[-3]["state_hex"])
    vga = {name: vga_checks(roles[name], fixture, state, runs[name])
           for name in ("reference-vga", "candidate-vga")}

    release = {"published": release_checks(original, original_report, fixture)}
    for name in ("reference-repeat", "candidate"):
        release[name] = release_checks(roles[name], runs[name], fixture)
    reference, ready, _, _, base_pcm = release["published"]
    reference_rgb = original_report["media"]["checkpoints"]["high-scores"]["rgb_sha256"]
    for name, (metrics, scenes, frames, offset, timeline) in release.items():
        same = ready.keys() & scenes.keys()
        metrics["shared_table_rgb_frames"] = len(same)
        metrics["published_table_rgb_frame"] = scenes.get(reference_rgb)
        if name == "published":
            continue
        metrics["audio_vs_published"] = compare_audio(base_pcm, timeline)
        metrics["menu_matches"] = all(row["rgb_sha256"] == reference["menu_frames"][label]["rgb_sha256"]
                                     for label, row in metrics["menu_frames"].items())
        if name == "candidate" and same:
            target = original_report["media"]["checkpoints"]["high-scores"]["frame_index"]
            chosen = reference_rgb if reference_rgb in same else min(same, key=lambda key: abs(ready[key] - target))
            index = scenes[chosen]
            path = output / "candidate-high-scores.png"
            Image.frombytes("RGB", (320, 200), frames[index - offset]).save(path)
            metrics["table_checkpoint"] = frame_report(path, index)

    reference_vga, candidate_vga = (vga[name] for name in ("reference-vga", "candidate-vga"))
    vga_fields = ("pages_sha256", "frame40_index_sha256", "frame40_dac_sha256", "escape_dac_sha256", "palette_trace")
    before, highlight, restored = (reference["menu_frames"][name]["rgb_sha256"]
                                   for name in ("before-down", "after-down", "after-up"))
    checks = {
        "release_scene_order": all(tuple(run["scene_order"]) == ROUTES[ROUTE]["scenes"] for run in runs.values()),
        "handoffs": not any(row["differences"] for row in trace),
        "scores_loaded": all(row["score_in_expected"] for row in vga.values()),
        "vga_and_dac": all(reference_vga[key] == candidate_vga[key] for key in vga_fields)
                        and all(row["vga_copy_matches"] for row in vga.values()),
        "probe_preserves_state": all(row["preserves_shared_state"] for row in vga.values()),
        "live_score_and_wav_assets": all(metrics["score_file_read_and_unchanged"]
                                         and metrics["track16_sha256"] == reference["track16_sha256"]
                                         for metrics, *_ in release.values()),
        "live_table_frame": all(release[name][0]["shared_table_rgb_frames"] for name in ("reference-repeat", "candidate")),
        "menu_navigation": before == restored and before != highlight
                           and all(release[name][0]["menu_matches"] for name in ("reference-repeat", "candidate")),
        "live_score_audio": all(release[name][0]["audio_vs_published"]["signal_present_in_both"]
                                for name in ("reference-repeat", "candidate")),
        "focused_music_parity": audio_result == 0,
        "memory_diagnostics": not any(run["memory_diagnostics"] for run in runs.values()),
    }
    result = {"checks": checks, "handoffs": trace, "vga": vga,
              "release": {name: data[0] for name, data in release.items()},
              "focused_audio": "audio-detail/report.json", "focused_audio_exit": audio_result}
    write_json(output / "comparison.json", result)
    return checks


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("assembly", "reference_run", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    assembly, baseline, dosbox, output = map(Path.resolve, (args.assembly, args.reference_run, args.dosbox, args.output))
    inputs = checked_inputs(baseline, ROUTE, dosbox)
    score_metadata = assembly / "build/first/hiscore/HISCORE.EXE"
    if score_metadata.read_bytes() != (assembly / "candidate" / HISCORE).read_bytes():
        raise ValueError("HISCORE build metadata must match the executable in the candidate root")
    output.mkdir(parents=True)
    rally = rebuilt_rally_observer(assembly / "candidate" / RALLY, output / "observer")
    roles, runs = {}, {}
    for label, role, observer in (("candidate", "candidate", None), ("reference-repeat", "reference", None),
                                  ("observed", "candidate", rally), ("reference-vga", "reference", None),
                                  ("candidate-vga", "candidate", None)):
        probe = None
        if label.endswith("-vga"):
            work = output / f"{label}-probe"
            work.mkdir()
            source = (assembly / role / HISCORE).read_bytes()
            symbols = read_scene_symbols(score_metadata, source) if role == "candidate" else None
            probe = work / "HISCORE.EXE"
            probe.write_bytes(guest_probe(source, work, False, False, score_audit=True,
                                          scene_symbols=symbols, record_patches=True))
        roles[label] = output / label
        runs[label] = play(assembly, role, dosbox, roles[label], inputs, observer, probe)
        print(f"Captured {label}", flush=True)
    audio_tool = Path(__file__).with_name("check_hiscore_dosbox_audio.py")
    audio = subprocess.run([sys.executable, "-B", audio_tool, assembly / "reference", dosbox, score_metadata,
                            output / "audio-detail"], check=False)
    checks = compare(baseline, output, roles, runs, audio.returncode)
    if not all(checks.values()):
        raise SystemExit(f"High Scores comparison differs; see {output / 'comparison.json'}")
    print(f"PASS assembled High Scores: {output / 'comparison.json'}")


if __name__ == "__main__":
    main()
