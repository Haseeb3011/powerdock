#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Build an optimised PowerDock, install it for the current user (~/.local) and start it.
#
#   ./install.sh               install and (re)start
#   ./install.sh --autostart   also start PowerDock at login
set -euo pipefail
cd "$(dirname "$0")"

prefix="$HOME/.local"
autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/io.github.haseeb3011.powerdock.desktop"

gen=()
[[ ! -f build-release/CMakeCache.txt && -x /usr/bin/ninja ]] && gen=(-G Ninja)
cmake -B build-release "${gen[@]}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" -DBUILD_TESTING=OFF
# A number: with Makefiles a bare --parallel starts every job at once.
cmake --build build-release --parallel "$(nproc)"
cmake --install build-release
kbuildsycoca6 >/dev/null 2>&1 || true

# Point the login entry at the installed binary (created if asked for, or if it already exists).
if [[ "${1:-}" == "--autostart" || -f "$autostart" ]]; then
    mkdir -p "$(dirname "$autostart")"
    cat > "$autostart" <<ENTRY
[Desktop Entry]
Type=Application
Name=PowerDock
Comment=A macOS-style dock for KDE Plasma
Icon=io.github.haseeb3011.powerdock
Exec="$prefix/bin/powerdock"
OnlyShowIn=KDE;
X-KDE-AutostartPhase=2
ENTRY
fi

# Replace whatever PowerDock is running with the installed one.
pkill -x powerdock 2>/dev/null && sleep 0.6 || true
# Not every distribution installs kstart, and there may be no session to start in.
if kstart --application io.github.haseeb3011.powerdock >/dev/null 2>&1; then
    echo "PowerDock installed to $prefix and started."
elif [[ -n ${WAYLAND_DISPLAY:-} ]]; then
    setsid "$prefix/bin/powerdock" >/dev/null 2>&1 </dev/null &
    echo "PowerDock installed to $prefix and started."
else
    echo "PowerDock installed to $prefix. Open PowerDock from your app launcher to start it."
fi
