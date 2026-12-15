"""Locate TRACK05 and a simultaneous engine sample in the post-start speaker recording."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "scripts"))
from runner_race_audio import TemplateSearch, engine_sample, identify_mix, mono_3khz, np, wave_reference


def analyze(raw, game):
    samples = np.fromfile(raw, dtype="<i2")
    signal = mono_3khz(samples[:, None], 48000) / 32768
    track = wave_reference(game, seconds=110)
    result = {"sha256": hashlib.sha256(raw.read_bytes()).hexdigest(), "sample_rate": 48000,
              "seconds": len(samples)/48000, "rms": float(np.sqrt(np.mean(signal**2)))}
    # The driver begins recording after the green light. Find track time using
    # independent windows before running the existing separated-source check.
    search = TemplateSearch(track, 900)
    candidates = []
    for t in range(3000, len(signal)-900, 1500):
        window = signal[t:t+900]
        if np.std(window) < 0.002:
            continue
        scores = search.scores(window)
        pos = int(np.argmax(scores))
        if scores[pos] > 0.27:
            candidates.append(pos-t)
    if candidates:
        consensus = max(([v for v in candidates if abs(v-start) < 240] for start in candidates), key=len)
        if len(consensus) >= 3:
            start = max(0, int(np.median(consensus)))
            result["track_offset_seconds"] = start/3000
            result["offset_votes"] = len(consensus)
            try:
                mix = identify_mix(48000, signal, track[start:], engine_sample(game))
                del mix["dma_rate_hz"]
                result["source_match"] = mix
            except ValueError as error:
                result["source_check"] = str(error)
    return result


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("raw", type=Path)
    p.add_argument("game", type=Path)
    args = p.parse_args()
    print(json.dumps(analyze(args.raw, args.game), indent=2))
