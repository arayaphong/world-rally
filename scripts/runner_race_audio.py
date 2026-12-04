"""Identify the two audio sources in ROAD's captured DMA stream."""

import argparse
import json
from pathlib import Path
import wave

from verify_no_cd import (
    TemplateSearch, align_music, engine_sample, find_engine, fit_sources, mono_3khz, np, wave_reference,
)

ANALYSIS_RATE = 3000


def read_dma(path):
    with wave.open(str(path), "rb") as capture:
        rate = capture.getframerate()
        if capture.getnchannels() != 1 or capture.getsampwidth() != 1:
            raise ValueError(f"Expected unsigned 8-bit mono DMA audio in {path}")
        samples = np.frombuffer(capture.readframes(capture.getnframes()), dtype="u1")
    if rate < ANALYSIS_RATE or len(samples) < 10 * rate:
        raise ValueError(f"Expected at least ten seconds of ROAD DMA audio in {path}")
    return rate, mono_3khz(samples[:, None], rate) / 128 - 1


def identify_mix(rate, mixed, track, engine):
    anchors = align_music(mixed, track)
    residual, fitted_music = fit_sources(mixed, track, anchors)
    score, position, engine_offset, pitch = find_engine(residual, engine, fitted_music, mixed)
    joint_window = slice(position, position + 220)
    return {
        "dma_rate_hz": rate,
        "track05_matching_windows": len(anchors),
        "track05_match_span_seconds": float(np.ptp(anchors[:, 0]) / ANALYSIS_RATE),
        "track05_window_ncc_median": round(float(np.median(anchors[:, 2])), 4),
        "mixed_engine_ncc": round(score, 4),
        "joint_window_start_seconds": round(position / ANALYSIS_RATE, 4),
        "joint_window_duration_ms": round(1000 * 220 / ANALYSIS_RATE, 2),
        "joint_window_track05_rms": round(float(np.std(fitted_music[joint_window])), 6),
        "joint_window_engine_matched_rms": round(float(np.std(residual[joint_window])) * score, 6),
        "engine_sample_source_offset": engine_offset,
        "engine_pitch_hz": round(pitch, 1),
    }


def verify_mix(game_root, mixed_path):
    """Identify TRACK05 and Engine together in a single race recording."""
    rate, mixed = read_dma(mixed_path)
    track = wave_reference(game_root, seconds=max(35, len(mixed) // ANALYSIS_RATE + 2))
    return identify_mix(rate, mixed, track, engine_sample(game_root))


def verify(game_root, mixed_path, silence_path):
    """Check the original mix and confirm that Engine survives silencing TRACK05."""
    rate, mixed = read_dma(mixed_path)
    control_rate, control = read_dma(silence_path)
    if control_rate != rate:
        raise ValueError(f"DMA sample rate changed in the silent TRACK05 run: {rate} to {control_rate}")
    track = wave_reference(game_root)
    engine = engine_sample(game_root)
    report = identify_mix(rate, mixed, track, engine)
    control_score, *_ = find_engine(control, engine)
    try:
        align_music(control, track)
    except ValueError as error:
        if not str(error).startswith("TRACK05 timeline not established"):
            raise
    else:
        raise ValueError("Silent TRACK05 control still matches the original track timeline")
    report["silent_track05_engine_ncc"] = round(control_score, 4)
    return report


def verify_output(mixed_path, speaker_path):
    """Match several ordered DMA excerpts to the default device's monitor."""
    source_rate, dma = read_dma(mixed_path)
    with wave.open(str(speaker_path), "rb") as capture:
        if capture.getnchannels() != 1 or capture.getsampwidth() != 2:
            raise ValueError(f"Expected a signed 16-bit mono speaker monitor in {speaker_path}")
        monitor_rate = capture.getframerate()
        samples = np.frombuffer(capture.readframes(capture.getnframes()), dtype="<i2")
    if monitor_rate < ANALYSIS_RATE or len(samples) < monitor_rate:
        raise ValueError("Speaker monitor contains less than one second of audio")

    monitor = mono_3khz(samples[:, None], monitor_rate) / 32768
    length = 270
    matcher = TemplateSearch(monitor, length)
    louder_than_noise = matcher.scale >= 4 / 32768 * np.sqrt(length)
    # Find each short fragment independently. Host resampling preserves the waveform
    # despite added startup silence or a paused stream between matched fragments.
    matches = []
    for first in range(0, len(dma) - length + 1, ANALYSIS_RATE // 3):
        excerpt = dma[first:first+length]
        if np.std(excerpt) < .004:
            continue
        scores = matcher.scores(excerpt)
        scores[~louder_than_noise] = -1
        received = int(np.argmax(scores))
        if scores[received] >= .80:
            matches.append((first, received, float(scores[received])))

    sequences = []
    for index, match in enumerate(matches):
        previous = (sequences[i] for i in range(index) if matches[i][1] + length <= match[1])
        sequences.append(max(previous, key=len, default=[]) + [match])
    ordered = max(sequences, key=len, default=[])
    if len(ordered) < 5 or ordered[-1][0] - ordered[0][0] < 2 * ANALYSIS_RATE:
        raise ValueError(f"Speaker monitor has only {len(ordered)} ordered DMA fragment matches")

    return {
        "dma_rate_hz": source_rate,
        "monitor_rate_hz": monitor_rate,
        "monitor_matching_windows": len(ordered),
        "monitor_window_duration_ms": 1000 * length / ANALYSIS_RATE,
        "monitor_window_ncc_median": round(float(np.median([match[2] for match in ordered])), 4),
        "dma_match_span_seconds": round((ordered[-1][0] - ordered[0][0]) / ANALYSIS_RATE, 4),
        "monitor_first_match_seconds": round(ordered[0][1] / ANALYSIS_RATE, 4),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game_root", type=Path)
    parser.add_argument("mixed", type=Path)
    parser.add_argument("silent_track05", type=Path)
    parser.add_argument("--speaker", type=Path, help="optional signed PCM16 mono WAV from the default sink monitor")
    args = parser.parse_args()
    report = verify(args.game_root, args.mixed, args.silent_track05)
    if args.speaker:
        report["speaker"] = verify_output(args.mixed, args.speaker)
    print(json.dumps(report, indent=2))
