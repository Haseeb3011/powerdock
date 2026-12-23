#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Remove PowerDock for the current user: give back the Super key, remove the
# login entry and delete what was installed into ~/.local. Settings are kept
# unless you ask otherwise. It never uses sudo.
#
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/uninstall.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/Haseeb3011/powerdock/main/uninstall.sh | bash -s -- --purge
#
#   --purge   also delete your PowerDock settings
set -euo pipefail

die() {
    printf 'PowerDock: %s\n' "$*" >&2
    exit 1
}

# Everything runs from main, so a download that is cut off does nothing.
main() {
    local config="${XDG_CONFIG_HOME:-$HOME/.config}"
    local cache="${XDG_CACHE_HOME:-$HOME/.cache}"
    local purge=0 program="" candidate arg

    for arg in "$@"; do
        [[ $arg == --purge ]] || die "unknown option: $arg (the only option is --purge)"
        purge=1
    done
    [[ $EUID -ne 0 ]] || die "run this as your own user, not as root."

    pkill -U "$(id -u)" -x powerdock 2>/dev/null && sleep 1 || true

    # The last one is wherever else a package put it (Nix profiles, for instance).
    for candidate in "$HOME/.local/bin/powerdock" /usr/bin/powerdock "$(command -v powerdock || true)"; do
        if [[ -x $candidate ]]; then
            program=$candidate
            break
        fi
    done
    # The program itself knows who had the Super key before it.
    if [[ -z $program ]] || ! QT_QPA_PLATFORM=offscreen "$program" --cleanup; then
        echo "Could not give the Super key back automatically."
        echo "Set it under System Settings → Keyboard → Shortcuts."
    fi

    rm -f "$HOME/.local/bin/powerdock" \
        "$HOME/.local/share/applications/io.github.haseeb3011.powerdock.desktop" \
        "$config/autostart/io.github.haseeb3011.powerdock.desktop" \
        "$HOME"/.local/share/icons/hicolor/{scalable,16x16,22x22}/apps/io.github.haseeb3011.powerdock.svg
    rm -rf "$cache/powerdock" "$HOME/.local/share/powerdock" "${XDG_STATE_HOME:-$HOME/.local/state}/powerdock"
    kbuildsycoca6 >/dev/null 2>&1 || true

    if ((purge)); then
        rm -f "$config/powerdockrc"
        echo "Removed your PowerDock settings."
    else
        echo "Kept your settings in $config/powerdockrc (use --purge to delete them)."
    fi

    if [[ -e /usr/bin/powerdock ]]; then
        echo "PowerDock is also installed as a package. Remove it with your package manager"
        echo "(on Arch: sudo pacman -R powerdock) to finish."
    else
        echo "PowerDock is uninstalled."
    fi
}

main "$@"
