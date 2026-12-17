# Development guide

How to set up, build, run, debug and extend PowerDock.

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

Other combinations should work but are untested.

## 2. Dependencies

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

### Simulating input

No input-injection tool (`ydotool`, `dotool`, `kdotool`, `wtype`) is installed, so clicks, hovering and drags are tested by hand.

## 6. Code conventions

- **C++:** C++20 (libkscreen needs it) with KDE compiler settings. Strings must be explicit: `u"…"_s`, `"…"_L1` or `QStringLiteral`. Signals and slots use `Q_SIGNALS`, `Q_SLOTS` and `Q_EMIT` (no Qt keywords).
- **QML:** types from the module are used directly (`import io.github.haseeb3011.powerdock`). Colours come from `DockTheme` (Plasma Style), never hard-coded, except the white badge text and the progress track. Sizes derive from `iconSize` or `Kirigami.Units`. Durations come from `Kirigami.Units`, and any infinite animation must be guarded against a zero duration.
- **User-visible text:** `i18nc()` with a context, in QML and C++.
- **Files** carry an SPDX licence header.
- **TasksModel use** stays in `Dock.qml`, `DockItem.qml` and `dockmenus.cpp`, to limit the damage if Plasma changes the API.

## 7. How to add things

**A new setting**
1. Add an `<entry>` to `src/powerdocksettings.kcfg`.
2. Use `DockSettings.myKey` in QML (it has a change signal).
3. Add a control to `src/qml/SettingsWindow.qml` that writes the value and calls `settingsWindow.save()`.
4. Document it in [CONFIGURATION.md](CONFIGURATION.md).

**A new QML file:** add it to `QML_FILES` in `src/CMakeLists.txt`.

**A new C++ type for QML:** add the `.cpp` and `.h` to `SOURCES` in `src/CMakeLists.txt`, and use `QML_ELEMENT` (plus `QML_SINGLETON` if needed). A header with `Q_INVOKABLE` methods taking `T*` must include `T` ([BUG-009](BUGS.md#bug-009-moc-static-assertion-on-qquickitem)).

## 8. Documentation rules

Every change keeps the docs true ([ADR-023](DECISIONS.md#adr-023-document-every-decision-and-bug)):

- a decision → a new ADR in [DECISIONS.md](DECISIONS.md);
- a bug (even one caught before running) → an entry in [BUGS.md](BUGS.md);
- a work session → an entry in [DEVLOG.md](DEVLOG.md);
- a change in how things work → [ARCHITECTURE.md](ARCHITECTURE.md);
- a test result → [TESTING.md](TESTING.md).

## 9. Releasing

First run `./scripts/test-old-kde.sh`: it builds, tests and starts the dock on an older KDE (needs Docker).

1. Set the version in `CMakeLists.txt` (`project(... VERSION x.y.z)`) and `pkgver` in `packaging/aur/PKGBUILD` (reset `pkgrel` to 1).
2. Set the recipe's `sha256sums` to `('SKIP')` (a tag can't contain its own checksum), commit, `git tag vx.y.z` and `git push origin main vx.y.z`. Both `get.sh` and the recipe install the tag. Then put the real checksum in the recipe (`makepkg -g` on a copy), commit and push. Create the GitHub release with `gh api repos/Haseeb3011/powerdock/releases`: `gh release create` asks for a permission the sign-in lacks.
3. For the AUR, copy `PKGBUILD` into the AUR repository, run `makepkg --printsrcinfo > .SRCINFO` there, commit both and push. This needs the owner's AUR account and SSH key.

To test `get.sh` without touching the running dock, give it a temporary `HOME`, point `POWERDOCK_REPO` at a local clone, and put stand-ins for `pkill`, `kstart` and `kbuildsycoca6` first in `PATH`.

## 10. Git

The remote is `origin` → `github.com/Haseeb3011/powerdock`. The main branch is `main`. Commits use the GitHub no-reply address, configured in this repository's local git config.

## Testing two screens on a one-screen PC

Run a headless KWin with two virtual screens inside its own D-Bus session, with a temporary `HOME`, `XDG_CONFIG_HOME` and `XDG_RUNTIME_DIR` so nothing real is touched:

```sh
dbus-run-session -- sh -c 'kwin_wayland --virtual --width 1280 --height 720 --output-count 2 --no-lockscreen --socket wayland-pdtest & ...'
```

Then start PowerDock with `WAYLAND_DISPLAY=wayland-pdtest`. Install it to a temporary prefix and put that in `XDG_DATA_DIRS`, or KWin won't grant it the window list. `kscreen-doctor output.Virtual-0.disable` / `.enable` stands in for unplugging, `.primary` changes the main screen, and `KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1` on KWin lets `spectacle -b -n -f -o file.png` take screenshots.
