#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-or-later
# Runs as root inside a container (see scripts/test-distros.sh), with the source
# on /src. "deps" installs exactly what get.sh would ask for, without recommended
# extras, so that a package the list forgets shows up; "check" builds and runs.
set -e

# There is no current KDE neon image. Ubuntu 24.04 with neon's own archive is how
# neon is made, and neon's base-files is what makes it call itself neon.
add_neon() {
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq ca-certificates curl gnupg
    curl -fsSL https://archive.neon.kde.org/public.key | gpg --dearmor -o /usr/share/keyrings/neon.gpg
    echo "deb [signed-by=/usr/share/keyrings/neon.gpg] http://archive.neon.kde.org/user noble main" \
        >/etc/apt/sources.list.d/neon.list
    apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq base-files
}

deps() {
    [ -z "${NEON:-}" ] || add_neon
    # get.sh is a bash script, and a bare image may not have bash yet.
    if command -v apt-get >/dev/null; then
        apt-get update -qq
    elif command -v zypper >/dev/null; then
        # The download mirrors time out now and then.
        printf 'download.transfer_timeout = 600\n' >>/etc/zypp/zypp.conf
        for attempt in 1 2 3; do
            zypper -n -q refresh >/dev/null && break
        done
    elif command -v xbps-install >/dev/null; then
        # A Void image is updated as a whole before anything is added to it.
        xbps-install -Syu -y xbps >/dev/null
        xbps-install -Syu -y >/dev/null
        command -v bash >/dev/null || xbps-install -y bash >/dev/null
    elif command -v apk >/dev/null; then
        command -v bash >/dev/null || apk add -q bash
    fi
    list=$(bash /src/get.sh --print-deps)
    # The extras are only for this test: a session bus to start the dock on.
    if command -v pacman >/dev/null; then
        pacman -Syu --noconfirm --needed $list dbus
    elif command -v apt-get >/dev/null; then
        DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $list dbus dbus-x11
    elif command -v dnf >/dev/null; then
        dnf install -y --setopt=install_weak_deps=False $list dbus-daemon
    elif command -v zypper >/dev/null; then
        zypper -n install --no-recommends $list dbus-1-daemon
    elif command -v xbps-install >/dev/null; then
        xbps-install -y $list dbus
    else
        apk add $list dbus
    fi
    echo "DEPS OK"
}

case ${1:-all} in
deps) deps ;;
check) exec bash /src/packaging/test/check.sh ;;
all) deps && exec bash /src/packaging/test/check.sh ;;
esac
