# SPDX-License-Identifier: GPL-2.0-or-later
# Swapping one installed PowerDock for another without ending up with none (ADR-102).
# Sourced by install.sh and update.sh.

dock_name=io.github.haseeb3011.powerdock

# What an installation is made of, below the prefix.
dock_files=(
    bin/powerdock
    share/applications/$dock_name.desktop
    share/icons/hicolor/scalable/apps/$dock_name.svg
    share/icons/hicolor/16x16/apps/$dock_name.svg
    share/icons/hicolor/22x22/apps/$dock_name.svg
    share/powerdock/update.sh
    share/powerdock/swap.sh
    share/powerdock/version
)

# Whether version $1 comes before version $2.
older() {
    [[ $1 != "$2" && $(printf '%s\n' "$1" "$2" | sort -V | head -n 1) == "$1" ]]
}

# Copy the installation at prefix $1 into folder $2, which holds nothing else.
save_files() {
    local file
    rm -rf "${2:?}"
    [[ -x $1/bin/powerdock ]] || return 0
    for file in "${dock_files[@]}"; do
        [[ -f $1/$file ]] || continue
        mkdir -p "$2/$(dirname "$file")"
        cp -p "$1/$file" "$2/$file"
    done
}

# Put what save_files kept in folder $2 back at prefix $1. Each file arrives beside its
# place and is renamed into it, so none is ever half written.
put_back() {
    local file
    [[ -x $2/bin/powerdock ]] || return 1
    for file in "${dock_files[@]}"; do
        [[ -f $2/$file ]] || continue
        mkdir -p "$1/$(dirname "$file")"
        cp -p "$2/$file" "$1/$file.new" && mv -f "$1/$file.new" "$1/$file" || return 1
    done
}

# The process of the dock in this session: whoever owns PowerDock's name on the bus.
dock_pid() {
    dbus-send --session --print-reply=literal --reply-timeout=2000 --dest=org.freedesktop.DBus \
        /org/freedesktop/DBus org.freedesktop.DBus.GetConnectionUnixProcessID \
        "string:$dock_name" 2>/dev/null | awk '{ print $NF }' || true
}

# Stop this session's dock, and any other started from prefix $1. Never by name: that
# would reach a dock in another session.
stop_dock() {
    local pid process i
    pid=$(dock_pid)
    for process in /proc/[0-9]*; do
        [[ $process/exe -ef $1/bin/powerdock ]] && pid+=" ${process#/proc/}"
    done
    [[ -n ${pid// /} ]] || return 0
    kill $pid 2>/dev/null || true
    for ((i = 0; i < 50; i++)); do
        kill -0 $pid 2>/dev/null || [[ -n $(dock_pid) ]] || return 0
        sleep 0.1
    done
}

# Start the dock of prefix $1 so that it outlives whoever runs this. Descriptor 9 is
# update.sh's lock, which the dock must not hold on to.
start_dock() {
    # What told the installer which version to build. Every app opened from the dock
    # would inherit it, and a later install from one of them would follow it (BUG-113).
    unset POWERDOCK_REF POWERDOCK_JOBS
    rm -f "${XDG_RUNTIME_DIR:-/tmp}/powerdock-starts" # crashes of the one before don't count
    kstart --application "$dock_name" >/dev/null 2>&1 9>&- && return 0
    [[ -n ${WAYLAND_DISPLAY:-} ]] || return 1
    systemd-run --user --collect --quiet "$1/bin/powerdock" >/dev/null 2>&1 9>&- && return 0
    setsid "$1/bin/powerdock" >/dev/null 2>&1 </dev/null 9>&- &
}

# Whether the dock of prefix $1 comes up and stays up. A crash at the start ends the
# process, and KDE's restart gives the next one another number.
dock_stays_up() {
    local pid="" i
    # With nothing to ask (no dbus-send, or no session to reach) it is taken as good.
    dbus-send --session --print-reply --reply-timeout=2000 --dest=org.freedesktop.DBus \
        /org/freedesktop/DBus org.freedesktop.DBus.GetId >/dev/null 2>&1 || return 0
    for ((i = 0; i < 60; i++)); do
        pid=$(dock_pid)
        [[ -n $pid && /proc/$pid/exe -ef $1/bin/powerdock ]] && break
        pid=""
        sleep 0.5
    done
    [[ -n $pid ]] || return 1
    sleep "${POWERDOCK_SETTLE:-8}"
    [[ $(dock_pid) == "$pid" ]]
}

# The new files are in place at prefix $1, and folder $2 holds the ones before. Start
# the new dock; if it does not stay up, put the old one back and return 3.
switch_dock() {
    local was off
    was=$(dock_pid)
    off=$(kreadconfig6 --file powerdockrc --group General --key DockEnabled 2>/dev/null || true)
    stop_dock "$1"
    if [[ $off == false && -z $was ]]; then
        echo "PowerDock installed to $1. It is turned off."
    elif ! start_dock "$1"; then
        echo "PowerDock installed to $1. Open PowerDock from your app launcher to start it."
    elif [[ $off == false ]] || dock_stays_up "$1"; then
        echo "PowerDock installed to $1 and started."
    elif put_back "$1" "$2"; then
        echo "The new version did not start. Bringing back the one from before..."
        stop_dock "$1"
        start_dock "$1" || true
        return 3
    else
        echo "PowerDock installed to $1, but it did not start. See: journalctl --user -t powerdock"
        return 1
    fi
}
