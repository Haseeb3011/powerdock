#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Runs inside the container (see scripts/test-old-kde.sh): build, test, and start
# the dock without a screen to catch QML that an older Qt cannot load.
set -u

cmake -S /src -B /tmp/b -G Ninja > /tmp/cfg.log 2>&1 || { tail -30 /tmp/cfg.log; exit 1; }
cmake --build /tmp/b > /tmp/bld.log 2>&1 || { grep error /tmp/bld.log | head; exit 1; }
echo "Debian build ok"
ctest --test-dir /tmp/b --output-on-failure || exit 1
export QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 LANG=C.UTF-8 XDG_RUNTIME_DIR=/tmp/run HOME=/tmp/home
mkdir -p -m 700 /tmp/run /tmp/home
dbus-run-session -- bash -c '
  /tmp/b/bin/powerdock > /tmp/run.log 2>&1 & p=$!
  sleep 6; /tmp/b/bin/powerdock --launcher >> /tmp/run.log 2>&1
  sleep 3; /tmp/b/bin/powerdock >> /tmp/run.log 2>&1
  sleep 3
  if kill -0 $p 2>/dev/null; then echo "dock still running"; kill $p; else exit 1; fi
  wait $p
  # Once more with the other launcher style, so its QML is loaded too.
  printf "[Launcher]\nLauncherStyle=FullScreen\n" >> $HOME/.config/powerdockrc
  /tmp/b/bin/powerdock >> /tmp/run.log 2>&1 & p=$!
  sleep 6; /tmp/b/bin/powerdock --launcher >> /tmp/run.log 2>&1
  sleep 3
  if kill -0 $p 2>/dev/null; then echo "dock still running (full screen)"; kill $p; else exit 1; fi'
running=$?
echo "--- log"; sort /tmp/run.log | uniq -c
if [[ $running -ne 0 ]] || grep -qE 'qrc:.*(Error|ambiguous|is not)|failed to load' /tmp/run.log; then
    echo "FAILED: the dock did not load cleanly"
    exit 1
fi
echo "PASSED"
