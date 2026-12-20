#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Download PowerDock, build it and install it for the current user (~/.local).
# Run it again to update, or to rebuild after a Plasma upgrade. It needs Plasma 6
# (KDE Frameworks 6.10, Qt 6.8 or newer). If packages are missing it shows the
# command for your distribution and asks before running it.
#
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/get.sh | bash -s -- --autostart
#
#   --print-deps            only list the packages this system needs, and stop
#   POWERDOCK_REF=<tag or branch>   install that instead of the newest release
#   POWERDOCK_REPO=<url>            download from somewhere else
set -euo pipefail

die() {
    printf 'PowerDock: %s\n' "$*" >&2
    exit 1
}

# Which package manager's names to use. ID_LIKE covers derived distributions
# (CachyOS, Manjaro, Kubuntu, KDE neon, Nobara...). Not decided by which commands
# exist: Debian has a game called pacman.
family() {
    local like
    like=" $(. "${1:-/etc/os-release}" 2>/dev/null && echo "${ID:-} ${ID_LIKE:-}") " || true
    case $like in
    *" arch "*) echo pacman ;;
    *" debian "* | *" ubuntu "*) echo apt-get ;;
    *" fedora "*) echo dnf ;;
    *suse*) echo zypper ;;
    *" void "*) echo xbps-install ;;
    *" alpine "*) echo apk ;;
    *) echo unknown ;;
    esac
}

os_id() {
    (. /etc/os-release 2>/dev/null && echo "${ID:-}") || true
}

packages() {
    # KDE neon builds Plasma itself and names a few packages its own way.
    if [[ $1 == apt-get && $(os_id) == neon ]]; then
        family_packages "$1" | sed -e 's/ libkscreen-dev / libkf6screen-dev /' \
            -e 's/ libplasmaactivities-dev / plasma-activities-dev /' \
            -e 's/qml6-module-org-kde-ksvg/kf6-ksvg/' \
            -e 's/qml6-module-org-kde-desktop/kf6-qqc2-desktop-style/' \
            -e 's/qml6-module-org-kde-iconthemes/kf6-kiconthemes/'
    else
        family_packages "$1"
    fi
}

# What each family calls the tools, headers and QML modules PowerDock needs.
# scripts/test-distros.sh installs these lists in a container of each and builds.
family_packages() {
    case $1 in
    pacman) echo \
        gcc git cmake extra-cmake-modules ninja qt6-base qt6-declarative \
        kcoreaddons kconfig ki18n kwindowsystem kdbusaddons kcrash kservice kio ksvg kirigami \
        kiconthemes kglobalaccel krunner kpipewire qqc2-desktop-style \
        layer-shell-qt libkscreen libplasma plasma-workspace plasma-activities plasma-activities-stats ;;
    apt-get) echo \
        g++ make git ca-certificates cmake ninja-build extra-cmake-modules pkg-config \
        qt6-base-dev qt6-declarative-dev qt6-declarative-dev-tools \
        libkf6coreaddons-dev libkf6config-dev libkf6i18n-dev libkf6windowsystem-dev libkf6dbusaddons-dev \
        libkf6crash-dev libkf6service-dev libkf6kio-dev libkf6svg-dev libkf6iconthemes-dev \
        libkf6globalaccel-dev libkf6runner-dev libkscreen-dev libplasmaactivities-dev libplasmaactivitiesstats-dev \
        libkirigami-dev liblayershellqtinterface-dev libplasma-dev plasma-workspace-dev plasma-workspace \
        qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtquick-controls qml6-module-qtquick-templates \
        qml6-module-qtquick-layouts qml6-module-qtqml-workerscript qml6-module-qttest \
        qml6-module-org-kde-kirigami qml6-module-org-kde-ksvg qml6-module-org-kde-pipewire \
        qml6-module-org-kde-desktop qml6-module-org-kde-iconthemes ;;
    dnf) echo \
        gcc-c++ git cmake extra-cmake-modules ninja-build pkgconf-pkg-config gettext \
        qt6-qtbase-devel qt6-qtdeclarative-devel \
        kf6-kcoreaddons-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kwindowsystem-devel kf6-kdbusaddons-devel \
        kf6-kcrash-devel kf6-kservice-devel kf6-kio-devel kf6-ksvg-devel kf6-kirigami-devel \
        kf6-kiconthemes-devel kf6-kglobalaccel-devel kf6-krunner-devel kf6-qqc2-desktop-style kpipewire kf6-kitemmodels-devel \
        libkscreen-devel plasma-activities-devel plasma-activities-stats-devel layer-shell-qt-devel \
        libplasma-devel plasma-workspace-devel plasma-workspace ;;
    zypper) echo \
        gcc-c++ git cmake kf6-extra-cmake-modules ninja pkgconf-pkg-config gettext \
        qt6-base-devel qt6-declarative-devel \
        kf6-kcoreaddons-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kwindowsystem-devel kf6-kdbusaddons-devel \
        kf6-kcrash-devel kf6-kservice-devel kf6-kio-devel kf6-ksvg-devel kf6-kirigami-devel \
        kf6-kiconthemes-devel kf6-kglobalaccel-devel kf6-krunner-devel \
        kf6-kirigami-imports kf6-ksvg-imports kf6-kiconthemes-imports kf6-qqc2-desktop-style kpipewire6-imports \
        libkscreen6-devel plasma6-activities-devel plasma6-activities-stats-devel layer-shell-qt6-devel \
        libplasma6-devel libplasma6-components plasma6-workspace-devel plasma6-workspace ;;
    xbps-install) echo \
        gcc make git cmake extra-cmake-modules ninja pkg-config gettext \
        qt6-base-devel qt6-declarative-devel \
        kf6-kcoreaddons-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kwindowsystem-devel kf6-kdbusaddons-devel \
        kf6-kcrash-devel kf6-kservice-devel kf6-kio-devel kf6-ksvg-devel kf6-kirigami-devel \
        kf6-kiconthemes-devel kf6-kglobalaccel-devel kf6-krunner-devel kf6-qqc2-desktop-style kpipewire \
        libkf6screen-devel plasma-activities-devel plasma-activities-stats-devel layer-shell-qt-devel \
        libplasma-devel plasma-workspace-devel plasma-workspace ;;
    apk) echo \
        build-base git cmake extra-cmake-modules samurai pkgconf gettext \
        qt6-qtbase-dev qt6-qtdeclarative-dev \
        kcoreaddons-dev kconfig-dev ki18n-dev kwindowsystem-dev kdbusaddons-dev kcrash-dev kservice-dev \
        kio-dev ksvg-dev kirigami-dev kiconthemes-dev kglobalaccel-dev krunner-dev qqc2-desktop-style kpipewire \
        libkscreen-dev plasma-activities-dev plasma-activities-stats-dev layer-shell-qt-dev \
        libplasma-dev plasma-workspace-dev plasma-workspace ;;
    esac
}

is_installed() {
    case $1 in
    pacman) pacman -T "$2" >/dev/null 2>&1 ;;
    apt-get) [[ $(dpkg-query -W -f='${Status}' "$2" 2>/dev/null) == *"ok installed"* ]] ;;
    dnf | zypper) rpm -q --whatprovides "$2" >/dev/null 2>&1 ;;
    xbps-install) xbps-query "$2" >/dev/null 2>&1 ;;
    apk) apk info -e "$2" >/dev/null 2>&1 ;;
    esac
}

# Ask before using sudo. With curl | bash the script itself arrives on stdin,
# so the answers have to be read from the terminal.
install_missing() {
    local manager=$1 reply="" root=sudo
    local -a command
    shift
    command -v sudo >/dev/null || root=doas
    case $manager in
    # No -y on pacman: refreshing the package list without upgrading can break an Arch system.
    pacman) command=("$root" pacman -S --needed) ;;
    apt-get) command=("$root" apt-get install) ;;
    dnf) command=("$root" dnf install) ;;
    zypper) command=("$root" zypper install) ;;
    xbps-install) command=("$root" xbps-install -S) ;;
    apk) command=("$root" apk add) ;;
    esac
    # An image-based system takes new packages into its next boot, not this one.
    if [[ -e /run/ostree-booted ]]; then
        die "this system is image-based. Add the packages with
  sudo rpm-ostree install $*
then restart and run this again."
    fi
    if command -v transactional-update >/dev/null; then
        die "this system is image-based. Add the packages with
  sudo transactional-update pkg install $*
then restart and run this again."
    fi

    printf 'PowerDock needs some packages that are not installed yet. This installs them:\n  %s %s\n' "${command[*]}" "$*"
    { exec 3</dev/tty; } 2>/dev/null ||
        die "there is no terminal to ask on. Run the command above, then run this again."

    printf 'Run it now? [y/N] ' >&2
    read -r reply <&3 || true
    [[ $reply == [yY] || $reply == [yY][eE][sS] ]] ||
        die "nothing was installed. Run the command above yourself, then run this again."

    "${command[@]}" "$@" <&3 ||
        die "the packages were not installed. Update your system first, then run this again. If a package
cannot be found, this release of your distribution may not have Plasma 6."
    exec 3<&-
}

# Everything runs from main, so a download that is cut off does nothing.
main() {
    local repo="${POWERDOCK_REPO:-https://github.com/Haseeb3011/powerdock.git}"
    local source_dir="${XDG_CACHE_HOME:-$HOME/.cache}/powerdock/source"
    local ref="${POWERDOCK_REF:-}"
    local arg manager package tags commit id="" print_deps=0
    local -a missing=() pass=()

    for arg in "$@"; do
        case $arg in
        --autostart) pass+=("$arg") ;;
        --print-deps) print_deps=1 ;;
        *) die "unknown option: $arg (the options are --autostart and --print-deps)" ;;
        esac
    done

    manager=$(family)
    if ((print_deps)); then
        [[ $manager != unknown ]] || die "no package list for this distribution."
        packages "$manager" | tr ' ' '\n'
        return
    fi

    [[ $EUID -ne 0 ]] || die "run this as your own user, not as root: it installs into your home folder."
    [[ ! -e /usr/bin/powerdock ]] || die "PowerDock is already installed as a package. Update it with your package manager."
    [[ ${XDG_SESSION_TYPE:-} == wayland ]] || echo "Warning: PowerDock needs a Plasma 6 Wayland session."
    id=$(os_id)
    [[ $id != nixos ]] || die "on NixOS, install the flake instead: see docs/INSTALL.md in the repository."
    [[ $id != steamos ]] || die "SteamOS keeps its system read-only and ships no build headers; it is not supported."

    if [[ $manager != unknown ]]; then
        for package in $(packages "$manager"); do
            is_installed "$manager" "$package" || missing+=("$package")
        done
        ((${#missing[@]} == 0)) || install_missing "$manager" "${missing[@]}"
    else
        echo "Warning: no package list for this distribution. Trying the build anyway; if it fails,"
        echo "install the development packages of what the error names (see docs/INSTALL.md in the repository)."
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
    "$source_dir/install.sh" "${pass[@]}" </dev/null
}

main "$@"
