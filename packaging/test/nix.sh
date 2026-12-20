#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# Runs inside a nixos/nix container (see scripts/test-distros.sh): build the flake
# and start the dock without a screen, to catch a QML module the wrapper misses.
set -eu
nix_() {
    nix --extra-experimental-features nix-command --extra-experimental-features flakes \
        --option filter-syscalls false --option http-connections 50 --option max-substitution-jobs 32 "$@"
}

rm -rf /tmp/s && cp -r /src /tmp/s && rm -rf /tmp/s/.git /tmp/s/build /tmp/s/build-release && cd /tmp/s
nix_ build path:/tmp/s
export QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 LANG=C.UTF-8 XDG_RUNTIME_DIR=/tmp/run HOME=/tmp/home
mkdir -p -m 700 /tmp/run /tmp/home
./result/bin/powerdock --version

cat >/tmp/start.sh <<'INNER'
/tmp/s/result/bin/powerdock >/tmp/run.log 2>&1 & p=$!
sleep 8; /tmp/s/result/bin/powerdock --launcher >>/tmp/run.log 2>&1
sleep 4
kill -0 $p 2>/dev/null || exit 1
echo "dock still running"
kill $p
INNER
running=0
nix_ shell nixpkgs#dbus -c sh -c \
    'dbus-run-session --config-file="$(dirname "$(dirname "$(command -v dbus-daemon)")")/share/dbus-1/session.conf" -- sh /tmp/start.sh' ||
    running=1
echo "--- log"; sort /tmp/run.log | uniq -c
if [ $running -ne 0 ] || grep -qE 'qrc:.*(Error|ambiguous|is not)|failed to load' /tmp/run.log; then
    echo "FAILED: the dock did not load cleanly"
    exit 1
fi
echo "PASSED"
