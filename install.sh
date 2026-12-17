#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Build an optimised KDock, install it for the current user (~/.local) and start it.
#
#   ./install.sh               install and (re)start
#   ./install.sh --autostart   also start KDock at login
set -euo pipefail
cd "$(dirname "$0")"

prefix="$HOME/.local"
autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/org.kde.kdock.desktop"

gen=()
[[ ! -f build-release/CMakeCache.txt && -x /usr/bin/ninja ]] && gen=(-G Ninja)
cmake -B build-release "${gen[@]}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" -DBUILD_TESTING=OFF
cmake --build build-release --parallel
cmake --install build-release
kbuildsycoca6 >/dev/null 2>&1 || true

# Point the login entry at the installed binary (created if asked for, or if it already exists).
if [[ "${1:-}" == "--autostart" || -f "$autostart" ]]; then
    mkdir -p "$(dirname "$autostart")"
    cat > "$autostart" <<ENTRY
[Desktop Entry]
Type=Application
Name=KDock
Comment=A macOS-style dock for KDE Plasma
Icon=latte-dock
Exec="$prefix/bin/kdock"
OnlyShowIn=KDE;
X-KDE-AutostartPhase=2
ENTRY
fi

# Replace whatever KDock is running with the installed one.
pkill -x kdock 2>/dev/null && sleep 0.6 || true
kstart --application org.kde.kdock >/dev/null 2>&1
echo "KDock installed to $prefix and started."
