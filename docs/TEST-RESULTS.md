# Test results

Dated records of what was run and what came out, oldest first. For what is covered today and what still needs a try, see [TESTING.md](TESTING.md).

Look things up by heading (`grep -n "^##" docs/TEST-RESULTS.md`); it is not for reading through. "Not tried" was true on its date: a later section may have covered it. Unless a section says otherwise, results come from the test desktop ([DEVELOPMENT.md §6](DEVELOPMENT.md#6-the-test-desktop-scriptsnest)), not from a real screen. A new record goes at the bottom.

## Packages, installer and uninstaller (2026-12-17)

Fresh clone, Release build (2026-12-17, after the publishing tidy-up): configured and built with no warnings, 4/4 tests passed.

Package and install script (2026-12-17), in a scratch copy with a local `v0.1.0` tag; nothing was installed on the machine:

| Check | Result |
|---|---|
| `makepkg` from the recipe (local source instead of GitHub) | Builds, 4/4 tests passed; contains `/usr/bin/powerdock` and the desktop file |
| `get.sh` piped into `bash`, fresh install with `--autostart`, temporary `HOME` | Installed `v0.1.0`, login entry written |
| Run again after newer tags `v0.9.0` and `v0.10.0` | Installed `v0.10.0` |
| `POWERDOCK_REF=main`; a version that doesn't exist | Installed `main`; clear error |
| Missing package (stand-in `pacman`); unknown option | Prints the `sudo pacman` command and stops; clear error |
| Script cut off halfway | Syntax error, nothing run |

Not tried: installing the package with pacman. Other distributions were checked [later](#distributions-2026-12-20).

After the release (2026-12-17), from GitHub with no sign-in and a temporary `HOME`: the README's `curl` line built and installed `v0.1.0`; `makepkg` with the unmodified recipe built it and passed 4/4 tests.

The ask-first package install (2026-12-17), with `get.sh` piped into `bash` in a pseudo-terminal and stand-ins for `pacman` and `sudo`, so nothing was installed:

| Check | Result |
|---|---|
| Answer `y` | Runs `sudo pacman -S --needed` with the missing packages, the next prompt reads from the terminal, and the script carries on |
| Just Enter; `n` | Nothing run; says to install them yourself |
| `pacman` fails | Stops and suggests `sudo pacman -Syu` |
| No terminal (`setsid`) | Prints the command and stops |

Not tried: the real `sudo` password prompt and a real `pacman` install.

After the rename to PowerDock (2026-12-17): clean rebuild with no warnings, 4/4 tests; installed copy running with the previous settings, Super shortcut registered to it.

Uninstaller (2026-12-17), private D-Bus session, stand-in shortcut service and `pkill`, temporary `HOME`:

| Check | Result |
|---|---|
| PowerDock had the Super key | Unregisters its shortcut, gives Plasma's launcher Alt+F1 and Meta, removes the files, keeps settings |
| Never had it, `--purge` | No key change; settings removed |
| Program already deleted | Says the key must be set by hand; still cleans up |

Not tried against Plasma's real shortcut service, or with a package installed.

## Verified on screen (screenshots, 2026-12-17)

| Check | Result |
|---|---|
| Dock appears at the bottom with the Plasma Style background, shadow and blur | ✅ |
| Blur follows the rounded corners | ✅ after [BUG-010](BUGS.md#bug-010-blur-region-wider-than-the-dock-square-corner) |
| Pinned apps imported from the old task manager | ✅ |
| Running apps after a separator, with dots | ✅ |
| Trash at the end, showing "full" when it has items | ✅ |
| Zoom and hover label (captured while the pointer happened to be over the dock) | ✅ |
| Unread badge and progress bar (`scripts/test-badges.py`) | ✅ |
| Settings window opens on a second launch and shows current values | ✅ |
| Settings change is saved to `powerdockrc` (icon size and max zoom changed by the user) | ✅ file contents |
| `./install.sh` installs and starts from `~/.local` with a clean journal | ✅ |
| Login entry is parsed correctly by systemd's autostart generator | ✅ (actual re-login not yet tried) |
| Settings open through the installed launcher entry | ✅ |
| Live window thumbnails work (throwaway test, not part of PowerDock yet) | ✅ |
| Two dots under an app with two windows (installed dock) | ✅ |
| Preview card for two windows and for one window, live thumbnails (opened with `--preview`, dev build) | ✅ |
| Launcher panel renders, lists apps, only the panel is blurred | ✅ |
| Launcher opens and closes through the global shortcut service (not the physical key) | ✅ |

## Older KDE (2026-12-17)

`scripts/test-old-kde.sh`, Debian 13 container (Frameworks 6.13, Plasma 6.3.6, Qt 6.8.2), no screen: builds, 3/3 tests pass, the dock stays running while the launcher and settings window are opened, no QML errors. Behaviour on a real Plasma 6.3 desktop is untested.

## Two screens, on/off and the launcher icon (2026-12-17)

In a private session: a headless `kwin_wayland --virtual --output-count 2` with its own D-Bus, home folder and runtime folder, permission checks on for windows. A scratch copy of the source had a hook that ran commands to change settings and call functions, so **no control was clicked with a pointer**. The hook is not in the repository.

| Check | Result |
|---|---|
| A dock on each screen | Yes (after BUG-034) |
| Apps on either screen show on both docks | Yes |
| Per-screen mode | Each dock shows its own screen's windows; pinned apps on both |
| Pin, unpin, reorder from either dock | Both docks stay identical (after BUG-036) |
| Untick a screen; list the main screen as hidden | Only that dock goes; the main screen keeps its dock |
| Change the main screen with `kscreen-doctor` | Followed each time |
| Disable and enable each screen, the main one too | Docks follow; program keeps running; order kept (after BUG-035) |
| Launcher from each dock's button; with no dock (as from Super); `--launcher` | Right screen; opens and closes |
| Button icon: theme, symbolic, image file; the picker | Applied live; KDE's picker opens |
| Switch off | No docks, Super key released, quits when settings close |
| Start while off: plain, `--settings` | Exits with a message; opens settings only |
| Switch on again | Both docks and the Super key back |

Shared order (BUG-037), in the same kind of session, calling the dock's own drag functions:

| Check | Result |
|---|---|
| Drag unpinned apps on either dock; pin and unpin running apps; replug a screen | Docks identical after each |
| Per-screen mode: drag on one dock | Only that dock changes |
| Per-screen mode turned off again | Every dock takes the main screen's order |

With three virtual screens: a dock on each with the same apps; unticking, unplugging and replugging one worked.

Debian 13 container (`scripts/test-old-kde.sh`): builds, 3/3 tests, dock starts; no screen list there, so it uses the fallback.

On the development PC (one screen): installed; launcher, pins, running apps and a preview card drawn correctly; settings file unchanged by the update. While the monitor was asleep the dock showed only its first frame, because KWin sends no new frames then; it redrew when the display woke.

**Not tried:** two real monitors, plugging a real cable, clicking the new settings controls, choosing an icon with the picker's OK button, and pressing the Super key with two screens.

## App launcher overhaul (2026-12-17)

In a private session as above, one virtual screen, with its own home folder and activity database, so the real favorites were not touched. This time **real pointer and key events** were sent to the nested KWin (its `org_kde_kwin_fake_input` protocol, permission checks off for that session only). Sample favorites and recent files were created for the test; the recent files were written straight into the private database, because events sent over D-Bus were not turned into history there.

| Check | Result |
|---|---|
| Favorites shown; "default browser" and a file among them | Yes |
| First order taken from a Kickoff list (two stored, the fuller one used) | Yes |
| A favorite added from outside while open | Appears |
| Drag a tile onto another; open the folder; type a name | Folder made, named, saved |
| Drag an app out; a folder left with one app | Removed; folder dissolves |
| Right-click: Remove from Favorites, Add to Favorites (All apps), Pin to Dock, Ungroup | All worked; KDE's database changed accordingly |
| All apps list; search; Enter | Listed; apps first (BUG-038); Konsole started |
| Arrow keys in favorites, All apps, search and the full-screen grid | Move the highlight (search after BUG-040, also with the pointer resting on the list) |
| Full screen: grid, page dots, dock in view, close from the dock button, Escape | Yes (after BUG-039) |
| Both styles over a fullscreen window | Launcher and dock shown |
| Settings: Style choice | Shown; chosen by script, not clicked |

The dock once stayed magnified under the open launcher: only when the test's pointer device disconnected between steps. With one device connected throughout, it cleared.

On the development PC: installed; the compact panel showed the real favorites in their Kickoff order and four real recent files. Four favorites KDE still lists are not installed and are left out. KDE's favorites database and `powerdockrc` were unchanged.

**Not tried:** changing favorites or making folders on the development PC, the session buttons, opening a recent file, the wheel for pages, two screens with the new launcher, a touch screen.

## Launcher animations and folder popup (2026-12-17)

In the same kind of private session (1280×720, real pointer and key events, `MacTahoe-Dark`). Animation frames were captured by stopping the animation and setting its two values by hand; timing was sampled from the running program.

| Check | Result |
|---|---|
| Compact panel grows from the dock button; favorites arrive one by one | Yes |
| Full screen zooms in; icons arrive diagonally; dock stays on top until closed | Yes |
| Timing at animation speed 0.75 | Open about 330 ms, close about 120 ms |
| Close, then open again 60 ms later | Turns round and stays open |
| Animation speed "instant" | Opens and closes at once |
| Blur around the half-grown panel | Window behind stays sharp outside the panel |
| Folder popup with 6 and 13 apps | 3 across; 4 across and scrolling (checked before it became its own window) |
| In the popup: reorder, rename, drag an app out, drag one back onto the folder | All saved as expected |
| Keys: open with Enter, move, Enter launches; Escape; typing goes to search | Yes |
| Click beside the popup; right-click menu, Remove from Folder | Closes only the folder; works, popup stays open |
| Switch to Breeze with light colours while running | Panel, fields, icons, folder tile and popup follow |
| `MacTahoe-Dark` with light colours | Text dark on dark: see the known limitation in BUGS.md |
| Debian 13 (Plasma 6.3, Qt 6.8): build, tests, both styles load | Passed (after BUG-044) |

**Not tried:** how smooth it looks on real hardware (screenshots cannot show that), opening from the Super key with the new animation, two screens, a touch screen.

## Folder popup as its own window (2026-12-17)

Same kind of session. KWin there renders with OpenGL and has the blur effect loaded.

| Check | Result |
|---|---|
| Only the popup is blurred; the panel around it stays sharp | Yes; through `MacTahoe-Dark` the blur is faint |
| Breeze light | Popup follows |
| Rename; arrows; Escape closes the folder only; typing goes to search | Yes |
| Click beside the popup on the panel | Closes the folder only |
| Right-click menu over the popup; Remove from Folder twice | Popup shrinks from 3 across to 2 |
| Drag: reorder inside, out onto the panel, back onto the folder | All saved; the icon follows the pointer in both windows |
| With a folder open: dock button, click outside the panel, toggle by command | Launcher closes, nothing left on screen, reopens |
| Enter on an app in the folder | App starts, launcher closes |
| Animation speed "instant" | Opens and closes at once |

A test-script trap: the command hook ignores a command identical to the last one, so repeated queries returned old answers until each was made unique.

**Not tried:** this on real hardware (KWin may add its own popup fade), a scrolling folder since the change, the Debian 13 check (run it before the next release).

## Full screen, page dots and headings from Plasma (2026-12-17)

Same kind of session, after replacing the three parts of ADR-052.

| Check | Result |
|---|---|
| Full screen over an open window, `MacTahoe-Dark` | Style's surface, window behind blurred, nearly opaque |
| Full screen, Breeze light | Surface, dots and field follow |
| Click the third page dot, then type | Page changes; typing still goes to search |
| Headings in full-screen search, compact All apps and its search | Style's section header |
| Click a heading, then type | Typing still searches |
| After the BUG-046 fix: click the third dot, then move on with the arrow keys | Page 3, then page 4; the dots follow both |
| "Favorites" and "Recent" titles, before and after, on the development PC (compact style, switched for the screenshots and restored) | Style's section header |
| "All apps ›", type, "‹ Back" | Title and button work; typing searches |

**Not tried:** this on real hardware beyond opening and closing, the Debian 13 check (run it before the next release).

## Full screen laid out like Launchpad (2026-12-17)

Same kind of session, at five screen sizes, `MacTahoe-Dark`.

| Check | Result |
|---|---|
| 1280x720, 1366x768 | 7 by 3 |
| 1920x1080, 2560x1440 | 7 by 5, icons larger on the bigger screen |
| 1080x1920 | 5 by 7 |
| Arrow Down across page ends | One row at a time, page follows (after BUG-047) |
| Pointer resting while searching; then moved | Best result stays selected; then the one under the pointer |
| Debian 13 (Plasma 6.3): build, tests, both styles load | Passed |

**Not tried:** screen scaling other than 100%, a real screen of any size but 1920x1080.

## Name label and scroll bar (2026-12-17)

| Check | Result |
|---|---|
| Hover a dock icon, `MacTahoe-Dark`, before and after | Line across the label before; none after |
| "All apps", before and after | Heading lines crossed the scroll bar before; stop short of it after |
| Frames smaller than their corners, compact launcher open and dock | Only the name label before; none after |

**Not tried:** the search list's width in a screenshot, the fixes on the development PC by eye.

## Before v0.2.0 (2026-12-18)

| Check | Result |
|---|---|
| Folder of 14: scrolls; arrows move and scroll it, pointer resting | Yes, after BUG-050 |
| Favorites long enough to scroll: arrows | Yes |
| Moving the mouse after using the arrows | Hover takes over |

## Polish sweep (2026-12-18)

Every surface and animation, opening and closing, driven with real pointer and key events in the test desktop (`scripts/nest`, 1280x720, `MacTahoe-Dark`, Plasma's animation speed as the user has it) and filmed frame by frame. 18 faults found and fixed: [BUG-051](BUGS.md#bug-051-the-blur-ran-a-frame-ahead-of-the-zooming-dock) to BUG-068. After the fixes:

| Area | Checked | Result |
|---|---|---|
| Dock | Zoom in and out; blur outline; rest while an icon is dragged off | Clean |
| Apps | Arrive and leave; pinned launch, quit, start from outside; unpinned launch from the launcher | Icons keep their place; the bounce is continuous |
| Attention, badges | Window and D-Bus urgency; count, "99+", progress | As intended |
| Hiding | Auto-hide, dodge windows, dodge active window; urgent reveal and re-hide | Clean |
| Drag and drop | Reorder; off the dock; file on an app, on the Trash, held over a running app | Work. A reordered icon snaps into its slot on release |
| Trash | Filled and emptied with KIO and with `gio`; emptied from outside | Icon follows |
| Preview card | Fade in and out, switching apps, closing a window from it | Clean |
| Launcher | Both styles, open, close, page turn; All apps and its row menu; search; the "Lock" label | Clean. Full screen: the blur arrives about 25 ms into the fade |
| Folder | Open and close; closes 0 to 400 ms after opening; reopen while closing; right-click, rim, press and drift | All close. Reopening within about 30 ms of the closing click does nothing |
| Settings window | Controls apply live; icon picker; Reset to Defaults | Work |
| Theme | Light colours and Breeze while running | Follows |
| Instant animation speed | Launch, launcher, folder | No animation left |
| Two virtual screens | A dock each; launcher from each button, both styles; unplug and replug | Work |
| Command line | `--launcher`, `--preview`, `--cleanup`, `--version`, `--help` | Work |
| 150% scaling | Icons and text; blur outline | Sharp; the blur's edge steps by a pixel or two, as whole-pixel regions must |
| Warnings and frames | `nest log`, `nest audit` | No QML errors; no frame too small |
| Tests | `ctest` | 4/4 |
| Older KDE | `scripts/test-old-kde.sh` (Debian 13) after the last fix | Builds, 3/3 tests, dock starts, both launcher styles load |

Seen and left as they are:

- The dock's background is a little darker while zoomed under a dark window: KWin's blur takes in nearby colour.
- On a small screen the settings window's lists can be covered by the dock, which is a panel above windows.

**Not tried:** two real monitors, scaling on real hardware, touch, the Super key in this sweep, what the power buttons do, live window thumbnails in this sweep (no PipeWire in the test desktop), how smooth it looks on real hardware. Afterwards, at the user's request, `./install.sh` put this build on the development PC: it built, started, left `powerdockrc` unchanged and logged no warnings in the first minutes. Its behaviour on screen there was not checked.

## Performance review and progress bar (2026-12-18)

Measured in the test desktop (`scripts/nest`, 1280x720, `MacTahoe-Dark`) with `nest mem` and `nest cpu`; the memory figure is PSS (what this process really costs, shared libraries split between their users). The method and the numbers are in [ARCHITECTURE.md §20](ARCHITECTURE.md#20-performance-and-memory); fixes are [BUG-069](BUGS.md#bug-069-the-progress-bar-did-not-match-the-plasma-style) to BUG-073.

| Check | Result |
|---|---|
| Fresh dock | 58–63 MB PSS. A bare Qt Quick window is 36 MB, so about 25 MB is PowerDock's own |
| Compact launcher opened | +22 MB (was +34); with a search typed about +8 more |
| Launcher closed, waited 25 s | Back to 82–88 MB (it was kept at 105–133 MB before); the window and its app list are destroyed and recreated correctly on the next opening |
| Settings window closed | Memory returns after the trim (it stayed up to 16 MB before) |
| Soak: 6 rounds of 5 launches and quits of an app, hover glides, launcher open, type, close | PSS rose 118 → 123 MB and was flat in the last rounds (+0.2 MB per round); after idle 88 MB; three more cycles 86, 83, 88 MB. File descriptors 40–45, not growing. No leak seen |
| CPU at rest | 0.7% in the test desktop, all of it the test hook's timer; 0.0% over 15 s on the development PC with the sweep's build |
| CPU, zoom continuously | 10 apps: about 6.7% GUI thread + 3.5% render thread of one core; 2 apps: 3.8% + 2.8% |
| CPU, launcher open and close in a loop | 1.2% compact, 1.7% full screen |
| Badge storm, 150 updates a second | About 3% of one core during it, 0.5% afterwards |
| Blur region work | 0.25 ms a frame on average, 2 ms at worst |
| Start-up | QML loaded after about 220 ms, event loop running at 290 ms |
| Search after the launcher is rebuilt | First results about 300 ms after typing, no slower than a warm search; Enter launches and closes the launcher in both styles |
| Dodge modes after the window-list change | Mode 2 hides when a window overlaps, mode 3 on the active window, mode 0 builds no window list; a quitting app shows the dock again |
| Magic Lamp targets | Published once on arrival, again after hide and show and when icons shift; checked by counting publishes with a temporary log line, since removed |
| Progress bar | Drawn from the Plasma Style's `bar_meter_horizontal`, 40% and 80% fills seen beside the count badge; before and after compared |
| Tests | `ctest` 4/4 |
| Older KDE | `scripts/test-old-kde.sh` (Debian 13): builds, 3/3 tests, dock starts, both launcher styles load. The first run showed a binding loop on the app list (BUG-074); gone after the fix |

Tried and not adopted (each under a dock measured against the same steps): `QSG_RENDER_LOOP=basic` saved 2.5 MB, `MALLOC_ARENA_MAX=2` 2 MB, Mesa shader cache off or `mesa_glthread=false` under 1 to 4 MB, the software renderer was worse. See ADR-065.

**Seen and left:** on switching the launcher style while a launcher exists, Qt logs "QQmlContext: Cannot set property on internal context." once; the original code did the same, checked by stashing the changes.

**Not tried:** memory and CPU on real hardware with the new build (the installed dock still runs the sweep's build, which was 157 MB PSS after 16 minutes before these changes); a long soak of hours; a real download's progress on screen (progress was driven with test signals); the bar in light themes other than Breeze.

### After the user used it on the PC (BUG-075, BUG-076)

The search highlight was filmed before (grows in over about 0.7 s) and after (in place at once). Opening the launcher after 20 s idle: first frame at 128 ms with the window kept, 240 ms when it was rebuilt (film and `qt.scenegraph.time.renderloop`); search, Enter-to-launch and reopening checked after the contents were released and after the window was destroyed (`destroyLauncher()` from `nest js`); `ctest` 4/4. The flicker the user saw is BUG-077. It needs their blur effect (Better Blur DX with force blur): with the effect and its settings copied into the test desktop, every opening had one frame with the whole desktop blurred; none in 137 frames after the fix, nor in 132 with KWin's own blur. The full-screen style and a hidden dock were checked with the effect too. Recording the real screen failed (Spectacle quits when started in the background).

### Launcher button and icon spacing (BUG-078, ADR-067)

Button icon beside app icons at rest and zoomed, with the user's icon theme; spacing at 0, 12 and 40%; the slider dragged with the pointer, applied at once and saved. Not tried: switching the icon theme while running, a dock wider than the screen.

### Before v0.2.1

`./scripts/test-old-kde.sh` (Debian 13) after all the changes above: builds, 3/3 tests, the dock starts, both launcher styles load; its images were removed again. `ctest` 4/4 here.

### Session buttons (ADR-068)

In the test desktop with `SessionButtons=ProfileAndPower`: both launcher styles drawn; the Power menu opens above the button (compact) and below it (full screen), right-aligned, native style; Escape closes the menu and keeps the launcher; Lock Screen closes the launcher; the profile button shows the hover frame and starts `kcmshell6 kcm_users`; `ctest` 4/4. The test desktop has no power service, so Sleep was hidden there (as designed) and was not run; Restart, Shut Down and Log Out were not clicked either (they call KDE's prompt). Not tried: Sleep on a real session, a very long name, the other launcher button states with the setting on a real PC.

### Sleep availability (ADR-068)

On the real session `qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement isActionSupported SuspendSession` returns true; the first version asked for a `canSuspend` method that does not exist there. After the fix the dock was installed; whether the menu then shows Sleep was left for the owner to look at, and Sleep itself was never run.

### Switching the dock off (BUG-079)

With the fix, the dock switched off from the settings window and on again 5 times (the settings window stays open each time), and the launcher window destroyed after opening 3 times; before the fix the dock process aborted on every switch-off (3 of 3). Found by `gdb` (abort while a dock window was deleted), then by building each commit since 0.2.0 in the test desktop: 5d6bc2f and later crash, earlier ones do not. An AddressSanitizer build did not report it. The Power label beside the button in the compact panel was looked at in the test desktop. The menu frame seen with the user's Kvantum theme is not a PowerDock fault (the same frame appears in Dolphin and in a plain Qt test program with that theme); nothing was changed for it.

### Expanding Power button and profile highlight (ADR-068)

Filmed opening and closing in the test desktop (about 0.12 s and 0.18 s); the profile highlight covers only the picture and name. CPU in the test desktop over 5 to 6 s: at rest with the launcher open 0.4% (0.8% without the expansion, so noise); hovering in and out twice a second 3.3% of a core against 0.5% for the plain label; memory unchanged (dock 85 MB PSS with the launcher open). Not measured on real hardware; a very long name was not tried.

### Footer shortcuts, no Power animation, right-click (ADR-068)

Compact and full-screen footers with the default (Settings only) and with Documents and Downloads added from the settings checkboxes (the choice saved to `powerdockrc` and shown at once); a name label beside the row on hover; clicking Documents closed the launcher and started the file manager on the Documents folder (clicking System Settings and Downloads was not tried); right-click on an empty place of the compact card, outside the card and in the full-screen grid opened "Dock Settings…", and choosing it closed the launcher and opened the settings; right-click on an app still gives the app's menu. Memory with three shortcuts was 0.7 MB more than with none (launcher open, 85.5 against 84.8 MB PSS, twice); hovering across them for 6 s used about 4% of a core (the removed animation's cost). Not tried: a long name with several shortcuts, real hardware.

### Before v0.2.2

`./scripts/test-old-kde.sh` (Debian 13) on the final code (session buttons, footer shortcuts, the BUG-079 fix): builds, 3/3 tests, the dock starts, both launcher styles load; its images were removed again. `ctest` 4/4 here.

### Right-click on a search result (BUG-080)

Typed "dolphin" in the compact launcher; right-click on the app result gave Open, Add to Favorites, Pin to Dock; Pin to Dock added `applications:org.kde.dolphin.desktop` to the launchers. A System Settings result gave the same menu. Not tried: a file result, the full-screen style, an app with its own actions in a result.

### Before v0.2.3

`./scripts/test-old-kde.sh` (Debian 13) on the final code (search-result right-click, BUG-080): builds, 3/3 tests, the dock starts; images removed again. `ctest` 4/4 here.

### Before v0.2.4

`./scripts/test-old-kde.sh` (Debian 13) on the final code (no lines beside the scroll bars and after list headings, stronger page title): builds, tests pass, the dock starts; images removed again. `ctest` 4/4 here. The look was checked in the test desktop and then on the owner's PC.

## Clicking the dock while the launcher is open (2026-12-19)

In the test desktop, BUG-081, compact style unless said. Before the fix a click on Dolphin's icon closed the launcher and started nothing.

After it: an icon click starts the app and closes the launcher, also over a full-screen Konsole and from the second of two screens (launcher on the first); right-click opens the dock's menu with the launcher still open, and typing after dismissing it searches; choosing "Open" there, clicking the Trash, the launcher button or elsewhere closes the launcher. The full-screen style and auto-hide work as before. Opening and closing were filmed: the dock is steady in every frame. `ctest` 4/4.

Not tried: the Super key, middle click, a window preview or a file drop onto the dock while the launcher is open.

### Before v0.2.5

`./scripts/test-old-kde.sh` (Debian 13) on the final code (BUG-081): builds, 3/3 tests, the dock starts; images removed again. `ctest` 4/4 here. The owner had it installed before the release.

## Distributions (2026-12-20)

In Docker containers, with the package lists of `get.sh` installed without recommended or weak extras. Each row: build, unit tests, `install.sh` into an empty home, the installed dock started without a screen in both launcher styles with no QML errors. Code: `main` after v0.2.5 (the program is the same as v0.2.5).

| Distribution | Plasma | Result | Found on the way |
|---|---|---|---|
| Arch | 6.8.4 | Passed, 4/4 tests | |
| Fedora 45 | 6.8.4 | Passed, 4/4 tests | `kf6-kitemmodels-devel` was missing (BUG-082) |
| openSUSE Tumbleweed | 6.8.4 | Passed, 3/3 tests | |
| Ubuntu 26.04 | 6.6 | Passed, 3/3 tests | |
| Debian 13 | 6.3 | Passed, 3/3 tests | |
| KDE neon (24.04 base) | 6.8.4 | Passed, 3/3 tests | five packages have other names than on Ubuntu |
| Alpine edge (musl) | 6.8.4 | Passed, 4/4 tests | |
| Void | 6.8.4 | Passed, 4/4 tests | `libkf6screen-devel`, `gettext` (BUG-082) |
| NixOS (nixos-unstable, flake) | 6.8.4 | Built; reports 0.2.5; dock and compact launcher start with no QML errors | full-screen style not started |

Also: on every one of the first eight, `get.sh`'s own installed-check finds nothing missing once its list is installed. On Ubuntu 26.04, as an ordinary user with `ninja-build` removed, `get.sh` showed the `apt-get` command, installed it after `y`, downloaded v0.2.5, built it and installed it into `~/.local`.

Not tried: any of these as a real desktop (look, blur, the window list and previews under that KWin, the Super key), the real `sudo` password prompt, image-based systems, Gentoo, Solus, ARM.

### Before v0.2.6

`./scripts/test-old-kde.sh` (Debian 13): builds, 3/3 tests, installs, both launcher styles start; images removed again. `ctest` 4/4 here. The distribution checks above were run on this code; `get.sh`'s way of picking the family changed after them and was checked against each image's `/etc/os-release`.

## Settings window in four pages (2026-12-21)

Built in the test desktop (1920 × 1080, one screen), ADR-074. Observed:
- All four pages open from the sidebar and fit in the window with no scrolling; the page title and the form show theme fonts and colours (dark scheme).
- "Defaults" opens a confirmation ("Every setting goes back to its default. The pinned apps stay."); Cancel closes it and changes nothing. OK was not pressed.
- The Icon size slider changed the dock at once (40 → 76 px) and the value persisted in the nest's settings.
- The launcher page shows the shortcut checkboxes in two columns with the "Profile and Power menu" footer.
- No QML warnings in `nest log` (only the portal registration message of the test desktop). `ctest`: 4/4 pass.
- Memory (PSS): 102.1 MB with the window open, 95.1 right after closing and 92.7 MB eight seconds later (threads 21 → 12).
- Not tried: the icon dialog, the off state (PowerDock switch), the shortcuts hiding with another footer, a small screen, real hardware.

## The app icon (2026-12-21)

- `nest build` installs the three files into the test prefix (`hicolor/scalable`, `16x16`, `22x22`); `desktop-file-validate` gives one warning (the keyword "dock" repeats the generic name), no error.
- In the test desktop the new icon shows in the settings window's title bar and on PowerDock's own item in the dock (about 48 px).
- Rendered at 16, 22, 32, 48, 64 and 128 px on light and dark backgrounds: every size reads as a dock with a zoomed middle icon; the 16 px one is the weakest.
- The build and `ctest` (4/4) pass after the change.
- Not tried: Kickoff, System Settings, the task manager, a light desktop, the login entry (checked in the code only).

## Smoother drag (2026-12-21)

Filmed in the test desktop (1920 × 1080), dragging by `nest input`:
- **Landing:** an icon let go inside the dock glides from the pointer to its slot in about 150–200 ms and shows only when it arrives (frame differences fell steadily over about nine frames, then none). The first version showed the icon twice for a moment; fixed (see the dev log).
- **Dragged off, then back:** the room closes within about 200 ms, the dock narrows with it, the label says "Remove"; on the way back the room opens again and the icon lands; the trash and the line before it stay with the background.
- **Dragged off and let go (pinned):** the dock stays closed up, the icon puffs away, the gap does not reopen. The app was removed from the test desktop's dock only.
- `nest log` shows no QML warnings; `ctest` 4/4.
- Not tried: an unpinned running app dragged off and let go, two screens, instant animation speed, a long drag across the whole dock, memory (nothing new runs at rest).

## Music controls in the preview (2026-12-21)

In the test desktop, with Dolphin running and a made-up MPRIS player (a small Python program on the nest's own bus, with Dolphin's desktop entry); the setting turned on with `nest js`:
- Hovering Dolphin opened the card with a row: previous, pause, next and, in the first version, the track "Shape Reality — Ash Electric" (the text was removed later; see below).
- **Next** changed the track (the made-up player logged "next", and a long title appeared, elided at the right edge); **play/pause** logged "playpause" and the icon changed between pause and play.
- With the player gone, the same card has no row and is not taller; with the setting off, no row.
- `nest mem` with the row shown: 86 MB PSS; CPU 0.3% of a core over 3 s while the card was open (no idle figure was taken for comparison).
- `ctest` 4/4; no QML warnings (the "PipeWire" error is the test desktop's, as before).
- Not tried: Spotify, a browser or any real player, two players for one app, a player quitting while the card is open, the Debian 13 build, a light theme.

**After the owner's first try (2026-12-21):**
- New C++ test `tst_mediaplayer` (`ctest`, 5/5): the owner's own cases (Spotify's launcher and player, Brave reporting `code-oss`, Firefox, Dolphin) and cases that must not match, with and without process numbers.
- Four looks of the row were drawn in the test desktop; look C was kept. Centred, no text.
- **Another program's player:** with a made-up player (another process) carrying Dolphin's desktop entry, Dolphin's card has **no** row, which is the VS Code/Brave case.
- **A real player:** Haruna (a KDE media player) playing a tone: hovering its icon shows the row (play/pause in the solid frame; previous and next dimmed, as there is one track). Pressing the buttons on it was not tried.
- Not tried: the owner's Spotify and Brave, a Flatpak player (the proxy-process rule is untested), several windows of one player.

## Super+1 to 9 (2026-12-21)

In the test desktop, which has its own shortcut service. A made-up `plasmashell` entry holding Meta+1 to 9 was written to the test desktop's shortcut file (the keys and names as on the owner's PC).
- Turning the option on: PowerDock holds Meta+1 to 9 and the made-up plasmashell holds none; `[AppKeys]` records the nine previous owners.
- Super+4 (Dolphin, the fourth app, in front): Dolphin was minimised; pressed again, it came back. The launcher did not open.
- Turning the option off: plasmashell had its keys back, PowerDock's shortcuts were empty, the records were gone.
- `powerdock --cleanup` with the option on: the same restore.
- The settings window shows the checkbox on the Dock page; `ctest` 5/5.
- Not tried: the real plasmashell, pressing a number with fewer apps than the number (the code returns without doing anything), several screens, Super+N while the launcher is open, starting an app that is not running (the code is the click's).

## Restart after a crash (2026-12-21)

In the test desktop; only the dock's own process was signalled. DrKonqi is not installed on this machine, so the dialog was not seen.
- Before the change: `kill -SEGV` on the dock left no dock.
- After: `kill -SEGV` started a new dock (new process, the same single dock window, the same pinned apps in the screenshot), through the single-instance service without trouble. The log shows "KCrash: Attempting to start …".
- A loop of crashes within a minute: the first three crashes each started the dock again (the file counted 2, 3, 4). The fourth start did not set the flag: crashing it started nothing and the file stayed at 4.
- A clean quit (`Qt.quit()`) left no dock running and deleted the file. `ctest` 5/5.
- Found: `kill -SEGV` is a signal sent by hand, not a fault: when the handler does not restart, it returns and the process keeps running with SIGSEGV blocked. Use `kill -ABRT` to see the real end (done: the dock was gone).
- Not tried: with DrKonqi installed (whether its dialog also appears next to the restart), a crash in the real session, a crash during logout.

## Minimising with a hidden dock (2026-12-21)

In the test desktop with Magic Lamp switched on (the nest now seeds it, as on the owner's desktop); Konsole maximised over the dock; its minimise button clicked, filmed.
- Before: the window flew about 250 ms to the empty place; the dock began to slide in at the end of it (about 300 ms after the click).
- After, dodge mode, one window: the dock slides in during the flight and is up when the window lands in the Konsole icon.
- After, dodge mode, with the layout republished while the dock was hidden (icon spacing changed): the same, the window lands in the icon (this showed that the backend reads the item's own place, not the rectangle).
- The owner installed it and confirmed the dock is on time.
- A first version put the target below the screen edge when the dock would stay hidden. Filmed: the window sank to the lower right. The owner, with Konsole and another app open, saw every minimise sweep from the right and asked for the old look. Removed; filmed again with Kate and Konsole both maximised and Kate minimised (Konsole still in the way, the dock stays hidden): an even funnel down to the icon's place, no sweep.
- Memory 54.8 MB PSS, CPU 0.7% over 3 s (first version); no warnings in the log; `ctest` passes.
- Not tried after the second version: the owner's desktop; several screens; dodge active window; restoring a window from a hidden dock.

## Icon drop when minimising (2026-12-21)

In the test desktop with Magic Lamp, Konsole or Kate maximised over the dock, the minimise button clicked, the bottom of the screen filmed.
- Auto-hide: the lamp ran to the icon's place and, as it closed, the Konsole icon appeared there and fell below the screen edge, shrinking, in about 250 ms.
- Dodge mode with one window: the dock came back and no icon dropped (frames show the dock rising, no extra icon).
- Dodge mode with Kate and Konsole both over the dock, Kate minimised: the dock stayed hidden and the Kate icon dropped.
- Memory, ten minimise-and-restore cycles each from a fresh start (PSS): setting on 53.5 → 57.3 MB, setting off 53.7 → 57.4 MB (the growth is the windows and the lamp, not the icon). CPU over 4 s around one minimise: 0.8 to 1.0% with it on, 1.0% with it off (the figures include the test commands); idle 0.3%. No warnings in the log.
- Several screens: see below.
- Not tried: the owner's desktop; the dock at another icon size; a window of a group with several windows; with animations set to instant (the code skips the drop; not run).
- Timing, second version (owner: the icon came late; it should catch the window): the icon fades in at once and waits at the funnel's tip. Filmed in auto-hide: the icon is there while the window is still above it, the funnel closes on it, then it falls. Not measured in milliseconds.

### Icon drop at other animation speeds (2026-12-21)

The test desktop's `AnimationDurationFactor` set to 0.25, 1, 3 and 0, auto-hide, Konsole maximised, minimise button clicked, filmed (frame times from the film; about 17 ms apart).
- **1 (normal):** the lamp ran about 250 ms; the icon was at the funnel's tip from about 65 ms after the first lamp frame, while the window was still above it; it fell as the funnel closed (done about 310 ms after).
- **3 (slow):** the lamp ran about 730 ms; the icon was there by about 130 ms and waited; it fell after the funnel closed. Looks right.
- **0.25 (fast):** the lamp ran about 65 ms. With the 60 ms check the icon came about 45 ms after the window had gone. With the check shortened to 25 ms it came about 15 ms after the last lamp frame: at this speed it appears as the window lands, not before it (the dock hears of the minimise only after KWin has started the lamp).
- **0 (instant):** no icon, the window just goes (the code skips the drop); no warnings in the log.
- The owner's installed build has the 60 ms check; the 25 ms one is not installed yet. Magic Lamp's own duration setting (KWin effect settings) was not changed in any run.
- Earlier arrival (owner: "fades in a bit early"): in auto-hide the 25 ms check is skipped and the fade-in is `shortDuration` / 3. Filmed at normal speed: the icon is fully there about 60 to 80 ms after the first lamp frame with the funnel still wide. The gain over the previous version is about 25 to 40 ms and is near the floor: the dock hears of the minimise only after KWin has started the lamp. Dodge modes still wait the 25 ms check. Not installed at the time of writing.

### Icon drop with two screens (2026-12-21)

Test desktop with two screens of 1280x720 (`nest start 1280x720 2`), auto-hide, `DropIconWhenMinimized` on, KWrite on screen 1 and Konsole on screen 2, the bottom strip of both screens filmed.
- Konsole (screen 2) minimised: the lamp flew to its icon on screen 2 and the icon dropped there; nothing dropped on screen 1.
- KWrite (screen 1) minimised: the icon dropped on screen 1 only.
- Not run: the same without the screen check (that every dock would drop an icon is read from the code, not observed); a window moved between screens while minimised; dodge modes with two screens; a minimise on a screen whose dock is visible. `ctest` passes; no new warnings in the log (only the known portal message).
- On the owner's own desktop: not tried.

## Ripple when the dock comes back (2026-12-21)

Withdrawn the same day ([ADR-082](DECISIONS.md#adr-082-the-icons-ripple-when-the-dock-comes-back)); kept as it was recorded.

Test desktop, one screen, `RippleWhenShown` on, five icons (apps, launcher button, Trash). The top edge of icons found in each film frame (frames about 17 ms apart).
- **First version** (wave starts with the slide, 0.14 × `longDuration` between icons): the icons rose about 16 px above their place as the dock arrived and settled; all peaked in the same frame, so it read as one bounce, not a wave.
- **Second version** (starts 0.8 × `longDuration` after the return, 0.3 × `longDuration` between icons), reveal by an attention reveal with the pointer away, origin the middle: the middle icon peaked at about 575 ms, the outer ones (Spotify, Brave) at about 630 ms; each rose 15 to 17 px and was back at rest by about 790 ms. The wave is outward from the middle, the whole thing about half a second after the dock is up.
- **Dodge mode, a real minimise** (Konsole maximised, minimise button): the dock came back at once, the lamp landed in the Konsole icon at about 480 ms, and the wave ran from the middle about 80 ms later (peaks between 560 and 690 ms). While the lamp ends, the icon it lands in is already starting to rise; not noticeable in the frames.
- **From the pointer** (auto-hide, pointer at the dock's left side): the dock came back and the icons rose; the zoom on the icon under the pointer hides most of it, so the wave is hard to see in that case. Not measured.
- **Resources**, test desktop, six reveals over 32 s each, the dock restarted for each: memory (PSS) on 55.4 → 56.6 MB, off 55.4 → 57.3 MB (the same within noise); CPU 1.3% on, 1.1% off, of one core (the figures include the test commands; an earlier run of three reveals gave 1.3% against 0.9%). That is about 20 ms of CPU per wave at most. At rest `rippleClock` is -1 and nothing runs. No warnings in the log; `ctest` passes.
- Not tried: the owner's desktop; several screens (each dock has its own wave); a wave while the pointer enters and zooms in the middle of it; another icon size; animations set to instant (the code skips it; not run); dodge active window.

## Ripple when a window lands (2026-12-21)

Test desktop with Magic Lamp, Konsole maximised, the minimise button clicked, the dock filmed; the top edge of icons read from the frames (about 17 ms apart).
- **Dock always visible, first strengths** (rise 0.2 × icon size, decay 0.6): the lamp landed at about 485 ms; Konsole's icon sank 6 px, Trash (next to it) rose 7 px, Brave (two away) 7 px, the file icon 4 px, Spotify 2 px; all back at rest by about 800 ms. Visible but weak, so the strengths were raised (0.26, decay 0.45, sink 0.1).
- **Dodge mode** (dock hidden under the maximised window), with the new strengths: the dock came back at once (rising by about 440 ms), the lamp landed at about 480 ms, Konsole sank 8 px, Trash rose 17 px (measured from its outline, which is rough), Brave 11 px, Spotify 5 px; back at rest by about 800 ms.
- **Resources**, six minimise-and-restore cycles over 30 s each, dock restarted for each: PSS on 55.3 → 59.0 MB, off 54.8 → 58.3 MB (the growth is the windows and the lamp); CPU 1.9% on, 1.5% off, of one core (includes the test's clicks and KWin's lamp). No warnings in the log; `ctest` passes.
- Not tried: the owner's desktop; several screens (each dock checks the window's screen, as the icon drop does); a changed Magic Lamp duration or another minimise effect; auto-hide with the dock hidden (the code starts no wave, not filmed); a window of an app with several windows; the pointer on the dock during the wave.

### Ripple when a window lands: faster and stronger (2026-12-21)

The owner found the reaction slow and a little weak. First reaction 0.55 × `longDuration` after the minimise (was 0.9), hump 1.0 (was 1.2), sink 0.14, rise 0.34 (were 0.1 and 0.26). Filmed again (times from the film, the window counted as gone when no dark pixels remain above the dock).
- **Dock always visible:** the hit icon started to sink at about 414 ms, the window was gone at about 473 ms; the sink peaked at about 455 to 497 ms (10 px), Trash next to it rose 20 px by 473 ms, Brave 15 px by 507 ms, the file icon 9 px, Spotify 6 px; everything at rest by about 640 ms. The reaction begins about 60 ms before the window is gone, as the lamp's tip reaches the icon, and the neighbours peak just after the landing.
- **Dodge mode** (dock rising from hidden): the dock was up by about 447 ms, the neighbours began to rise at about 450 ms, the window was gone at about 497 ms, the peak was at about 530 to 547 ms, at rest by about 650 ms.
- Not repeated: memory and CPU (the same structure as before: one clock, nothing at rest). `ctest` passes. Not tried on the owner's desktop.

### Landing ripple and icon drop at other animation speeds (2026-12-21)

The owner asked that both follow whatever animation speed is set. Test desktop, `AnimationDurationFactor` 0.25, 0.5, 1, 2, 3 and 0, Magic Lamp, Konsole maximised, the minimise button clicked, filmed; times in ms from the film (frames 17 ms apart; "lamp" is from the first change in the window to the last frame with the window over the dock).
- **Landing ripple** (`RippleWhenMinimized`, dock always visible), the neighbours' peak against the moment the window is gone:

  | Factor | Lamp | Hit icon starts to sink | Neighbours peak | Against window gone |
  |---|---|---|---|---|
  | 0.25 | 55 | 314 | 346 | 32 after |
  | 0.5 | 120 | 384 | 397 | 19 after |
  | 1 | 246 | 391 | 509 | 3 after |
  | 2 | 463 | 530 | 746 | at the moment |
  | 3 | 701 | 653 | 988 | 16 before |

  The effect lengthens and shortens with the lamp (hump 50, 100, 200, 400, 600 ms: it is `longDuration`), and the peak stays within about 30 ms of the landing. At 0.25 the reaction starts as the window is gone, not before. Factor 0: no reaction, no warnings.
- **Icon drop** (auto-hide): at 1, 2 and 3 the icon is there from the start of the lamp, waits, and falls as the funnel closes (at 2 filmed: gone at about 780, the lamp ends at about 790); at 0.5 it was last seen 12 ms after the window; at 0.25 and 1 as in the earlier run; at 0 nothing drops. (My automatic reading of the icon's position was unreliable, picking up the window's own grey; the statements above are from the frames.)
- The dock hears of a minimise about 20 ms after the lamp starts at every speed: that part does not scale, which is why the fastest speed is the least exact.
- **Not changed by this:** the lamp's own duration (KWin's Magic Lamp setting, default 250 ms) is not read. With another value both effects keep their timing for the default length (early for a longer lamp, late for a shorter). Not tried.

### Minimise animation length and the launcher (2026-12-21)

Test desktop, Magic Lamp, speed 1.
- **`DockApp.minimizeAnimationMs()`** (called from the dock's QML while it ran, kwinrc changed between calls): Magic Lamp on without the key 250; `AnimationDuration=600` 600; `AnimationDuration=0` 250; Squash on 250; both off 0; no `[Plugins]` group 250; text in the value 250; no kwinrc file 250. No warnings in the log. Not run on another distribution; the function only reads a file through KConfig and falls back to the defaults, so nothing depends on the KWin version.
- **Lamp set to 600 ms** (`[Effect-magiclamp] AnimationDuration=600` in the nest's kwinrc; the key and group names confirmed by it: the lamp then took 574 ms in the film): the landing ripple's neighbours peaked at 778 ms, the moment the window was gone (it had started to sink at 710); the icon drop waited at the funnel's tip and fell as it closed (last frames about 815 to 866 ms). Before this change both were timed for 250 ms.
- **Launcher closing** (compact style, dock always visible, pointer away, Escape): the launcher panel shrank toward its button and was gone at about 250 ms; the button icon sank 11 px and peaked at about 240 to 255 ms, Spotify next to it rose 16 px (peak about 236 to 258 ms), the file icon 10 px, Brave 7 px; at rest again by about 420 ms. Not filmed: the full-screen style, closing by the button itself with the pointer on the dock (the zoom hides most of the wave), closing by choosing an app, a second screen.
- `ctest` passes.

## Before 0.3.0 (2026-12-21)

- `ctest` 5/5 here.
- `./scripts/test-old-kde.sh` (Debian 13): builds, 4/4 tests, installs, both launcher styles start; passed.
- `./scripts/test-distros.sh` (the CMake files and `install.sh` changed since 0.2.6: the icon is installed with `ECMInstallIcons`): arch, fedora, tumbleweed, ubuntu, debian, neon, alpine and void passed. NixOS (the flake) was not run.
- Test desktop, one screen, a profile with neither setting in `powerdockrc`: both read true; minimising KWrite with its title-bar button started the ripple (the clock ran from 83 ms to 383 ms across the samples and was back at rest afterwards); the log showed only the known portal message. The launcher's ripple is removed in the code (no `onLauncherOpenChanged` left); closing the launcher was not filmed again.

## Recent files in the menu (2026-12-22)

- `ctest` 5/5.
- Test desktop, one screen, history entries written into its own activity database (files kept outside any hidden folder, as paths containing `/.` are skipped). Dock: the submenu on a pinned app that was not running and on a running one (below the window list); folders for Dolphin; a file chosen opened in KWrite. Konsole, which takes no files, showed no submenu although the database had an entry for it. With the setting off the menu was as before. Compact and full-screen launcher: the submenu on a search result; in the compact one a file chosen opened and the launcher closed.
- Memory (`nest mem`, the first layout): +3 MB after the first menu, no growth after ten more.
- Not tried: history that Plasma records by itself (nothing was recorded in the test desktop, by D-Bus events or by KWrite), Favorites and "All apps" right-clicks (same call as search results), choosing a file in the full-screen launcher, two files of one name, long names, history turned off.

## Show and hide delays (2026-12-22)

- `ctest` 5/5.
- Test desktop, auto-hide, one screen. Timed from the pointer reaching or leaving the dock's zone to `dockHidden` changing, for show/hide of 120/600, 800/2000, 0/0 and 1000/3000 ms: 102/591, 794/2001, 0/0 and 1001/3001 ms, with one show and one hide each (no flicker at 0). With a 0 ms hide delay the pointer moved from an icon up into its preview card and back without the dock hiding.
- The owner tried the build on their desktop ("looks fine") and set the defaults to 40 and 400 ms. Those two values themselves were not timed again.
- Not tried: the dodge modes with other delays, two screens, a touch screen.

## Sound indicator and mute button (2026-12-22)

- `ctest` 6/6, with the new `tst_soundmatch`.
- Test desktop, one screen, its own PipeWire with every hardware monitor off (only "Dummy Output"), silent audio.
  - Matching (with the speaker on icons that was later removed): `konsole -e mpv --no-video` gave the sound to mpv, not to Konsole.
  - Preview button: Haruna muted and unmuted, playing and paused, and play/pause still worked; mpv, which has no player controls, had the button alone; with both playing, muting mpv left Haruna unmuted.
- Memory (`nest mem`), a fresh dock and one playing app, previews opened and closed, media controls on against off: after one preview private 46.8 against 45.6 MB, after ten more 48.2 against 46.8 MB. Idle CPU 0.4% of a core both ways, with the preview closed.
- Installed on the owner's PC; they tried it and approved the preview button. The speaker on the icon was removed after that.
- Not tried: a real browser, Spotify, a Flatpak app, two screens, a system without plasma-pa, NixOS. The distribution check (`scripts/test-distros.sh`) has not run since the new import.

## Recently used apps (2026-12-22)

- `ctest` 6/6.
- Test desktop, one screen. Closed apps stayed with no dot, three at most, after the running ones; a click reopened one (filmed: the bounce carried over); "Keep in Dock" pinned it and "Remove from Recent Apps" dropped it. Closing the last running app and one before it were filmed.
- The switch: unchecked in the settings window, the icons went and the list was emptied; checked again, a newly closed app appeared.
- Two virtual desktops with "Only apps on the current desktop": an app open on the other desktop was not listed, and was once closed.
- Memory (`nest mem`), two runs each, three recent apps against the setting off: private 44.2 and 44.3 MB against 43.5 MB. Idle CPU 0.6 to 1.0% of a core both ways.
- Installed on the development PC at the owner's request; it built and the dock started. The owner then asked for the commit, with the setting off by default.
- Not tried: two screens, several activities, the hide modes, instant animation speed, a real desktop.

## Left and right edges (2026-12-22)

Test desktop, 1280x720, 48 px icons. `ctest` 6/6.

- Seen on the left and right edges: dock, dots, zoom, label, preview card with one and two windows (stacked), an icon's right-click menu, the compact launcher, the full screen launcher (left), recent apps (left).
- Filmed: auto-hide showing and hiding (right), a Magic Lamp minimise into the dock with the ripple (left), the dropping icon with the dock hidden (right), dragging to reorder and dragging off with the poof (left). A hidden left dock came back when the pointer touched the edge.
- Dodge windows (left): maximising a window hid the dock, restoring it brought it back.
- Two screens: a left dock on each, set in the config file before starting.
- The edge changed from the settings window and while running; the bottom dock looked as before.
- Memory and CPU at rest, the same on all three edges: private 37.1 to 37.2 MB, 0.3% of a core.
- Not tried: a real desktop, real thumbnails (the test desktop has no PipeWire), a panel above or below the dock, dropping files on the dock or the Trash, more icons than fit, instant animation speed, the music and mute buttons in the stacked card. (Panels and more icons than fit were tried later: below.)

## Sharing the edge with Plasma's panels, and fitting (2026-12-22)

Test desktop, 1920x1080, with `plasmashell` running in it and panels made through `qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript`. "Area" is `workspace.clientArea(KWin.MaximizeArea, …)`, read by a KWin script after each change. `ctest` 6/6.

| Case | Result |
|---|---|
| Two floating corner panels, 56 px; dock 68 px; before the fix | area 956 high (124 reserved) |
| The same, after | 1012; dock and panels on one line |
| Panels 30, 40, 48, 56, 90 px, changed with the dock running | 1012, except 990 at 90 |
| Panels dodging, auto-hiding, windows go below | 1012 |
| Panels removed and added; top panel alone and with bottom ones | as expected (1012; y 30, 982) |
| `plasmashell` quit and started again | 1012 both times, panels at the edge |
| Dock icons 96 and 32 px; auto-hide and dodge | 958, 1024; 1024 |
| Full-width and centred 44 px panel | dock 44 px in, 968; 1036 with the dock auto-hiding |
| Full width made from corner panels, and back | noticed within 14 s; re-centring seen when an app opened |
| Left dock: bottom panels only; left panel 40 and 90 px | x 68; 68, 90; bottom panels unmoved |
| Two screens, panels on one | each dock right; only that screen's limited in length |
| 14, 20, 24 pins between corner panels | 48, 41, 35 px icons |
| 45 pins there | dock inside the panels, 30 px |
| 24 and 60 pins, no panels | 48 px; 24 px, whole width |
| 24 pins on the left edge | 28 px, fits the height |

- Seen: the launcher above a dock inside a full-width panel; dodge there hid the dock under a maximised window; Overview showed no trace of the strips.
- Filmed: an app opening in a full dock ([BUG-093](BUGS.md#bug-093-a-full-dock-snaps-smaller-before-the-new-icon-grows), fixed; BUG-094, open).
- At rest with panels, with `PanelSpace` switched off and on: private 42.7 and 43.0 MB, 0.7–0.8% of a core both; no queries in 20 idle seconds (before the settings watch was added).
- Not tried: the owner's desktop, scaled screens, panels of other themes (a fitting floating panel is taken as 16 px longer than Plasma says), widgets locked by an administrator, another dock or bar on the same edge.

## A screen's own size and visibility (2026-12-22)

Test desktop, two screens of 1280x720. `ctest` 7/7 (new: `tst_screenvalues`).

- Second screen 80 px and auto-hide: only that dock changed; first stayed 48 px, reserving 68. Kept after a restart.
- Chosen by clicking the drop-down (40 px); kept when the default size then changed.
- Screenshot with 72 px and dodge windows on the second screen.
- "Defaults" removed both lists.
- One screen: the settings page has no new controls.
- Scrolling the Dock page changed a setting ([BUG-095](BUGS.md#bug-095-scrolling-the-settings-window-changes-settings)); fixed and scrolled again.
- Not tried: a real second screen, unplugging one, dodge actually hiding on only one screen, the launcher opened by the keyboard with unequal docks.

## The seek bar (2026-12-22)

Test desktop, Haruna playing a 3:42 test video. `ctest` 7/7 (`tst_mediaplayer` now checks the time format).

- The card showed the player's time and length. A click on the bar moved the player from 0:13 to 2:52.
- Dragging the handle far outside the card: the card stayed; the player jumped to 0:00 on release, then the card closed.
- Paused: a click moved the player, and both showed the same time ([BUG-096](BUGS.md#bug-096-the-seek-bar-shows-another-time-than-the-player-after-a-jump)).
- Mouse wheel over the bar: the position did not change.
- D-Bus calls in 5 s: 10 with the card up and playing, 0 with it closed.
- A fake MPRIS player: no bar with `CanSeek` false, or with no length; without a track id a click sent `Seek` with the difference and the card showed the new time; quitting it removed the card.
- Dock on the left edge: the row fits the narrow card.
- Memory against the same build without the bar, two runs each: the same before any preview (39.7 MB private); after three previews 42.8 to 42.9 MB without, 44.4 to 45.0 MB with. Idle CPU the same (0.2 to 0.3%).
- Installed on the owner's PC: the owner reports that it works. Which players they tried was not said.
- Not tried: a track changing while the bar is held.

## File-copy progress (2026-12-22)

Test desktop with `plasmashell` as the job server; Dolphin, split view, copying 30,000 small files.

- `dbus-monitor` showed `LauncherEntry.Update` from plasmashell for `application://org.kde.dolphin`: `count` 1, `progress` 0.1 rising to 0.98.
- The dock showed the bar on Dolphin's icon and a badge "1"; both were gone when the copy finished.
- With the owner's accent colour (dark purple) the filled part of the bar is faint.
- Not tried: two jobs at once, a paused job, Ark, a browser download, on the owner's desktop.
- With a Plasma panel (icon-only task bar) beside the dock, jobs made through `org.kde.JobViewServerV2` as an app makes them: both showed "1" with one job and "2" with two. The panel's badge is dark, the dock's red like all its badges. `ctest` 8/8 (new: `tst_launcherbadges`).

## "All apps": categories and two views (2026-12-22)

Test desktop, 91 apps. `ctest` 9/9 (new: `tst_categories`).

- **Compact and full screen, both views:** the View button's menu switched them and the choice was saved. A category chip narrowed the list.
- **A category:** opened from the small icons or the name; filmed opening and closing (it grows from its box and shrinks back). On closing, one frame near the end shows the popup's blur without its content; not compared with a folder popup.
- **Mouse:** an app started straight from a box closed the launcher and then counted as used. Right-click inside an opened category showed the app's menu. Escape closed the menu, a click beside the popup closed the popup.
- **Keyboard:** arrows chose a box, Enter opened it, arrows moved inside, Escape closed it, a typed letter went to the search. In the compact list, Left and Right changed category.
- **Screens:** 1366x768 and 1080x1920 as well as 1920x1080, full screen.
- **Settings:** the "All apps" row shows on the App Launcher page.
- **Memory** (private, compact panel, measured 30 s after closing, over up to four openings): last commit 66 to 69 MB; list view about 73 MB; category view 75 to 79 MB, levelling off. At rest about 38 MB for both builds. Leaving out the reading of categories saved about 3 MB, leaving out the category row about 2 to 4 MB.
- **Idle CPU:** 0.6 to 0.8% of a core after closing, as before (the measuring itself is about 0.7%).
- **Not tried:** the owner's desktop, two screens, a light colour scheme, a right-to-left language, menus edited by hand.

## Right-click outside the compact launcher (2026-12-22)

In the test desktop, 1920x1080, bottom dock (BUG-102).

- **Before:** right click on the bare desktop, launcher open: the "Dock Settings…" menu (reproduced).
- **After:** the launcher closes, as with a left click. The same with a category popup open and with a favorites folder open.
- **Unchanged:** right click on an empty place inside the panel gives "Dock Settings…"; so does the background of the full-screen grid. A right click inside the panel but outside an open category popup closes only the popup.
- **Not tried:** a side dock, two screens, right click on a Plasma panel while the launcher is open.

## Full-screen pages: dragging and the arrow keys (2026-12-23)

In the test desktop, 1920x1080, three pages (BUG-103 to 105, ADR-097). The test input moves in steps of 40 to 100 px, and the first two steps are used up before Qt counts a drag, so distances are what the pages moved.

- **Drag:** the pages follow the pointer; 200 px turned a page (the limit is 192), 30 px went back, a quick 90 px flick turned one, both ways. Past the first and last page they moved at half speed and sprang back.
- **Drag from an app:** turned the page, started nothing, no tile lit during or after. Hovering highlights again afterwards.
- **Drag above and below the grid:** turns a page; a plain click there still closes. Right-button drag turns nothing.
- **Glide after release:** 0.26 to 0.31 s at normal speed, about 20 ms at instant, 0.74 to 0.79 s at `AnimationDurationFactor` 3.
- **Wheel:** one page per notch, as before.
- **Arrows:** right from the edge of page 1 to the same row of page 2 and left back again; at the right edge of the last page, nothing happens.
- **Settings:** the "All apps" row is removed; the build and the 9 tests pass.
- **Not tried:** a real mouse or a touchscreen, the owner's desktop, an upright or small screen, a list with one page only, two screens.

## Memory with graphics memory counted (2026-12-23)

Asked for because the installed dock's service had reported memory peaks of 465 and 556 MB, against 230 MB for a copy from before the categories. In the test desktop, 1920x1080; five rounds per run, each opening the compact and the full-screen launcher, then 35 s idle; a last reading after 5.5 minutes more. MB of the dock's own (anonymous) memory plus its graphics memory (`drm-total-system` in `/proc/PID/fdinfo`), sampled four times a second. Earlier memory figures in this file leave graphics memory out.

| Run | Highest | 35 s after closing | 5.5 min later |
|---|---|---|---|
| Last commit, list | 221 | 202 | 149 |
| Working tree, list | 217 | 200 | 152 |
| Working tree, categories (four opened each time) | 256 | 216 | 171 |

- **No growth** from round to round in any run.
- **At start:** about 62 MB (67 for categories).
- **The list view** costs what it did before. **The category view** adds about 15 MB of graphics memory in use and about 20 MB that is still held after 5.5 minutes.
- **Also in the last commit:** about 94 MB of graphics memory still held 5.5 minutes after closing (25 MB at start). Not looked into.
- **The installed copy**, 35 minutes in, with the owner's own use: 126 MB resident and 48 MB swapped, peaks of 319 MB and 156 MB swapped (service figures, file cache included).
- **Not reproduced:** the 465 and 556 MB. Not covered: window previews, the settings window, hours of use.

## Release checks after 0.3.0, stopped partway (2026-12-23)

- `ctest` 9/9 here.
- `scripts/test-old-kde.sh` (Debian 13): failed to build ([BUG-106](BUGS.md#bug-106-did-not-build-on-qt-68-after-the-seek-bar)); after the fix it built, passed 8/8, installed and started with both launcher styles.
- `scripts/test-distros.sh`: arch and fedora passed. Stopped during tumbleweed at the owner's request, before a performance pass. Not run: tumbleweed, ubuntu, debian, neon, alpine, void, nixos.
- Test desktop, no `powerdockrc`: the dock, both launchers and Settings open; only the known log warnings.
- These must be run again after further code changes.

## Performance overhaul (2026-12-23)

Test desktop, 1920x1080, ten pinned apps, release build of both versions, same steps. "Before" is commit `0716f9b`.

**Memory** (own = private memory; graphics = `drm-total-system` in `/proc/PID/fdinfo`; MB):

| State | Before: own + graphics | After |
|---|---|---|
| At rest, 14 s after start | 39 + 25 | 36 + 24 |
| Each launcher view opened once, at the most | 217 together | 178 together |
| 30 s after the launcher closed | 80 + 126 | 58 + 25 |

**Work:**

| | Before | After |
|---|---|---|
| At rest (test desktop) | only the test hook's 20 wake-ups a second (the installed dock: one in 20 s) | only the test hook's |
| Zooming continuously, mouse at 1000 Hz | 42% of a core | 15% |
| The same, mouse at 125 Hz | 14.5% | 10.8% |
| QML evaluations in 2 s of zooming | 87,000 | 29,000 |
| Longest preparation of a frame as the pointer first enters | 18 to 20 ms | 4 to 9 ms |
| Start to first frame | 305 to 331 ms | 225 to 245 ms |
| Compact launcher, 20 s or more after its last use, to first frame | 163 to 196 ms | 55 to 74 ms |
| Full-screen launcher, the same | 163 to 186 ms | 100 to 127 ms |
| Loaded libraries at start | 294 | 280 |

**Looks and behaviour:**

| Check | Result |
|---|---|
| Look, compared pixel by pixel with the version before | 28 states: at rest, three places zoomed, badge, progress bar at rest and zoomed, left and right edge at rest and zoomed, preview card; compact panel, its list, a hovered row, scrolled, search, category boxes, an open category; the full-screen grid, keyboard choice, second page, boxes, an open category; a folder closed and open; settings. All the same but for the blinking text cursor |
| Blur outline | the same as KSvg's for the 16 Plasma Styles installed here, at seven sizes each (`tst_frameshape`) |
| Input at 1000 reports a second | a click at the end of a sweep starts the right app; reordering; dragging off; click beside the launcher |
| Minimising | filmed with the dock shown and hidden: same target, ripple and icon drop as before |
| Launcher's first opening after a pause, and closing | filmed, both styles: appears 50 to 90 ms sooner, no flash |
| Preview with a live window | the same picture; the card's code is ready 31 ms after the first hover, the card due after 400 |
| Two screens | zoom, launcher and auto-hide on each |
| Making and destroying the launcher | 24 rounds with folders, search and categories, then 90 more: no crash; own memory 62 to 72 MB, level from the 45th of the 90 on |
| A window changing its title 20 times a second | no more wake-ups than before |
| `ctest` | 10/10 |

Not covered: another graphics driver, a 4K or fast screen, scaling, a real 1000 Hz mouse, hours of use, Debian 13 and the other distributions (to be run before the release).

How: the sampler, scripts and pictures were temporary. `nest input sweep X Y MS HZ` moves as a mouse of that rate does.

## The full-screen launcher's log warnings (2026-12-23)

A window holding nothing but Plasma's `PageIndicator`, run with Qt's `qml` tool, logged `QQmlContext: Cannot set property on internal context.` 3 times with 3 dots and 5 times with 5. So the warning comes from Plasma's page dots, once per dot, and not from PowerDock (BUG-088, BUG-101).

## The shorter settings window (2026-12-23)

ADR-101, in the test desktop at 1280x720 with a real pointer and keys.

| Check | Result |
|---|---|
| Every page, one and two screens | photographed; each fits the default window without scrolling |
| Search | "autohide" finds "Hide the dock"; "zzz" says that nothing was found; Escape clears it; choosing a page leaves it |
| Sliders | dragging, Right, Home and End; the zoom's left end turns it off and one step right turns it on at 1.1 |
| Wheel over a slider | value unchanged; the page scrolls in a window 360 px high. In the window of before, the same wheel changed icon size and spacing (BUG-110) |
| Other controls, each tried once | Recent apps; screen edge left and bottom; hiding by keyboard, after which the delays appear; four power buttons, after which the shortcuts go |
| Reset, after changing five settings | all back to their defaults, and the controls follow |
| Off and on | no dock, window stays with its note; dock back |
| Second screen unplugged with its page open | goes to General, and the page leaves the sidebar |
| Memory (PSS) after 5 and 15 openings, 20 s later | 110.5 and 115.1 MB; the window of before 115.6 and 119.4 (BUG-111) |
| Log | no new warnings |
| `ctest` | 11/11 |
| Debian 13 (`test-old-kde.sh`) | builds, tests and starts; the settings window itself was not opened there |

Not tried: every setting once, the icon picker, a light colour scheme, a real second monitor.

## Updating (2026-12-23)

ADR-102. In a throwaway test desktop, with releases 0.4.0 to 0.4.11 made from a local copy of the source and a stand-in for GitHub's answer. The owner's dock was not touched.

| Check | Result |
|---|---|
| `install.sh` over the running dock | installed, the new one running |
| Check for Updates | the newer version offered, with the notice at the foot of the sidebar |
| Update | the old dock kept running through the build; then the new one; Go Back offered |
| A release that crashes 3 s after it starts | the one before put back and running; the window says which version did not start |
| A release that does not compile | the installed version and its process untouched |
| Go Back | the version before, running; "You are back…" |
| **Update or Repair**: the command line of the desktop file's action, run by hand | updated to the newest release |
| A failed update while the window stayed open | shown when the window got the focus back (BUG-114) |
| Retry in Terminal | a terminal with the build's error, then "Press Enter to close" |
| Details | opens `update.log` (the test desktop asks with what) |
| Environment of the dock an update started | no `POWERDOCK_REF` or `POWERDOCK_JOBS` (BUG-113) |
| In a throwaway service of the real session | a child of the service is ended with it; a unit of its own survives (BUG-112) |
| `ctest` | 13/13 |
| Debian 13 (`test-old-kde.sh`) | builds, 12/12 tests, installs |

Not tried (a whole update on a real desktop with systemd was, [below](#the-daily-check-and-the-owners-pc-2026-12-23)): real GitHub with a newer release than the one installed; choosing Update or Repair in the menu itself; missing packages; a copy from a package manager; a dock that is turned off (only in `tst_swap.sh`); `uninstall.sh`; `test-distros.sh`.

## The daily check, and the owner's PC (2026-12-23)

ADR-103. Memory in the test desktop, installed build, a real HTTPS request to GitHub:

| Check | Result |
|---|---|
| Request made inside the dock | PSS 80.9 MB before, 86.3 and 86.5 MB after (two runs); 80.8 MB after the same time with the check off |
| Request made by `powerdock --latest-release` | the dock's own memory (Private_Dirty) 42.2 MB at 40 s, 42.2–42.3 MB at 110 s, the same with the check off (two runs each). PSS varied from 53 to 80 MB with what else was running |
| `ctest` | 13/13 |
| Debian 13 (`test-old-kde.sh`) | builds, 12/12 tests, installs |

On the owner's PC, `install.sh` run in a systemd unit, over the installed 0.3.0, pointed at a local test release:

| Check | Result |
|---|---|
| Install | built, installed, the new dock started in its own app service; the version before kept in `previous` |
| First check by itself | about a minute after the start it found 0.3.0.1; the notification was accepted by Plasma |
| Dock's own memory afterwards | 50.6 MB |
| **Update**, pressed by the owner | `update.sh` ran in `powerdock-update.service`; 2 min 4 s, 1.3 GB peak; the old dock's service stopped and the installer lived on; 0.3.0.1 running in a new app service; 0.3.0 kept |
| After the test settings were taken away | the first check reached the real GitHub, found 0.3.0, said nothing; 52.1 MB |
| Update or Repair's script with a copy newer than every release (throwaway `HOME`) | nothing downloaded or changed (BUG-116) |
| `install.sh` once more, with that fix, over 0.3.0.1 | 0.3.0 running in its app service, none of the test settings |

## Release checks for 0.4.0: missing packages, uninstaller, packaged copy (2026-12-23)

In the Debian 13 test image, as an ordinary user, with local releases:

| Check | Result |
|---|---|
| `update.sh` with `ninja-build` removed, no terminal | state failed, 0.3.0 kept, the log gives the `apt-get` command |
| The same in a terminal, answering yes (what **Retry in Terminal** runs) | package installed, 0.3.1 built and installed, 0.3.0 kept for Go Back |
| `uninstall.sh` with a dock running | dock stopped, settings kept; the three icons were left (BUG-117), fixed and run again: nothing else of PowerDock left |
| `uninstall.sh --purge` | settings removed too |

In the test desktop, with a dock the updater cannot replace (not in `~/.local`, as a packaged copy): a newer version is offered with "Update it with your package manager" and What's New; no Update button and no daily-check switch.

## Distributions for 0.4.0 (2026-12-23)

A snapshot of commit `2ebef70` plus the uninstaller fix, one after another (`scripts/test-distros.sh`, then `nixos`):

| Distribution | Result |
|---|---|
| Arch, Fedora 45, Alpine edge, Void | built, 13/13 tests, installed, dock started with both launcher styles |
| openSUSE Tumbleweed, Ubuntu 26.04.1, Debian 13, KDE neon | built, 12/12 tests (`appstreamtest` not there), installed, started the same way |
| NixOS (flake) | built; reports 0.3.0; dock and compact launcher start |

The version number was still 0.3.0.

## Release of 0.4.0 (2026-12-23)

| Check | Result |
|---|---|
| Debian 13 test image: 0.3.0 installed by its own installer and running, then the install command pointed at the release commit | 0.4.0 installed, a new dock running, the old one gone, settings kept, updater installed |
| `test-old-kde.sh` on the release commit | builds, 12/12 tests, installs, starts |
| `makepkg` with the pinned recipe, installing nothing | checksum passed, 13/13 tests, package holds the updater scripts |
| After publishing: the README's command from GitHub, in a clean container | installed 0.4.0 |
| `powerdock --latest-release` against GitHub | `v0.4.0` |

Not tried yet: updating an installed dock to a newer release found on GitHub.

## First update from GitHub (2026-12-23)

The owner's PC, the dock built from source and still numbered 0.3.0, after 0.4.0 was published:

| Check | Result |
|---|---|
| **Check for Updates** and **Update**, pressed by the owner | built in `powerdock-update.service` from the GitHub repository at `v0.4.0` while the old dock ran; 2 min 48 s, 1.2 GB peak |
| Afterwards | 0.4.0 running in a new app service, no installer variables, no load errors, 0.3.0 kept for Go Back; 56.6 MB of its own |
