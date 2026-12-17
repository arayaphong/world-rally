"""Check completed VGA snapshots, palette-only updates, and X11 worker close."""

import ctypes as c
import os
from pathlib import Path
import re
import select
import subprocess
import sys
import tempfile
from time import monotonic, sleep

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
sys.path.insert(0, str(REPO / "scripts"))
from runner_x11 import RunnerWindow


class XWindowAttributes(c.Structure):
    _fields_ = [
        ("x", c.c_int), ("y", c.c_int), ("width", c.c_int), ("height", c.c_int),
        ("border_width", c.c_int), ("depth", c.c_int), ("visual", c.c_void_p),
        ("root", c.c_ulong), ("window_class", c.c_int), ("bit_gravity", c.c_int),
        ("win_gravity", c.c_int), ("backing_store", c.c_int), ("backing_planes", c.c_ulong),
        ("backing_pixel", c.c_ulong), ("save_under", c.c_int), ("colormap", c.c_ulong),
        ("map_installed", c.c_int), ("map_state", c.c_int), ("all_event_masks", c.c_long),
        ("your_event_mask", c.c_long), ("do_not_propagate_mask", c.c_long),
        ("override_redirect", c.c_int), ("screen", c.c_void_p),
    ]


def expect_line(stream, pattern):
    deadline = monotonic() + 5
    while (remaining := deadline - monotonic()) > 0:
        readable, _, _ = select.select([stream], [], [], remaining)
        if not readable:
            break
        line = stream.readline()
        if not line:
            break
        if match := re.fullmatch(pattern, line.strip()):
            return match
    raise RuntimeError(f"Worker stopped or timed out awaiting {pattern!r}")


def expect_pixel(window, expected):
    deadline = monotonic() + 5
    while monotonic() < deadline:
        pixel = window.pixel_rgb(17, 33)
        if pixel == expected:
            return
        sleep(0.02)
    raise RuntimeError(f"Expected X11 pixel {expected}, got {pixel}")


def wait_until_viewable(window):
    get_attributes = window.xlib.XGetWindowAttributes
    get_attributes.restype = c.c_int
    get_attributes.argtypes = (c.c_void_p, c.c_ulong, c.POINTER(XWindowAttributes))
    attributes = XWindowAttributes()
    viewable = 2  # IsViewable in X11/X.h.
    deadline = monotonic() + 5
    while monotonic() < deadline:
        if (get_attributes(window.display, window.window, c.byref(attributes))
                and attributes.map_state == viewable):
            return
        sleep(0.02)
    raise RuntimeError(f"X11 window {window.window:#x} did not become viewable")


def check(binary):
    with subprocess.Popen(
        [binary], stdin=subprocess.PIPE, stdout=subprocess.PIPE, bufsize=0
    ) as worker:
        try:
            xid = int(expect_line(worker.stdout, rb"x11_window=([0-9a-f]+)")[1], 16)
            expect_line(worker.stdout, rb"x11_palette_fixture_presented=1")
            with RunnerWindow(xid) as window:
                wait_until_viewable(window)
                expect_pixel(window, (255, 0, 0))
                worker.stdin.write(b"palette\n")
                expect_pixel(window, (0, 255, 0))
                worker.stdin.write(b"publish\n")
                expect_pixel(window, (0, 0, 255))
                window.close()
            expect_line(worker.stdout, rb"worker_closed=1")
            if worker.wait(timeout=5) != 0:
                raise RuntimeError("Worker fixture failed after WM_DELETE_WINDOW")
        finally:
            if worker.poll() is None:
                worker.kill()
                worker.wait(timeout=5)


def main():
    with tempfile.TemporaryDirectory(prefix="wrf-palette-worker-") as folder:
        binary = Path(folder) / "palette-worker"
        runner = REPO / "runner"
        subprocess.run(
            [
                os.environ.get("CXX", "c++"), "-std=c++17", "-O2", "-pthread",
                "-I", runner, HERE / "palette_worker.cpp",
                runner / "frontend.cpp", runner / "real_mode.cpp",
                "-lx86emu", "-lX11", "-o", binary,
            ],
            check=True,
        )
        check(binary)
    print("X11 worker showed red, palette-only green, then blue and joined on close.")


if __name__ == "__main__":
    main()
