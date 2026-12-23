#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# data/update/swap.sh, with stand-ins for the dock: no bus, nothing started or stopped.
set -euo pipefail
. "$(dirname "$0")/../data/update/swap.sh"
t=$(mktemp -d)
trap 'rm -rf "${t:?}"' EXIT
export HOME=$t XDG_RUNTIME_DIR=$t

failed=0
is() { # what, got, wanted
    [[ $2 == "$3" ]] || { echo "FAILED: $1: got '$2', wanted '$3'"; failed=1; }
}

install_version() {
    mkdir -p "$t/prefix/bin" "$t/prefix/share/powerdock"
    echo "program $1" >"$t/prefix/bin/powerdock"
    chmod +x "$t/prefix/bin/powerdock"
    echo "$1" >"$t/prefix/share/powerdock/version"
}

real_start=$(declare -f start_dock)

# The stand-ins.
dock_pid() { echo "$RUNNING"; }
kreadconfig6() { echo "$ENABLED"; }
stop_dock() { calls+=" stop"; }
start_dock() { calls+=" start:$(cat "$1/bin/powerdock")"; }
dock_stays_up() { [[ $(cat "$1/bin/powerdock") == "$GOOD" ]]; }

try() { # running pid, enabled, the program that would stay up
    RUNNING=$1 ENABLED=$2 GOOD=$3 calls="" code=0
    install_version 1
    save_files "$t/prefix" "$t/kept"
    install_version 2
    switch_dock "$t/prefix" "$t/kept" >/dev/null || code=$?
}

try 42 true "program 2"
is "a good update: result" "$code" 0
is "a good update: program" "$(cat "$t/prefix/bin/powerdock")" "program 2"
is "a good update: calls" "$calls" " stop start:program 2"

try 42 true "program 1"
is "a bad update: result" "$code" 3
is "a bad update: program" "$(cat "$t/prefix/bin/powerdock")" "program 1"
is "a bad update: version" "$(cat "$t/prefix/share/powerdock/version")" 1
is "a bad update: calls" "$calls" " stop start:program 2 stop start:program 1"
[[ -x $t/prefix/bin/powerdock ]] || is "a bad update: still a program" no yes

try "" false none
is "turned off and not running: result" "$code" 0
is "turned off and not running: calls" "$calls" " stop"

# A first installation has nothing to go back to.
rm -rf "${t:?}/prefix" "${t:?}/kept"
RUNNING=42 ENABLED=true GOOD=none calls="" code=0
save_files "$t/prefix" "$t/kept"
install_version 2
switch_dock "$t/prefix" "$t/kept" >/dev/null || code=$?
is "a first install that does not start" "$code" 1

# An older release is never put over a newer copy unasked (BUG-116).
older 0.3.0 0.3.0.1 || is "0.3.0 before 0.3.0.1" no yes
older 0.9.0 0.10.0 || is "0.9.0 before 0.10.0" no yes
older 0.4.0 0.4.0 && is "a version before itself" yes no
older 0.4.1 0.4.0 && is "0.4.1 before 0.4.0" yes no

# The dock is started without the installer's variables (BUG-113).
eval "$real_start"
kstart() { seen="${POWERDOCK_REF-none} ${POWERDOCK_JOBS-none}" && echo "$seen" >"$t/seen"; }
export POWERDOCK_REF=v1 POWERDOCK_JOBS=2
start_dock "$t/prefix"
is "variables the dock gets" "$(cat "$t/seen")" "none none"

exit $failed
