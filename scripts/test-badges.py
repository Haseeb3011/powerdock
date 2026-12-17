#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""
Publish Unity LauncherEntry badges for testing PowerDock, the way a real app does.

PowerDock forgets an app's badges as soon as the D-Bus connection that sent them
goes away (the app quit). One-shot tools like `gdbus emit` disconnect at once,
so their badges vanish immediately. This script stays connected for a while.

Examples:
  scripts/test-badges.py                                   # demo: count on Spotify, progress on Brave
  scripts/test-badges.py org.kde.dolphin --count 5
  scripts/test-badges.py firefox --progress 0.4 --seconds 60
  scripts/test-badges.py org.telegram.desktop --urgent
"""

import argparse

from gi.repository import Gio, GLib


def emit(bus, app_id, props):
    uri = app_id if app_id.startswith("application://") else f"application://{app_id.removesuffix('.desktop')}.desktop"
    bus.emit_signal(None, "/io/github/haseeb3011/powerdock/test", "com.canonical.Unity.LauncherEntry", "Update",
                    GLib.Variant("(sa{sv})", (uri, props)))


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("app", nargs="?", help="desktop file id, e.g. org.kde.dolphin")
    parser.add_argument("--count", type=int, help="unread count to show")
    parser.add_argument("--progress", type=float, help="progress from 0.0 to 1.0")
    parser.add_argument("--urgent", action="store_true", help="ask for attention (the icon bounces)")
    parser.add_argument("--seconds", type=int, default=20, help="how long to stay connected (default 20)")
    args = parser.parse_args()

    bus = Gio.bus_get_sync(Gio.BusType.SESSION)

    if args.app is None:
        emit(bus, "spotify-launcher", {"count": GLib.Variant("x", 7), "count-visible": GLib.Variant("b", True)})
        emit(bus, "brave-browser", {"progress": GLib.Variant("d", 0.6), "progress-visible": GLib.Variant("b", True)})
    else:
        props = {}
        if args.count is not None:
            props["count"] = GLib.Variant("x", args.count)
            props["count-visible"] = GLib.Variant("b", args.count > 0)
        if args.progress is not None:
            props["progress"] = GLib.Variant("d", args.progress)
            props["progress-visible"] = GLib.Variant("b", True)
        if args.urgent:
            props["urgent"] = GLib.Variant("b", True)
        emit(bus, args.app, props)

    bus.flush_sync(None)
    print(f"Badges published; they disappear when this script exits in {args.seconds} s.")
    loop = GLib.MainLoop()
    GLib.timeout_add_seconds(args.seconds, loop.quit)
    loop.run()


if __name__ == "__main__":
    main()
