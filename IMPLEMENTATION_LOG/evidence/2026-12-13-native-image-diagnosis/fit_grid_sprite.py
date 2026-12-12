#!/usr/bin/env python3
"""Match the parked driver's HERO0A image against the 27 poses in the original MAW asset."""

import argparse
import hashlib
import json
from pathlib import Path
import struct

import numpy as np
from PIL import Image

from compare_grid import HERE, NATIVE


def sprite_frames(raw):
    offset = 0
    for _ in range(27):
        width, height = struct.unpack_from(">HH", raw, offset)
        start = offset + 4
        yield np.frombuffer(raw, np.uint8, count=width * height, offset=start).reshape(height, width)
        offset = start + width * height
    if offset != len(raw):
        raise ValueError("unexpected HERO0A.MAW length")


def color_codes(rgb):
    r, g, b = (rgb.astype(np.uint32) >> 2).T
    return (r << 12) | (g << 6) | b


def best_fit(target, source, palette):
    # MAW pixels with index zero are transparent. The target contains the car and background too.
    # Try small size adjustments around the source and integer origins around the driver's on-screen seat.
    # The DOS sampler need not use either nearest-neighbour phase tested here.
    h, w = source.shape
    top = np.arange(122, 136)
    best = {"score": -1}
    for width in range(w - 3, w + 4):
        left = np.arange(156 - width // 2, 164 - width // 2)
        for height in range(h - 2, h + 3):
            for phase in (0., .5):
                sx = ((np.arange(width) + phase) * w / width).astype(int)
                sy = ((np.arange(height) + phase) * h / height).astype(int)
                template = source[np.ix_(sy, sx)]
                y, x = np.nonzero(template)
                colors = palette[template[y, x]]
                # Screen candidate origins on a uniform subset of pixels, then score the best four
                # locations against every opaque texel. Each final comparison is exact DAC6 equality.
                pick = np.linspace(0, len(x) - 1, 96, dtype=int)
                match = target[top[:, None, None] + y[pick], left[None, :, None] + x[pick]] == colors[pick]
                hits = match.sum(axis=2).ravel()
                for index in np.argpartition(hits, -4)[-4:]:
                    iy, ix = np.unravel_index(index, (len(top), len(left)))
                    xx, yy = int(left[ix]), int(top[iy])
                    same = int(np.sum(target[yy + y, xx + x] == colors))
                    score = same / len(x)
                    if (score, same) > (best["score"], best.get("equal", 0)):
                        best = {"score": score, "equal": same, "opaque": len(x), "width": width,
                                "height": height, "x": xx, "y": yy, "nearest_phase": phase}
    return best


def verify(input_dir):
    raw = (input_dir / "DATA/HERO0A.MAW").read_bytes()
    if hashlib.sha256(raw).hexdigest() != "6d834db71975db687ae83ee5a3bcc85fa1c101d8f2cd852b21bc455495c7298c":
        raise ValueError("unexpected HERO0A.MAW")
    palette_raw = (input_dir / "BACK/BLOX00.RAW").read_bytes()
    if hashlib.sha256(palette_raw).hexdigest() != "61af7b7f13018a8f29890377b72fdb5bbd4a7f71a059c0375cb2e2976f823c0c":
        raise ValueError("unexpected BLOX00.RAW")
    palette = color_codes(np.frombuffer(palette_raw[32:800], dtype=np.uint8).reshape(256, 3))
    result = {"asset": "wrf/DATA/HERO0A.MAW", "sha256": hashlib.sha256(raw).hexdigest()}
    for label, path in [("DOSBox", HERE / "dosbox-grid.png"), ("native", NATIVE)]:
        with Image.open(path) as im:
            target = color_codes(np.asarray(im.convert("RGB")).reshape(-1, 3)).reshape(200, 320)
        poses = [{"pose": pose, **best_fit(target, source, palette)} for pose, source in enumerate(sprite_frames(raw))]
        result[label] = sorted(poses, key=lambda pose: -pose["score"])
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("wrf", type=Path, help="game resource directory containing DATA and BACK")
    args = parser.parse_args()
    print(json.dumps(verify(args.wrf), indent=2))
