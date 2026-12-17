#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Build, test and start PowerDock on an older KDE (Debian 13) in a container.
# Run it before every release. It needs Docker and installs nothing on the host.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
docker build -q -t powerdock-test:debian13 - < "$repo/packaging/test/debian13.Dockerfile"
docker run --rm -v "$repo:/src:ro" powerdock-test:debian13 bash /src/packaging/test/check.sh
