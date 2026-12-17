#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Runs inside the test desktop's private D-Bus session: a nested KWin, then
# whatever `nest sh` sends.
N=$1 WIDTH=$2 HEIGHT=$3 SCREENS=$4
KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 \
    kwin_wayland --virtual --width "$WIDTH" --height "$HEIGHT" --output-count "$SCREENS" \
    --no-lockscreen --socket wayland-pdtest > "$N/kwin.log" 2>&1 &
kwin=$!
for _ in $(seq 50); do [[ -S $XDG_RUNTIME_DIR/wayland-pdtest ]] && break; sleep 0.2; done
sleep 2
kbuildsycoca6 > /dev/null 2>&1
# The one pointer and keyboard of this desktop. Held open for reading and
# writing, the pipe never runs out.
exec 3<> "$N/input"
"$N/inject" "$N/input.done" <&3 > "$N/inject.log" 2>&1 &
sleep 0.3
touch "$N/ready"
while kill -0 $kwin 2>/dev/null && [[ ! -e $N/stop ]]; do
    if [[ -e $N/next.sh ]]; then
        mv "$N/next.sh" "$N/running.sh"
        bash "$N/running.sh" > "$N/out.log" 2>&1
        rm -f "$N/running.sh"
    fi
    sleep 0.05
done
rm -f "$N/ready"
# By its full path: your own dock has the same name.
pkill -f "^$N/prefix/bin/powerdock" 2>/dev/null
kill $kwin 2>/dev/null
