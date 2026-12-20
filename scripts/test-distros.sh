#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Install get.sh's package list, build, test, install and start PowerDock in a
# container of each distribution. Needs Docker and installs nothing on the host.
#
#   scripts/test-distros.sh                 all but NixOS, one after another
#   scripts/test-distros.sh fedora alpine   only these
#   scripts/test-distros.sh nixos           the flake (can take an hour)
#
# Downloads a few GB each time. Logs are kept in /tmp/powerdock-distros/.
set -uo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
logs=/tmp/powerdock-distros
mkdir -p "$logs"

declare -A image=(
    [arch]=archlinux:latest
    [fedora]=fedora:latest
    [tumbleweed]=opensuse/tumbleweed:latest
    [ubuntu]=ubuntu:latest
    [debian]=debian:trixie
    [alpine]=alpine:edge
    [void]=ghcr.io/void-linux/void-glibc-full:latest
    [neon]=ubuntu:24.04
    [nixos]=nixos/nix:latest
)
(($#)) || set -- arch fedora tumbleweed ubuntu debian neon alpine void

failed=0
for name in "$@"; do
    [[ -n ${image[$name]:-} ]] || { echo "unknown distribution: $name (${!image[*]})"; exit 1; }
    script=distro.sh environment=()
    [[ $name != nixos ]] || script=nix.sh
    [[ $name != neon ]] || environment=(-e NEON=1)
    if docker run --rm --pull always "${environment[@]}" -v "$repo:/src:ro" "${image[$name]}" \
        sh "/src/packaging/test/$script" >"$logs/$name.log" 2>&1; then
        echo "$name: passed"
    else
        echo "$name: FAILED, see $logs/$name.log"
        failed=1
    fi
done
exit $failed
