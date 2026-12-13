"""Compare the production world-to-VGA sampler against DOSBox captures with known roll angles."""
import argparse
import gzip
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import tarfile
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SIZE = 64000
HEADER = struct.Struct("<4Ii8I8I")


def verify(exe, table, case, raw, mode, angle):
    stride = HEADER.size + SIZE
    final = HEADER.unpack_from(raw, 14*stride)
    assert final[0] == 15 and final[2] == mode and final[8] == 320
    frames = [raw[i*stride+HEADER.size:(i+1)*stride] for i in range(15)]
    # Mode 0's final speed-HUD checkpoint already contains all world-space HUD writes.
    world = frames[7] if mode else frames[13]
    result = bytearray(subprocess.check_output([exe, str(mode), str(angle), table], input=world))
    if mode:
        # In these modes the DOS HUD draws onto VGA between bands. Apply only the
        # observed HUD writes, so this assertion measures the native world sampler.
        for i in (8, 10, 12):
            for k, (before, after) in enumerate(zip(frames[i], frames[i+1])):
                if before != after:
                    result[k] = after
    # The presenter owns VGA rows 1..196 in sampled modes, and 1..198 in copy mode.
    # Pixels outside are inherited from the mode switch/test seed.
    end = 320 * (197 if mode else 199)
    count = sum(x != y for x, y in zip(result[320:end], frames[14][320:end]))
    return {"case": case, "mode": mode, "angle_input": angle, "pixels": end-320, "different": count}


def check(install):
    table = install / "wrf/DATA/SIN512.BIN"
    fixture = HERE.parent / "2026-12-08-road-present-c"
    index = json.loads((fixture / "capture-index.json").read_text())
    assert sha256(table.read_bytes()).hexdigest() == index["sin512_sha256"]
    with TemporaryDirectory() as tmp:
        exe = Path(tmp) / "present"
        road = ROOT / "src/native/scenes/road"
        subprocess.run(["c++", "-std=c++17", "-O2", "-I", road, "-I", ROOT / "src/native/abi",
                        HERE / "presentation_fixture.cpp", road / "road_view.cpp", "-o", exe], check=True)
        original = HERE.parent / "2026-12-08-road-render-inventory"
        archive = gzip.decompress((original / "render-captures.bin.gz").read_bytes())
        refs = json.loads((original / "render-capture-index.json").read_text())["frames"]
        results = []
        for rec in refs:
            if rec["scene_frame"] != 64:
                continue
            raw = archive[rec["offset"]:rec["offset"]+rec["bytes"]]
            assert sha256(raw).hexdigest() == rec["sha256"]
            results.append(verify(exe, table, "ready", raw, rec["mode"], 0))
        with tarfile.open(fixture / "present-captures.tar.gz") as captures:
            for name, mode, angle in (("mode1_right_limit",1,7),("mode2_left",2,-5),("mode3_right",3,7)):
                rec = index["captures"][name]["le"]
                raw = captures.extractfile(rec["member"]).read()
                assert sha256(raw).hexdigest() == rec["sha256"]
                results.append(verify(exe, table, name, raw, mode, angle))
    return results


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("install", type=Path)
    data = check(p.parse_args().install.resolve())
    print(json.dumps(data, indent=2))
    if any(case["different"] for case in data):
        raise SystemExit(1)
