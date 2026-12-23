#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
# Update the PowerDock in ~/.local, apart from the dock it replaces (ADR-102). The
# settings window runs it, and so does "Update or Repair" in the application menu.
#
#   update.sh            build and install the newest release
#   update.sh v0.4.1     that release
#   update.sh --back     go back to the version before the last update
#
# Progress is in ~/.local/state/powerdock/update.log, the outcome in update there.
set -euo pipefail

# Never waited for long: with nothing to receive it, a notification can hang for half a minute.
say() {
    command -v notify-send >/dev/null &&
        timeout 5 notify-send -a PowerDock -i io.github.haseeb3011.powerdock "PowerDock" "$1" 9>&- || true
}

# $1 running, done, back, rolledback or failed; $2 the version it is about.
record() {
    printf 'state=%s\nversion=%s\npid=%s\n' "$1" "${2#v}" "$$" >"$state_dir/update.new"
    mv -f "$state_dir/update.new" "$state_dir/update"
}

finish() {
    record "$1" "$2"
    say "$3"
}

# Everything runs from main: an update replaces this file while it runs.
main() {
    local here prefix="$HOME/.local" repo="${POWERDOCK_REPO:-https://github.com/Haseeb3011/powerdock.git}"
    local source_dir="${XDG_CACHE_HOME:-$HOME/.cache}/powerdock/source"
    local previous="$prefix/share/powerdock/previous"
    local ref="${1:-}" tags script code=0 version installed
    here=$(cd "$(dirname "$0")" && pwd)
    . "$here/swap.sh"

    state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/powerdock"
    mkdir -p "$state_dir"
    if command -v flock >/dev/null; then
        exec 9>"$state_dir/lock"
        flock -n 9 || { echo "PowerDock is being updated already."; exit 1; }
    fi
    [[ -t 1 ]] || exec >"$state_dir/update.log" 2>&1

    if [[ $ref == --back ]]; then
        version=$(cat "$previous/share/powerdock/version" 2>/dev/null || true)
        record running "$version"
        # The same swap as an update: a version that does not stay up is not kept.
        save_files "$prefix" "$prefix/share/powerdock/swap"
        put_back "$prefix" "$previous" || {
            finish failed "$version" "Could not go back to the version before."
            return 1
        }
        switch_dock "$prefix" "$prefix/share/powerdock/swap" || code=$?
        rm -rf "${prefix:?}/share/powerdock/swap"
        case $code in
        0)
            rm -rf "${previous:?}"
            finish back "$version" "Back on version $version."
            ;;
        3) finish rolledback "$version" "Version $version did not start, so the one you had is back." ;;
        *) finish failed "$version" "Could not go back to the version before." ;;
        esac
        return "$code"
    fi

    record running "$ref"
    trap 'finish failed "$ref" "The update did not work. PowerDock is as it was."' ERR
    if [[ -z $ref ]]; then
        tags=$(git ls-remote --tags --refs --sort=-v:refname "$repo" 'v*')
        ref=${tags%%$'\n'*}
        ref=${ref##*refs/tags/}
        # "Update or Repair" must not put an older release over a newer copy (BUG-116).
        installed=$(cat "$prefix/share/powerdock/version" 2>/dev/null || true)
        if [[ -n $installed ]] && older "${ref#v}" "$installed"; then
            rm -f "$state_dir/update"
            echo "PowerDock $installed is newer than the newest release, ${ref#v}."
            say "Version $installed is newer than the newest release, so nothing was changed."
            return 0
        fi
        record running "$ref"
    fi
    echo "Downloading..."
    say "Building ${ref#v}. The dock keeps running meanwhile."

    if [[ -d $source_dir/.git ]]; then
        git -C "$source_dir" remote set-url origin "$repo"
        git -C "$source_dir" fetch --quiet --force --tags --prune origin
    else
        mkdir -p "$(dirname "$source_dir")"
        git clone --quiet "$repo" "$source_dir"
    fi
    # The new release's own installer, which knows what that release needs.
    script=$(mktemp)
    git -C "$source_dir" show "$ref:get.sh" >"$script"
    trap - ERR

    # Half the processors, at low priority: the desktop stays usable.
    POWERDOCK_REF=$ref POWERDOCK_JOBS=$((($(nproc) + 1) / 2)) \
        nice -n 10 bash "$script" 9>&- || code=$?
    rm -f "$script"
    case $code in
    0) finish done "$ref" "Updated to version ${ref#v}." ;;
    3) finish rolledback "$ref" "Version ${ref#v} did not start, so the one you had is back." ;;
    *) finish failed "$ref" "The update did not work. PowerDock is as it was." ;;
    esac
    return "$code"
}

main "$@"
