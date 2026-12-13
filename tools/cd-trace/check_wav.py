#!/usr/bin/env python3
"""Compare the ripped WAV with a DOSBox CD audio capture of the same passage."""
from array import array
import csv
import math
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import wave

ROOT = Path(__file__).resolve().parents[2]
MUSIC = ROOT / "game/wrf/MUSIC"


def correlation(a, b):
    energy = sum(x*x for x in a) * sum(x*x for x in b)
    return sum(x*y for x,y in zip(a,b)) / math.sqrt(energy) if energy else 0


def verify(path):
    samples = array("f")
    samples.frombytes(path.read_bytes())
    if sys.byteorder != "little":
        samples.byteswap()
    with wave.open(str(MUSIC / "TRACK02.WAV"), "rb") as wav:
        wav.setpos(10*44100 + 22050)
        pcm = array("h")
        pcm.frombytes(wav.readframes(11025))
    if sys.byteorder != "little":
        pcm.byteswap()
    step = 67
    lref, rref = pcm[::2*step], pcm[1::2*step]
    offsets = [2 * round(i*step*48000/44100) for i in range(len(lref))]
    left, right = samples[::2], samples[1::2]
    def mono_score(at):
        return correlation(lref, [left[at + k//2] for k in offsets])
    limit = len(left) - offsets[-1]//2
    best = max(range(0, limit, 8), key=mono_score)
    best = max(range(max(0,best-8), min(limit,best+9)), key=mono_score)
    lout = [left[best+k//2] for k in offsets]
    rout = [right[best+k//2] for k in offsets]
    normal = (correlation(lref,lout), correlation(rref,rout))
    stereo = correlation([a-b for a,b in zip(lref,rref)], [a-b for a,b in zip(lout,rout)])
    swapped = array("h", lref)
    swapped.byteswap()
    wrong_endian = correlation(swapped,lout)
    print(f"TRACK02 CD vs WAV: L={normal[0]:.4f}, R={normal[1]:.4f}, "
          f"L-R={stereo:.4f}, swapped-byte control={wrong_endian:.4f}")
    if min(normal) < .93 or stereo < .85 or wrong_endian > .45:
        raise ValueError("Channel order or sample format not confirmed")


def main():
    with (MUSIC / "TRACKS.CSV").open() as f:
        track, *_ = csv.DictReader(f)
    if track["file"] != "TRACK02.WAV":
        raise ValueError("Unexpected disc manifest")
    start = int(track["index1_sector"]) + 750
    exe, = (ROOT / "game/runtime").glob("dosbox-staging-*/dosbox")
    with TemporaryDirectory(prefix="wrf-cd-wav-") as tmp:
        work = Path(tmp)
        subprocess.run(["as", "--32", "--defsym", f"START_LBA={start}", "-o", work/"sample.o",
                        Path(__file__).with_name("cd_sample.s")], check=True)
        subprocess.run(["ld", "-m", "elf_i386", "--build-id=none", "-Ttext=0x100", "--oformat=binary",
                        "-o", work/"SAMPLE.COM", work/"sample.o"], check=True)
        capture = work/"audio.raw"
        env = dict(os.environ, SDL_AUDIODRIVER="disk", SDL_DISKAUDIOFILE=str(capture))
        subprocess.run([exe, "--noprimaryconf", "--nolocalconf", "--set", "mididevice=none",
                        "-c", "mount c .", "-c", f'mount d "{ROOT / "game/WorldRal/WRF.cue"}"',
                        "-c", "c:", "-c", "sample.com", "-c", "exit"], env=env, cwd=work,
                       timeout=20, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, check=True)
        verify(capture)


if __name__ == "__main__":
    main()
