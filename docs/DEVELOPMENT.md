# Development guide

How to set up, build, run, debug and extend PowerDock. For a change to the program, start with [MAINTAINING.md](MAINTAINING.md).

## 1. Development environment

PowerDock was built and tested on this setup:

| Component | Version |
|---|---|
| Distribution | CachyOS (Arch-based), kernel 7.3 |
| Plasma / KWin | 6.8.4, **Wayland** session |
| KDE Frameworks | 6.33 |
| Qt | 6.12.1 |
| GPU / screen | Intel UHD 630, one 1920×1080 output at 100% scale |
| Theming in use | Plasma Style MacTahoe-Dark, widget style Kvantum, custom accent colour |

That is the only real desktop it has run on. Other distributions are built and started in containers (below).

## 2. Dependencies

On any supported distribution, `./get.sh --print-deps` lists the packages. The lists live in `family_packages()` in `get.sh`, one per package manager (`packages()` changes a few names for KDE neon). A new dependency goes into **every** list there, into `packaging/aur/PKGBUILD`, `packaging/nix/package.nix` and `packaging/test/debian13.Dockerfile`. A newly supported distribution also goes into the table in [INSTALL.md](INSTALL.md#distributions) and the README. Then check the lists:

```sh
scripts/test-distros.sh                 # all but NixOS, one after another; several GB of downloads
scripts/test-distros.sh fedora alpine   # or some of them
scripts/test-distros.sh nixos           # the flake; can take an hour
```

Each run takes a fresh image, installs exactly the list without recommended or weak extras, builds, runs the tests, runs `install.sh` into an empty home and starts the installed dock in both launcher styles without a screen (`packaging/test/distro.sh`, `check.sh`). KDE neon is Ubuntu 24.04 with neon's own archive added. NixOS builds the flake and starts the result (`packaging/test/nix.sh`).

On Arch or CachyOS with a Plasma desktop, the Qt, KF6, libplasma, plasma-workspace (LibTaskManager), libkscreen, KRunner, plasma-activities, plasma-activities-stats and layer-shell-qt libraries **and their headers** are already installed. Only these are needed on top:

```sh
sudo pacman -S extra-cmake-modules ninja
```

`extra-cmake-modules` is required. Without it CMake fails inside KF6CoreAddons. `ninja` is optional; `run.sh` falls back to Make.

## 3. Building and running

```sh
./run.sh                     # the normal loop: build and (re)start the dock
```

`run.sh` configures a Debug build in `build/` on the first run (Ninja if available), builds with all cores, stops a running `powerdock`, sets `QT_FORCE_STDERR_LOGGING=1` and runs the new binary in the foreground. Stop it with Ctrl+C.

Manual equivalent:

```sh
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build
QT_FORCE_STDERR_LOGGING=1 ./build/bin/powerdock
```

`compile_commands.json` is written to `build/` for editors and clang tools.

### Installing

```sh
./install.sh               # Release build, install to ~/.local, restart
./install.sh --autostart   # also start at login
```

It installs `~/.local/bin/powerdock` and `~/.local/share/applications/io.github.haseeb3011.powerdock.desktop`.

To remove: `./uninstall.sh` (add `--purge` to delete the settings too). To test it without touching your own dock and shortcuts, run it under `dbus-run-session` with a temporary `HOME`, a stand-in `org.kde.kglobalaccel` service and a stand-in `pkill`.

## 4. Testing

```sh
ctest --test-dir build --output-on-failure
```

Details and the manual checklist are in [TESTING.md](TESTING.md).

## 5. Debugging

| Need | Command |
|---|---|
| Errors and `console.log` from a running dock | `journalctl --user -t powerdock -f` |
| Same, in the terminal | `QT_FORCE_STDERR_LOGGING=1 ./build/bin/powerdock` |
| Is it running? | `pgrep -a powerdock` |
| Current settings | `cat ~/.config/powerdockrc` |
| Wayland protocol traffic (blur, masks, layer-shell) | `WAYLAND_DEBUG=1 ./build/bin/powerdock 2> wl.log` |
| Screenshot without interaction | `spectacle -b -n -f -o shot.png` |
| Fake badges | `scripts/test-badges.py` (see `--help`) |
| Open or close the launcher | `powerdock --launcher` |
| Open a window preview without the mouse (previews must be on) | `powerdock --preview code` (stays 12 s) |
| Reset PowerDock's settings | quit PowerDock, then `rm ~/.config/powerdockrc` (pins are re-imported) |

**Important:** on a systemd session Qt logs to the journal, not the terminal. A dock that "silently" fails to start has almost always logged a QML error there ([BUG-006](BUGS.md#bug-006-dock-silently-fails-to-start-readonly-property-with-a-behavior)).

`/usr/bin/qmltestrunner` may be the **Qt 5** one; use `/usr/lib/qt6/bin/qmltestrunner` by hand ([BUG-003](BUGS.md#bug-003-unit-test-fails-with-no-output)).

## 6. The test desktop (`scripts/nest`)

A nested KWin with its own D-Bus session and home folder, in which the dock can be driven with a real pointer and keyboard and photographed frame by frame. Nothing on your desktop is touched ([ADR-055](DECISIONS.md#adr-055-a-test-desktop-in-the-repository)). Needs `kwin_wayland`, `wayland-scanner`, `python-gobject`, Pillow and ImageMagick.

```sh
scripts/nest/nest build                  # after any source change (the copy it builds has a test hook)
scripts/nest/nest start                  # 1280x720, one screen; or: start 1920x1080 2
scripts/nest/nest dock                   # restart the dock after another build
scripts/nest/nest shot now               # screenshot; prints the PNG's path
scripts/nest/nest log                    # the dock's warnings, counted
scripts/nest/nest audit                  # themed frames drawn too small for their corners
scripts/nest/nest mem "label"             # the dock's memory: PSS is the figure to watch
scripts/nest/nest cpu 5                  # its CPU use per thread over 5 s (run it while something happens)
scripts/nest/nest stop
```

**Pointer and keys** (actions are listed at the top of `inject.c`). The dock's icons are near the bottom middle of the screen:

```sh
scripts/nest/nest input glide 640 690 sleep 500                     # hover
scripts/nest/nest input sweep 900 690 1000 1000                      # 1 s along the dock, as a 1000 Hz mouse
scripts/nest/nest input down left up left                           # click
scripts/nest/nest input move 640 690 down left glide 640 300 sleep 300 up left    # drag off
scripts/nest/nest input type kate key enter                         # search and start, launcher open
```

**Ask or change the running dock.** `js` evaluates one expression or statement list inside it and prints **one line** of result:

```sh
scripts/nest/nest js 'DockSettings.hideMode = 1'                    # auto-hide
scripts/nest/nest js 'dockList()[0].dockHidden + " " + launcherOpen'
```

**Film an animation.** `film NAME MS [X,Y,W,H] [actions…]` captures every changed frame for `MS` milliseconds while doing the actions. Crop to the part that moves: it captures faster and costs far less to look at. `shots/NAME.png` is a contact sheet; `shots/NAME/<ms>.png` are the frames.

```sh
scripts/nest/nest film zoom-in 700 200,520,880,200 glide 640 690
scripts/nest/nest film zoom-out 700 200,520,880,200 glide 640 200
scripts/nest/nest film open 900 sh '$HOME/../prefix/bin/powerdock --launcher'    # sh: a command instead of input
```

**Other things to set up** (`sh` runs a shell command inside; anything that keeps running needs `> /dev/null 2>&1 &`):

| Need | How |
|---|---|
| A window | `nest sh 'konsole > /dev/null 2>&1 &'`; close with `nest quit-apps konsole`. **Never `pkill`**: it reaches your own apps |
| Badges, urgency | copy `scripts/test-badges.py` into the nest folder and run it with `nest sh` |
| Instant animations | `nest sh 'kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0'`, then `nest dock` |
| Unplug a screen (two screens) | `nest sh 'kscreen-doctor output.Virtual-1.disable'` (`.enable`, `.primary`) |
| Frame times | `POWERDOCK_NEST_ENV='QSG_RENDER_TIMING=1 QT_LOGGING_RULES=qt.scenegraph.time.renderloop=true' scripts/nest/nest dock`, then `nest log` shows the lines |
| Start over | `nest stop`, then delete `~/.cache/powerdock-nest/home`. Settings, favorites and screen scaling persist until you do |

The repository's path has a space in it: quote it when a command inside `sh` names a file there.

**What it cannot show:** live window thumbnails (no PipeWire), how smooth something feels, real monitors, scaling on real hardware, touch.

**Bisecting a regression in the test desktop.** `git worktree add <dir> <commit>`, copy the current `scripts/nest` into it (older commits lack it), run its `nest build` and the same steps, repeat per commit. Found BUG-079 this way. A crash that an AddressSanitizer build does not show can still be real (memory freed by code it does not cover): use `gdb -batch -ex run -ex bt` on the nest's binary, with its output sent to `dock.log` (`nest js` reads that file).

**Test input gotchas.** Key names are `esc`, not `escape` (an unknown name kills the input helper and later `nest input` hangs: restart the nest). `scroll N` takes one number and moves a slider if the pointer is over one. A right click is `down right` then `up right`; press for ~120 ms or Qt ignores it. `nest js` needs the test hook: only the binary `nest build` makes has it. Set `POWERDOCK_NEST_ENV` on the same line as `nest dock`/`start`: it does not persist between calls.

## 7. Code conventions

- **C++:** C++20 (libkscreen needs it) with KDE compiler settings. Strings must be explicit: `u"…"_s`, `"…"_L1` or `QStringLiteral`. Signals and slots use `Q_SIGNALS`, `Q_SLOTS` and `Q_EMIT` (no Qt keywords).
- **QML:** types from the module are used directly (`import io.github.haseeb3011.powerdock`). Colours come from `DockTheme` (Plasma Style), never hard-coded, except the white badge text. Sizes derive from `iconSize` or `Kirigami.Units`. Durations come from `Kirigami.Units`, and any infinite animation must be guarded against a zero duration.
- **User-visible text:** `i18nc()` with a context, in QML and C++.
- **Files** carry an SPDX licence header.
- **TasksModel use** stays in `Dock.qml`, `DockItem.qml` and `dockmenus.cpp`, to limit the damage if Plasma changes the API.

## 8. How to add things

**A new setting**
1. Add an `<entry>` to `src/powerdocksettings.kcfg`.
2. Use `DockSettings.myKey` in QML (it has a change signal).
3. Add a control to `src/qml/SettingsWindow.qml` that writes the value and calls `settingsWindow.save()`.
4. Document it in [CONFIGURATION.md](CONFIGURATION.md).

**A new QML file:** add it to `QML_FILES` in `src/CMakeLists.txt`.

**A new C++ type for QML:** add the `.cpp` and `.h` to `SOURCES` in `src/CMakeLists.txt`, and use `QML_ELEMENT` (plus `QML_SINGLETON` if needed). A header with `Q_INVOKABLE` methods taking `T*` must include `T` ([BUG-009](BUGS.md#bug-009-moc-static-assertion-on-qquickitem)).

## 9. Documentation rules

Every change keeps the docs true ([ADR-023](DECISIONS.md#adr-023-document-every-decision-and-bug)):

- a decision → a new ADR in [DECISIONS.md](DECISIONS.md);
- a bug (even one caught before running) → an entry in [BUGS.md](BUGS.md);
- a work session → an entry in [DEVLOG.md](DEVLOG.md);
- a change in how things work → [ARCHITECTURE.md](ARCHITECTURE.md);
- a test result → [TESTING.md](TESTING.md);
- a new setting → [CONFIGURATION.md](CONFIGURATION.md).

Short forms for each are in [MAINTAINING.md](MAINTAINING.md#6-records-to-write).

## 10. Releasing

**Before:** `ctest` passes; the manual checks that matter for what changed are done; `./scripts/test-old-kde.sh` passes (it builds, tests and starts the dock on an older KDE; needs Docker); if the dependencies, `get.sh`, `install.sh` or CMake files changed, `./scripts/test-distros.sh` passes too; `TESTING.md` and `DEVLOG.md` are written; `git status` is clean.

1. Set the version in `CMakeLists.txt` (`project(... VERSION x.y.z)`) and `pkgver` in `packaging/aur/PKGBUILD` (reset `pkgrel` to 1). Update the version in the README's status line and in `CLAUDE.md`, and add the release to [ROADMAP.md](ROADMAP.md#released).
2. Set the recipe's `sha256sums` to `('SKIP')` (a tag can't contain its own checksum), commit, `git tag vx.y.z` and `git push origin main vx.y.z`. Both `get.sh` and the recipe install the tag. Then put the real checksum in the recipe (`makepkg -g` on a copy), commit and push. Create the GitHub release with `gh api repos/Haseeb3011/powerdock/releases`: `gh release create` asks for a permission the sign-in lacks.
3. **The AUR is on hold:** registration of new accounts is closed (since 2026-12-17), so nothing is uploaded; keep `packaging/aur/PKGBUILD` current and see [ROADMAP.md](ROADMAP.md#on-hold). When an account exists: copy `PKGBUILD` into the AUR repository, run `makepkg --printsrcinfo > .SRCINFO` there, commit both and push. This needs the owner's AUR account and SSH key.

To test `get.sh` without touching the running dock, give it a temporary `HOME`, point `POWERDOCK_REPO` at a local clone, and put stand-ins for `pkill`, `kstart` and `kbuildsycoca6` first in `PATH`.

## 11. Git

The remote is `origin` → `github.com/Haseeb3011/powerdock`. The main branch is `main`. Commits use the GitHub no-reply address, configured in this repository's local git config.
