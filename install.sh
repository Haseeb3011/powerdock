#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Build an optimised PowerDock, install it for the current user (~/.local) and start it.
#
#   ./install.sh               install and (re)start
#   ./install.sh --autostart   also start PowerDock at login
set -euo pipefail
cd "$(dirname "$0")"
. data/update/swap.sh

prefix="$HOME/.local"
autostart="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/io.github.haseeb3011.powerdock.desktop"

gen=()
[[ ! -f build-release/CMakeCache.txt && -x /usr/bin/ninja ]] && gen=(-G Ninja)
cmake -B build-release "${gen[@]}" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$prefix" -DBUILD_TESTING=OFF || exit 1
# A number: with Makefiles a bare --parallel starts every job at once.
cmake --build build-release --parallel "${POWERDOCK_JOBS:-$(nproc)}" || exit 1 # never 3, which means rolled back
# Does the new program run at all? (A missing library shows here.)
QT_QPA_PLATFORM=offscreen build-release/bin/powerdock --version >/dev/null || {
    echo "PowerDock: the new build does not run. Nothing was changed." >&2
    exit 1
}

version=$(sed -n 's/^CMAKE_PROJECT_VERSION:[A-Z]*=//p' build-release/CMakeCache.txt)
kept="$prefix/share/powerdock"
save_files "$prefix" "$kept/swap"
if ! cmake --install build-release || ! echo "$version" >"$kept/version"; then
    put_back "$prefix" "$kept/swap" && echo "PowerDock: could not install; put back what was there." >&2
    exit 1
fi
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

# Make the new one, keep the old one, swap them, and go back if the new one does not
# stay up (ADR-102). Until the swap the installed PowerDock is not touched.
code=0
switch_dock "$prefix" "$kept/swap" || code=$?
# The version before, to go back to by hand. A rebuild of the same one keeps the older.
if ((code == 0)) && [[ -x $kept/swap/bin/powerdock && $(cat "$kept/swap/share/powerdock/version" 2>/dev/null) != "$version" ]]; then
    rm -rf "${kept:?}/previous"
    mv "$kept/swap" "$kept/previous"
fi
rm -rf "${kept:?}/swap"
exit "$code"
