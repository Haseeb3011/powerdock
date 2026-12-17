#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""
Capture part of the test desktop many times in a row, to look at an animation
frame by frame. Run by `nest film`; needs python-gobject and Pillow.

    film.py OUTDIR MILLISECONDS [X,Y,W,H]

Writes OUTDIR/<milliseconds since the start>.png for every frame that differs
from the one before it.
"""

import os
import sys
import threading
import time

from gi.repository import Gio, GLib
from PIL import Image


def capture(bus, area):
    read_end, write_end = os.pipe()
    chunks = []

    def drain():
        while chunk := os.read(read_end, 1 << 20):
            chunks.append(chunk)

    reader = threading.Thread(target=drain)
    reader.start()
    fds = Gio.UnixFDList.new()
    handle = fds.append(write_end)
    os.close(write_end)
    if area:
        method, args = "CaptureArea", GLib.Variant("(iiuua{sv}h)", (*area, {}, handle))
    else:
        method, args = "CaptureWorkspace", GLib.Variant("(a{sv}h)", ({}, handle))
    reply, _ = bus.call_with_unix_fd_list_sync(
        "org.kde.KWin", "/org/kde/KWin/ScreenShot2", "org.kde.KWin.ScreenShot2", method, args,
        None, Gio.DBusCallFlags.NONE, 5000, fds, None)
    del fds
    reader.join(timeout=5)
    os.close(read_end)
    info = reply.unpack()[0]
    return (info["width"], info["height"]), info["stride"], info["format"], b"".join(chunks)


def main():
    out, duration = sys.argv[1], int(sys.argv[2]) / 1000
    area = tuple(int(v) for v in sys.argv[3].split(",")) if len(sys.argv) > 3 else None
    os.makedirs(out, exist_ok=True)
    bus = Gio.bus_get_sync(Gio.BusType.SESSION)
    frames, last, start = [], None, time.monotonic()
    while (now := time.monotonic() - start) < duration:
        size, stride, kind, data = capture(bus, area)
        if data != last:
            frames.append((int(now * 1000), size, stride, kind, data))
            last = data
    for at, size, stride, kind, data in frames:
        # QImage formats: 4 to 6 are (A)RGB32, stored blue first; 16 to 18 RGBA8888.
        order = "RGBA" if 16 <= kind <= 18 else "BGRA"
        Image.frombuffer("RGBA", size, data, "raw", order, stride, 1).convert("RGB").save(f"{out}/{at:06d}.png")
    print(f"{len(frames)} different frames")


main()
