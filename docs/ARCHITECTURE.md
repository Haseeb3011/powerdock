# Architecture

How PowerDock works, from the window it lives in down to how one icon decides where to draw itself. *Why* it is built this way is in [DECISIONS.md](DECISIONS.md); each section links its decision.

**Read only what you need:** [MAINTAINING.md §3](MAINTAINING.md#3-where-things-are) says which section and which files belong to each feature.

| | |
|---|---|
| The program and its files | [1](#1-the-big-picture), [2](#2-source-tree), [15 settings and plumbing](#15-settings-the-settings-window-and-app-plumbing) |
| Windows on the screen | [3 surfaces, blur, panels](#3-the-window-dockwindow), [18 several screens](#18-one-dock-per-screen) |
| The row of icons | [4 tasks](#4-tasks-where-the-icons-come-from), [5 layout and zoom](#5-layout), [6 one icon](#6-inside-a-dockitem) |
| Behaviour | [7 pointer](#7-pointer-input-and-hover), [8 hiding](#8-visibility-hide-modes), [9 clicks](#9-what-a-left-click-does-dockactivate), [10 dragging](#10-drag-and-drop) |
| Parts | [11 badges](#11-badges-launcherbadges), [12 menus](#12-menus-dockmenus), [13 Trash](#13-trash-trash), [16 previews, music, sound](#16-window-previews), [17 launcher](#17-app-launcher) |
| Across everything | [14 theming](#14-theming), [19 animations](#19-animations), [20 performance and memory](#20-performance-and-memory) |

## 1. The big picture

PowerDock is one process, `powerdock`:

- a **C++ backend** (`src/*.cpp`) for what QML can't do or does badly: layer-shell windows, blur, D-Bus, native menus, KIO jobs, global shortcuts;
- a **QML front end** (`src/qml/`) for everything visual: layout, zoom, animation, input;
- **Plasma's own libraries** for the hard parts: `libtaskmanager` for windows and pinned apps, `libplasma` and `KSvg` for theming, `KWindowEffects` for blur, KRunner for search;
- **two shell scripts** (`data/update/`) that replace the installed copy from outside the dock ([§15.1](#151-updating)).

```
Main.qml                        what exists once: screens, launcher, settings, Super key
 ├─ Dock.qml × screens          a DockWindow: layout, zoom, hiding, drag and drop
 │   ├─ LauncherButton.qml
 │   ├─ DockItem.qml × N        one per row of the TasksModel
 │   ├─ RecentItem.qml × 0–3    recently used apps
 │   ├─ TrashItem.qml
 │   ├─ HoverLabel.qml, Poof.qml
 │   └─ DockPreview.qml         the window previews, once wanted
 ├─ Launcher.qml                a LauncherWindow, while in use
 └─ SettingsWindow.qml          a normal window, while open

C++ singletons used by the QML
   DockSettings    ~/.config/powerdockrc          DockTheme       Plasma Style colours
   DockApp         login entry, icons, trimming   DockMenus       native QMenus
   Screens         connected screens              Trash           state and actions
   LauncherBadges  badges and jobs, from D-Bus    AppLauncher     applications, session, Super key
   AppKeys         Super+1 to 9                   Favorites, RecentFiles   KDE's history
   Updater         a newer release, updating
```

## 2. Source tree

```
PowerDock/
├── CMakeLists.txt              Version; ECM and find_package for Qt, KF6, Plasma, LayerShellQt, LibTaskManager
├── run.sh                      Build and restart a debug dock
├── get.sh, install.sh, uninstall.sh   Install from source on any supported distribution (ADR-071)
├── src/
│   ├── CMakeLists.txt          The powerdock target, its QML module (io.github.haseeb3011.powerdock), install rules
│   ├── main.cpp                App setup, command line, importing pins on first run, restart after a crash
│   ├── powerdocksettings.kcfg  Settings schema → generated DockSettings class
│   │                           -- windows
│   ├── shellwindow.*           ShellWindow: base of every surface; blur, contrast, input mask, pointer, screen
│   ├── frameshape.*            FrameShape: the outline of a themed frame at any size, for the blur (§3.3)
│   ├── dockwindow.*            DockWindow: the dock's layer-shell surface
│   ├── panelspace.*            PanelSpace: sharing the edge with Plasma's panels (§3.5)
│   ├── launcherwindow.*        LauncherWindow: the launcher's layer-shell surface
│   ├── popupwindow.*           PopupWindow: a popup with the style's blur (an open folder or category)
│   │                           -- services for the QML
│   ├── dockapp.*               DockApp: start at login, reset, window highlight, icons, memory trimming, KWin's minimise time
│   ├── docktheme.*             DockTheme: Plasma Style colours
│   ├── dockmenus.*             DockMenus: every right-click menu, and the Power and View menus (§12)
│   ├── launcherbadges.*        LauncherBadges: badges and file jobs over D-Bus (§11)
│   ├── trash.*                 Trash: empty or full, open, empty, move to trash (§13)
│   ├── screens.*               Screens: connected screens and which one is the main one (§18)
│   ├── appkeys.*               AppKeys: Super+1 to 9 (§15)
│   ├── mediaplayer.*           MediaPlayer: finding and controlling an app's music player (§16.1)
│   ├── soundmatch.*            SoundMatch: whether a sound stream belongs to an app (§16.2)
│   ├── applauncher.*           AppLauncher: applications, launching, session actions, user folders, Super key (§17)
│   ├── favorites.*             Favorites: KDE's favorites
│   ├── recentfiles.*           RecentFiles: Plasma's recent files
│   ├── searchmodel.h           SearchModel: KRunner's search
│   ├── updater.*               Updater: a newer release, and starting update.sh (§15.1)
│   ├── savenow.h               Writes a changed setting out at once
│   └── qml/
│       ├── Main.qml            Root: one Dock per screen; launcher, settings window, Super key
│       ├── Dock.qml            One screen's dock: metrics, slots, zoom, hiding, drag and drop, tasks model
│       ├── DockTile.qml        The place of one icon, on any edge: the base of the next four (§5.0)
│       ├── DockItem.qml, RecentItem.qml, LauncherButton.qml, TrashItem.qml
│       ├── IconAhead.qml       Draws an icon's zoomed size before it is needed (§5.5)
│       ├── HoverLabel.qml, Poof.qml, FlatButton.qml
│       ├── Magnifier.js        Zoom and layout maths (unit-tested)
│       ├── ScreenValues.js     Settings per screen (unit-tested, §18.1)
│       ├── PreviewController, PreviewSizes, DockPreview, WindowPreview, SeekBar, SoundStreams   Previews (§16)
│       ├── Launcher, CompactLauncher, FullScreenLauncher and their parts   The launcher (§17)
│       └── SettingsWindow, SettingsGroup, SettingRow, SettingsSearch.js   The settings window (§15)
├── data/                       The desktop file (with "Update or Repair"), icons/ (ADR-075),
│                               update/ (update.sh, swap.sh, §15.1)
├── flake.nix                   The NixOS package (packaging/nix/package.nix)
├── packaging/                  Arch recipe (not on the AUR), Nix package, container checks
├── scripts/
│   ├── nest/                   The test desktop (DEVELOPMENT.md §6)
│   ├── test-badges.py          Publishes fake badges
│   ├── test-old-kde.sh         Builds and starts on Debian 13, in Docker
│   └── test-distros.sh         The same, plus the install, on each supported distribution
├── tests/                      Unit tests (TESTING.md)
└── docs/                       This documentation
```

## 3. The window: `DockWindow`

> `DockWindow`, `LauncherWindow` and `PopupWindow` share a base class, `ShellWindow` (`src/shellwindow.cpp`), which does the blur and contrast described in §3.3 and places the window on its screen (§18). The first two are layer-shell surfaces.

`DockWindow` (`src/dockwindow.cpp`) is a `QQuickWindow` subclass registered to QML, and `Dock.qml`'s root is a `DockWindow { … }`. Decision: [ADR-002](DECISIONS.md#adr-002-wayland-layer-shell-surface-via-layershellqt).

### 3.1 Layer-shell setup

This happens in the constructor, because it must be done before the platform window exists:

| Setting | Value | Why |
|---|---|---|
| Scope | `dock` | Identifies the surface to KWin |
| Layer | `LayerTop` | Above normal windows. Fullscreen windows still cover it, which is correct. `LayerOverlay` while the launcher is open on its screen (§17). |
| Anchors | the dock's edge and both sides next to it (Bottom + Left + Right; Left or Right + Top + Bottom) | A strip the whole length of the edge, so zoom can lengthen the dock without resizing the surface. Set from `edge`, which is fixed once the window is shown (§5.0). |
| Exclusive edge | the dock's edge | Space is reserved there when the exclusive zone is > 0 |
| Exclusive zone | from `PanelSpace` (§3.5) | QML's `reservedSpace` (above 0 only in "Always visible" mode) when no panel reserves on the edge; -1 when one does |
| Keyboard | None | The dock never takes keyboard focus |
| Activate on show | false | Showing the dock never steals focus |
| `wantsToBeOnActiveScreen` | false | Stays on the screen it was made for (§18) |

The window's **length** along its edge is set to the screen's (`fitToScreen()`); the compositor shortens it to what panels leave free. Its **thickness** comes from QML: enough for a fully zoomed icon, plus bounce height, plus the label or preview card (see §5.1). Most of it is transparent and click-through.

The window is shown in `componentComplete()`, after QML has set all properties, so the surface is created with the right size and mask.

### 3.2 Input mask (click-through)

`inputRect` (in window coordinates) becomes `QWindow::setMask(QRegion)`, which Qt's Wayland backend sends as the surface's input region. Pointer events outside it go to whatever is underneath. QML sets `inputRect` to the `hoverZone` item (§7):

- **at rest:** the dock background plus the gap down to the screen edge;
- **while zoomed:** extended upwards to cover the grown icons;
- **when hidden:** a 2 px strip at the screen edge, to reveal the dock.

An empty `QRegion` would mean "the whole window takes input", so `updateInputMask()` never sends one and falls back to a 1 px strip. Changes are joined and set once, as the next frame is made (`updateInputMaskSoon`).

### 3.3 Blur and background contrast

`blurItems` is a list of QML items: the dock background, the labels, the preview card, the launcher's surface, the folder popup's frame. `blurRegion()` takes each one that is visible and **at least a quarter opaque**. Blur cannot fade, so on something nearly faded away it would be left as an empty blurred box (BUG-056). For each item it:

1. builds its shape. If the item has an `imagePath` (it is a `KSvg.FrameSvgItem`), PowerDock asks its own `FrameShape` for that image path and prefix. Otherwise the shape is the item's rectangle. (Why its own: [BUG-010](BUGS.md#bug-010-blur-region-wider-than-the-dock-square-corner).) `FrameShape` takes KSvg's `mask()` once, at a small size, and stretches it in the middle for every other; a style where that would not be exact is found out at the start and asked each time (`tst_frameshape` compares both for every installed style);
2. maps it through the item's position and transform into the window (slide, zoom and the launcher's scale included);
3. merges all the shapes into one region.

The region goes to `KWindowEffects::enableBlurBehind` and `KWindowEffects::enableBackgroundContrast`, with the enabled state and contrast, intensity and saturation taken from `Plasma::Theme`. Your Plasma Style decides whether there is blur at all, exactly as for panels.

**When it is sent** matters more than it looks ([ADR-057](DECISIONS.md#adr-057-blur-is-measured-after-the-animations-and-sent-after-the-scene-sync)). KWin applies a region with the next frame it is handed, so the region has to leave with the frame it was measured for:

1. A geometry change calls `scheduleEffectsUpdate()`, which only marks the region dirty and asks for a frame.
2. `afterAnimating` (GUI thread, this frame's animation values are in place) computes the region.
3. `afterSynchronizing` (the render thread has taken over the scene; the previous frame is certainly gone) sends it: directly with the single-threaded renderer, otherwise queued to the GUI thread. A region that is already in force is not sent again.

Sending earlier put the blur one frame ahead of everything that moves (BUG-063); sending it unqueued-late put it a frame behind (BUG-051). A window always has a region: `blurNothing()` names a pixel outside it before the first show, on every hide and when nothing is to be blurred. KWindowSystem puts the last region it was given on a new surface as it appears, and blur effects that force blur take the whole window when there is none (BUG-077, ADR-066). QML also calls `scheduleEffectsUpdate()` when something moves only its parent (the dock sliding, a popup growing), because the child's own geometry doesn't change.

### 3.4 Screen geometry

`screenGeometry` exposes the screen rectangle in global compositor coordinates. QML uses it to find windows overlapping the dock (§8.2). It updates when the window moves to another screen or the screen's geometry changes. Signals connect with `Qt::UniqueConnection` through a member slot; see [BUG-013](BUGS.md#bug-013-qtuniqueconnection-with-a-lambda).

### 3.5 Sharing the edge with Plasma's panels (`PanelSpace`)

[ADR-091](DECISIONS.md#adr-091-the-dock-shares-its-edge-with-plasmas-panels). QML says how much to keep clear (`reservedSpace`) and how short the dock can get (`shortestLength`); `PanelSpace` decides:

| Panels reserving on the dock's edge | Dock's zone | Margin | Strip reserves | `lengthLimit` |
|---|---|---|---|---|
| none | `reservedSpace` | 0 | nothing | 0 |
| leaving room in the middle | -1 | 0 | what `reservedSpace` exceeds the panel by | that room |
| in the middle | -1 | the panel's zone (`edgeOffset`) | `reservedSpace` | 0 |

Two `SpaceStrip`s (1 px, transparent, no input, bottom layer, scope `powerdock-space`): the **gauge**, stretched across the screen, whose size KWin changes with every reservation; and the **strut**, made anew for each change ([BUG-090](BUGS.md#bug-090-a-change-to-the-reserving-strip-is-not-sent-while-windows-cover-it)). The gauge's resize, `plasmashell` registering, its settings being saved and the dock's length changing start a 100 ms timer; then `plasmashell` is asked, asynchronously and without being started for it.

`edgeOffset` is added to the dodge rectangle (`dockRect`) and to the room the launcher keeps.

## 4. Tasks: where the icons come from

`Dock.qml` creates a `TaskManager.TasksModel`, the same model Plasma's own task manager uses, configured like Plasma's Icons-only Task Manager in manual-sort mode. Decision: [ADR-003](DECISIONS.md#adr-003-reuse-plasmas-tasksmodel-from-libtaskmanager).

| Property | Value | Effect |
|---|---|---|
| `groupMode` | `GroupApplications` | One icon per app; several windows become a group |
| `groupInline` | false | Groups are one row with child rows |
| `sortMode` | `SortManual` | The user's order, which drag-reorder changes |
| `separateLaunchers` | false | Pinned launchers and windows share one list |
| `launchInPlace` | true | A launching app stays in its pinned position |
| `hideActivatedLaunchers` | true | A pinned app that is running shows as its window row, not twice |
| `filterByVirtualDesktop` | setting `CurrentDesktopOnly` | |
| `filterByActivity` | true | Only the current activity's windows |
| `filterByScreen` | setting `ScreenAppsOnly` | Off by default: every dock shows the apps of all screens (§18) |

**Rows are replaced, not updated.** The model gives an app a *new row* when it starts, when its window opens and when it quits: an add and a remove within a millisecond, in either order. Since each row is a delegate, the dock hands over from the old `DockItem` to the new one (§5.2, [ADR-058](DECISIONS.md#adr-058-icons-hand-over-between-rows-and-a-departed-one-leaves-a-closing-gap)). Don't keep a reference to a `DockItem` across model changes.

Rows expose roles such as `IsLauncher`, `IsWindow`, `IsStartup`, `IsActive`, `IsGroupParent`, `IsDemandingAttention`, `HasLauncher`, `LauncherUrlWithoutIcon`, `AppId`, `AppName`, `decoration` and `display`. Methods used: `requestActivate`, `requestNewInstance`, `requestToggleMinimized`, `requestClose`, `requestOpenUrls`, `requestAddLauncher`, `requestRemoveLauncher`, `move`, `syncLaunchers`, `requestPublishDelegateGeometry`.

**Persistence:** on startup `launcherList` is set from `DockSettings.launchers`. Whenever the model changes its launcher list (pin, unpin, reorder plus `syncLaunchers()`), `onLauncherListChanged` writes it back and saves `powerdockrc`.

**First-run import:** if `powerdockrc` has no `Launchers` key yet, `importPanelLaunchers()` in `main.cpp` reads `plasma-org.kde.plasma.desktop-appletsrc`. It finds the first panel (`org.kde.panel`) containing `org.kde.plasma.icontasks` or `org.kde.plasma.taskmanager` and copies that widget's `launchers`. See [ADR-012](DECISIONS.md#adr-012-import-pinned-apps-from-plasmas-task-manager-on-first-run).

## 5. Layout

### 5.0 Along and across

[ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge). The sections below describe the bottom edge; on a side edge the same is turned:

- **Along the dock** is x at the bottom and y at a side. `Magnifier.layout`, the slots and `pointerX` know only this direction (`Dock.alongOf` picks it from a point; `contentStart` is where the resting row starts).
- **Across** is the distance from the screen edge. `Dock.baseline` is where a resting icon's side nearest the edge is, and `zoomedEnd` how far the largest icon reaches. Everything is placed from these two.
- `DockTile` places an icon's slot, gives the position and `transformOrigin` for its icon (`iconX`, `iconY`, `iconOrigin`), turns a lift into a move away from the edge (`awayX`, `awayY`) and slides on the axis along the dock only.
- `Main.qml` makes the docks anew when the edge changes.
- On a side edge the preview card stacks its windows (`WindowPreview.vertical`), and the launcher is told the edge and the room the dock takes (`Launcher.dockEdge`, `dockSpace`).

### 5.1 Metrics

All are derived from the icon size and zoom settings. `Dock.iconSize` is `DockSettings.iconSize` (default 48), or less when the dock would not fit: `fittingSize` is the largest size at which `lengthAt(size)` (icons, lines, zoom and frame) fits `lengthLimit` or the window's length; `shownSize` eases to it ([ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons)). The surface's thickness and `reservedSpace` use the set size.

| Name | Formula | At 48 px |
|---|---|---|
| `spacing` | round(iconSize × `IconSpacing` / 100), 12% by default | 6 |
| `slotSize` | iconSize + spacing | 54 |
| `separatorSlotSize` | max(2, min(spacing, 12% of iconSize)) × 2 + 1 | 13 |
| `indicatorSpace` (strip below icons for dots) | max(5, round(iconSize / 8)) | 6 |
| `bounceHeight` | round(iconSize × 0.5) | 24 |
| background height | svg top margin + iconSize + indicatorSpace + svg bottom margin | depends on the Plasma Style |
| window thickness | gap + svg edge margin + indicatorSpace + iconSize × maxZoom + bounceHeight + label or card (its height at the bottom, its width at a side) + small spacing | depends on the card |

`baseline` is the edge-side of a resting icon in window coordinates (its bottom, at the bottom edge). Every icon is positioned relative to it and grows **away from the screen edge** from it.

### 5.2 Slots

The dock is a row of **slots**, computed in `Dock.qml` as `slots`:

```
[launcher][task 0]…[task k] | [task k+1]…[task n][recent…] | [trash]
                            ↑ separator                     ↑ separator (only if Trash shown and something is before it)
```

- A **task slot** is `slotSize × appear` wide, where `appear` animates from 0 to 1 when an item is created, so new icons open a gap smoothly.
- A **separator slot** is `separatorSlotSize` wide and **not zoomable**.
- The **pinned/running separator** follows `separatorAfter`, the last row whose item is pinned (`IsLauncher || HasLauncher`), and only when at least one unpinned row exists. Its width follows the largest `appear` of the unpinned icons, so it opens with the first of them.
- A **gap slot** is the room a departed icon leaves (`gapRow`, `gapWidth`). `closeGap` takes its width to 0. A separator that goes leaves a gap the same way.
- `slots` returns the list, the slot index of each row, of the launcher button and of the Trash, and the plain widths the zoom maths works on.

`itemsRevision` is bumped on `Repeater.itemAdded` and `itemRemoved`, so bindings that call `tasksRepeater.itemAt()` re-run once delegates exist, or when another delegate takes the same index (`hoveredItem`).

**One value per movement.** While an app arrives or leaves, only `appear` or `gapWidth` animates; the icons' positions, the separators and the background are all worked out from it, so they move together. Giving icons their own slide on top made the background and the icons run at different speeds (BUG-059). The slide (`Behavior on x`) is for reordering only, pulsed by `rowsMoved`.

**Handing over** (`replaceRow`, on every `itemAdded`): the new item takes over from a row of the same launcher URL that is only a launcher or a startup, or from one removed less than 100 ms ago (`departed`). `DockItem.takeOver()` sets it to full size, carries the launch state and the point of the bounce, and `fillGap` takes back the gap the old one had just left (BUG-060).

### 5.3 Magnification (`Magnifier.js`)

The maths is in a `.pragma library` file with no QML dependencies, so it can be unit-tested. Decision: [ADR-006](DECISIONS.md#adr-006-cos-magnification-anchored-at-the-pointer).

**Scale of one slot**, where `d` = distance from the slot's *rest* centre to the pointer and `R` = range:

```
scale(d) = 1 + (maxZoom − 1) · cos²(π·d / 2R)   for |d| < R
scale(d) = 1                                     otherwise
```

cos² gives a bell curve: maxZoom under the pointer, falling smoothly and with zero slope to 1 at distance R. That smoothness is what makes it feel fluid. `R = zoomRange × slotSize`, with a default of 2.5 slots.

**Laying out the row:** zoomed widths are `width × scale` (non-zoomable slots keep scale 1), and positions are their running sums. Then the whole row is **shifted** so that the point under the pointer stays under the pointer:

1. Find the slot `k` that contains the pointer in *rest* coordinates, and the fraction `f` of the way across it.
2. In the zoomed layout, that same point is at `x[k] + f · width[k]`.
3. `offset = pointer − zoomedPoint`; add `offset` to every `x`.

When the pointer is outside the row, the zoomed point is extrapolated linearly from the nearest end, which keeps the layout continuous. The result `{ x[], width[], scale[], start, end, restWidth }` is in rest coordinates (0 = left edge of the resting row). `start..end` is the zoomed row's extent, and the background spans exactly that, so the dock widens around the zoom as on macOS.

**Easing in and out:** `amount` (0…1) multiplies the extra scale. `Dock.zoomAmount` animates to 1 when the pointer is inside and back to 0 when it leaves, over `Kirigami.Units.longDuration` (OutCubic). The pointer keeps its last position while zoom eases out, so the icons settle back smoothly.

`slotAt(result, pos)` returns the slot under a position. It's used for hover, the label, drag targets and drops.

### 5.4 Positioning items

- `content` is an `Item` whose `x` is the left edge of the **resting** row, centred on the screen: `(window.width − restWidth) / 2`. It never moves while zooming, so the rest coordinates stay stable.
- Each icon (`DockTile`) is placed at `x = layout.x[slot]`, `width = layout.width[slot]`, `y = baseline − iconSize × zoom`, with its height reaching down to the window bottom. So the clickable area runs from the top of the zoomed icon down to the screen edge, including the gap (Fitts's law: slamming the pointer into the edge still hits the icon).
- The background `FrameSvgItem` is placed at `content.x + layout.start − svg left margin` and is `(end − start) + both margins` wide.

### 5.5 Rendering icons sharply

`Kirigami.Icon` rasterises an icon at its item size, and re-rasterising every frame while zooming is expensive. PowerDock instead:

- renders each icon at `renderSize` = `iconSize × maxZoom` **while zoom is active** (`hiResIcons`: pointer inside, zoom easing, or dragging), and at exactly `iconSize` otherwise;
- displays it at `iconSize × zoom × appear` through a `scale` transform about its side nearest the screen edge (`iconOrigin`).

The zoomed size is drawn ahead of time by `IconAhead.qml`: once an icon has stood still for 400 ms, an unseen `Kirigami.Icon` with the same source and colours draws it into the icon loader's cache, and goes (BUG-109).

The result: one re-rasterisation per icon when the pointer enters, from the cache, smooth GPU scaling during zoom, and pixel-exact icons at rest. `roundToIconSize: false` is required, or Kirigami snaps the render size to standard icon sizes. Decision: [ADR-007](DECISIONS.md#adr-007-render-icons-at-maximum-size-only-while-zooming).

### 5.6 Recently used apps

[ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones).

- **The list:** `Dock.rememberRecent` puts an unpinned app's `applications:` address at the front of `DockSettings.recentApps` when its row appears and again when it goes.
- **What a dock shows:** `syncRecent` takes the first three that are installed, shown in menus, not pinned and without an icon here (`DockApp.appInfo`), and changes `recentModel` only where it differs. It runs when rows, pins, the list or the setting change, and **at once** when a row is removed (BUG-086).
- **Layout:** `RecentItem` slots (`type: "recent"`) come after the tasks and before the Trash's line, so hover, zoom and the input region treat them as icons. The line after the pinned apps also opens for them. A removed one leaves its own closing gap (`recentGapWidth`).
- **Handing over:** a click bounces the icon and launches; the app's new row takes over from it in `replaceRow`, bounce included. When the last running app closes, its recent icon takes over in place.
- **Filtered docks:** the `everywhere` `Loader` holds a second `TasksModel` with no filters while the setting is on and this dock filters by desktop or screen, or there is more than one activity.

## 6. Inside a `DockItem`

| Part | Implementation |
|---|---|
| Icon | `Kirigami.Icon` with source `model.decoration`; scaled (§5.5); hidden while it is the dragged item |
| Bounce | A `Translate` on the icon moves it `bounce × bounceHeight` away from the edge; `bounce` animates 0→1→0. The ripple (§8.4) is added there too |
| Launch bounce | Loops while `launching` or `model.IsStartup`. Each half takes `longDuration × 1.4` (OutQuad up, InQuad down, like gravity). `alwaysRunToEnd` lets the last bounce land. `launching` is set when a click launches a not-running app, and cleared when the app gets a window or after 10 s. |
| Attention bounce | 3 bounces (each half `longDuration × 1.2`) when `IsDemandingAttention` or badge `urgent` becomes true, repeated every 5 s while it lasts. Skipped while a launch bounce is running. |
| Animations off | If Plasma's animation speed is "instant", no bounces, gaps or slides run. Kirigami reports `longDuration` as **1** then, never 0, so the check is `longDuration > 1` (`Dock.animationsEnabled`, BUG-065). A near-zero infinite loop would spin the CPU. |
| Running dots | One circle per window, at most 3, each `max(4, iconSize/12)` px wide, centred in `indicatorSpace`. The count is `ChildCount` for a group, otherwise 1. In a `Loader`, for running apps only. Accent colour for the active app, text colour at 75% otherwise. |
| Badge | A pill at the top right of the icon, in the Plasma Style's negative (red) text colour with white bold text; "99+" above 99. It is a child of the icon, so it zooms with it. In a `Loader`, made only while there is a count. |
| Progress | The Plasma Style's progress bar (`widgets/bar_meter_horizontal`: `bar-inactive` track, `bar-active` fill, height from `hint-bar-size`), 80% of the icon's width at its foot, as Plasma's own `ProgressBar` draws it. In a `Loader`, made only while there is progress, and not scaled with the icon. It follows the bounce. ([ADR-064](DECISIONS.md#adr-064-the-progress-bar-is-the-plasma-styles)) |
| Appear | `appear` animates 0→1 on creation (OutCubic, `longDuration`); the slot width and icon scale multiply by it. A new item that takes over from another starts at 1 (§5.2). |
| Slide | In `DockTile.qml`: `Behavior on x` (`y` on a side edge) runs only while `dock.animateLayout` is on (a short while after rows **move**), and only for an item that has had its first place (`placed`) and is fully there. So reordering animates, a new icon grows where it belongs (BUG-058), and zoom tracking doesn't lag. |
| Magic Lamp target | An invisible `minimizeTarget` item at the rest icon's position and size. Its geometry is published with `requestPublishDelegateGeometry` 250 ms after the layout settles or the row's start moves (it is centred, BUG-072), when the dock is not zoomed. It is put in its place as it is published. Its `y` takes `hideOffset` away, so it stands at the icon's place with the dock shown whether or not the dock is slid away ([ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once)). When the dock is zoomed nothing polls: the timer starts when the zoom has settled (BUG-071). libtaskmanager's Wayland backend reads the **delegate item's own** geometry when it is published and ignores the rectangle argument (BUG-083); that is why a correctly sized stand-in item is passed and why its own place is what is set. |
| Clicks | Left: `dock.activate(row)` (§9). Middle: `requestNewInstance`. Right: `DockMenus.showTaskMenu`. |
| Drag start | Left press, then movement beyond `Qt.styleHints.startDragDistance`, calls `dock.beginDrag()`; later moves call `dock.moveDrag()` and release calls `dock.endDrag()`. A click that turned into a drag is not treated as a click. |

## 7. Pointer input and hover

**One report a frame** ([ADR-099](DECISIONS.md#adr-099-one-pointer-report-a-frame)): a mouse may report its place 1000 times a second. `ShellWindow::event` passes the first move on and holds those that follow within the same frame, the latest replacing the one before. It is passed on as the next frame is made (`UpdateRequest`), after half a frame if none is being made, and before any other input event, so a click lands where the pointer is.

`hoverZone` is a non-visual `Item` at window level. It is not inside the sliding container (§8), so it always covers the dock's real position or the reveal strip. It holds:

- a `HoverHandler`, which sets `pointerX = scene x − content.x` (rest coordinates) while the pointer is over the zone and no icon drag is running;
- a `DropArea` for external drags (§10.2);
- the spring-loading timer (§10.2).

`pointerInside` = not dragged off ∧ (hovering ∨ over the preview card ∨ external drag inside ∨ dragging an icon). It drives `zoomAmount`. "Not dragged off" comes first because Wayland keeps the pointer on the dock while the button is held, so the hover check alone stays true (BUG-061). `hoveredSlot`, `hoveredIndex`, `trashHovered` and `hoveredItem` derive from `slotAt(dockLayout, pointerX)`.

**Hover label:** a `HoverLabel` centred over `hoveredItem` and placed above its *zoomed* top. It ignores bounce, so it doesn't jump. It shows when zoom is above 60%, the item isn't pressed, and nothing is being dragged, and it fades over `shortDuration`. It waits for a new icon to have its place (`placed`, or `tookOver`), and stays away until an open preview card is gone. The text is `AppName`, falling back to `display` ([BUG-008](BUGS.md#bug-008-label-says-spotify-launcher)). The label is drawn inside the window rather than as a Plasma tooltip popup; see [ADR-008](DECISIONS.md#adr-008-in-window-hover-label-instead-of-plasma-tooltips).

## 8. Visibility (hide modes)

Decision: [ADR-010](DECISIONS.md#adr-010-visibility-modes-and-how-dodging-works).

### 8.1 When it hides

- **`wantsHidden`** is false while the pointer is over the zone, a preview card is open, a file or an icon is being dragged over the dock, one of its menus or the launcher is open (`visibilityLocks`), or an attention reveal is running. Otherwise the mode decides:
  - **Always visible:** never hidden. `reservedSpace` is the gap plus the background's height at the set icon size, so maximised windows stop above the dock (shared with Plasma's panels, §3.5).
  - **Auto-hide:** hidden.
  - **Dodge windows:** hidden while any window overlaps the dock (§8.2).
  - **Dodge active window:** hidden while the active window overlaps it.
- **`dockHidden`** follows `wantsHidden` through a timer: `ShowDelay` (40 ms) to show when the pointer asks, none when the windows in the way have gone, `HideDelay` (400 ms) to hide ([ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)).
- **Sliding:** all visuals live in `slider`, which moves by `hideOffset` (InOutQuad, `longDuration`), far enough to put the dock and its shadow beyond the screen edge.
- **Revealing:** when hidden, `hoverZone` is a 2 px strip at the edge, as long as the dock.
- **Attention reveal:** any icon asking for attention (a window demanding it, or an app saying it is `urgent` over D-Bus) calls `revealForAttention()`, which shows the dock for 3 s. Off with "Bounce: When an app needs attention" (BUG-068).

### 8.2 Overlap detection

A second `TasksModel` (`windowsModel`) lists single windows (`GroupDisabled`) on this screen, desktop and activity, without minimised ones. It exists only in the two dodging modes (`Dock.dodging`, an `Instantiator`).

- A change to it restarts a 50 ms timer that runs `updateOverlap()`: rows coming, going or moving, or a window's geometry, minimised, hidden or active state (not its title). A window that is minimised or hidden is read at once ([ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once)).
- `updateOverlap()` skips minimised and hidden windows and tests each window's `Geometry` role (global coordinates) against `dockRect()`, then sets `windowsOverlap` and `activeWindowOverlap`.
- `dockRect()` is the **resting** dock plus the gap behind it, so a zoomed dock never makes itself hide.

### 8.3 Icon drop when minimising

With `DropIconWhenMinimized`, a window minimised while the dock is hidden, and stays hidden, ends with its app's icon falling past the screen edge ([ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden)):

1. `tasksModel.dataChanged` reports `IsMinimized`. Every dock hears of every minimise, so a window on another screen is ignored (its `ScreenGeometry` role).
2. In the dodge modes `dropCheck` looks 25 ms later whether the dock is coming back. In auto-hide nothing can bring it back, so there is no check.
3. `dropLoader` builds one icon at its place in the dock. It appears at once, waits for the window to funnel onto it, falls, and is destroyed, about half a second in all.

The wait is 0.3 × `longDuration`, plus or minus what KWin's minimise animation (`lampMs()`) is longer or shorter than its usual 250 ms.

### 8.4 Ripple when a window lands

With `RippleWhenMinimized`, a window minimised on this screen makes the icon it lands in sink and the others rise in a wave ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)):

1. `noteImpact` remembers the icon's place. 25 ms later `impactCheck` starts the wave with `startImpact(origin, landingMs)`, unless the dock is still hidden.
2. `landingMs` is the length of the minimise animation, less those 25 ms. `lampMs()` works it out from KWin's own config (`DockApp.minimizeAnimationMs()`, [ADR-084](DECISIONS.md#adr-084-the-dock-reads-the-length-of-kwins-minimise-animation)) and the animation speed.
3. One clock, `impactClock`, runs. Every icon's `Translate` asks `Dock.impactLift(centre)`, which depends on the clock and the distance from the origin.

Between waves the clock is at -1, `impactLift` is not asked, and nothing exists or runs for it.

## 9. What a left click does (`Dock.activate`)

| Situation | Action |
|---|---|
| Pinned app, not running | `requestActivate` launches it, and the icon starts its launch bounce |
| Still starting up | Nothing |
| One window, already active | Minimise it, if "Minimizes it when it is already active" is on (the default) |
| One window, not active | Activate it (un-minimising if needed) |
| Several windows, one of them active | Activate the least recently used one (cycles through windows) |
| Several windows, none active | Activate every non-minimised window, oldest first, so the most recent ends up on top (like macOS's "bring the app forward"). If all are minimised, restore the most recent. |

The windows of a group are read as child rows (`makeModelIndex(row, child)`) with the `IsActive`, `IsMinimized` and `LastActivated` roles. Decision: [ADR-011](DECISIONS.md#adr-011-click-behaviour).

## 10. Drag and drop

### 10.1 Dragging icons (inside PowerDock)

- `beginDrag(row)` stores the icon, whether it was pinned, and its launcher URL, and sets `dragRow`.
- `moveDrag(pos)` updates `dragScenePos` and `pointerX`, so zoom keeps tracking. If the pointer is over another task slot it calls `tasksModel.move(dragRow, target)` **live**, and the other icons slide out of the way. A pinned app can't be moved to the right of the separator.
- **Dragged off:** `dragOutside` is true when the pointer is above the zoomed icon area (beyond `zoomedEnd`). While it holds, the dock rests (§7), the ghost shrinks to rest size and a "Remove" label appears for pinned apps (unpinned apps show a faded ghost). This relies on Wayland's implicit pointer grab, which keeps delivering motion to the dock during a press, even outside its surface.
- `endDrag()`:
  - dragged off or dropped on the Trash, and pinned → `requestRemoveLauncher` plus a puff of smoke;
  - an unpinned app dropped left of the separator → `requestAddLauncher` (pins it);
  - then `syncLaunchers()` saves the new order.
- The **ghost** is a `Kirigami.Icon` at window level following the pointer (zoomed size, or rest size when dragged off), clamped to the window top. The original slot stays as an empty gap, except while a *pinned* app is dragged off: then `dragClose` animates the slot's width to 0 and back ([ADR-076](DECISIONS.md#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off)). `moveDrag` does not reorder while `dragClose > 0`.
- **Landing:** when released inside the dock, `endDrag` calls `dragGhost.startSettle(url)`. `settleUrl` keeps the icon hidden (`DockItem.dragged`), and the ghost's position and size go from the release point to the item's live place (`landing`, read from `settleItem`, found again by launcher URL) with `settle` 0→1 over `longDuration`; then `finishSettle()` shows the icon.
- **Poof** (`Poof.qml`): the icon shrinks and fades while 7 translucent circles in the text colour expand outwards and drift up. It lasts `2 × longDuration`, then the item destroys itself. It is skipped when animations are off.

### 10.2 Drops from other apps

`DropArea` over `hoverZone`:

- **on the Trash:** `Trash.moveToTrash(urls)`;
- **`.desktop` files or `applications:` URLs:** pinned (`requestAddLauncher`) and then moved to the drop position, by matching the launcher file's base name after the model updates (`Qt.callLater`), then `syncLaunchers()`;
- **other files on an app:** `requestOpenUrls(index, urls)` opens them with that app;
- **spring loading:** while a drag hovers a running, inactive app for 800 ms, that app is activated, so you can drop into its window.

## 11. Badges (`LauncherBadges`)

Decision: [ADR-013](DECISIONS.md#adr-013-badges-from-unity-launcherentry-only).

- On construction it connects to the session-bus signal `com.canonical.Unity.LauncherEntry.Update(s app_uri, a{sv} properties)` from **any** sender and path. The slot takes a trailing `QDBusMessage` so it knows the sender.
- Keys are normalised: `application://org.foo.Bar.desktop`, `applications:org.foo.Bar.desktop`, `file:///…/org.foo.Bar.desktop` and `org.foo.Bar` all become `org.foo.bar`.
- Updates are **partial merges** of `count`, `count-visible`, `progress` (clamped to 0…1), `progress-visible` and `urgent`. An update that changes nothing is dropped, and `changed()` is sent at most every 80 ms, so an app reporting progress many times a second costs the icons one re-read per tenth of a second (BUG-073).
- A `QDBusServiceWatcher` watches each sender's unique bus name. When it disappears (the app quit), that app's entries are dropped.
- QML calls `entry(launcherUrl, appId)` inside a binding that also reads `revision`, which increments on every change, so badges update live.
- **File copies and other jobs** arrive the same way: Plasma's job server sends `Update` for the app that owns a job, with `count` = running jobs and `progress` = their average, marked `proxied-for` = `kuiserver` ([ADR-095](DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server)). These are kept in a table of their own: they override the app's entry while jobs run, and leave it as it was.
- **Limitation:** the protocol has no query method, so badges sent before PowerDock started appear only after the app's next update.

## 12. Menus (`DockMenus`)

Decision: [ADR-014](DECISIONS.md#adr-014-native-qmenu-context-menus-built-in-c).

- `showTaskMenu(tasksModel, row, anchor)` casts the QML `TasksModel` to `TaskManager::TasksModel*` (linked C++ library) and builds a `QMenu`:
  1. **Windows:** the app's open windows (group children, or the single window), as checkable entries with the active one checked; clicking one activates it.
  2. **Recent Files** (with `RecentFilesInMenu`; [ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)): a submenu, see below.
  3. **App actions:** the `[Desktop Action …]` entries from the app's `.desktop` file (`KService::actions()`), started with `KIO::ApplicationLauncherJob`.
  4. **New Window** (running and `CanLaunchNewInstance`), or **Open** (not running).
  5. **Keep in Dock** (checkable), which pins or unpins.
  6. **Close Window** / **Close All N Windows** (`requestClose`; on a group this closes all its windows). It closes windows rather than quitting the app: a tray app such as Spotify keeps running, so "Quit" would be a false promise.
- The service is resolved from the launcher URL. `applications:` URLs use `serviceByStorageId`. `preferred://filemanager|browser|mailer` use the user's default app for `inode/directory`, `x-scheme-handler/https` or `mailto`. `.desktop` file URLs are read directly. Otherwise the app id is looked up by desktop name.
- `addRecentFiles` (used by `showTaskMenu` and `showLauncherMenu`, so the dock, both launcher styles and search results): when the menu is opened, one query of Plasma's history (PlasmaActivities Stats) for the app's names, the desktop id and its last part (`org.kde.gwenview` and `gwenview`), newest first. Up to five files that still exist are listed (folders too for an app that opens `inode/directory`; hidden files never); two of one name get their folder added. Only apps whose `Exec` takes files or addresses get the submenu. A file opens with that app (`KIO::ApplicationLauncherJob` with its address), and from the launcher the launcher closes. Nothing is watched or kept between menus.
- `showTrashMenu`: Open Trash, Empty Trash… (disabled when the Trash is empty).
- `showRecentMenu`: a recently used app (§5.6): its recent files and actions, Open, Keep in Dock, Remove from Recent Apps.
- `showDockMenu`, on an empty part of the dock: only the next entry.
- **Dock Settings…** ends every menu of the dock (`addSettingsAction`), because icons cover nearly all of it (BUG-022). It emits `settingsRequested`.
- `showLauncherMenu(appId, actions, item, position)` (an app's or result's menu in the launcher, and the empty-place "Dock Settings…" menu) and `showActionsMenu(actions, anchor, below)` (the Power menu: its right edge on the anchor's, above it or below). Both report the choice as `launcherActionTriggered(id)`.
- **Style:** menus are drawn by the user's widget style (ADR-069); a translucent Kvantum theme may add a frame that other Qt apps show too.
- **Popup:** the menu's window gets the dock as its transient parent (Wayland needs an `xdg_popup` parent), and it is placed centred above the anchor item. `open` is true while a menu exists and keeps the dock from hiding. When the menu hides, `openChanged` is queued so the click that closed it lands before the dock can hide.

## 13. Trash (`Trash`)

- **State:** two sources, watched with `KDirWatch`, far cheaper than listing `trash:/`:
  - `[Status] Empty=` in `~/.config/trashrc`, which KIO's trash worker keeps for the trash of every disk;
  - the `*.trashinfo` files in `~/.local/share/Trash/info`, because other programs (GTK and Electron apps, `gio`) move files there without touching `trashrc` (BUG-062).
  Empty means both say so. A change in the home folder has the last word, since it may be newer than `trashrc`. ([ADR-061](DECISIONS.md#adr-061-the-trash-also-looks-in-the-home-folders-trash))
- **Open:** `KIO::OpenUrlJob(trash:/)`, which opens your file manager.
- **Empty:** `KIO::DeleteOrTrashJob(EmptyTrash, DefaultConfirmation)` shows the standard KDE confirmation.
- **Move to trash:** `KIO::DeleteOrTrashJob(Trash, DefaultConfirmation)`, which follows your "confirm moving to trash" setting.
- Jobs have **no parent**. KJobs delete themselves, and a parent could die first ([BUG-011](BUGS.md#bug-011-trash-jobs-parented-to-a-temporary-object)).

## 14. Theming

Decision: [ADR-004](DECISIONS.md#adr-004-native-theming-through-plasmas-own-assets) and [ADR-005](DECISIONS.md#adr-005-plasma-style-colours-via-plasmatheme-not-kirigamitheme).

| Element | Source |
|---|---|
| Dock background | `KSvg.FrameSvgItem`, `widgets/panel-background` from the active Plasma Style |
| Dock shadow | The same SVG with prefix `shadow`, expanded by its own margins |
| Blur and contrast | `KWindowEffects`, with parameters from `Plasma::Theme` |
| Hover label | `widgets/tooltip` frame, text in the Plasma Style's *Tooltip* text colour |
| Launcher panel and folder popup | `dialogs/background` and its shadow; blur behind the panel as above |
| Launcher buttons, folder tiles, hover and drop highlight | `widgets/button` and `widgets/viewitem` |
| Launcher search and name fields, scroll bars | Plasma's own controls (`PlasmaExtras`, `PlasmaComponents`); scroll bars without the theme's side hairline (inset 0); list headings are `SectionHeader.qml` (Plasma's header minus its line) |
| Dots, separators, smoke, badge, progress | `DockTheme` (Plasma Style colours: text, highlight/accent, negative) |
| Icons | Your icon theme through `Kirigami.Icon` |
| Animation durations | `Kirigami.Units.longDuration` / `shortDuration`, which follow Plasma's animation speed |
| Menus | `QMenu` with your widget style (Breeze, Kvantum…) |
| Settings window | Kirigami with the `org.kde.desktop` Qt Quick Controls style, like System Settings |

A `Plasma::Theme` instance is created in `main()`, in `DockWindow` and in `DockTheme`. Creating one makes KSvg resolve images from the active Plasma Style, and its `themeChanged` triggers a blur update and colour rebinding when you switch styles.

## 15. Settings, the settings window and app plumbing

- `powerdocksettings.kcfg` is compiled by `kconfig_target_kcfg_file` into the `DockSettings` singleton (with mutators, notify signals and properties, registered to QML). C++ (`DockSettings::self()`) and QML share one instance; the generated `create()` returns `self()`. Keys: [CONFIGURATION.md](CONFIGURATION.md).
- `SettingsWindow.qml` is a `Kirigami.ApplicationWindow` ([ADR-101](DECISIONS.md#adr-101-settings-that-are-shorter-and-can-be-searched)): a sidebar with a search field and the pages, and beside it **one** scrolling column that holds every setting. Each is a `SettingRow` in a `SettingsGroup`, which names its page. A row works out by itself whether it is `shown`: on the current page, or, while something is typed, if `SettingsSearch.matches` finds the query in its title, its `words`, its group or its page. A group is there while one of its rows is. `available: false` (without effect now) leaves a row out of its page and greys it in a search; `applies: false` (not on this computer) leaves it out of both. Rows for a switch, a slider, side-by-side buttons and a drop-down are inline components. `SliderRow` does its own steps, because Plasma's slider draws a tick for each `stepSize`, and passes the wheel on to the page (BUG-110). Every control writes its setting and calls `DockSettings.save()` immediately, and the dock reacts through bindings (live apply). "Reset…" asks first. The window sets `transientParent: null` so it is a normal top-level window, not a child of the layer surface. It destroys itself when closed, with a deferred `destroy`.
- **Super+1 to 9** (`AppKeys`, [ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)): nine `QAction`s registered with KGlobalAccel in the `powerdock` component (`activate-app-1`…`9`), the same take-and-give-back as the Super key (`globalShortcutsByKey`, `stealShortcutSystemwide`, `setForeignShortcutKeys`), one `[AppKeys]` record per key. `Main.qml` turns them on when the dock is on and `AppsOnSuperNumber` is set, and calls `Dock.openAppNumber(n)` on the main screen's dock when one is pressed. `--cleanup` gives them back.
- **Opening it:** from the dock's right-click menu (`DockMenus.settingsRequested` → `Dock.openSettings()`), or by **starting `powerdock` again**. `KDBusService(Unique)` forwards the second launch to the running instance as `activateRequested`, and `main.cpp` invokes `openSettings` on the QML root.
- `DockApp.startAtLogin` writes or removes `~/.config/autostart/io.github.haseeb3011.powerdock.desktop`, with `Exec=` set to the running binary's absolute path and `X-KDE-AutostartPhase=2`. `resetToDefaults()` restores every setting except the pinned apps, the order and folders of the favorites, and whether the dock is on.
- `KCrash::initialize()` turns on KDE crash handling (DrKonqi). After `KDBusService` is up, `KCrash::AutoRestart` is set unless this is the fourth start within a minute (`countStart()` in `main.cpp`, the file `powerdock-starts` in the runtime folder; a clean exit removes it), so a crash starts the dock again but a crash at every start does not loop ([ADR-079](DECISIONS.md#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop)).

### 15.1 Updating

[ADR-102](DECISIONS.md#adr-102-updating-without-ever-being-left-without-a-dock).

```
Updater (updater.cpp) ── asks GitHub ── "0.4.1 is newer"
   └─ systemd-run, its own unit ─▶ update.sh ─▶ get.sh of v0.4.1 ─▶ install.sh
                                                                      build, --version
                                                                      swap.sh: keep, install, stop, start, watch
                                                                      └─ not up: put back, start the old one (exit 3)
```

- `data/update/update.sh` and `swap.sh` are installed to `~/.local/share/powerdock/`. `install.sh` sources `swap.sh` from the source tree, so a first install and the curl command behave the same.
- `update.sh` records `state=` (`running`, `done`, `back`, `rolledback`, `failed`), `version=` and its `pid=` in `~/.local/state/powerdock/update`, and its output in `update.log`. `Updater` reads them when made, when the settings window opens or gets the focus (`refresh()`, which acts only on a record it has not read), and every 0.7 s while an update runs; a `running` record whose process is gone counts as failed. An outcome about another version than the one running is not shown.
- A look for a release is `powerdock --latest-release`, its own short-lived process: certificates and caches would otherwise stay in the dock.
- `main` makes the one `Updater` and QML is handed it. `setAutomatic` (the setting, and only for a copy in `~/.local`) starts the daily look; `check.ini` in the state folder holds when it looked, what it found and what it has notified ([ADR-103](DECISIONS.md#adr-103-looking-for-a-new-version-once-a-day)).
- `update.sh --back` puts `previous` back through the same `switch_dock`, so it is watched like an update.
- `notify-send` is given 5 s: with nothing to receive it, it can hang for half a minute before any output.
- The dock is found by who owns `io.github.haseeb3011.powerdock` on the session bus, never by name alone: a test desktop must not stop the real dock.
- `flock` keeps two updates apart. Descriptor 9, the lock, is closed for whatever gets started.

## 16. Window previews

See [ADR-027](DECISIONS.md#adr-027-window-previews-and-multi-window-indicator).

| Part | Role |
|---|---|
| `PreviewController.qml` | Which app's card is open, and when: open, switch and close delays; hold while the card is hovered; `dismiss()` after a click until the pointer leaves; `pin()` for `--preview` |
| `PreviewSizes.qml` | The card's sizes, which the dock's surface needs before there is a card |
| `DockPreview.qml` | `WindowPreview` in its place on the dock. `Dock.previewLoader` loads it in the background when the pointer first rests on an app with windows (about 30 ms; the card is due after 400) and keeps it |
| `WindowPreview.qml` | The card: app name, a list with each window's title, close button and live thumbnail (side by side; one under the other on a side edge), then the seek bar and the music row |
| `Dock.qml` | Places the card above fully zoomed icons, centred on the icon's **resting** position so it doesn't drift with the zoom; adds a "bridge" hover area between icons and card |
| `DockWindow.popupRect` | Second input rectangle (card plus bridge), merged with `inputRect` into the input mask |
| `DockApp.highlightWindows` | Calls `org.kde.KWin.HighlightWindow.highlightWindows` over D-Bus |

- **Permission:** the desktop file requests `zkde_screencast_unstable_v1`. KWin matches it to the program through the `Exec` path.
- **Streams:** `TaskManager.ScreencastingRequest { uuid }` gives a PipeWire node, drawn by `PipeWireSourceItem`. They exist only while the card is open. Until a frame arrives, the app icon is shown.
- **Stable delegates:** the list model is just the window ids, reassigned only when the set changes, so title changes don't restart streams.
- **Sizing:** thumbnails shrink to fit the screen down to a minimum width, then the list scrolls (mouse wheel included).
- **Window height:** when previews are on, the surface reserves the card's height above the icons (transparent and click-through). With music controls on, that includes one more row, kept even for an app without a player (the card is then shorter and sits on the same line).
- **While the card is open:** the dock won't hide, icons stay as zoomed as they were, and no name label is drawn. It closes on click, drag, menu, or when the app's last window goes.
- **Fading** (`shortDuration`): `appItem` is the app the controller wants, `shownItem` what the card draws. Closing clears only `appItem`, so the contents stay while they fade, and the card takes no pointer then. Changing from one app's card to another keeps it solid. Its blur goes once it is under a quarter visible (§3.3).

### 16.1 Music controls and the seek bar

[ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview), [ADR-094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card). `MediaPlayer` (`mediaplayer.cpp`) finds an app's MPRIS player over D-Bus and controls it.

- **In:** `desktopId` and `pid`, set by the card from the app it shows or the one the pointer is on (`candidate`); `DockItem.appPid` is the task's `AppPid`. A change of either starts one search: the bus's names, then each player's `DesktopEntry`, state and process, and `matches()` decides (`tst_mediaplayer`).
- **Out:** `available`, `playing`, `title`, `artist`, what the player can do, `seekable`, `length` and `position` (microseconds); `playPause()`, `previous()`, `next()`, `seek()`.
- It listens to the chosen player (`PropertiesChanged`, `Seeked`) and to `NameOwnerChanged`, and drops both when cleared: nothing is watched at rest.
- **Position:** players don't announce it. `SeekBar.qml`, loaded while the player can seek, asks every 500 ms while it plays, and 300 ms after a jump.

### 16.2 Sound and muting

[ADR-088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview).

- `Dock.qml` loads `SoundStreams.qml` (a `Loader`) while a preview with media controls is open; otherwise nothing of it exists. It is a file of its own so that the dock starts without plasma-pa.
- `SoundStreams.qml` watches `SinkInputModel`: for each stream its process, program, name, portal app id, `corked` and `muted`. A counter (`revision`) goes up on each change, and the card's bindings read it. `stateFor(appId, appPid)` gives `present`, `sounding` and `muted`; `toggleMute` sets every stream of the app. Event sounds (`virtualStream`) are left out.
- `SoundMatch` (`soundmatch.cpp`) decides whose a stream is: the portal's id; else the app's process or a child with the same program name up to it (read from `/proc`); else a fitting name. `tst_soundmatch` covers it.
- The preview card's button stands at the right of the media row, or in its middle for an app with no player (`hasSound`, `hasRow`).

## 17. App launcher

Decisions: [ADR-044](DECISIONS.md#adr-044-two-launcher-layouts-chosen-in-the-settings) to [053](DECISIONS.md#adr-053-the-full-screen-is-laid-out-like-launchpad), then those named below.

| Part | Role |
|---|---|
| `LauncherButton.qml` | The first slot in the dock; click toggles the launcher, right-click opens the dock menu |
| `Launcher.qml` | The window both styles share: opening and closing, the search model, the favorites arrangement, the right-click menu. Made on first use, taken down when idle (§17.1) |
| `CompactLauncher.qml` | The panel: search, favorites, recent files, user and session buttons, "All apps" |
| `FullScreenLauncher.qml` | The paged grid of every app, search and session buttons |
| `Categories.js` | Which box each app is in and the order in it (unit-tested) |
| `CategoryBar.qml`, `ViewButton.qml` | The row of categories over the list, and the List or Categories switch |
| `CategoryGrid.qml`, `CategoryPopup.qml` | A box per category, and an opened one |
| `FavoritesGrid.qml` | Favorite tiles, folders and dragging |
| `FolderPopup.qml` | An open folder: a popup window that grows from its tile; name field, scrolling, drop target |
| `PopupWindow` (C++) | A popup with the Plasma Style's blur |
| `FavoriteTile.qml` | A tile that can be clicked, right-clicked and dragged, in the grid or the popup |
| `FavoriteLayout.js` | Order and folders: merging the stored layout with KDE's list, and every drag result (unit-tested) |
| `AppList.qml`, `SearchResults.qml`, `SearchField.qml`, `AppTile.qml`, `FlatButton.qml`, `LauncherLabel.qml`, `SectionHeader.qml`, `ItemFrame.qml` (the highlight), `PointerWatch.qml` (has the mouse really moved?) | The pieces |
| `LauncherWindow` | Full-screen layer surface with exclusive keyboard, scope `dock`; top layer, with its screen's dock on the overlay layer while it is open, so the dock stays clickable; `Dock.closeLauncher()` shuts it when the dock is used ([ADR-070](DECISIONS.md#adr-070-an-open-launcher-leaves-the-dock-clickable)) |
| `Favorites` (C++) | KDE's favorites through `PlasmaActivitiesStats`: read, watch, add, remove, open |
| `RecentFiles` (C++) | The four newest files in Plasma's history, read at each opening |
| `SearchModel` (C++) | `KRunner::ResultsModel` with Kickoff's order of result kinds |
| `AppLauncher` (C++) | Application list (refreshed when KDE's service database changes), launching, the user's name and picture, each app's top-level menu category, `usedApps()` from KDE's history (to which `launch` adds), session actions over D-Bus (`sleep` through PowerDevil, `accountSettings` runs `kcmshell6 kcm_users`), the Super key |
| `PowerButtons.qml`, `FooterButton.qml`, `ProfileButton.qml` | Four buttons, or (`SessionButtons=ProfileAndPower`) the footer shortcuts (`FooterShortcuts`: `AppLauncher.openFolder`, System Settings via `launch`) and one Power button whose menu is `DockMenus.showActionsMenu`; the result comes back as `launcherActionTriggered` and `Launcher.runSessionAction` closes the launcher and acts. Right-click on an empty place inside the compact panel or on the full-screen background calls `Launcher.showBackgroundMenu` ("Dock Settings…", `dock-settings` in `runMenuAction`); any click outside the compact panel closes the launcher. [ADR-068](DECISIONS.md#adr-068-session-buttons-a-profile-button-footer-shortcuts-and-one-power-menu) |

### 17.1 Lifetime

- **Lifetime** ([ADR-098](DECISIONS.md#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand)): the code of `Launcher` and `SettingsWindow` is loaded with `Qt.createComponent`, not with the dock; the launcher's in the background four seconds after start (`Main.prepareLauncher`). `toggleLauncher` builds the window on first use. 20 s after it hides (`launcherIdle`) `destroyLauncher` takes it down and `DockApp.trimMemorySoon()` gives memory back. The search (`SearchModel`, whose KRunner starts a thread per runner) is made by `Launcher.searchFor` with the first letter typed, and goes with the window. `AppLauncher.apps` is built when first read and kept.
- **Only what is shown is made:** the compact panel's list of all apps, the folder popup (while there is a folder), a folder's frame, a letter's heading, a box's tooltip, and the highlight of a tile or row (`ItemFrame.qml`) are in `Loader`s. (A trap: [MAINTAINING.md §5](MAINTAINING.md#5-traps-already-paid-for), the row on `Loader`.)

### 17.2 Opening, closing and keys

- **Ways to open:** the dock button, the Super key, or `powerdock --launcher`.
- **Animation:** `Launcher.shown` (0 to 1) grows the panel from `originAlong`, the dock button's place along its edge (`Dock.launcherButtonPos()`), or zooms the full-screen grid; `Launcher.clock` counts milliseconds for `arrival(order, count)`, which each tile uses. `opened` turns false when closing starts, the window hides when it ends. Timings are in [§19](#19-animations). `ShellWindow` maps the blur shape through the transform, and QML asks for an update as `shown` changes.
- **Text while scaling:** what is scaled is drawn once into a layer (`layer.enabled` while `shown < 1`) and the layer is scaled, or the letters break up (BUG-052).
- **Keys:** type to search; arrows and Tab move; Enter launches or opens a folder; Escape steps back (search, open folder, All apps) and then closes.
- **One highlight:** in every list the keyboard's choice and the pointer's are one highlight, and Enter starts that one. `PointerWatch.qml` tells a real mouse movement from things scrolling under a resting pointer. A full-screen page turn drops a choice that is no longer in view (BUG-057).
- **Closing:** Escape, a click outside, the Super key again, launching something, or losing focus (not to its own menu). If the window is taken down from outside (its screen unplugged), it is marked closed at once (BUG-067).

### 17.3 The two styles and "All apps"

- **Full-screen grid:** a page of 7 by 5 (5 by 7 upright) spread over the screen, icon size from the row height, fewer on small screens (ADR-053). Empty until the view has a size. Pages turn by wheel, dots, arrow keys at the side edges (`step`) and dragging ([ADR-097](DECISIONS.md#adr-097-full-screen-pages-turn-by-dragging-and-at-their-side-edges)): the `ListView` is interactive, its glide after release replaced by one at Plasma's speed; each page's `MouseArea` keeps the wheel from it; a drag above or below the pages is turned into a page turn by the backdrop's `MouseArea`; after a drag `PointerWatch` is told to forget, or the tile left under the pointer lights up.
- **Full-screen backdrop:** the style's `dialogs/background` with no borders, so its opacity is the style's. The blur shape is the whole view (`ShellWindow` works it out from `imagePath` and ignores `enabledBorders`).
- **All apps, two ways** ([ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category)): `AllAppsView` picks the list or the boxes. The boxes, and in the compact panel the list, are made when first shown and go with the view. `CategoryPopup` is made at the first opening of a category and waits to be placed before its window shows (BUG-098). The View button's menu is `DockMenus.showActionsMenu`, its choices checkable; `Launcher.runMenuAction` saves them. In the full-screen launcher the category row keeps the full width, or the grid is built twice (BUG-100).

### 17.4 Folders

- **Folder popup:** `FolderPopup.qml` places a `PopupWindow` (an `xdg_popup` of the launcher's layer surface) and, in the launcher, closes it on a click beside it. `PopupWindow` is a `ShellWindow` without layer shell, so blur and contrast work as for the other surfaces. The popup takes the keyboard: arrows, Enter and Escape are handled there, and other typing is added to the search field. Dragging crosses two windows, so positions go through global coordinates. A popup the compositor dismisses closes the folder.
- **Folder closing** ([ADR-059](DECISIONS.md#adr-059-how-a-folder-closes)): while it shrinks, the window lets input through (`Qt.WindowTransparentForInput`), an unseen `MouseArea` covers its tiles (not `enabled: false`, which greys icons), and after shrinking the window stays 50 ms, empty and unblurred, so KWin's own popup fade has nothing to show (BUG-053, 054, 064).
- **Clicks on an opening folder:** a second click within the double-click time at the spot that opened it is ignored (`FavoritesGrid.openedAt`), or a double-click would start an app.

### 17.5 Menus and theme

- **Menu:** `DockMenus.showLauncherMenu` shows the app's own actions plus those the launcher asks for, and reports the choice back.
- **Pin to Dock** edits `DockSettings.launchers`; the docks follow, so no task model is touched here.
- **Theme:** the view overrides `Kirigami.Theme` with `DockTheme`'s colours, so Plasma controls and symbolic icons inside match the Plasma Style.

### 17.6 The Super key, and uninstalling

- **Super key:** [ADR-030](DECISIONS.md#adr-030-kdock-takes-over-the-super-key). `setSuperKeyEnabled` runs at start-up and when the setting changes.
- **Uninstalling:** `powerdock --cleanup` unregisters the shortcut, gives Meta back to the recorded owner and deletes the login entry, without starting a dock. `uninstall.sh` runs it before deleting files ([ADR-036](DECISIONS.md#adr-036-an-uninstaller)).

## 18. One dock per screen

Decisions: [ADR-040](DECISIONS.md#adr-040-one-dock-per-screen), [ADR-041](DECISIONS.md#adr-041-ask-libkscreen-which-screen-is-the-main-one), [ADR-042](DECISIONS.md#adr-042-turning-powerdock-off).

- **`Screens`** (C++ singleton) lists the connected screens, the main one first, from Qt plus libkscreen. It updates on plug, unplug and a change of main screen.
- **`Main.qml`** works out which screens get a dock (none when turned off) and updates a `ListModel` row by row, so an `Instantiator` adds or removes only the dock concerned.
- **Placing a window:** `ShellWindow.screenName` sets the screen and the position, both needed (BUG-034). The position is the screen's **middle**: a new window has no size, Qt picks its screen from the middle of its rectangle, and at a corner that falls on the neighbour (BUG-066). Empty leaves the choice to KWin, which the launcher uses for the Super key.
- **Once per program:** app launcher, settings window, Super key, the command-line entry points.
- **Per dock:** its `TasksModel` (optionally filtered to its screen), zoom, hiding and previews. A menu or the launcher keeps only its own dock from hiding.
- **Shared pins:** each model's `launcherList` is bound to the setting. The dock where the change was made saves it; the others follow and then run `arrangePins()` (BUG-035, BUG-036).
- **Shared order:** while every dock shows every app, `Main.shareOrder()` copies one dock's whole order to the others after a drag, pin or unpin, matching icons by app id and launcher URL (BUG-037).

### 18.1 A screen's own settings

[ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility). `Dock.setIconSize` and `Dock.hideMode` are this screen's entry in `ScreenIconSizes` / `ScreenHideModes` (`ScreenValues.js`), else `IconSize` / `HideMode`. Everything in `Dock.qml` uses these two, never the settings themselves.

## 19. Animations

Every duration follows Plasma's animation speed. `Kirigami.Units.longDuration` is 200 ms at normal speed and `shortDuration` is half of it; at "instant" both are 1 ms, which counts as off (§6). The launcher and folder durations are written in milliseconds at normal speed and scaled by `longDuration / 200`.

| What | Opening / in | Closing / out | Where |
|---|---|---|---|
| Zoom | `zoomAmount` → 1, `longDuration`, OutCubic | → 0, same | `Dock.qml` |
| App arrives | `appear` 0→1, `longDuration`, OutCubic; the separator with it | the gap closes (`closeGap`), same | `DockItem.qml`, `Dock.qml` |
| App's row swapped | nothing: the new icon takes over (§5.2) | | `Dock.qml` |
| Reorder | slide `longDuration`, OutCubic, for `longDuration + 50` after `rowsMoved` | | `DockTile.qml` |
| Dock hides / shows | slide in after `ShowDelay` (40 ms), `longDuration`, InOutQuad | slide out after `HideDelay` (400 ms), same | `Dock.qml` |
| Launch bounce | loop, each half `longDuration × 1.4`, OutQuad up and InQuad down; lands before stopping; gives up after 10 s | | `DockItem.qml` |
| Attention bounce | 3 bounces, halves `longDuration × 1.2`, again every 5 s; dock revealed 3 s | | `DockItem.qml`, `Dock.qml` |
| Name label, "Remove" | fade `shortDuration` | same | `Dock.qml` |
| Drag ghost | size `shortDuration` | glides into its slot, `longDuration` (§10.1) | `Dock.qml` |
| Room of a pinned app dragged off | opens again, `longDuration`, OutCubic | closes, same (`dragClose`) | `Dock.qml` |
| Icons shrinking to fit | `shownSize`, `longDuration` | same | `Dock.qml` |
| Ripple when a window lands | each icon `longDuration`, 0.16 × `longDuration` after its neighbour (§8.4) | | `Dock.qml` |
| Icon drop | fades in `shortDuration / 3`, waits (§8.3) | falls `longDuration`, InCubic | `Dock.qml` |
| Poof | 7 puffs `2 × longDuration`; the icon shrinks and fades in the first 60% | | `Poof.qml` |
| Preview card | opens after 400 ms, fade `shortDuration`; 150 ms to switch apps (stays solid) | 300 ms after leaving, fade `shortDuration` | `PreviewController.qml`, `WindowPreview.qml` |
| Launcher | grows 240 ms (bezier 0.2, 0.85, 0.2, 1); tiles arrive from 80 ms, each 200 ms, up to 18 ms apart, all done by 440 ms | shrinks 160 ms, InCubic; reopening turns it round from where it is | `Launcher.qml` |
| Full-screen pages | after a drag, 250 ms at normal speed (§17) | | `FullScreenLauncher.qml` |
| Folder and category popup | grows from its tile, 200 ms, bezier 0.2, 0.8, 0.2, 1 | 150 ms InCubic, then 50 ms empty | `FolderPopup.qml`, `CategoryPopup.qml` |
| Menus, settings window, KWin's effects | Qt's and KWin's own | | not PowerDock's |

Rules that hold for all of them:

- A thing on its way out takes no clicks, and keeps its contents until it is gone.
- One value drives one movement; nothing animates a second time on top of it.
- Infinite animations check `animationsEnabled`.
- To look at one, film it ([DEVELOPMENT.md §6](DEVELOPMENT.md#6-the-test-desktop-scriptsnest)); frame by frame is how every one of BUG-051 to 064 was found or confirmed.

## 20. Performance and memory

Test desktop at 1920x1080, ten pinned apps, Intel graphics, 2026-12-23. How it was before, and the whole comparison: [TEST-RESULTS.md](TEST-RESULTS.md#performance-overhaul-2026-12-23).

| Memory (MB) | Own | Graphics |
|---|---|---|
| At rest, 14 s after start | 36 | 24 |
| Every launcher view opened once, at the most | 178 together | |
| 30 s after the launcher closed | 58 | 25 |

| Work | |
|---|---|
| At rest | no wake-ups of its own (since ADR-103, one an hour) |
| Zooming without a pause | 11% of a core with a mouse at 125 Hz, 15% at 1000 Hz |
| Start to first frame | 225 to 245 ms |
| Launcher after a pause, to first frame | 55 to 74 ms compact, 100 to 127 ms full screen |
| Preparing the first zoomed frame | 4 to 9 ms (a frame at 60 Hz lasts 16.7) |

A change that makes one of these clearly worse needs a reason. *Own* is private memory; *graphics* is `drm-total-system` in `/proc/PID/fdinfo`. The test desktop's hook adds about 0.7% of a core (it reads a file every 50 ms).

What the dock does to stay this small:

- **Nothing runs at rest.** No polling timers (BUG-071), except one an hour that asks only whether a day has passed since the last look for a new version (ADR-103); animations stop at "instant" speed; a hidden or idle dock draws no frames.
- **Things exist while they are used:** the launcher and its search (§17), the settings window, the preview card (§16), an icon's dots, badge and progress bar (`Loader`), the dodge window list (§8.2), the preview streams (§16), the sound streams (§16.2), the recent apps' icons and second task list (§5.6), the Poof.
- **Caches are bounded:** icons are drawn at two sizes only (§5.5); Qt's pixmap cache is emptied when a window goes.
- **Freed memory is handed back** after a window is taken down (`DockApp.trimMemorySoon`: QML component cache, garbage collection, pixmap cache, `malloc_trim`), and once 8 s after start.
- **The graphics driver gives memory back too** (`ShellWindow::drainGraphicsCache`, BUG-108): Mesa keeps freed buffers and looks for old ones only when another is freed. After a trim, a texture is made and freed in a few frames, 2.5, 4 and 6 s later.
- **No buffers that are not used:** PowerDock's own windows have no depth or stencil buffer (`ShellWindow`). Rotated clipping would need the stencil buffer back.
- **One pointer report a frame** (§7), and nothing in an icon that a zoom would recalculate for no use: `impactLift` is only asked during a wave, the minimise target is placed when published.
- **Changes arrive in bursts:** blur is computed once per frame (§3.3), badge updates are joined (§11), window changes are filtered by role (§8.2).

How to find the next saving: `nest mem` after each step of a use (open it, use it, close it, wait), and look at what does not come back; `nest cpu 5` while doing it; `POWERDOCK_NEST_ENV=QSG_RENDER_TIMING=1 QT_LOGGING_RULES=qt.scenegraph.time.renderloop=true nest dock` for frame times. Tried and left alone: [ADR-065](DECISIONS.md#adr-065-performance-is-measured-and-what-did-not-help-is-left-alone).

