#!/usr/bin/env python3
"""Test the installed front.so's composition and save recovery against the DOS reference.

The mock host provides in-memory copies of real resources and captures ABI frames.
The real flag texture tests full indexed frames. Zeroing only its texels isolates
the four text/portrait pages without inspecting the module's private memory.
"""
import argparse
import ctypes as C
import hashlib
import json
from pathlib import Path
import struct

from indexed_png import zero_png_pixels

ROOT = Path(__file__).resolve().parents[1]
REFERENCE = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-12-modern-os-port-phase-1-closure/high-scores/comparison.json"
FIXTURE = ROOT / "IMPLEMENTATION_LOG/evidence/2026-12-11-modern-os-port-1-4-3/inputs/HISCORE.DAT"
SCORES = "data/HISCORE/HISCORE.DAT"
FLAG = "assets/HISCORE/FLG_TILE.png"

u8, u32, i32, ptr = C.c_uint8, C.c_uint32, C.c_int32, C.c_void_p
byteptr = C.POINTER(u8)
Read = C.CFUNCTYPE(i32, ptr, C.c_char_p, C.c_uint64, byteptr, u32, C.POINTER(u32))
Write = C.CFUNCTYPE(i32, ptr, C.c_char_p, byteptr, u32)
Present = C.CFUNCTYPE(i32, ptr, byteptr, byteptr)
Submit = C.CFUNCTYPE(i32, ptr, u32, byteptr, u32)
SetPair = C.CFUNCTYPE(i32, ptr, u32, u32)
Effect = C.CFUNCTYPE(i32, ptr, u32)


class KeyEvent(C.Structure):
    _fields_ = [("key", u8), ("pressed", u8)]


Poll = C.CFUNCTYPE(i32, ptr, C.POINTER(KeyEvent))


class Host(C.Structure):
    _fields_ = [("abi", u32), ("size", u32), ("context", ptr), ("read", Read),
                ("present", Present), ("poll", Poll), ("pcm", Submit), ("write", Write),
                ("track", SetPair), ("engine", SetPair), ("effect", Effect)]


class GridEntry(C.Structure):
    _fields_ = [("driver", u32), ("is_player", u8), ("alternate_color", u8)]


class State(C.Structure):
    _fields_ = [("grid", GridEntry * 8), ("course", u32), ("credits", u32), ("lap_limit", u32),
                ("driver_name", C.c_char * 3), ("grid_ready", u8), ("skip_setup", u8), ("fade_in_menu", u8)]


class Result(C.Structure):
    _fields_ = [("action", u32), ("next", u32)]


class Scene(C.Structure):
    _fields_ = [("abi", u32), ("size", u32),
                ("enter", C.CFUNCTYPE(i32, C.POINTER(Host), C.POINTER(State), u32, C.POINTER(ptr))),
                ("update", C.CFUNCTYPE(i32, ptr, C.POINTER(Host), C.POINTER(State), C.POINTER(Result))),
                ("leave", C.CFUNCTYPE(None, ptr, C.POINTER(Host), C.POINTER(State)))]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def run(install, scene, save, *, pages=False, animated=False):
    data = {path: (install / path).read_bytes() for path in [
        "data/SETUP/SETUP.CFG", "assets/DATA/FONT8X82.png", "assets/DATA/FON16X16.png",
        FLAG, "assets/HISCORE/PORT16.png",
    ]}
    if save is not None:
        data[SCORES] = bytes(save)
    if not animated:
        data[FLAG] = zero_png_pixels(data[FLAG])
    written, frames, palettes, queue, tracks = [], [], [], [], []

    @Read
    def read(ctx, name, offset, out, capacity, used):
        content = data.get(name.decode())
        if content is None:
            used[0] = 0
            return -2
        chunk = content[offset:offset + capacity]
        C.memmove(out, chunk, len(chunk))
        used[0] = len(chunk)
        return 0

    @Write
    def write(ctx, name, source, count):
        if name.decode() != SCORES:
            return -1
        written.append(C.string_at(source, count))
        return 0

    @Present
    def present(ctx, pixels, rgb):
        frames.append(digest(C.string_at(pixels, 64000)))
        palettes.append(digest(bytes(c >> 2 for c in C.string_at(rgb, 768))))
        return 0

    @Poll
    def poll(ctx, event):
        event[0] = queue.pop(0) if queue else KeyEvent()
        return 0

    @SetPair
    def track(ctx, number, volume):
        tracks.append((number, volume))
        return 0

    host = Host(3, C.sizeof(Host), None, read, present, poll, Submit(lambda *_: 0), write, track,
                SetPair(lambda *_: 0), Effect(lambda *_: 0))
    state = State()
    instance = ptr()
    if scene.enter(C.byref(host), C.byref(state), 5, C.byref(instance)):
        raise ValueError("failed to enter installed High Scores module")
    try:
        result = Result()
        count = 151 if pages else 43 if animated else 1
        for tick in range(count):
            if pages and tick in (0, 50, 100):
                queue.extend([KeyEvent(5, 1), KeyEvent(5, 0)])  # WRF_KEY_ENTER
            if scene.update(instance, C.byref(host), C.byref(state), C.byref(result)) or result.action != 0:
                raise ValueError(f"unexpected exit at tick {tick}")
    finally:
        scene.leave(instance, C.byref(host), C.byref(state))
    return frames, palettes, written, tracks


def verify(install):
    library = C.CDLL(str(install / "modules/front.so"))
    library.wrf_get_scene.restype = C.POINTER(Scene)
    scene = library.wrf_get_scene().contents
    if scene.abi != 3 or scene.size < C.sizeof(Scene):
        raise ValueError(f"expected scene ABI 3, got {scene.abi}")
    ref = json.loads(REFERENCE.read_text())["vga"]["reference-vga"]
    fixture = FIXTURE.read_bytes()
    defaults = b"".join(struct.pack("<B3sI", i, name, ticks) for i, (name, ticks) in
                        enumerate([(b"gin", 21000), (b"lem", 25200), (b"pat", 29400), (b"wrf", 8400)])) * 16
    frames, _, written, _ = run(install, scene, fixture, pages=True)
    page_hashes = [frames[i] for i in (0, 50, 100, 150)]
    if page_hashes != ref["pages_sha256"] or written:
        raise ValueError(f"score pages or file writes differ: pages={page_hashes}, writes={len(written)}")
    animation, dac, _, tracks = run(install, scene, fixture, animated=True)
    frame40 = ref["frame40_index_sha256"]
    if frame40 not in animation or dac[animation.index(frame40)] != ref["frame40_dac_sha256"]:
        raise ValueError(f"reference composed frame 40 absent near tick 40: {animation[38:41]}")
    if tracks[0][0] != 16 or tracks[-1][0] != 0:
        raise ValueError("TRACK16 lifecycle mismatch")
    dflt_frames, _, _, _ = run(install, scene, defaults)
    missing, _, creations, _ = run(install, scene, None)
    if missing != dflt_frames or creations != [defaults]:
        raise ValueError("missing save failed to initialize exact 512-byte default")
    partial = fixture[:19]
    invalid = bytearray(fixture)
    invalid[0] = 8
    for damaged, normalized in [(partial, partial[:16] + defaults[16:]),
                                 (invalid, defaults[:8] + fixture[8:])]:
        rendered, _, writes, _ = run(install, scene, damaged)
        expected, _, _, _ = run(install, scene, normalized)
        if rendered != expected or writes:
            raise ValueError("damaged save must replace only incomplete/invalid rows in memory")
    return {"source_fixture_sha256": digest(fixture), "pages_sha256": page_hashes,
            "reference_frame40_native_tick": animation.index(frame40), "frame40_index_sha256": frame40,
            "frame40_dac_sha256": ref["frame40_dac_sha256"], "track_start_stop": tracks,
            "missing_created_sha256": digest(creations[0]), "truncated_and_invalid_rows": "passed"}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("installation_root", type=Path)
    args = parser.parse_args()
    print(json.dumps(verify(args.installation_root.resolve()), indent=2))
