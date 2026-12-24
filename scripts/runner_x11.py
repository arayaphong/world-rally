"""Drive only the X11 window created by the runner under test."""

import ctypes as c
import os
from pathlib import Path
import socket
import struct
from threading import Lock
import time
import zlib

HEADLESS_KEYS = {
    "PadUp": 128, "PadDown": 129, "PadLeft": 130, "PadRight": 131,
    "PadA": 132, "PadX": 133, "PadRT": 134, "PadLT": 135, "PadStart": 136, "PadB": 137,
    "PadY": 138, "PadLB": 139, "PadRB": 140, "PadBack": 141,
    "Up": 1, "KP_Up": 1,
    "Down": 2, "KP_Down": 2,
    "Left": 3, "KP_Left": 3,
    "Right": 4, "KP_Right": 4,
    "Return": 5, "KP_Enter": 5,
    "space": 6,
    "Escape": 7,
    "Shift_R": 8,
    "Tab": 9, "ISO_Left_Tab": 9,
    "q": 10, "Q": 10, "w": 11, "W": 11, "e": 12, "E": 12, "r": 13, "R": 13,
    "t": 14, "T": 14, "y": 15, "Y": 15, "u": 16, "U": 16, "i": 17, "I": 17,
    "o": 18, "O": 18, "p": 19, "P": 19,
    "bracketleft": 20, "bracketright": 21,
    "Control_L": 22, "Control_R": 22,
    "a": 23, "A": 23, "s": 24, "S": 24, "d": 25, "D": 25, "f": 26, "F": 26,
    "g": 27, "G": 27, "h": 28, "H": 28, "j": 29, "J": 29, "k": 30, "K": 30,
    "l": 31, "L": 31,
    "semicolon": 32, "apostrophe": 33, "grave": 34,
    "Shift_L": 35,
    "z": 36, "Z": 36, "x": 37, "X": 37, "c": 38, "C": 38, "v": 39, "V": 39,
    "b": 40, "B": 40, "n": 41, "N": 41, "m": 42, "M": 42,
    "comma": 43, "period": 44, "slash": 45,
    "Alt_L": 46, "Alt_R": 46, "ISO_Level3_Shift": 46,
    "Caps_Lock": 47,
    "Home": 48, "KP_Home": 48,
    "Prior": 49, "KP_Prior": 49,
    "End": 50, "KP_End": 50,
    "Next": 51, "KP_Next": 51,
    "Insert": 52, "KP_Insert": 52,
    "Delete": 53, "KP_Delete": 53,
    "backslash": 54, "less": 54,
}


class KeyEvent(c.Structure):
    _fields_ = [
        ("type", c.c_int), ("serial", c.c_ulong), ("send_event", c.c_int),
        ("display", c.c_void_p), ("window", c.c_ulong), ("root", c.c_ulong),
        ("subwindow", c.c_ulong), ("time", c.c_ulong), ("x", c.c_int), ("y", c.c_int),
        ("x_root", c.c_int), ("y_root", c.c_int), ("state", c.c_uint),
        ("keycode", c.c_uint), ("same_screen", c.c_int),
    ]


class ClientMessage(c.Structure):
    _fields_ = [
        ("type", c.c_int), ("serial", c.c_ulong), ("send_event", c.c_int),
        ("display", c.c_void_p), ("window", c.c_ulong), ("message_type", c.c_ulong),
        ("format", c.c_int), ("data", c.c_long * 5),
    ]


class FocusEvent(c.Structure):
    _fields_ = KeyEvent._fields_[:5] + [("mode", c.c_int), ("detail", c.c_int)]


class XEvent(c.Union):
    _fields_ = [
        ("key", KeyEvent), ("client", ClientMessage), ("focus", FocusEvent), ("pad", c.c_long * 24),
    ]


class XErrorEvent(c.Structure):
    _fields_ = [
        ("type", c.c_int), ("display", c.c_void_p), ("resourceid", c.c_ulong),
        ("serial", c.c_ulong), ("error_code", c.c_ubyte), ("request_code", c.c_ubyte),
        ("minor_code", c.c_ubyte),
    ]


XErrorHandler = c.CFUNCTYPE(c.c_int, c.c_void_p, c.POINTER(XErrorEvent))
# XSetErrorHandler is process-wide, even across separate display connections.
capture_lock = Lock()


class XImage(c.Structure):
    _fields_ = [
        ("width", c.c_int), ("height", c.c_int), ("xoffset", c.c_int), ("format", c.c_int),
        ("data", c.c_void_p), ("byte_order", c.c_int), ("bitmap_unit", c.c_int),
        ("bitmap_bit_order", c.c_int), ("bitmap_pad", c.c_int), ("depth", c.c_int),
        ("bytes_per_line", c.c_int), ("bits_per_pixel", c.c_int),
        ("red_mask", c.c_ulong), ("green_mask", c.c_ulong), ("blue_mask", c.c_ulong),
    ]


class RunnerWindow:
    def __init__(self, window):
        self.window = window
        sock_path = Path(f"/tmp/wrf-headless-{window}.sock")
        if os.environ.get("WRF_HEADLESS") not in (None, "", "0") or sock_path.exists():
            self.headless = True
            self.sock_path = str(sock_path)
            self.sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
            self.sock.settimeout(8.0)
            self.sock.connect(self.sock_path)
            self.xlib = None
            self.display = None
            return
        self.headless = False
        self.sock = None
        self.xlib = c.CDLL("libX11.so.6")
        for name, result, arguments in (
            ("XOpenDisplay", c.c_void_p, [c.c_char_p]),
            ("XCloseDisplay", c.c_int, [c.c_void_p]),
            ("XDefaultRootWindow", c.c_ulong, [c.c_void_p]),
            ("XStringToKeysym", c.c_ulong, [c.c_char_p]),
            ("XKeysymToKeycode", c.c_ubyte, [c.c_void_p, c.c_ulong]),
            ("XInternAtom", c.c_ulong, [c.c_void_p, c.c_char_p, c.c_int]),
            ("XSendEvent", c.c_int, [c.c_void_p, c.c_ulong, c.c_int, c.c_long, c.POINTER(XEvent)]),
            ("XFlush", c.c_int, [c.c_void_p]),
            ("XGetGeometry", c.c_int, [c.c_void_p, c.c_ulong, c.POINTER(c.c_ulong),
                                      c.POINTER(c.c_int), c.POINTER(c.c_int),
                                      *[c.POINTER(c.c_uint)] * 4]),
            ("XSetErrorHandler", c.c_void_p, [c.c_void_p]),
            ("XGetImage", c.POINTER(XImage), [c.c_void_p, c.c_ulong, c.c_int, c.c_int,
                                             c.c_uint, c.c_uint, c.c_ulong, c.c_int]),
            ("XGetPixel", c.c_ulong, [c.POINTER(XImage), c.c_int, c.c_int]),
            ("XDestroyImage", c.c_int, [c.POINTER(XImage)]),
        ):
            function = getattr(self.xlib, name)
            function.restype, function.argtypes = result, arguments
        self.display = self.xlib.XOpenDisplay(None)
        if not self.display:
            raise ValueError("X11 verification requires an accessible DISPLAY")

    def __enter__(self):
        return self

    def __exit__(self, *_):
        if self.headless:
            if self.sock is not None:
                try:
                    self.sock.close()
                except OSError:
                    pass
                self.sock = None
            return
        self.xlib.XCloseDisplay(self.display)

    def _hs_recv_exact(self, n):
        buf = bytearray()
        while len(buf) < n:
            chunk = self.sock.recv(n - len(buf))
            if not chunk:
                raise ValueError("headless socket closed unexpectedly")
            buf.extend(chunk)
        return bytes(buf)

    def _hs_read_rgb(self):
        self.sock.sendall(b"R\n")
        return self._hs_recv_exact(320 * 200 * 3)

    def send(self, event, mask=0):
        if not self.xlib.XSendEvent(self.display, self.window, 0, mask, c.byref(event)):
            raise ValueError("XSendEvent failed")
        self.xlib.XFlush(self.display)

    def key(self, name, pressed):
        if self.headless:
            code = HEADLESS_KEYS.get(name)
            if not code:
                raise ValueError(f"key absent from headless keyboard map: {name}")
            self.sock.sendall(f"K {code} {1 if pressed else 0}\n".encode("ascii"))
            return
        event = XEvent()
        event.key.type = 2 if pressed else 3  # KeyPress / KeyRelease
        event.key.display = self.display
        event.key.window = self.window
        event.key.root = self.xlib.XDefaultRootWindow(self.display)
        event.key.same_screen = 1
        event.key.keycode = self.xlib.XKeysymToKeycode(
            self.display, self.xlib.XStringToKeysym(name.encode("ascii"))
        )
        if not event.key.keycode:
            raise ValueError(f"key absent from X11 keyboard map: {name}")
        self.send(event, 1 if pressed else 2)  # KeyPressMask / KeyReleaseMask

    def focus_out(self):
        if self.headless:
            self.sock.sendall(b"F\n")
            return
        event = XEvent()
        event.focus.type = 10  # FocusOut
        event.focus.display = self.display
        event.focus.window = self.window
        self.send(event, 1 << 21)  # FocusChangeMask

    def close(self):
        if self.headless:
            self.sock.sendall(b"C\n")
            return
        event = XEvent()
        event.client.type = 33  # ClientMessage
        event.client.display = self.display
        event.client.window = self.window
        event.client.format = 32
        event.client.message_type = self.xlib.XInternAtom(self.display, b"WM_PROTOCOLS", 0)
        event.client.data[0] = self.xlib.XInternAtom(self.display, b"WM_DELETE_WINDOW", 0)
        self.send(event)

    def _read_image(self, x, y, width, height, timeout=8):
        # Mapping and reparenting can temporarily make the drawable unreadable
        # even once WM_STATE is Normal. Probe the requested pixels themselves.
        deadline = time.monotonic() + timeout
        errors = []

        @XErrorHandler
        def handle_error(display, event):
            e = event.contents
            errors.append((display, e.resourceid, e.request_code, e.error_code))
            return 0

        while True:
            errors.clear()
            with capture_lock:
                previous = self.xlib.XSetErrorHandler(c.cast(handle_error, c.c_void_p))
                try:
                    # XGetImage waits for the server reply or its error before returning.
                    image = self.xlib.XGetImage(self.display, self.window, x, y, width, height,
                                                c.c_ulong(-1).value, 2)
                finally:
                    self.xlib.XSetErrorHandler(previous)
            if image and not errors:
                return image
            if image:
                self.xlib.XDestroyImage(image)
            # X_GetImage=73, BadMatch=8, BadDrawable=9. Keep unexpected errors visible.
            if not errors or any(request != 73 or code not in (8, 9) or display != self.display
                                 for display, _, request, code in errors):
                raise ValueError(f"could not read runner window {self.window:#x}: X11 errors {errors}")
            if time.monotonic() >= deadline:
                raise ValueError(f"runner window {self.window:#x} did not become readable: X11 errors {errors}")
            time.sleep(.02)

    def wait_mapped(self, timeout=8):
        if self.headless:
            deadline = time.monotonic() + timeout
            while time.monotonic() < deadline:
                self.sock.sendall(b"M\n")
                reply = self._hs_recv_exact(2)
                if reply == b"1\n":
                    return
                time.sleep(.01)
            raise ValueError(f"headless runner {self.window} did not paint a frame")
        image = self._read_image(0, 0, 1, 1, timeout)
        self.xlib.XDestroyImage(image)

    def pixel_rgb(self, x, y):
        if self.headless:
            rgb = self._hs_read_rgb()
            off = (y * 320 + x) * 3
            return (rgb[off], rgb[off + 1], rgb[off + 2])
        image = self._read_image(x, y, 1, 1)
        try:
            pixel = self.xlib.XGetPixel(image, 0, 0)
            info = image.contents
            masks = info.red_mask, info.green_mask, info.blue_mask
            if not all(masks):
                raise ValueError("the runner drawable has no RGB visual")
            return tuple(round(255 * (pixel & mask) / mask) for mask in masks)
        finally:
            self.xlib.XDestroyImage(image)

    def save_frame(self, path):
        width, height = 320, 200
        if self.headless:
            rgb = self._hs_read_rgb()
            rows = bytearray()
            stride = width * 3
            for y in range(height):
                rows.append(0)
                rows.extend(rgb[y * stride:(y + 1) * stride])
            def chunk(kind, data):
                return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
            header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
            path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) +
                             chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))
            return
        image = self._read_image(0, 0, width, height)
        try:
            masks = (image.contents.red_mask, image.contents.green_mask, image.contents.blue_mask)
            if not all(masks):
                raise ValueError("the runner drawable has no RGB visual")
            units = tuple(mask & -mask for mask in masks)
            tops = tuple(mask // unit for mask, unit in zip(masks, units))
            palette = {}
            rows = bytearray()
            for y in range(height):
                rows.append(0)  # PNG row filter type None.
                for x in range(width):
                    pixel = self.xlib.XGetPixel(image, x, y)
                    if pixel not in palette:
                        palette[pixel] = bytes(((pixel & mask) // unit * 255 + top // 2) // top
                                               for mask, unit, top in zip(masks, units, tops))
                    rows.extend(palette[pixel])
        finally:
            self.xlib.XDestroyImage(image)

        def chunk(kind, data):
            return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

        header = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
        path.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) +
                         chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b""))

    def check_background(self, expected):
        if self.headless:
            rgb = self._hs_read_rgb()
            for y in range(0, 120, 11):
                for x in range(0, 320, 13):
                    off = (y * 320 + x) * 3
                    actual = rgb[off:off + 3]
                    wanted = expected[off:off + 3]
                    if actual != wanted:
                        raise ValueError(f"headless pixel ({x},{y}) is {actual!r}, expected {wanted!r}")
            return
        # Read only the runner's drawable. The top 120 logical rows contain BG_LOGO.RAW.
        root, x_origin, y_origin = c.c_ulong(), c.c_int(), c.c_int()
        width, height, border, depth = (c.c_uint() for _ in range(4))
        if not self.xlib.XGetGeometry(self.display, self.window, c.byref(root), c.byref(x_origin),
                                     c.byref(y_origin), c.byref(width), c.byref(height),
                                     c.byref(border), c.byref(depth)):
            raise ValueError("could not read the X11 window dimensions")
        if (width.value, height.value) != (320, 200):
            raise ValueError(f"X11 drawable is {width.value}x{height.value}, expected 320x200")
        image = self._read_image(0, 0, 320, 120)
        try:
            masks = (image.contents.red_mask, image.contents.green_mask, image.contents.blue_mask)
            if not all(masks):
                raise ValueError("the runner drawable has no RGB visual")
            for y in range(0, 120, 11):
                for x in range(0, 320, 13):
                    rgb = expected[(y * 320 + x) * 3:(y * 320 + x + 1) * 3]
                    wanted = 0
                    for value, mask in zip(rgb, masks):
                        unit = mask & -mask
                        wanted |= ((value * (mask // unit) + 127) // 255) * unit
                    actual = self.xlib.XGetPixel(image, x, y)
                    if actual != wanted:
                        raise ValueError(f"X11 pixel ({x},{y}) is {actual:#x}, expected {wanted:#x}")
        finally:
            self.xlib.XDestroyImage(image)
