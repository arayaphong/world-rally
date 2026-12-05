#!/usr/bin/env python3
"""Trace BOINK with a synthetic looping MOD and extended effect E91."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from check_boink_audio_modes import synthetic_tune_bytes
import trace_boink_addresses as tracer

MUSIC = "SPL/COFFEE2.MOD"
CARDS = {
    "sb2": (0x20, 1, 1),
    "sbpro": (0x21, 1, 1),
    "sb16": (0x22, 5, 2),
    "sb16-dma1": (0x22, 1, 2),
    "ultrasound": (0x10, 3, 1),
}


def gravis_voices(lines):
    voices = []
    for line in lines:
        if not line.startswith("boink_gf1_voice="):
            continue
        fields = dict(field.split("=", 1) for field in line.split())
        voices.append({
            "voice": int(fields["boink_gf1_voice"]),
            "length": int(fields["end"]) - int(fields["start"]) + 1,
            "frequency": int(fields["frequency"]),
            "volume": int(fields["volume"]),
            "sample_hash": fields["sample_hash"],
        })
    return voices


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "runner", "candidate", "output"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--effects-voices", choices=(0, 2, 4, 8), default=8, type=int)
    parser.add_argument("--card", choices=CARDS, default="sbpro")
    parser.add_argument("--verify", action="store_true", help="require the measured audio invariants")
    args = parser.parse_args()
    state = bytes.fromhex(json.loads(tracer.PREVIOUS_REFERENCE.read_text())["reference"]["shared_hex"])
    game = args.game.resolve()
    runner = args.runner.resolve()
    output = args.output.resolve()
    output.mkdir()

    tune = synthetic_tune_bytes()
    card, dma, sample_bytes = CARDS[args.card]
    assets = tracer.ASSETS
    tracer.ASSETS = (*assets, MUSIC)
    with TemporaryDirectory() as temp:
        source = Path(temp)
        for name in assets:
            path = source / name
            path.parent.mkdir(parents=True, exist_ok=True)
            if name == "WorldRal/SETUP/SETUP.CFG":
                cfg = bytearray((game / name).read_bytes())
                cfg[11] = args.effects_voices
                path.write_bytes(cfg)
            else:
                path.symlink_to(game / name)
        music = source / MUSIC
        music.parent.mkdir()
        music.write_bytes(tune)
        for name, executable in (("reference", game / "WorldRal/GO/BOINK.EXE"),
                                 ("candidate", args.candidate.resolve())):
            tracer.run(source, runner, executable, state, output / name,
                       original=name == "reference", card=card, dma=dma, tracker=True, timeout=30.0)

    summary = {"fixture_sha256": sha256(tune).hexdigest(), "effects_voices": args.effects_voices, "card": args.card}
    for name in ("reference", "candidate"):
        directory = output / name
        trace = json.loads((directory / "coverage.json").read_text())
        summary[name] = {key: trace[key] for key in ("status", "guest_exit", "image_sha256",
                                                     "records", "le_unique_addresses",
                                                     "dma.u8", "final.ppm") if key in trace}
        summary[name]["messages"] = [
            line for line in (directory / "runner.log").read_text().splitlines()
            if line.startswith(("init32_r error", "Could not open file", "boink_return_mode="))
        ]
        if args.card == "ultrasound":
            summary[name]["gravis_voices"] = gravis_voices(trace["gravis_trace"])
    trace = json.loads((output / "reference" / "coverage.json").read_text())
    summary["reference"]["loop_resume"] = next(
        site for site in trace["original_sites"] if site["instruction_object_offset"] == "0x60253")
    summary["reference"]["extended_effects"] = [
        site for site in trace["additional_transfers"] if site["offset"] in {"0x59909", "0x59919"}
    ]
    if all("dma.u8" in summary[name] and "final.ppm" in summary[name]
           for name in ("reference", "candidate")):
        ref, cand = [(output / name / "dma.u8").read_bytes() for name in ("reference", "candidate")]
        common_samples = min(len(ref), len(cand)) // sample_bytes
        summary["comparison"] = {
            "common_dma_samples": common_samples,
            "different_common_dma_samples": sum(ref[i:i + sample_bytes] != cand[i:i + sample_bytes]
                                                for i in range(0, common_samples * sample_bytes, sample_bytes)),
            "candidate_end_sample_delta": (len(cand) - len(ref)) // sample_bytes,
            "final_frames_match": summary["reference"]["final.ppm"] == summary["candidate"]["final.ppm"],
        }
    if args.card == "ultrasound":
        ref, cand = (summary[name]["gravis_voices"] for name in ("reference", "candidate"))
        matching_tune = bool(ref and cand) and ref[0]["voice"] == 0 and ref[0] == cand[0]
        comparison = summary.setdefault("comparison", {})
        comparison["gravis_fixture_note_matches"] = matching_tune
        comparison["gravis_voices_match"] = bool(ref) and ref == cand
    (output / "synthetic-tracker.json").write_text(json.dumps(summary, indent=2) + "\n")
    if args.verify:
        comparison = summary.get("comparison")
        if args.card == "ultrasound":
            matches = comparison and comparison["gravis_voices_match"]
        else:
            matches = (comparison and comparison["common_dma_samples"] and comparison["final_frames_match"]
                       and not comparison["different_common_dma_samples"])
        if not matches or any(summary[name]["status"] for name in ("reference", "candidate")):
            raise SystemExit("synthetic tracker differs; see synthetic-tracker.json")


if __name__ == "__main__":
    main()
