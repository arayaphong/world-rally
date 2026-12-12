#!/usr/bin/env python3
"""Call the DOS MOD decoders and SB mix engines with identical synthetic voices."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import struct
import subprocess

from build_rally import CC_FLAGS, SOURCE
from build_road_keyboard import link_payload
from build_road_surface import append_payload
from build_start import REFERENCE_SHA256
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road, TESTS
from le_image import load_le


def run(binary, dosbox, work):
    work.mkdir()
    le = load_le(binary)
    code, abi = work/"probe.o", work/"abi.o"
    subprocess.run(["gcc", "-m32", *CC_FLAGS[1:], "-I", SOURCE, "-c", TESTS/"start_sound_probe.c", "-o", code], check=True)
    subprocess.run(["as", "--32", "-o", abi, TESTS/"start_sound_probe.S"], check=True)
    pos = le.file_backed_bytes
    raw, syms = link_payload(work, [abi, code], pos, "observe_sound",
                             dict(song_entry=0x3fc55, bank_entry=0x3fd76, mixer_entry=0x40e08))
    site = 0x708
    patched, _ = patch_road(binary, le, [(le.data_file_offset+site, "e96c280200",
                                          branch(b"\xe9", site, syms["observe_sound"]))])
    program, _ = append_payload(patched, raw)
    (work/"PROBE.EXE").write_bytes(program)
    with (work/"host.log").open("w") as log:
        subprocess.run([dosbox,"--noprimaryconf","--nolocalconf","--set","cpu_cycles=30000","-c",
                        "mount c .","-c","c:","-c","probe","-c","exit"], cwd=work, stdout=log, stderr=log,
                       env=dict(os.environ,SDL_VIDEODRIVER="offscreen",SDL_AUDIODRIVER="dummy"),
                       timeout=35, check=True)
    return (work/"RESULT.BIN").read_bytes()


def main():
    p=argparse.ArgumentParser(description=__doc__)
    for k in ("reference","candidate","dosbox","output"):
        p.add_argument(k,type=Path)
    a=p.parse_args()
    ref=a.reference.read_bytes()
    if sha256(ref).hexdigest()!=REFERENCE_SHA256:
        raise ValueError("Expected prepared START.EXE")
    candidate=a.candidate.read_bytes()
    out=a.output.resolve()
    out.mkdir(parents=True)
    with ThreadPoolExecutor(2) as pool:
        jobs=[pool.submit(run,b,a.dosbox.resolve(),out/name) for b,name in
              ((ref,"reference"),(candidate,"candidate"))]
        left,right=[job.result() for job in jobs]
    header=2*(1+31*6)*4+8+128+3*4+8
    if len(left)!=len(right) or len(left)!=header+16*224+2*(1+2+4+8)*2*16:
        raise ValueError(f"Unexpected snapshot lengths {len(left)}, {len(right)}")
    if left!=right:
        off=next(i for i,(x,y) in enumerate(zip(left,right)) if x!=y)
        raise ValueError(f"First module/mixer difference at byte {off}: {left[off]} vs {right[off]}")
    if struct.unpack_from("<i",left)[0]!=62 or struct.unpack_from("<ii",left,header-8)!=(-1,-1):
        raise ValueError("DOS module fixture missed valid or invalid return")
    report=dict(reference_sha256=REFERENCE_SHA256,candidate_sha256=sha256(candidate).hexdigest(),
                decoder_slots=62,invalid_signatures=2,pcm_cases=16,channels=[1,2,4,8],
                samples_per_case=48,snapshot_bytes=len(left),snapshot_sha256=sha256(left).hexdigest())
    (out/"sound.json").write_text(json.dumps(report,indent=2)+"\n")
    print("PASS MOD headers, loops and finetunes for 62 instruments, 16 paired SB PCM blocks")


if __name__=="__main__":
    main()
