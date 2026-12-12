"""Measure the completed X11 route's first-red frame against the archived DOSBox photograph."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
from PIL import Image

HERE = Path(__file__).resolve().parent
DAC = bytes(x >> 2 for x in range(256))


def check(route, output):
    report = json.loads((route / "report.json").read_text())
    assert report["pass"] and report["direct"] and report["scotland"]["exit"] == 0
    paths = [HERE.parent / "2026-12-13-native-image-diagnosis/dosbox-grid.png",
             HERE.parent / "2026-12-13-native-scotland-route/ready.png", route / "ready.png"]
    images = [Image.open(p).convert("RGB") for p in paths]
    assert all(im.size == (320, 200) for im in images)
    rgb = [im.tobytes().translate(DAC) for im in images]
    lamps = [(100*320 + x)*3 for x in (112,144,176,208)]
    for frame in rgb:
        assert [frame[o:o+3] for o in lamps] == [bytes([63,51,47]), bytes([8,8,8]), bytes([8,8,8]), bytes([8,8,8])]
    def different(frame):
        return sum(rgb[0][i:i+3] != frame[i:i+3] for i in range(0, len(frame), 3))
    before, after = map(different, rgb[1:])
    assert before == 47663 and after < before
    output.mkdir(parents=True, exist_ok=True)
    pair = Image.new("RGB", (640, 200))
    pair.paste(images[0])
    pair.paste(images[2], (320,0))
    pair.save(output / "grid-pair.png")
    result = {"pixels":64000,"different_before":before,"different_after":after,
              "road_so_sha256":report["manifest"]["modules/road.so"],
              "frame_rgb_sha256":[sha256(im.tobytes()).hexdigest() for im in images],
              "handoffs":report["scotland"]["handoffs"],"direct":report["direct"],
              "peak_observed_kmh":max(r["speed"] for r in report["scotland"]["road_state"]),
              "quit_status":report["scotland"]["exit"]}
    (output / "route-check.json").write_text(json.dumps(result, indent=2)+"\n")
    print(json.dumps(result))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("route", type=Path)
    p.add_argument("output", type=Path)
    args = p.parse_args()
    check(args.route, args.output)
