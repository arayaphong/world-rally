"""Check a V1 C scene's pixels, key bytes, audio and close event through the installed runner."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
sys.path.insert(0, str(REPO / "scripts"))
from runner_x11 import RunnerWindow


def run(install, output, *, close_early):
    label = "wm-close" if close_early else "input"
    trace = output / f"{label}.log"
    env = dict(os.environ, WRF_TRACE="1", ALSA_CONFIG_PATH=str(install / "audio.conf"))
    with trace.open("w") as stream, subprocess.Popen(
        [install / "wrf-runner", "--module", install, "io"], env=env, cwd=install,
        stdout=stream, stderr=subprocess.STDOUT
    ) as child:
        try:
            deadline = time.monotonic() + 8
            while not (match := re.search(r"^x11_window=(\w+)$", trace.read_text(), re.M)):
                if child.poll() is not None or time.monotonic() > deadline:
                    raise ValueError(f"No X11 module window, see {trace}")
                time.sleep(.01)
            # XGetImage requires a mapped drawable. The window ID exists before
            # XWayland's window manager makes the child viewable.
            while True:
                wm = subprocess.run(["xprop", "-id", "0x" + match[1], "WM_STATE"],
                                    capture_output=True, text=True)
                if "Normal" in wm.stdout:
                    break
                if child.poll() is not None or time.monotonic() > deadline:
                    raise ValueError("Module window did not reach Normal WM_STATE")
                time.sleep(.02)
            with RunnerWindow(int(match[1], 16)) as window:
                while window.pixel_rgb(319, 199) != (255, 0, 253):
                    if time.monotonic() > deadline:
                        raise ValueError("Module frame did not arrive")
                    time.sleep(.01)
                if close_early:
                    window.close()
                else:
                    window.save_frame(output / "native-frame.png")
                    for key in ("Down", "Escape"):
                        window.key(key, True)
                        time.sleep(.03)
                        window.key(key, False)
            if child.wait(timeout=5) or "module_finish=io scene=0" not in trace.read_text():
                raise ValueError(f"Native scene failed, see {trace}")
        finally:
            if child.poll() is None:
                child.kill()


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("runner", type=Path)
    p.add_argument("output", type=Path)
    args = p.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True)
    with tempfile.TemporaryDirectory(dir=out) as temp:
        install = Path(temp)
        modules = install / "modules"
        modules.mkdir()
        shutil.copy2(args.runner, install / "wrf-runner")
        subprocess.run([os.environ.get("CC", "cc"), "-std=c11", "-fPIC", "-shared", "-Wall", "-Wextra",
                        "-I", REPO / "runner", HERE / "io_scene.c", "-o", modules / "io.so"], check=True)
        (install / "audio.conf").write_text('pcm.null { type null }\npcm.!default { type file slave.pcm "null" file "capture.u8" format "raw" }\n')
        run(install, out, close_early=False)
        # RunnerWindow writes RGB scanlines without filters or ancillary chunks.
        from zlib import decompress
        frame = (out / "native-frame.png").read_bytes()
        rows = decompress(frame[41:41 + int.from_bytes(frame[33:37], "big")])
        samples = b"".join(bytes((v, 255 - v, 3 * v % 256))
                           for y in range(200) for x in range(320) for v in (y // 25 * 32 + x // 10,))
        if len(rows) != 200 * 961 or any(rows[::961]) or b"".join(rows[i+1:i+961] for i in range(0,len(rows),961)) != samples:
            raise ValueError("X11 capture differs from the palette-expanded frame")
        pcm = (install / "capture.u8").read_bytes()
        if pcm != bytes((i * 37 + 19) % 256 for i in range(2048)):
            raise ValueError("ALSA file PCM differs from module samples")
        run(install, out, close_early=True)
        result = {"pixels_compared": 320*200, "rgb_sha256": hashlib.sha256(samples).hexdigest(),
                  "scan_codes": ["e0","50","e0","d0","01","81"], "pcm_bytes": len(pcm),
                  "pcm_rate_hz": 22222, "pcm_sha256": hashlib.sha256(pcm).hexdigest(), "wm_close": True}
        (out / "io.json").write_text(json.dumps(result, indent=2) + "\n")
        print("PASS: 64,000 X11 pixels, Down/Escape make and break, 2,048 ALSA bytes and window close")


if __name__ == "__main__":
    main()
