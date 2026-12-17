#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Download PowerDock, build it and install it for the current user (~/.local).
# Run it again to update, or to rebuild after a Plasma upgrade.
#
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash -s -- --autostart
#
#   POWERDOCK_REF=<tag or branch>   install that instead of the newest release
#   POWERDOCK_REPO=<url>            download from somewhere else
set -euo pipefail

die() {
    printf 'PowerDock: %s\n' "$*" >&2
    exit 1
}

# Everything runs from main, so a download that is cut off does nothing.
main() {
    local repo="${POWERDOCK_REPO:-https://github.com/Haseeb3011/powerdock.git}"
    local source_dir="${XDG_CACHE_HOME:-$HOME/.cache}/powerdock/source"
    local ref="${POWERDOCK_REF:-}"
    local arg tags missing commit

    for arg in "$@"; do
        [[ $arg == --autostart ]] || die "unknown option: $arg (the only option is --autostart)"
    done

    [[ $EUID -ne 0 ]] || die "run this as your own user, not as root: it installs into your home folder."
    [[ ! -e /usr/bin/powerdock ]] || die "PowerDock is already installed as a package. Update it with your package manager."
    [[ ${XDG_SESSION_TYPE:-} == wayland ]] || echo "Warning: PowerDock needs a Plasma 6 Wayland session."

    # Never run sudo from a piped script: say what is missing and stop.
    if command -v pacman >/dev/null; then
        missing=$(pacman -T gcc git cmake extra-cmake-modules ninja qt6-base qt6-declarative \
            kcoreaddons kconfig ki18n kwindowsystem kdbusaddons kcrash kservice kio ksvg kirigami \
            kiconthemes kglobalaccel kpipewire qqc2-desktop-style layer-shell-qt libplasma plasma-workspace) || true
        if [[ -n $missing ]]; then
            die "some packages are missing. Install them, then run this again:
  sudo pacman -S --needed $(echo $missing)"
        fi
    else
        echo "Warning: PowerDock has only been tested on Arch-based systems. Trying the build anyway."
        for arg in git cmake; do
            command -v "$arg" >/dev/null || die "please install $arg first."
        done
    fi

    if [[ -z $ref ]]; then
        tags=$(git ls-remote --tags --refs --sort=-v:refname "$repo" 'v*') || die "could not reach $repo"
        ref=${tags%%$'\n'*}
        ref=${ref##*refs/tags/}
        ref=${ref:-main}
    fi

    if [[ -d $source_dir/.git ]]; then
        git -C "$source_dir" remote set-url origin "$repo"
        git -C "$source_dir" fetch --quiet --force --tags --prune origin || die "could not download from $repo"
    else
        mkdir -p "$(dirname "$source_dir")"
        git clone --quiet "$repo" "$source_dir" || die "could not download from $repo"
    fi

    commit=$(git -C "$source_dir" rev-parse --quiet --verify "origin/$ref^{commit}" ||
        git -C "$source_dir" rev-parse --quiet --verify "$ref^{commit}") || die "there is no version called $ref"
    git -C "$source_dir" checkout --quiet --force --detach "$commit"

    echo "Building PowerDock $ref..."
    # Start clean: after a Plasma upgrade an old build may not notice the new libraries.
    rm -rf "$source_dir/build-release"
    "$source_dir/install.sh" "$@" </dev/null
}

main "$@"
