# Maintaining PowerDock

How to change PowerDock later without re-reading the whole project, and without cutting corners. Written for whoever does the next update, a person or an AI assistant.

## 1. Asking for a change (for the owner)

These save time and tokens and cost nothing in quality:

- **One subject per session.** Start a new session (or `/clear`) for an unrelated change. A long session re-reads its whole history on every step.
- **Say where, what and when.** "Full-screen launcher: after closing a folder, the next click does nothing" beats "the folder is buggy". Say how often it happens.
- **Attach a screenshot** for anything visual, and say which screen it was on.
- **Batch small related things** into one request.
- **Say how far to go:** fix only; or also install on this PC; push; release. Nothing is pushed, installed or released unless asked.
- **After a Plasma, Qt or KDE Frameworks upgrade**, if the dock is gone or misbehaves, choose **Update or Repair PowerDock** in its entry's menu in the app launcher (or run `get.sh` or `./install.sh`), and say which versions changed.

## 2. Starting a change (for whoever does it)

1. `CLAUDE.md`, then this page.
2. Find the feature in the map below. Read **those files and that section**, nothing else yet.
3. `grep -n "^## BUG-" docs/BUGS.md` and read the entries that name the feature. Most traps were already met once.
4. If the change goes against a decision, `grep -n "^## ADR-" docs/DECISIONS.md` and read that one. Decisions are superseded by a new record, not edited away.

Don't read the records (`DECISIONS.md`, `BUGS.md`, `TEST-RESULTS.md`, `DEVLOG.md`) from top to bottom, and don't open the images. What is planned next is in [ROADMAP.md](ROADMAP.md).

## 3. Where things are

QML is in `src/qml/`, C++ in `src/`. § is the section of [ARCHITECTURE.md](ARCHITECTURE.md).

| Feature | Files | § | Check with |
|---|---|---|---|
| Layout and zoom, screen edge | `Dock.qml` (`slots`, `dockLayout`, `baseline`), `DockTile.qml`, `IconAhead.qml`, `Magnifier.js`, `dockwindow.cpp`, `shellwindow.cpp` (`holdMove`) | 5, 7 | `tst_magnifier`; film; anything placed on screen: all three edges |
| One icon: dots, badge, progress, bounce, clicks | `DockItem.qml`, `Dock.qml` (`activate`), `launcherbadges.cpp` | 6, 9, 11 | `scripts/test-badges.py`; film |
| Apps arriving and leaving | `Dock.qml` (`replaceRow`, `leaveGap`), `DockItem.qml` (`takeOver`) | 4, 5.2 | film a launch and a quit, pinned and not |
| Recently used apps | `Dock.qml` (`syncRecent`, `rememberRecent`, `everywhere`), `RecentItem.qml`, `dockmenus.cpp` (`showRecentMenu`), `dockapp.cpp` (`appInfo`, `icon`) | 5.6 | close the last running app and one before it, and reopen: film all three; the switch; two virtual desktops |
| Hiding | `Dock.qml` (`wantsHidden`, `hideOffset`, `pointerWantsShown`, `updateOverlap`, `dropLoader`, `impactLift`), `DockItem.qml` (`minimizeTarget`, the icon's `Translate`), `LauncherButton.qml` and `TrashItem.qml` (their `Translate`), `dockwindow.cpp` | 8 | each hide mode; a window over the dock; minimise a window with the dock hidden and film it (Magic Lamp is on in the nest) |
| Drag and drop | `Dock.qml` (`beginDrag`…, `dropArea`), `Poof.qml` | 10 | drag by hand or with `nest input` |
| Blur, surfaces, screens | `shellwindow.cpp`, `frameshape.cpp`, `dockwindow.cpp`, `launcherwindow.cpp`, `popupwindow.cpp`, `screens.cpp`, `ScreenValues.js`, `Main.qml` | 3, 18 | film over the wallpaper; `nest start 1280x720 2` |
| Panels, reserved space, fitting | `panelspace.cpp`, `dockwindow.cpp` (`place`), `Dock.qml` (`fittingSize`, `lengthAt`, `reservedSpace`) | 3.5, 5.1 | `plasmashell` in the nest with panels added by `evaluateScript`; read KWin's maximise area ([how](TEST-RESULTS.md#sharing-the-edge-with-plasmas-panels-and-fitting-2026-12-22)) |
| Restart after a crash | `main.cpp` (`countStart`, `KCrash::setFlags`) | 15 | in the nest: `kill -ABRT` the dock's own process (never `-SEGV`: a signal sent by hand lets the handler return and the process lives on); watch the starts file |
| Super+1 to 9, the Super key | `appkeys.cpp`, `applauncher.cpp` (`setSuperKeyEnabled`), `Main.qml`, `Dock.qml` (`openAppNumber`) | 15 | the test desktop has its own shortcut service: check take, press, give back, `--cleanup` |
| Window previews, music row, seek bar | `PreviewController.qml`, `WindowPreview.qml`, `DockPreview.qml`, `PreviewSizes.qml`, `SeekBar.qml`, `mediaplayer.cpp`, `Dock.qml` | 16, 16.1 | `tst_previewcontroller`, `tst_mediaplayer`; thumbnails only on a real desktop; Haruna in the test desktop has an MPRIS player |
| Sound: the preview's mute button | `SoundStreams.qml`, `soundmatch.cpp`, `WindowPreview.qml`, `Dock.qml` (`soundLoader`) | 16.2 | `tst_soundmatch`; the test desktop with its own PipeWire and no hardware monitors, so nothing real is muted or heard |
| Launcher | `Launcher.qml`, `CompactLauncher.qml`, `FullScreenLauncher.qml`, `AppList.qml`, `SearchResults.qml` (right-click menu), `applauncher.cpp`, `searchmodel.h` | 17 | both styles; right-click an app, a search result and an empty place; in full screen drag the pages (also from an app and from beside the grid) and press left and right at a page's edge |
| Launcher footer: profile, shortcuts, Power menu | `PowerButtons.qml`, `FooterButton.qml`, `ProfileButton.qml`, `Launcher.qml` (`runSessionAction`), `dockmenus.cpp` (`showActionsMenu`); settings `SessionButtons`, `FooterShortcuts` | 17, 12, [ADR-068](DECISIONS.md) | both styles; Power menu above and below; Sleep only where supported |
| Favorites and folders | `FavoritesGrid.qml`, `FavoriteTile.qml`, `FolderPopup.qml`, `FavoriteLayout.js`, `favorites.cpp` | 17 | `tst_favoritelayout`; open, close, click while closing |
| "All apps": categories and the two views | `CategoryGrid.qml`, `CategoryPopup.qml`, `CategoryBar.qml`, `ViewButton.qml`, `Categories.js`, `CompactLauncher.qml`, `FullScreenLauncher.qml`, `applauncher.cpp` (`readCategories`, `usedApps`) | 17 | `tst_categories`; both views in both styles; open and close a category (film); keyboard; right-click in a category; an upright screen |
| Menus, recent files | `dockmenus.cpp` (`addRecentFiles`), `Launcher.qml` | 12 | right-click each kind, dock and both launcher styles; recent files need history entries, written into the nest's own database ([how](TEST-RESULTS.md#recent-files-in-the-menu-2026-12-22)) |
| Trash | `trash.cpp`, `TrashItem.qml` | 13 | `kioclient move` and `gio trash`, then empty |
| Settings | `powerdocksettings.kcfg`, `SettingsWindow.qml`, `SettingsGroup.qml`, `SettingRow.qml`, `SettingsSearch.js`, `dockapp.cpp` | 15, [CONFIGURATION.md](CONFIGURATION.md) | `tst_settingssearch`; change it with the dock running; search for it; two screens for the Screens page |
| Colours and theme | `docktheme.cpp`, the `KSvg.FrameSvgItem`s | 14 | a light and a dark style; `nest audit` |
| Timings | see the table | 19 | film opening **and** closing |
| Memory and CPU | `nest mem`, `nest cpu`; what is kept and when it is let go | 20 | before and after, same steps |
| Updating, going back | `updater.cpp`, `data/update/update.sh`, `swap.sh`, `install.sh`, the desktop file's action | 15.1 | `tst_updater`, `tst_swap.sh`; a good, a crashing and an unbuildable release, in a throwaway test desktop ([how](DEVELOPMENT.md#6-the-test-desktop-scriptsnest)) |
| Install, uninstall, distributions | `get.sh` (`family_packages()`), `install.sh`, `uninstall.sh`, `flake.nix`, `packaging/`, `scripts/test-distros.sh`, `main.cpp` (`--cleanup`) | 15, 17.6 | the test desktop, or a container; a temporary `HOME` alone is not enough ([DEVELOPMENT.md §3](DEVELOPMENT.md#installing)) |

## 4. How much checking

Do the row that matches, and every row above it.

| The change | Check |
|---|---|
| Words, docs | Read the diff |
| Arithmetic or arrangement logic | Add to the unit test; `ctest` |
| Behaviour | `ctest`; then `nest build`, `nest start`, do the thing; `nest log` shows no new warnings |
| Anything that moves or appears | Film it opening **and** closing and look at the frames; `nest audit`; show the owner before switching a new look on |
| Surfaces, blur, screens, hiding | Also two screens, and auto-hide |
| Anything that keeps something alive, or adds a timer, binding or window | `nest mem` after a use and after waiting 25 s; `nest cpu 5` at rest. Nothing may run at rest, and nothing may grow from one use to the next |
| Before a release | [DEVELOPMENT.md §10](DEVELOPMENT.md#10-releasing), including the Debian 13 check |

Test recipes: [DEVELOPMENT.md §6](DEVELOPMENT.md#6-the-test-desktop-scriptsnest).

## 5. Traps already paid for

**Tasks and the desktop**

| Trap | Ref |
|---|---|
| The task model gives an app a **new row** when it starts, opens a window and quits. Delegates are recreated; don't hold on to them | BUG-060 |
| Keep `TasksModel` use in `Dock.qml`, `DockItem.qml` and `dockmenus.cpp` | ADR-001 |
| Every `dataChanged` restarts work: look at which roles changed first | BUG-073 |
| GTK and Electron apps trash files without telling KDE | BUG-062 |
| A KRunner result's app is the `.desktop` file in `urls[0]`, not its id | BUG-080 |
| A new way to open something from the dock must call `Dock.closeLauncher()`, or the open launcher stays over the app | BUG-081, ADR-070 |

**Windows and blur**

| Trap | Ref |
|---|---|
| A blur region takes effect with the next frame handed to KWin; Qt's GUI thread runs ahead of rendering. Keep the `afterAnimating` / `afterSynchronizing` split | BUG-051, 063 |
| Blur cannot fade: skip it under a quarter opacity | BUG-056 |
| Never leave a window without a blur region: "force blur" effects then blur all of it, and the launcher's covers the screen. Use `blurNothing()`. KWindowSystem also reapplies the last region on the next show | BUG-077 |
| Qt picks a new window's screen from the middle of its rectangle; never place an empty one at a screen's corner | BUG-066 |
| A window can be taken down from outside (screen unplugged). Reset its "open" state | BUG-067 |
| A window's `visibleChanged(false)` also fires while it is being deleted, after the derived class's members are gone. Disconnect such handlers in the destructor | BUG-079 |
| A layer surface that windows cover gets no frames: a changed exclusive zone or size is not sent. Make it anew | BUG-090 |
| A popup made at the moment it is wanted must be placed before its window shows, or the size 0 ends the program | BUG-098 |
| A popup's input: `Qt.WindowTransparentForInput` while it closes | BUG-054 |

**QML and drawing**

| Trap | Ref |
|---|---|
| A `Loader` has properties `item`, `progress`, `source` and `status`: unqualified inside one, they are the loader's, even over an id of that name outside | BUG-069, 084 |
| Disabled items draw Kirigami icons grey. Block input with a cover, not `enabled: false` | BUG-064 |
| Native text breaks up when scaled: draw into a layer while animating | BUG-052 |
| A themed frame smaller than its corners draws dark lines | BUG-048 |
| Plasma's scroll bars and list headings draw the theme's lines. Use `SectionHeader.qml`, and insets of 0 on a `ScrollBar` | ADR-072 |
| KDE's drop-downs and number boxes change with the mouse wheel: `wheelEnabled: false` on a page that scrolls. Its slider ignores that: cover it with a `MouseArea` | BUG-095, 110 |
| A new QML file must be listed in `src/CMakeLists.txt` | |

**Movement and the pointer**

| Trap | Ref |
|---|---|
| At "instant" animation speed `longDuration` is **1**, never 0 | BUG-065 |
| One value per movement: a second animation on top runs at another speed | BUG-059 |
| A list moving under a resting pointer reports hover. Use `PointerWatch` | BUG-040, 047, 050 |

**Memory and CPU**

| Trap | Ref |
|---|---|
| A timer that starts itself again while a condition is false is polling: start it when the condition becomes true | BUG-071 |
| Make things when used and let them go when idle; freed memory only returns after `DockApp.trimMemorySoon()` | BUG-070 |
| Freed graphics memory stays with Mesa until something else is freed; a dock at rest frees nothing | BUG-108 |
| Never set Qt's or Mesa's environment variables in the dock, or hand it an installer's: every app started from it inherits them | ADR-098, BUG-113 |
| An HTTPS request leaves some 6 MB behind: make it in a short-lived process | ADR-103 |
| PSS moves with what else has the same libraries loaded: compare two builds by private memory (`Private_Dirty`) | ADR-103 |

**Installing and updating**

| Trap | Ref |
|---|---|
| What the dock starts is part of its systemd service and is ended with it. Anything that stops the dock runs in a unit of its own | BUG-112 |
| `install.sh` stops whichever dock is on the session bus, whatever its `HOME` | ADR-102 |
| `notify-send` can hang for half a minute when nothing receives it: give it a `timeout` | ADR-102 |

**Building elsewhere, and testing**

| Trap | Ref |
|---|---|
| A new library goes into every list in `get.sh`, the PKGBUILD, `package.nix` and the Debian Dockerfile. Distributions split packages differently: only a container shows what a list misses | BUG-082, [DEVELOPMENT.md §2](DEVELOPMENT.md#2-dependencies) |
| Older KDE and Qt lack some newer API; guard it and run the Debian check | BUG-031, 106 |
| A fault only the user sees may come from their setup: compare their `kwinrc` (effects) with the test desktop's and load it there | BUG-077 |
| Native menus look doubled (ring plus inner box) under a translucent Kvantum theme. Test a plain Qt program or Dolphin before blaming the dock | ADR-069 |
| `QQmlContext: Cannot set property on internal context.` in the log comes from Plasma's page dots | BUG-088 |
| Qt logs to the journal, and `/usr/bin/qmltestrunner` may be Qt 5's | BUG-003, 006 |
| A crash that appeared "somewhere in the last releases": ASan may stay silent; run under `gdb` and try the commits one by one | BUG-079, [DEVELOPMENT.md §6](DEVELOPMENT.md#6-the-test-desktop-scriptsnest) |

## 6. Records to write

Append; no need to read the old entries to get the form. The last number: `grep "^## BUG-" docs/BUGS.md | tail -1` (same for `ADR-`).

**Bug** (`BUGS.md`, plus a row in its index table):

```markdown
## BUG-NNN: One line saying what went wrong

- **Found:** date, how.
- **Symptom:**
- **Cause:**
- **Fix:**
- **Status:** Fixed; what was actually checked.
```

**Decision** (`DECISIONS.md`, plus a row in its index table):

```markdown
## ADR-NNN: The decision

- **Status:** Accepted, date.
- **Context:** why it came up.
- **Decision:**
- **Not chosen:** and why.
- **Consequences:**
```

**Journal** (`DEVLOG.md`): `## date: subject`, the request, what was done, what is left.

And, as they apply:

| What | Where |
|---|---|
| Behaviour or structure | `ARCHITECTURE.md`, and the map above if files moved |
| A setting | `CONFIGURATION.md` |
| What was run and what came out | a dated section at the end of `TEST-RESULTS.md`; and move the item in the table of `TESTING.md` |
| Another way to install, another distribution | `INSTALL.md` |
| Something built, released or planned | `ROADMAP.md` |

The README stays short: only what would make someone choose PowerDock goes there ([ADR-073](DECISIONS.md#adr-073-a-short-readme)). Say each thing in one place and link to it ([ADR-100](DECISIONS.md#adr-100-current-documents-and-records-are-kept-apart)). Write as verified only what was seen.

## 7. Saving tokens without saving on care

- Search first (`grep -n`), then read the range you need.
- Film cropped areas, look at the contact sheet, open single frames only where something looks wrong.
- Don't start subagents for a small change: each begins knowing nothing.
- One commit per fix, with a message saying what the user would notice. Later, `git log --oneline` and `git show` answer "why" without reading code.
- Reproduce a bug before fixing it, and repeat the same steps after. This is not the place to save.
