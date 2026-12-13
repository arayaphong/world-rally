#!/usr/bin/env python3
"""Extract WRF's verified, single-BIN mixed-mode CUE as PCM WAV tracks."""
import argparse
import csv
import hashlib
import os
from pathlib import Path
from tempfile import NamedTemporaryFile
import wave

ROOT = Path(__file__).resolve().parents[1]
IMAGE_SHA = "85318a39fd39cb89e08538c90e1ea3c5aca01ff5aec85617cc7e57630f7bde24"
CUE_SHA = "1da52f377ded60ab020c9f7a3beb6218c6b51b6c45e220e4c6513fdeff5c0d4c"


def rip(cue, image, dest, *, only=None):
    # This disc's sample byte order and the INDEX 0 placement were verified
    # for this particular image. Do not silently apply them to another disc.
    if hashlib.sha256(cue.read_bytes()).hexdigest() != CUE_SHA:
        raise ValueError("Unknown CUE layout")
    tracks = {}
    for line in cue.read_text().splitlines():
        fields = line.split()
        if fields[:1] == ["TRACK"]:
            number = int(fields[1])
            tracks[number] = dict(kind=fields[2])
        elif fields[:1] == ["INDEX"]:
            minute, second, frame = map(int, fields[2].split(":"))
            tracks[number][int(fields[1])] = (minute * 60 + second) * 75 + frame
    rows = []
    dest.mkdir(parents=True, exist_ok=True)
    with image.open("rb") as source:
        if hashlib.file_digest(source, "sha256").hexdigest() != IMAGE_SHA:
            raise ValueError("Unknown BIN image")
        eof = os.fstat(source.fileno()).st_size // 2352
        for num, track in tracks.items():
            if track["kind"] != "AUDIO" or (only is not None and num not in only):
                continue
            start = track[1]
            end = tracks[num+1][1] if num+1 in tracks else eof
            total = (end-start) * 2352
            name = f"TRACK{num:02}.WAV"
            source.seek(start * 2352)
            with NamedTemporaryFile(dir=dest, delete=False) as tmp:
                path = Path(tmp.name)
            try:
                pcm_hash = hashlib.sha256()
                with wave.open(str(path), "wb") as wav:
                    wav.setparams((2, 2, 44100, 0, "NONE", ""))
                    remaining = total
                    while remaining:
                        block = source.read(min(remaining, 1024*1024))
                        if not block:
                            raise EOFError(name)
                        wav.writeframesraw(block)
                        pcm_hash.update(block)
                        remaining -= len(block)
                with wave.open(str(path), "rb") as check:
                    if check.getparams()[:4] != (2, 2, 44100, total // 4):
                        raise ValueError(f"Invalid WAV header in {name}")
                    verify = hashlib.sha256()
                    while block := check.readframes(262144):
                        verify.update(block)
                    if verify.digest() != pcm_hash.digest():
                        raise ValueError(f"PCM mismatch in {name}")
                with path.open("rb") as completed:
                    wav_hash = hashlib.file_digest(completed, "sha256").hexdigest()
                path.replace(dest / name)
                rows.append((num, name, track.get(0, ""), start, end-start, total//4,
                             pcm_hash.hexdigest(), wav_hash))
            finally:
                path.unlink(missing_ok=True)
    return rows


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--cue", type=Path, default=ROOT / "game/WorldRal/WRF.cue")
    p.add_argument("--bin", type=Path, default=ROOT / "game/WorldRal/WRF.bin")
    p.add_argument("--output", type=Path, default=ROOT / "game/wrf/MUSIC")
    args = p.parse_args()
    rows = rip(args.cue, args.bin, args.output)
    with NamedTemporaryFile(dir=args.output, mode="w", newline="", delete=False) as manifest:
        writer = csv.writer(manifest)
        writer.writerow(("track", "file", "index0_sector", "index1_sector", "sectors",
                         "stereo_frames", "pcm_sha256", "wav_sha256"))
        writer.writerows(rows)
    Path(manifest.name).replace(args.output / "TRACKS.CSV")
    print(f"{len(rows)} WAV tracks verified in {args.output}")


if __name__ == "__main__":
    main()
