#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Build PowerDock and run it from the build tree.
set -euo pipefail
cd "$(dirname "$0")"
if [[ ! -f build/CMakeCache.txt ]]; then
    gen=()
    [[ -x /usr/bin/ninja ]] && gen=(-G Ninja)
    cmake -B build "${gen[@]}" -DCMAKE_BUILD_TYPE=Debug
fi
cmake --build build --parallel
# Replace an already running instance (KDBusService makes it unique).
pkill -x powerdock 2>/dev/null && sleep 0.3 || true
# Qt logs to the journal by default; show warnings in the terminal instead.
export QT_FORCE_STDERR_LOGGING=1
exec ./build/bin/powerdock "$@"
