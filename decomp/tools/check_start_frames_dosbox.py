#!/usr/bin/env python3
"""Compare indexed frames and DAC data produced by real START code at equal game ticks."""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import struct
import sys

from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
from build_rally import build
from build_road_surface import append_payload
from check_road_finish_dosbox import assemble
from check_road_le_c_call import branch
from check_road_le_checkpoints import patch_road
from check_start_dosbox import SOURCE, START, run_case
from le_image import load_le

TAIL = 0x4fe70
SIZE = 16 + 768 + 2*64000


def sample(path, root, dosbox, work, rolling):
    work.mkdir()
    binary = path.read_bytes()
    layout = load_le(binary)
    before = layout.image[TAIL:TAIL+5]
    if before[0] != 0xe9:
        raise ValueError("Expected the START jump after WAV poll")
    target = TAIL + 5 + int.from_bytes(before[1:], "little", signed=True)
    pos = layout.file_backed_bytes
    raw, symbols = assemble("start_frames_probe.S", "observe", work, pos, {"run_frame": target})
    image, _ = patch_road(binary, layout, [(layout.data_file_offset+TAIL, before.hex(),
                                          branch(b"\xe9", TAIL, pos+symbols["observe_frame"]))])
    patched, _ = append_payload(image, raw)
    result = run_case(work / "run", dosbox, root, patched, rolling)
    result.update(exe_sha256=sha256(binary).hexdigest(), dispatch=hex(target))
    return result, (work / "run/FRAMES.BIN").read_bytes()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "candidate", "dosbox", "output"):
        parser.add_argument(name, type=Path)
    a = parser.parse_args()
    game, candidate, dosbox, out = (p.resolve() for p in (a.game, a.candidate, a.dosbox, a.output))
    out.mkdir(parents=True)
    fixture = out / "rolling.c"
    fixture.write_text(SOURCE)
    rolling, _ = build([fixture])
    with ThreadPoolExecutor(2) as pool:
        jobs = [pool.submit(sample, exe, game, dosbox, out/name, rolling)
                for exe, name in ((game/START, "reference"), (candidate, "candidate"))]
        (ref, left), (new, right) = [job.result() for job in jobs]
    if not len(left) or len(left) % SIZE or len(left) != len(right):
        raise ValueError(f"Invalid capture sizes {len(left)}, {len(right)}")
    rows = []
    for i in range(0, len(left), SIZE):
        src, dst = left[i:i+SIZE], right[i:i+SIZE]
        n, selected, fade, shade, done = struct.unpack_from("<3I2B", src)
        for name, lo, hi in (("state", 0, 16), ("dac", 16, 784), ("vga", 784, 64784),
                              ("back-buffer", 64784, SIZE)):
            if src[lo:hi] != dst[lo:hi]:
                d = next(j for j in range(lo, hi) if src[j] != dst[j])
                raise ValueError(f"Frame {n} differs in {name} at {d-lo}: {src[d]} vs {dst[d]}")
        rows.append(dict(frame=n, selected=selected, fade=fade, shade=shade, done=done,
                         sha256=sha256(dst).hexdigest()))
        if n == 21:
            pic = Image.frombytes("P", (320,200), dst[784:64784])
            pic.putpalette(bytes((v << 2) | (v >> 4) for v in dst[16:784]))
            pic.convert("RGB").save(out / "menu.png")
    if {r["selected"] for r in rows} != set(range(4)) or {r["fade"] for r in rows} != {0,1,2} or rows[-1]["done"] != 1:
        raise ValueError("Missing a menu selection, fade or final handoff")
    report = dict(reference=ref, candidate=new, count=len(rows), frame_bytes=SIZE, frames=rows)
    (out / "frames.json").write_text(json.dumps(report, indent=2)+"\n")
    print(f"PASS {len(rows)} identical START frames, all four rows and both fades")


if __name__ == "__main__":
    main()
