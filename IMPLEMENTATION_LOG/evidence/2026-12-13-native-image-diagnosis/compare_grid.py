#!/usr/bin/env python3
"""Compare the native Scotland grid to the DOSBox first-red-lamp capture (320 x 200)."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess

from PIL import Image

HERE = Path(__file__).resolve().parent
EVIDENCE = HERE.parent
NATIVE = EVIDENCE / "2026-12-13-native-scotland-route/ready.png"
RELEASE = EVIDENCE / "2026-12-12-modern-os-port-phase-1-closure/scotland"
ORIGINAL_RGB = "1ce099f82bbfd12baf8da42002e07c5e9b6fb2bfc67ba46efeb216a69bf0eea2"
NATIVE_RGB = "c156b94685a1ce9a5df6baeb0e853f7e8f563ea238c7b8c96e6856c39b1de565"
SIZE = (320, 200)
RGB_BYTES = 320 * 200 * 3
DAC = bytes(value >> 2 for value in range(256))
RED = [(63, 51, 47), (8, 8, 8), (8, 8, 8), (8, 8, 8)]
REGIONS = {
    "all": (0, 0, 320, 200),
    "left_facade": (0, 100, 72, 149),
    "right_facade": (220, 30, 320, 66),
    "near_left_ground": (54, 164, 96, 192),
    "player_car_area": (100, 132, 220, 193),
    "first_lamp_interior": (104, 92, 120, 108),
}
# Zero-based video frame numbers in the Phase 1 DOSBox captures.
VIDEOS = {
    "reference-repeat": {"manifest": "reference-repeat.json", "first_red": 2561, "last_red": 2642},
    "release": {"manifest": "candidate-release.json", "first_red": 2367, "last_red": 2435},
}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def read_image(path):
    with Image.open(path) as im:
        if im.size != SIZE:
            raise ValueError(f"Expected a 320 x 200 frame at {path}")
        return im.convert("RGB")


def lamp_colors(image):
    return [tuple(channel >> 2 for channel in image.getpixel((x, 100))) for x in (112, 144, 176, 208)]


def from_avi(path, name):
    metadata = VIDEOS[name]
    manifest = json.loads((RELEASE / metadata["manifest"]).read_text())
    with path.open("rb") as video:
        if hashlib.file_digest(video, "sha256").hexdigest() != manifest["media"]["avi_sha256"]:
            raise ValueError(f"{name} recording SHA-256 differs from the Phase 1 report")
    first = metadata["first_red"]
    # Capture the frame preceding the first red lamp, that first lamp and the +8 frame.
    selection = f"select=eq(n\\,{first-1})+eq(n\\,{first})+eq(n\\,{first+8})"
    raw = subprocess.check_output(["ffmpeg", "-nostdin", "-loglevel", "error", "-i", str(path),
                                   "-an", "-vf", selection, "-frames:v", "3", "-fps_mode", "passthrough",
                                   "-f", "rawvideo", "-pix_fmt", "rgb24", "pipe:1"])
    if len(raw) != 3 * RGB_BYTES:
        raise ValueError(f"{name}: expected three complete RGB frames")
    images = [Image.frombytes("RGB", SIZE, raw[i:i+RGB_BYTES]) for i in range(0, len(raw), RGB_BYTES)]
    if lamp_colors(images[0]) == RED or any(lamp_colors(im) != RED for im in images[1:]):
        raise ValueError(f"{name}: unexpected first-red timing")
    if digest(images[2].tobytes()) != ORIGINAL_RGB:
        raise ValueError(f"{name}: unexpected RGB hash at frame {first+8}")
    return images[2]


def difference(left, right):
    aa, bb = left.tobytes(), right.tobytes()
    return sum(aa[i:i+3] != bb[i:i+3] for i in range(0, len(aa), 3))


def dac6(image):
    return Image.frombytes("RGB", SIZE, image.tobytes().translate(DAC))


def report(native, original, blox):
    n6, o6 = dac6(native), dac6(original)
    result = {"size": SIZE, "rgb_sha256": {"dosbox": digest(original.tobytes()), "native": digest(native.tobytes())},
              "first_red_lamp_center_dac6": lamp_colors(native),
              "whole_frame_rgb8_differences": difference(native, original), "regions_dac6": {}}
    for name, box in REGIONS.items():
        changed = difference(n6.crop(box), o6.crop(box))
        result["regions_dac6"][name] = {"box_xyxy_exclusive": box,
                                       "pixels": (box[2] - box[0]) * (box[3] - box[1]), "different_pixels": changed}
    for name, meta in VIDEOS.items():
        data = json.loads((RELEASE / meta["manifest"]).read_text())
        result[name] = {"avi_sha256": data["media"]["avi_sha256"], "video_rate": data["media"]["video_rate"],
                        "road_exe_sha256": data["executables_before_probe"]["WorldRal/ROAD.EXE"],
                        "first_red_frame": meta["first_red"], "compared_frame": meta["first_red"] + 8}
    if blox:
        raw = blox.read_bytes()
        if digest(raw) != "61af7b7f13018a8f29890377b72fdb5bbd4a7f71a059c0375cb2e2976f823c0c":
            raise ValueError("Unexpected Scotland BLOX00.RAW")
        pal = raw[32:800].translate(DAC)
        colors = set(zip(pal[0::3], pal[1::3], pal[2::3]))
        for name, im in [("native", n6), ("dosbox", o6)]:
            pixels = im.tobytes()
            used = set(zip(pixels[0::3], pixels[1::3], pixels[2::3]))
            result[name + "_palette"] = {"distinct_dac6_colors": len(used), "outside_BLOX00_palette": len(used - colors)}
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--release-avi", type=Path, help="Phase 1 LE2C Scotland release DOSBox AVI")
    p.add_argument("--reference-avi", type=Path, help="Phase 1 original WAV build reference-repeat DOSBox AVI")
    p.add_argument("--blox", type=Path, help="optional wrf/BACK/BLOX00.RAW for palette verification")
    p.add_argument("--output-dir", type=Path, default=HERE)
    args = p.parse_args()
    originals = [from_avi(path, name) for path, name in [(args.release_avi, "release"),
                                                         (args.reference_avi, "reference-repeat")] if path]
    original = originals[0] if originals else read_image(HERE / "dosbox-grid.png")
    native = read_image(NATIVE)
    if digest(original.tobytes()) != ORIGINAL_RGB or digest(native.tobytes()) != NATIVE_RGB:
        raise ValueError("Grid comparison requires the recorded frame pair")
    if lamp_colors(native) != RED or lamp_colors(original) != RED:
        raise ValueError("Expected first red light in both images")
    report_data = report(native, original, args.blox)
    args.output_dir.mkdir(parents=True, exist_ok=True)
    original.save(args.output_dir / "dosbox-grid.png")
    pair = Image.new("RGB", (640, 200))
    pair.paste(original, (0, 0))
    pair.paste(native, (320, 0))
    pair.save(args.output_dir / "grid-pair.png")
    (args.output_dir / "grid.json").write_text(json.dumps(report_data, indent=2) + "\n")
    diff = report_data["regions_dac6"]["all"]["different_pixels"]
    print(f"{diff}/64000 pixels differ at DAC6. DOSBox on the left, native on the right.")


if __name__ == "__main__":
    main()
