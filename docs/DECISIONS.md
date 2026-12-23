# Design decisions

Every significant decision in PowerDock, as an Architecture Decision Record: its context, the decision, what else was considered and the consequences. Records are never deleted: when a decision changes, the old record is marked **Superseded** and a new one says why. Look one up in the table or with `grep`; the file is not for reading through.

Records up to 034 use the old name, **KDock** ([ADR-035](#adr-035-the-name-powerdock-and-the-app-id)). "The user" and "the owner" are the same person. Which release has what is in [ROADMAP.md](ROADMAP.md#released); records up to ADR-103 are in 0.4.0 or earlier.

**Statuses:** Accepted · Superseded · Withdrawn · Deferred

| # | Decision | Status |
|---|---|---|
| [001](#adr-001-standalone-dock-instead-of-a-panel-widget) | Standalone dock instead of a panel widget | Accepted |
| [002](#adr-002-wayland-layer-shell-surface-via-layershellqt) | Wayland layer-shell surface via LayerShellQt | Accepted |
| [003](#adr-003-reuse-plasmas-tasksmodel-from-libtaskmanager) | Reuse Plasma's TasksModel | Accepted |
| [004](#adr-004-native-theming-through-plasmas-own-assets) | Native theming through Plasma's own assets | Accepted |
| [005](#adr-005-plasma-style-colours-via-plasmatheme-not-kirigamitheme) | Plasma Style colours via `Plasma::Theme` | Accepted |
| [006](#adr-006-cos-magnification-anchored-at-the-pointer) | cos² magnification anchored at the pointer | Accepted |
| [007](#adr-007-render-icons-at-maximum-size-only-while-zooming) | Render icons at maximum size only while zooming | Accepted |
| [008](#adr-008-in-window-hover-label-instead-of-plasma-tooltips) | In-window hover label instead of Plasma tooltips | Accepted |
| [009](#adr-009-c-backend-qml-front-end-kconfigxt-settings) | C++ backend, QML front end, KConfigXT settings | Accepted |
| [010](#adr-010-visibility-modes-and-how-dodging-works) | Visibility modes and how dodging works | Accepted; delays changed by ADR-087 |
| [011](#adr-011-click-behaviour) | Click behaviour | Accepted |
| [012](#adr-012-import-pinned-apps-from-plasmas-task-manager-on-first-run) | Import pinned apps on first run | Accepted |
| [013](#adr-013-badges-from-unity-launcherentry-only) | Badges from Unity LauncherEntry only | Accepted |
| [014](#adr-014-native-qmenu-context-menus-built-in-c) | Native QMenu context menus built in C++ | Accepted |
| [015](#adr-015-trash-state-from-trashrc) | Trash state from `trashrc` | Accepted; extended in ADR-061 |
| [016](#adr-016-pinnedrunning-separator-and-pinning-by-dragging) | Pinned/running separator and pinning by dragging | Accepted |
| [017](#adr-017-live-drag-reordering-and-drag-off-to-remove) | Live drag reordering and drag-off to remove | Accepted |
| [018](#adr-018-bottom-edge-only-in-v1) | Bottom edge only in v1 | Superseded by ADR-040 and ADR-090 |
| [019](#adr-019-blur-shape-from-our-own-framesvg) | Blur shape from our own FrameSvg | Accepted; stretched from one answer since 2026-12-23 |
| [020](#adr-020-single-instance-second-launch-opens-settings) | Single instance; second launch opens settings | Accepted |
| [021](#adr-021-leave-the-users-existing-panel-alone-until-they-decide) | Leave the user's existing panel alone until they decide | Accepted |
| [022](#adr-022-gpl-20-or-later) | GPL-2.0-or-later | Accepted |
| [023](#adr-023-document-every-decision-and-bug) | Document every decision and bug | Accepted |
| [024](#adr-024-private-github-repository-and-no-reply-commit-email) | Private GitHub repository, no-reply commit email | Private until ADR-037; the email part stands |
| [025](#adr-025-no-notification-count-badges-for-now) | No notification-count badges for now | Deferred |
| [026](#adr-026-per-user-install-in-local) | Per-user install in `~/.local` | Accepted |
| [027](#adr-027-window-previews-and-multi-window-indicator) | Window previews and multi-window indicator | Accepted |
| [028](#adr-028-visual-changes-are-reviewed-before-they-are-switched-on) | Visual changes are reviewed before they are switched on | Accepted |
| [029](#adr-029-a-basic-app-launcher-inside-kdock) | A basic app launcher inside KDock | Superseded by ADR-044 to 047 |
| [030](#adr-030-kdock-takes-over-the-super-key) | KDock takes over the Super key | Accepted |
| [031](#adr-031-the-launcher-surface-uses-the-dock-window-type) | The launcher surface uses the `dock` window type | Accepted |
| [032](#adr-032-a-generic-launcher-icon) | A generic launcher icon | Accepted |
| [033](#adr-033-preparing-to-publish) | Preparing to publish | Accepted; name settled in ADR-035 |
| [034](#adr-034-installing-and-updating) | Installing and updating | Accepted |
| [035](#adr-035-the-name-powerdock-and-the-app-id) | The name PowerDock, and the app ID | Accepted |
| [036](#adr-036-an-uninstaller) | An uninstaller | Accepted |
| [037](#adr-037-release-v010-publicly) | Release v0.1.0 publicly | Accepted |
| [038](#adr-038-support-older-plasma-and-check-it-in-a-container) | Support older Plasma, and check it in a container | Accepted |
| [039](#adr-039-the-install-script-may-install-missing-packages-after-asking) | The install script may install missing packages, after asking | Accepted; other package managers in ADR-071 |
| [040](#adr-040-one-dock-per-screen) | One dock per screen | Accepted |
| [041](#adr-041-ask-libkscreen-which-screen-is-the-main-one) | Ask libkscreen which screen is the main one | Accepted |
| [042](#adr-042-turning-powerdock-off) | Turning PowerDock off | Accepted |
| [043](#adr-043-the-launcher-buttons-icon-can-be-chosen) | The launcher button's icon can be chosen | Accepted |
| [044](#adr-044-two-launcher-layouts-chosen-in-the-settings) | Two launcher layouts, chosen in the settings | Accepted |
| [045](#adr-045-the-favorites-are-kdes-own) | The favorites are KDE's own | Accepted |
| [046](#adr-046-folders-are-powerdocks-own-arrangement) | Folders are PowerDock's own arrangement | Accepted; opens as in ADR-050 |
| [047](#adr-047-search-with-krunner) | Search with KRunner | Accepted |
| [048](#adr-048-the-full-screen-launcher-sits-under-the-dock) | The full-screen launcher sits under the dock | Accepted, extended by 070 |
| [049](#adr-049-the-launcher-grows-from-its-button-and-the-icons-arrive-one-by-one) | The launcher grows from its button, and the icons arrive one by one | Accepted |
| [050](#adr-050-a-folder-opens-as-a-popup-that-grows-out-of-its-tile) | A folder opens as a popup that grows out of its tile | Accepted |
| [051](#adr-051-the-launcher-is-built-from-the-plasma-styles-parts) | The launcher is built from the Plasma Style's parts | Accepted |
| [052](#adr-052-no-effects-outside-plasmas-theming-system) | No effects outside Plasma's theming system | Accepted |
| [053](#adr-053-the-full-screen-is-laid-out-like-launchpad) | The full screen is laid out like Launchpad | Accepted |
| [054](#adr-054-section-headings-keep-the-styles-line) | Section headings keep the style's line | Superseded by ADR-072 |
| [055](#adr-055-a-test-desktop-in-the-repository) | A test desktop in the repository | Accepted |
| [056](#adr-056-one-highlight-in-the-launchers-lists) | One highlight in the launcher's lists | Accepted |
| [057](#adr-057-blur-is-measured-after-the-animations-and-sent-after-the-scene-sync) | Blur is measured after the animations, sent after the scene sync | Accepted |
| [058](#adr-058-icons-hand-over-between-rows-and-a-departed-one-leaves-a-closing-gap) | Icons hand over between rows; a departed one leaves a closing gap | Accepted |
| [059](#adr-059-how-a-folder-closes) | How a folder closes | Accepted |
| [060](#adr-060-fading-things-keep-their-contents-and-lose-their-blur-early) | Fading things keep their contents and lose their blur early | Accepted |
| [061](#adr-061-the-trash-also-looks-in-the-home-folders-trash) | The Trash also looks in the home folder's trash | Accepted |
| [062](#adr-062-a-short-guide-for-maintenance-read-first) | A short guide for maintenance, read first | Accepted |
| [063](#adr-063-the-launcher-is-built-on-demand-and-taken-down-when-idle) | The launcher is built on demand and taken down when idle | Accepted; amended by ADR-098 |
| [064](#adr-064-the-progress-bar-is-the-plasma-styles) | The progress bar is the Plasma Style's | Accepted |
| [065](#adr-065-performance-is-measured-and-what-did-not-help-is-left-alone) | Performance is measured, and what did not help is left alone | Accepted |
| [066](#adr-066-a-window-always-names-a-blur-region) | A window always names a blur region | Accepted |
| [067](#adr-067-icon-spacing-is-a-share-of-the-icon-size) | Icon spacing is a share of the icon size | Accepted |
| [068](#adr-068-session-buttons-a-profile-button-footer-shortcuts-and-one-power-menu) | Session buttons: a profile button, footer shortcuts and one Power menu | Accepted |
| [069](#adr-069-native-menus-follow-the-widget-style) | Native menus follow the widget style | Accepted |
| [070](#adr-070-an-open-launcher-leaves-the-dock-clickable) | An open launcher leaves the dock clickable | Accepted |
| [071](#adr-071-one-installer-that-builds-from-source-on-every-distribution) | One installer that builds from source on every distribution | Accepted |
| [072](#adr-072-no-lines-beside-scroll-bars-or-after-headings) | No lines beside scroll bars or after headings | Accepted |
| [073](#adr-073-a-short-readme) | A short README | Accepted |
| [074](#adr-074-the-settings-window-in-four-pages) | The settings window in four pages | Superseded by ADR-101 |
| [075](#adr-075-powerdocks-own-icon) | PowerDock's own icon | Accepted |
| [076](#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off) | The dragged icon lands, and its room closes when dragged off | Accepted |
| [077](#adr-077-music-controls-in-the-window-preview) | Music controls in the window preview | Accepted (on by default since 2026-12-21) |
| [078](#adr-078-super1-to-9-open-the-first-nine-apps) | Super+1 to 9 open the first nine apps | Accepted (on by default since 2026-12-21) |
| [079](#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop) | The dock starts again after a crash, but not in a loop | Accepted |
| [080](#adr-080-the-dock-reads-a-minimise-at-once) | The dock reads a minimise at once | Accepted (the below-the-edge part was withdrawn) |
| [081](#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden) | An icon drops below the edge when a window is minimised with the dock hidden | Accepted (on by default) |
| [082](#adr-082-the-icons-ripple-when-the-dock-comes-back) | The icons ripple when the dock comes back | Withdrawn |
| [083](#adr-083-the-dock-ripples-when-a-window-lands-in-it) | The dock ripples when a window lands in it | Accepted (on by default) |
| [084](#adr-084-the-dock-reads-the-length-of-kwins-minimise-animation) | The dock reads the length of KWin's minimise animation | Accepted |
| [085](#adr-085-both-minimise-effects-on-by-default-and-the-launcher-does-not-ripple) | Both minimise effects on by default, and the launcher does not ripple | Accepted |
| [086](#adr-086-an-apps-recent-files-in-its-right-click-menu) | An app's recent files in its right-click menu | Accepted (on by default) |
| [087](#adr-087-the-show-and-hide-delays-are-settings) | The show and hide delays are settings | Accepted |
| [088](#adr-088-an-app-playing-sound-can-be-muted-from-its-preview) | An app playing sound can be muted from its preview | Accepted |
| [089](#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones) | Recently used apps share the section after the pinned ones | Accepted (off by default) |
| [090](#adr-090-the-dock-can-stand-on-the-left-or-right-edge) | The dock can stand on the left or right edge | Accepted (bottom by default) |
| [091](#adr-091-the-dock-shares-its-edge-with-plasmas-panels) | The dock shares its edge with Plasma's panels | Accepted |
| [092](#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons) | A dock too long for its edge shrinks its icons | Accepted |
| [093](#adr-093-each-screen-can-have-its-own-icon-size-and-visibility) | Each screen can have its own icon size and visibility | Accepted |
| [094](#adr-094-a-seek-bar-in-the-preview-card) | A seek bar in the preview card | Accepted |
| [095](#adr-095-file-copy-progress-comes-from-plasmas-job-server) | File-copy progress comes from Plasma's job server | Accepted |
| [096](#adr-096-all-apps-can-be-a-list-or-a-box-per-category) | "All apps" can be a list or a box per category | Accepted |
| [097](#adr-097-full-screen-pages-turn-by-dragging-and-at-their-side-edges) | Full-screen pages turn by dragging and at their side edges | Accepted |
| [098](#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand) | The launcher goes whole after 20 seconds, and loads on demand | Accepted; amends ADR-063 |
| [099](#adr-099-one-pointer-report-a-frame) | One pointer report a frame | Accepted |
| [100](#adr-100-current-documents-and-records-are-kept-apart) | Current documents and records are kept apart | Accepted |
| [101](#adr-101-settings-that-are-shorter-and-can-be-searched) | Settings that are shorter and can be searched | Accepted |
| [102](#adr-102-updating-without-ever-being-left-without-a-dock) | Updating without ever being left without a dock | Accepted |
| [103](#adr-103-looking-for-a-new-version-once-a-day) | Looking for a new version once a day | Accepted |

---

## ADR-001: Standalone dock instead of a panel widget

- **Status:** Accepted, 2026-12-17. The user chose it from two options presented during planning.
- **Context:** The goal is macOS dock behaviour (above all parabolic zoom) while staying native to Plasma. Plasma's panels are windows of fixed thickness owned by plasmashell. A widget inside a panel can't draw outside the panel's rectangle and can't change the panel's input region.
- **Options:**
  1. **Panel widget:** a replacement for the Icons-only Task Manager. Panel features (floating, auto-hide, settings) stay native, but zoom can only grow within a thick panel, and the empty space above resting icons would block clicks on the windows beneath.
  2. **Standalone dock (chosen):** our own surface on the screen edge, using Plasma's libraries for tasks, theming and blur.
  3. A hybrid (widget plus an overlay window for zoom): fragile synchronisation of two windows, visible glitches. Rejected.
- **Decision:** Option 2.
- **Consequences:**
  - Real zoom over windows and true click-through are possible.
  - KDock must implement what panels give for free: hiding, reserving space, settings UI, and screen handling.
  - KDock replaces the user's bottom task panel (Plasma containment 23: Kickoff plus Icons-only Task Manager). Their tray panel (44) and system-monitor panel (67) stay.
  - It depends on libtaskmanager's QML API, which isn't a stable public API, so Plasma upgrades may need small fixes. Latte Dock suffered from the same. We keep TasksModel use in few places to limit the impact.

## ADR-002: Wayland layer-shell surface via LayerShellQt

- **Status:** Accepted
- **Context:** A dock must sit at a screen edge above normal windows, never take focus, optionally reserve space, and appear on every desktop. On Wayland, the `wlr-layer-shell` protocol (which KWin supports) does exactly this, and layer-shell-qt makes it usable from Qt.
- **Decision:**
  - `LayerShellQt::Window` on a `QQuickWindow` subclass, at `LayerTop`, anchored bottom + left + right, with no keyboard interactivity.
  - The surface is **as wide as the screen** and **tall enough for a fully zoomed, bouncing icon plus its label**. Only a computed input region takes clicks.
- **Alternatives:**
  - Resize the surface to the dock's current width every frame while zooming. That means many configure round-trips and jitter. Rejected.
  - The plasma-shell protocol (what plasmashell uses): private to Plasma and not usable from third-party clients. Rejected.
  - X11: not targeted, since the user runs Wayland.
- **Consequences:** The window never resizes during zoom, which keeps it smooth. Click-through relies on `QWindow::setMask` mapping to the Wayland input region (it does in QtWayland). Fullscreen windows correctly cover the dock.

## ADR-003: Reuse Plasma's TasksModel from libtaskmanager

- **Status:** Accepted
- **Context:** Tracking windows, app identity, grouping, startup notifications, launchers, activities and desktops correctly on Wayland is a lot of subtle work. Plasma's task manager already does it in `libtaskmanager`, which ships a QML module (`org.kde.taskmanager`) and C++ headers.
- **Decision:** Use `TaskManager.TasksModel`, configured like Plasma's Icons-only Task Manager in manual-sort mode, plus a second, ungrouped model for overlap detection. Use the C++ class directly where needed (menus).
- **Alternatives:** Our own window tracking via the `plasma-window-management` protocol (a large amount of duplicated work); KWin scripting (asynchronous and awkward).
- **Consequences:**
  - App matching, launch feedback, grouping and persistence behave exactly like Plasma's task manager.
  - Magic Lamp is supported through `requestPublishDelegateGeometry`.
  - The API may change between Plasma releases.
  - Licence: libtaskmanager is GPL, which led to [ADR-022](#adr-022-gpl-20-or-later).

## ADR-004: Native theming through Plasma's own assets

- **Status:** Accepted
- **Context:** The user insisted that KDock be "natively integrated to everything, the theming and everything", with no visual reskin.
- **Decision:**
  - The background is the active Plasma Style's `widgets/panel-background` SVG, and the shadow is the same SVG's `shadow` prefix.
  - Blur and contrast come from `KWindowEffects`, with values from `Plasma::Theme`.
  - The label uses the `widgets/tooltip` frame.
  - Animation durations come from `Kirigami.Units`, which follow Plasma's animation-speed setting.
  - Menus use QMenu, so they take the user's widget style. The settings window is Kirigami.
- **Alternatives:** Our own rounded rectangle and glass look. Rejected because it would ignore the user's style.
- **Consequences:** KDock looks right with any Plasma Style; it was verified with MacTahoe-Dark. Its look depends on the style's panel SVG, which may have large margins in some styles.

## ADR-005: Plasma Style colours via `Plasma::Theme`, not `Kirigami.Theme`

- **Status:** Accepted
- **Context:** In a normal app, `Kirigami.Theme` reports the **application colour scheme**, which can differ from the **Plasma Style's** colours that panels use. This user has the MacTahoe-Dark Plasma Style and a Kvantum widget style. A probe to compare the two in QML printed nothing (Qt's log output is routed to the journal; see [BUG-007](BUGS.md#bug-007-qt-messages-not-visible-in-the-terminal)).
- **Decision:** A small C++ singleton, `DockTheme`, exposes `Plasma::Theme::color(role, colorSet)` for text, background, highlight, negative and tooltip colours, and is notified on `themeChanged`. That is the same source panels use.
- **Consequences:** Dots, separators and badges match the panel's colours exactly and update live when the style changes. The settings window, being an app window, deliberately uses the app colour scheme.

## ADR-006: cos² magnification anchored at the pointer

- **Status:** Accepted
- **Context:** Zoom is the headline feature. It must be smooth (no kinks), symmetric, and the icon under the pointer must not "run away" as neighbours grow.
- **Decision:**
  - scale = `1 + (max−1)·cos²(πd/2R)` inside range R, and 1 outside it. This curve has zero slope at both the peak and the edge, so there are no visible kinks.
  - Positions are cumulative sums of the zoomed widths, shifted so the point under the pointer maps to itself. The background spans the zoomed extent, so the dock widens as on macOS.
  - `amount` (0…1) eases zoom in and out.
  - The maths lives in `Magnifier.js` as pure functions, covered by unit tests (continuity, anchoring, symmetry, easing, empty input).
- **Alternatives:**
  - A Gaussian falloff: never exactly reaches 1, so needs a cutoff, which leaves a kink.
  - A linear falloff: kinks at the peak and the edge.
  - Not anchoring: the icon slides away from the pointer.
- **Consequences:** Default max zoom 1.8×, range 2.5 slots. Both are configurable.

## ADR-007: Render icons at maximum size only while zooming

- **Status:** Accepted
- **Context:** Scaling a 48 px raster up to 86 px looks blurry, and re-rasterising SVG icons at a new size on every frame is costly.
- **Decision:** While zoom is active, icons render once at `iconSize × maxZoom` and are drawn smaller with a `scale` transform. At rest they render at exactly `iconSize`. `roundToIconSize: false` stops Kirigami from snapping sizes.
- **Alternatives:** Always render at max size (resting icons are slightly soft from downscaling); re-render every frame (slow).
- **Consequences:** Sharp at rest, sharp when zoomed, and one re-render per icon on hover enter and exit.

## ADR-008: In-window hover label instead of Plasma tooltips

- **Status:** Accepted
- **Context:** macOS shows the app name just above the hovered icon, following the zoom. Plasma's `ToolTipArea` opens a separate popup window positioned relative to the item. Popups from a layer-shell surface are a less-tested path, and the popup wouldn't follow the icon smoothly.
- **Decision:** Draw the label inside the dock's own surface, using the Plasma Style's `widgets/tooltip` frame and tooltip text colour, blurred like the dock. The window height includes room for it.
- **Consequences:** It looks native and moves smoothly with the zoom. The window is about 30 px taller, which costs nothing because that area is click-through.

## ADR-009: C++ backend, QML front end, KConfigXT settings

- **Status:** Accepted
- **Context:** Animation-heavy UI is easiest in QML. Layer-shell, blur, D-Bus, KIO and QMenu need C++.
- **Decision:**
  - The QML module `org.kde.kdock` is built with `qt_add_qml_module`, with C++ types registered through `QML_ELEMENT` and `QML_SINGLETON`.
  - Settings come from `kdocksettings.kcfg` via `kconfig_target_kcfg_file(... SINGLETON GENERATE_PROPERTIES MUTATORS QML_REGISTRATION ...)`, giving one `DockSettings` instance shared by C++ and QML, with change signals.
  - The build uses KDE's ECM settings (`KDEInstallDirs`, `KDECMakeSettings`, `KDECompilerSettings`), which enforce strict string casts (`QStringLiteral`, `_s`, `_L1`).
- **Consequences:**
  - ECM (`extra-cmake-modules`) is a hard build dependency, because KF6CoreAddons itself loads it.
  - The generated header is named after the `.kcfg` file (`kdocksettings.h`), not the class ([BUG-002](BUGS.md#bug-002-generated-settings-header-not-found)).

## ADR-010: Visibility modes and how dodging works

- **Status:** Accepted
- **Context:** macOS offers "always visible" (windows don't cover the dock) and "automatically hide". Plasma panels add "dodge windows". The user's old task panel used a dodge-style mode.
- **Decision:**
  - Four modes: **Always visible** (reserves space with the exclusive zone), **Auto-hide**, **Dodge windows** (default), and **Dodge the active window**.
  - Overlap is computed in QML from an ungrouped TasksModel's `Geometry` role against the resting dock rectangle plus the gap below it.
  - Hidden means the visuals slide below the edge and the input region shrinks to a 2 px strip.
  - It shows after 120 ms and hides after 600 ms (settings since [ADR-087](#adr-087-the-show-and-hide-delays-are-settings), 40 and 400 ms by default).
  - It never hides while hovered, dragging, a menu is open, or (for 3 s) when an app asks for attention.
- **Alternatives:** KWin screen-edge reservations (`plasma-shell` auto-hide); not available to layer-shell clients.
- **Consequences:** A 2 px strip at the bottom edge always belongs to the dock, as with Plasma's own auto-hide panels. Dodging uses the resting rectangle, so a zoomed dock never makes itself hide.

## ADR-011: Click behaviour

- **Status:** Accepted
- **Context:** macOS: a click activates the app, bringing all its windows forward. Plasma and Windows users expect clicking the active app to minimise it.
- **Decision:**
  - **Launcher:** launch it.
  - **Single window:** activate it, or minimise it if already active (this is a setting, on by default).
  - **Group, none active:** activate all non-minimised windows from oldest to newest.
  - **Group, one active:** cycle to the least recently used window.
  - **Middle-click:** new instance.
- **Consequences:** Behaviour mixes both conventions and is documented in [ARCHITECTURE §9](ARCHITECTURE.md#9-what-a-left-click-does-dockactivate). Raising several windows at once may flash briefly on slow systems.

## ADR-012: Import pinned apps from Plasma's task manager on first run

- **Status:** Accepted
- **Context:** Switching to KDock shouldn't lose the user's pinned apps.
- **Decision:** If `kdockrc` has no `Launchers` key, copy `launchers` from the first Icons-only or regular task manager found in a Plasma panel (read-only access to `plasma-org.kde.plasma.desktop-appletsrc`). If none is found, the defaults are file manager, browser, Konsole and System Settings.
- **Consequences:** On this machine it imported `preferred://filemanager`, Brave, Spotify and Stremio. The import never runs again once the key exists.

## ADR-013: Badges from Unity LauncherEntry only

- **Status:** Accepted
- **Context:** Apps publish counts and progress with the `com.canonical.Unity.LauncherEntry.Update` D-Bus signal. Thunderbird, Telegram, Discord, Firefox and many Electron apps use it.
- **Decision:**
  - Listen to the signal from any sender and merge partial updates.
  - Drop an app's badges when its D-Bus connection disappears.
  - Match apps by normalised desktop-file id.
- **Consequences:** No polling. But the protocol has no "query", so counts sent before KDock started are unknown until the app's next update. See [ADR-025](#adr-025-no-notification-count-badges-for-now) for the notification-based alternative.

## ADR-014: Native QMenu context menus built in C++

- **Status:** Accepted
- **Context:** Menus must look like the rest of the desktop (the user's widget style is Kvantum) and need app metadata (desktop actions) and task operations.
- **Decision:**
  - `DockMenus` builds `QMenu`s in C++, casting the QML TasksModel to `TaskManager::TasksModel*` (linking `PW::LibTaskManager`).
  - App actions come from `KService` and launch with `KIO::ApplicationLauncherJob`.
  - Each menu is a popup transient to the dock window and placed centred above the icon.
  - The last entry says **Close Window / Close All N Windows**, not "Quit". Closing windows doesn't quit tray apps, and we shouldn't claim otherwise.
- **Alternatives:** QML `Menu` (Kirigami or Plasma Components). It would not follow the Kvantum widget style and would be another popup type on a layer surface.
- **Consequences:** Menus look native, and `QApplication` (not `QGuiApplication`) is required.

## ADR-015: Trash state from `trashrc`

- **Status:** Accepted. Extended by [ADR-061](#adr-061-the-trash-also-looks-in-the-home-folders-trash).
- **Decision:** KIO's trash worker maintains `[Status] Empty` in `~/.config/trashrc`. KDock watches that file with `KDirWatch` instead of listing `trash:/`. Opening, emptying and trashing use the same KIO jobs as Dolphin, with the user's confirmation settings.
- **Consequences:** Cheap and immediate. If a future KIO stops writing that key, the icon would always look empty; that is easy to detect and switch to `KDirLister`.

## ADR-016: Pinned/running separator and pinning by dragging

- **Status:** Accepted
- **Decision:**
  - The separator sits after the last pinned row, and only when an unpinned row exists.
  - A second separator precedes the Trash.
  - Pinned apps can't be dragged to the right of the separator.
  - An unpinned app dropped to the left of the last pinned app gets pinned (macOS behaviour).
  - Separators are thin lines in the Plasma text colour at 35% opacity, and they don't zoom.
- **Consequences:** If manual sorting ever places an unpinned app among pinned ones, it appears inside the pinned group until moved. That is acceptable.

## ADR-017: Live drag reordering and drag-off to remove

- **Status:** Accepted
- **Decision:**
  - While dragging, call `TasksModel.move()` whenever the pointer crosses into another slot, so neighbours slide aside.
  - The icon follows the pointer as a ghost.
  - Above the zoomed icons is the "remove zone": it shows a "Remove" label, and releasing there unpins with a puff of smoke.
  - Dropping onto the Trash also unpins.
  - `syncLaunchers()` persists the order on release.
- **Alternatives:** Qt Quick's `Drag` with `DropArea` for internal moves. That would make internal and external drags interfere and complicate the ghost. Rejected.
- **Consequences:** It relies on Wayland's implicit pointer grab delivering motion outside the surface during a press. This is standard behaviour, and drag-off was filmed in the test desktop on 2026-12-18.

## ADR-018: Bottom edge only in v1

- **Status:** Superseded for the side edges by [ADR-090](#adr-090-the-dock-can-stand-on-the-left-or-right-edge). Since [ADR-040](#adr-040-one-dock-per-screen) there is a dock per screen.
- **Decision:** v1 supports the bottom edge on one (primary) screen. The layout maths works along one axis, so left and right edges mainly need the axis and anchors swapped.
- **Consequences:** Left and right edges and multiple monitors are on the [roadmap](ROADMAP.md).

## ADR-019: Blur shape from our own FrameSvg

- **Status:** Accepted
- **Context:** Using `FrameSvgItem.mask()` produced a blur region with square corners that stuck out past the dock's rounded right edge ([BUG-010](BUGS.md#bug-010-blur-region-wider-than-the-dock-square-corner)). Sending the region after the next render didn't fix it.
- **Decision:** Do what Plasma's `PanelView` does. Keep a `KSvg::FrameSvg` per image path and prefix, `resizeFrame()` it to the item's exact size, and use its `mask()`.
- **Consequences:** The blur matches the rounded shape exactly.
- **Since 2026-12-23:** `FrameShape` asks KSvg once, at a small size, and stretches the answer ([ARCHITECTURE.md §3.3](ARCHITECTURE.md#33-blur-and-background-contrast)).

## ADR-020: Single instance; second launch opens settings

- **Status:** Accepted
- **Decision:** `KDBusService(Unique)` allows only one KDock. Starting `kdock` again (for example from the app launcher) opens the settings window in the running instance instead.
- **Consequences:** The app launcher entry doubles as "open settings", like many macOS utilities. During development a freshly started `kdock` silently exits if the old one hasn't finished quitting; `run.sh` kills the old one and waits first.

## ADR-021: Leave the user's existing panel alone until they decide

- **Status:** Accepted
- **Context:** The old bottom task panel (containment 23) overlaps KDock; it was seen popping up over it during testing ([BUG-014](BUGS.md#bug-014-old-plasma-task-panel-overlaps-kdock)). Removing it means editing Plasma's configuration.
- **Decision:** Don't touch the user's Plasma panels without explicit approval. When approved, back up `plasma-org.kde.plasma.desktop-appletsrc` first and remove or hide only containment 23.
- **Outcome, 2026-12-17:** the user removed the old panel themselves. That panel also held the Application Launcher, so no launcher button remains.

## ADR-022: GPL-2.0-or-later

- **Status:** Accepted
- **Decision:** Licence KDock under GPL-2.0-or-later, because it links GPL `libtaskmanager`. Files carry SPDX headers, and the full text is in `LICENSES/`.

## ADR-023: Document every decision and bug

- **Status:** Accepted, 2026-12-17, requested by the user.
- **Decision:**
  - Every decision goes in this file.
  - Every bug (including ones caught before running) goes in [BUGS.md](BUGS.md), with symptom, cause, fix and status.
  - Each work session goes in [DEVLOG.md](DEVLOG.md).
  - Architecture changes go in [ARCHITECTURE.md](ARCHITECTURE.md).
  - The rule is restated in `CLAUDE.md` so future sessions follow it.

## ADR-024: Private GitHub repository and no-reply commit email

- **Status:** Accepted, 2026-12-17, the user's choice. Public since [ADR-037](#adr-037-release-v010-publicly), as `powerdock`; the no-reply address is still used.
- **Decision:**
  - The repository is `github.com/Haseeb3011/kdock`, private while the user reviews it.
  - Commits use the user's GitHub no-reply address, configured for this repository only, so their personal email isn't published in the history.

## ADR-025: No notification-count badges for now

- **Status:** Deferred
- **Context:** Plasma's own task manager also shows **unread notification counts** as badges. During testing it showed "47" on WhatsApp where KDock showed nothing. Those counts come from Plasma's notification history, which lives inside plasmashell, the notification server. libnotificationmanager's `Notifications` model expects to run inside that server process; using it from KDock could make KDock compete for the `org.freedesktop.Notifications` name or see an empty history.
- **Decision:** Don't do it in v1. Options for later:
  - (a) watch `Notify` calls with a D-Bus monitor and count per app (gives no "read" state);
  - (b) ask upstream for a D-Bus API exposing unread counts;
  - (c) investigate whether a read-only client mode of `NotificationManager::Notifications` is safe.
- **Update, 2026-12-21:** Plasma has such a route, `RegisterWatcher`; not tried yet. See item 5 of the [feature review](proposals/feature-review-2026-12.md#undecided).

## ADR-026: Per-user install in `~/.local`

- **Status:** Accepted, 2026-12-17
- **Decision:**
  - `install.sh` makes a Release build in `build-release/` and installs to `~/.local`, needing no root.
  - The desktop file is generated with the binary's **absolute** path, because `~/.local/bin` can't be assumed to be on every session's `PATH`, and KWin matches interface permissions by executable path.
  - The script updates the login entry if one exists (or with `--autostart`), and restarts KDock from the installed entry.
- **Alternatives:** a system-wide install or an Arch package (later, for distribution).
- **Consequences:** `./run.sh` temporarily replaces the installed dock with a debug build; run `./install.sh` to update the installed one.

## ADR-027: Window previews and multi-window indicator

- **Status:** Indicator and previews **Accepted** (2026-12-17).
- **Options and feasibility test:** [proposals/window-previews-and-indicators.md](proposals/window-previews-and-indicators.md). The user asked for native previews and for the choices to be made together.
- **Indicator:** one dot per window, at most 3; all in the accent colour for the active app.
- **Previews:**
  - a card in the dock's own surface, using `widgets/tooltip`, `widgets/viewitem` and KWin window streams;
  - opens after 400 ms (configurable), switches after 150 ms, closes 300 ms after the pointer leaves;
  - click activates, ✕ or middle-click closes, hovering a thumbnail highlights the window;
  - the timing is in `PreviewController.qml`, separate from the visuals, so it can be tested.
- **Locked in:** after seeing every option, the user chose the version as built ("the current one works best"): previews are on by default and the desktop file requests `zkde_screencast_unstable_v1`. The other options, including "Show All Windows", were not taken up.

## ADR-028: Visual changes are reviewed before they are switched on

- **Status:** Accepted, 2026-12-17
- **Context:** The user wants to review visual changes as screenshots or Claude artifacts. Their reply "A works the best" was read as approving both the indicator and the previews; only the dots were approved, and they had not seen any preview yet.
- **Decision:**
  - A new visual feature is shown first, and stays off by default until approved.
  - Each choice needs its own approval; when a reply could mean one or several, ask.

## ADR-029: A basic app launcher inside KDock

- **Status:** Superseded by [ADR-044](#adr-044-two-launcher-layouts-chosen-in-the-settings) to [ADR-047](#adr-047-search-with-krunner), 2026-12-17. It was requested by the user as a first scaffold to improve later. The layer surface and the session calls remain.
- **Context:** Removing the old panel also removed Plasma's Application Launcher, so nothing opened applications from the dock and the Super key did nothing.
- **Decision:**
  - A button at the start of the dock, and a panel with a search field, a five-column grid of applications and Lock, Log Out, Restart and Shut Down.
  - Its own list (`KApplicationTrader`) and its own simple ranking (`LauncherSearch.js`).
  - A separate full-screen transparent layer surface with exclusive keyboard focus, so typing searches immediately and a click outside closes it.
  - Drawn with the Plasma Style's `dialogs/background`, `widgets/lineedit` and `widgets/viewitem`.
  - Log Out, Restart and Shut Down go through `org.kde.LogoutPrompt`, which asks for confirmation.
- **Alternatives:** add Plasma's launcher widget to another panel (quick, but not part of the dock); embed Plasma's Kickoff (a plasmoid; it needs plasmashell).
- **Consequences:** No favourites, categories, or file and calculator search yet. The visual design is a first version for the user's review.
- **Structure:** `ShellWindow` now holds the shared layer-shell and blur code; `DockWindow` and `LauncherWindow` derive from it.

## ADR-030: KDock takes over the Super key

- **Status:** Accepted, 2026-12-17; the user asked for the Super key to work.
- **Decision:**
  - With "Open it with the Super key" on (the default), KDock registers the global shortcut `Meta` and takes it from its current holder, recording that action and its keys in `kdockrc` (`[SuperKey]`).
  - Turning the option off releases the key and gives it back.
  - Only `Meta` is taken: Plasma keeps `Alt+F1`.
  - `~/.config/kglobalshortcutsrc` was backed up to `kglobalshortcutsrc.before-kdock` first.
- **Consequences:**
  - The key does nothing while KDock isn't running.
  - Before uninstalling, turn the option off.
  - A default that takes a shortcut is right for this user, but should be reconsidered before wider distribution.

## ADR-031: The launcher surface uses the `dock` window type

- **Status:** Accepted, 2026-12-17
- **Context:** The user's Better Blur DX effect forces blur on every window not in its list, which blurred the whole screen behind the launcher ([BUG-026](BUGS.md#bug-026-whole-screen-blurred-behind-the-launcher)).
- **Decision:** Give the launcher's layer surface the scope `dock`, like the dock. The effect then leaves it alone, and only the card is blurred.
- **Consequences:** It relies on how KWin and that effect treat dock windows. Without the effect it changes nothing visible.

## ADR-032: A generic launcher icon

- **Status:** Accepted, 2026-12-17, the user's choice.
- **Context:** The button used `start-here-kde`, which the user's icon theme draws as an Apple logo. The user didn't want it.
- **Decision:** Use `view-app-grid-symbolic` (a 3×3 grid; `view-grid` as fallback), tinted with the Plasma Style's text colour. No vendor or distribution logos.

## ADR-033: Preparing to publish

- **Status:** Accepted, 2026-12-17; the name was settled later (ADR-035).
- **Context:** The user asked about open-sourcing KDock, then for the tidying up to be done first.
- **Done:** license headers on the build files and scripts; `CONTRIBUTING.md`; clone, uninstall and Super-key notes in the README; new screenshots. The history was checked: only the GitHub no-reply address, and no email address, username or home path.
- **Name:** "KDock" is already used by other projects on GitHub, including the Plasma 6 docks `thicking/kdockw` and `cesarconte/kdock`. The AUR had no `kdock` package. A search for "swelldock" on the AUR and GitHub found nothing. Trademarks were not checked.
- **Not done at the time:** the repository stayed private until the user said to publish it (ADR-037).

## ADR-034: Installing and updating

- **Status:** Accepted, 2026-12-17, the user's choice ("go ahead with both"). "No updater inside the dock" is changed by [ADR-102](#adr-102-updating-without-ever-being-left-without-a-dock).
- **Context:** The user asked for an update system and a one-line `curl` install, and whether that would be as native.
- **Decision:**
  - an Arch package recipe (`packaging/aur/PKGBUILD`), so the package manager handles updates and removal once it is on the AUR;
  - `get.sh`, which downloads the newest `v*` tag (or `main` if there is none) into `~/.cache/kdock` and runs `install.sh`; running it again updates or rebuilds;
  - no updater inside the dock.
- **Why source builds:** KDock links Plasma's own libraries, so one prebuilt binary could break on another Plasma version. Flatpak and AppImage don't suit a dock that needs this much access to the desktop and its theme.
- **Safety:** `get.sh` never runs `sudo` (it prints the command), refuses to run as root or alongside a packaged copy, and does all its work in a function called on the last line, so a cut-off download does nothing.
- **Consequences:** Users need the build tools. The recipe uses a normal package rather than `-git`, because AUR helpers don't update `-git` packages by default; this means tagging releases.

## ADR-035: The name PowerDock, and the app ID

- **Status:** Accepted, 2026-12-17, the user's choice. Settles the question left open in ADR-033.
- **Context:** Other projects use "KDock". The user first chose MagniDock, then, while the rename was being done, PowerDock, "since we are going to add many things into it".
- **Checks:** no `powerdock` package on the AUR or in the pacman repositories, nothing in the KDE Store or Flathub, and no Linux dock of that name found by web search. There are several small, unrelated GitHub repositories and an empty GitHub organisation `Powerdock`; an App Store app "Power Dock" charges electric vehicles; `powerdock.com` is registered. Trademarks were not checked. In KDE, "power" also refers to power management, which was pointed out to the user.
- **Decision:** the app, command, package, settings file (`powerdockrc`), install script variables (`POWERDOCK_*`) and GitHub repository become `powerdock` / PowerDock. The app ID becomes `io.github.haseeb3011.powerdock` (BUG-029).
- **Migration:** done once, by hand, on the only installed machine. The app has no migration code, since nothing had been released.

## ADR-036: An uninstaller

- **Status:** Accepted, 2026-12-17.
- **Context:** The user asked about uninstalling. It was a list of manual steps, and skipping the first left the Super key assigned to a program that no longer existed (BUG-030).
- **Decision:** `powerdock --cleanup` does the per-user undo (shortcut, Super key, login entry), because only the program knows the recorded previous owner. `uninstall.sh`, which can be piped from `curl`, quits the dock, runs it and deletes the `~/.local` files and cache. Settings are kept unless `--purge`. It never runs `sudo`; for a package it prints the `pacman` command.
- **Not done:** no uninstall button in the settings window. That would be a visible change for the user to approve.

## ADR-037: Release v0.1.0 publicly

- **Status:** Accepted, 2026-12-17, the user's instruction ("lock it and then release").
- **Decision:** make `Haseeb3011/powerdock` public, tag `v0.1.0` and publish it as a GitHub release, with the install script and package recipe pointing at the tag.
- **Known at release:** much of the interactive behaviour has not been verified by hand (see [TEST-RESULTS.md](TEST-RESULTS.md)), and only CachyOS has been tried. The README says so.
- **Not included:** the AUR package, which needs the user's account.

## ADR-038: Support older Plasma, and check it in a container

- **Status:** Accepted, 2026-12-17.
- **Context:** the first release was only built on the development machine and broke elsewhere (BUG-031, BUG-032).
- **Decision:** keep older Plasma working, with Debian 13 (KDE Frameworks 6.13, Plasma 6.3, Qt 6.8) as the oldest system checked. Missing calls are detected when configuring rather than by version number. `scripts/test-old-kde.sh` builds, tests and starts the dock there, and is run before every release.
- **Limits:** the container has no screen, so it catches build and QML loading errors, not behaviour. CI would be better; pushing workflow files needs a GitHub permission the current sign-in lacks.

## ADR-039: The install script may install missing packages, after asking

- **Status:** Accepted, 2026-12-17, the user's choice.
- **Context:** `get.sh` printed the `pacman` command and stopped, so a new machine needed two steps. Until now the rule was that a piped script never runs `sudo`.
- **Decision:** show the command, ask (default no), and only then run `sudo pacman -S --needed`. Keep `pacman`'s own confirmation. Read the answers from `/dev/tty`, because with `curl | bash` standard input is the script. Without a terminal, print the command and stop.
- **Not done:** no `--noconfirm`, and no `-y`: refreshing the package list without a full upgrade can break an Arch system. An out-of-date list can make the download fail; the script then suggests `sudo pacman -Syu`.

## ADR-040: One dock per screen

- **Status:** Accepted, 2026-12-17, the user's choice.
- **Decision:** every chosen screen gets its own dock (`Main.qml` creates them). The main screen always has one; the others have one unless unticked in the settings, so a newly plugged screen gets a dock. By default every dock shows every running app. A setting makes each dock show only the apps with windows on its screen; pinned apps stay on all docks.
- **Shared:** pinned apps, all settings, the app launcher, the settings window and the Super key. **Per screen:** the task list, zoom, hiding and previews.
- **Launcher:** from a dock's button it opens on that screen; from the Super key KWin chooses the active screen.
- **Screens are remembered by connector name** (`HiddenScreens`), so a monitor moved to another port counts as new.
- **Order:** while every dock shows every app, they share one order, pinned or not; a drag, pin or unpin on one is copied to the others. With per-screen apps the lists differ, so only the pinned order is shared.

## ADR-041: Ask libkscreen which screen is the main one

- **Status:** Accepted, 2026-12-17.
- **Context:** on Wayland, Qt's `primaryScreen()` does not follow the order set in System Settings.
- **Decision:** read it from libkscreen, which every Plasma desktop has, falling back to Qt's answer until it replies or if it can't. Its headers need C++20, so the project moved from C++17.

## ADR-042: Turning PowerDock off

- **Status:** Accepted, 2026-12-17, the user asked for an on/off option.
- **Decision:** a switch at the top of the settings. Off removes every dock, gives the Super key back and, once the settings window closes, quits. At login a turned-off PowerDock exits at once. The application-menu entry runs `powerdock --settings`, which opens the settings even when off, so there is a way back on. When PowerDock is already running, the entry opens the settings as before.
- **Not chosen:** removing the login entry when off, which would forget the "start at login" choice.

## ADR-043: The launcher button's icon can be chosen

- **Status:** Accepted, 2026-12-17, the user's request.
- **Decision:** KDE's own icon picker (theme icon or image file), with Reset. The app grid stays the default (ADR-032). Symbolic icons are tinted like the Plasma Style's text; others keep their colours.

## ADR-044: Two launcher layouts, chosen in the settings

- **Status:** Accepted, 2026-12-17. The user picked A and B from four mockups and said they will mostly use A.
- **Decision:** **Compact panel** (default): a panel above the dock with search, favorites, recent files, session buttons and an "All apps" list. **Full screen:** every app in a paged grid, with the dock still in view. `LauncherStyle` chooses.
- **Not chosen:** a category sidebar (C) and a search bar alone (D).
- **All apps view:** not in the mockup; added so the compact panel can reach every app. Extended by [ADR-096](#adr-096-all-apps-can-be-a-list-or-a-box-per-category).

## ADR-045: The favorites are KDE's own

- **Status:** Accepted, 2026-12-17, the user's requirement ("aligned with the native KDE favorites").
- **Decision:** read, add and remove through KDE's activity manager, under the same names Plasma's launchers use, with the public `PlasmaActivitiesStats` library (`Favorites`). A change in Kickoff shows in PowerDock and the other way round. File favorites and "default browser" entries are shown too.
- **Order:** KDE stores an order per launcher widget, not one for all. PowerDock starts from the stored list that contains the most of today's favorites (newest widget on a tie). Once you rearrange in PowerDock, it keeps its own arrangement, and nothing is written back to Plasma's order.
- **Not chosen:** Kickoff's own QML model (`org.kde.plasma.private.kicker`), which is private and tied to a widget instance.

## ADR-046: Folders are PowerDock's own arrangement

- **Status:** Accepted, 2026-12-17, the user asked for folders like Windows 10's. How a folder opens was replaced by [ADR-050](#adr-050-a-folder-opens-as-a-popup-that-grows-out-of-its-tile).
- **Decision:** drag a tile onto the middle of another to make a folder; drag beside a tile to reorder; a folder opens under its row, where it can be named; drag an app out, or use its menu, to remove it. A folder left with one app becomes that app. `FavoriteLayout` in `powerdockrc` stores order and folders only; which apps are favorites stays KDE's.
- **Safety:** the stored layout is changed only by something the user does. If KDE's list is briefly empty, nothing is lost.
- **Limit:** KDE has no folders, so Kickoff shows the same apps flat.

## ADR-047: Search with KRunner

- **Status:** Accepted, 2026-12-17. The user was asked about search and did not answer; this is the default chosen for them.
- **Decision:** `KRunner::ResultsModel`, the search behind KRunner and Kickoff: apps, files, settings, sums. It follows System Settings → Search, including which kinds come first (apps unless changed). It replaces `LauncherSearch.js`, which searched apps only.

## ADR-048: The full-screen launcher sits under the dock

- **Status:** Accepted, 2026-12-17.
- **Context:** both on the overlay layer, KWin kept the launcher above the dock (BUG-039).
- **Decision:** in full-screen style the launcher goes to the *top* layer and its screen's dock to the *overlay* layer while it is open. The compact panel stays on the overlay layer. A fullscreen window still ends up behind either, because KWin raises it only while it has the focus.

## ADR-049: The launcher grows from its button, and the icons arrive one by one

- **Status:** Accepted, 2026-12-17. The user picked a mix of two of the three opening animations shown.
- **Decision:** the compact panel grows out of the dock's launcher button (240 ms); about a third of the way in, the favorites start popping into place one after another, all done by 440 ms. Only the app icons arrive one by one: search, recent files and the bottom row come with the panel. The total is the same for any number of favorites. Closing shrinks back into the button (160 ms) with no cascade. Full screen zooms in while the icons arrive from the top left to the bottom right.
- **Speed:** all of it, and the folder popup, follows Plasma's animation speed; "instant" turns it off.
- **Typing and clicking** work from the first moment; opening again while it is closing turns it round.

## ADR-050: A folder opens as a popup that grows out of its tile

- **Status:** Accepted, 2026-12-17. The user picked it from three popups. Replaces the panel under the folder's row in ADR-046. The blur was changed the same day (below).
- **Decision:** the popup grows from the folder's tile. It is a window of its own (`PopupWindow`), so KWin blurs only what is behind it, with the Plasma Style's blur and contrast settings, as for Plasma's own popups; the panel around it stays as it is. Up to 4 apps are 2 across, 5 to 9 are 3 across, more are 4 across and scroll after 3 rows. A click beside it, or Escape, closes it. An app dragged out of the popup closes it and can be dropped anywhere in the grid. The size rule was Claude's suggestion, to be confirmed by use.
- **The name** is plain text; the field's frame shows only while it is being renamed (the user's feedback on the first build).

## ADR-051: The launcher is built from the Plasma Style's parts

- **Status:** Accepted, 2026-12-17, the user's requirement: changing the theme must change the launcher "as if it was native".
- **Decision:** frames, buttons, the search and name fields, tooltips and scroll bars come from the active Plasma Style (`KSvg` frames, `PlasmaExtras.SearchField`, `PlasmaComponents.TextField` and `ScrollBar`); colours come from `DockTheme`; the launcher overrides `Kirigami.Theme` with them, so that symbolic icons and controls match even when the application colour scheme differs. No colours, corner shapes or button looks of our own where the style has one.
- **Not chosen:** `PlasmaComponents.ToolButton`, whose text takes the application colours; `FlatButton` draws the style's tool-button frame instead.

## ADR-052: No effects outside Plasma's theming system

- **Status:** Accepted, 2026-12-17, the user's requirement: "don't do anything that doesn't match with the inbuilt theming system (not talking about the current theme)".
- **Decision:** surfaces, blur, contrast and controls come from what Plasma's theming provides to any theme; nothing that imitates or overrides it. The first folder popup blurred and faded the panel with an effect of PowerDock's own, which a theme could not influence: removed. Qt Quick Effects is no longer used.
- **Cost:** how much shows through a popup is now up to the style and KWin's blur setting; with `MacTahoe-Dark` it is faint.
- **Then replaced too** (the user's choice, same day): the full-screen launcher's tinted background is the style's `dialogs/background` without borders, its page dots are `PlasmaComponents.PageIndicator`, and the letter and category headings in "All apps" and search results are `PlasmaExtras.ListSectionHeader`. How opaque the full screen is now comes from the style; with `MacTahoe-Dark` it is nearly opaque.
- **Left as is:** the faint blur, which the user will tune through themes.
- **The "Favorites", "All apps" and "Recent" titles** followed (the user's choice): `PlasmaExtras.ListSectionHeader`, with the "All apps" / "Back" button after its line. (Without the line since [ADR-072](#adr-072-no-lines-beside-scroll-bars-or-after-headings).)
- **Still PowerDock's own drawing:** the line that marks where a dragged favorite will drop.

## ADR-053: The full screen is laid out like Launchpad

- **Status:** Accepted, 2026-12-17. The user's feedback: the grid stayed a small block in the middle of a bigger screen; it should spread out and adapt, as on macOS.
- **Before:** at most 7 by 4, fixed cells and 64 px icons on every screen.
- **Decision:** a page of 7 by 5 (5 by 7 on an upright screen) spread over 86% of the width and all the height above the dock. Icons take the room a row leaves, 48 to 128 px. A screen too small for that many gets fewer rows or columns (no cell under 7 grid units).
- **Not chosen:** keeping 64 px icons and adding more of them (9 by 5 at 1920x1080, 12 by 7 at 2560x1440). It was crowded on big screens. Both were shown as screenshots at three sizes.
- **No setting:** not asked for.

## ADR-054: Section headings keep the style's line

- **Status:** Superseded by [ADR-072](#adr-072-no-lines-beside-scroll-bars-or-after-headings), 2026-12-18. It was the user's choice on 2026-12-17 after seeing both.
- **Context:** the user suggested dropping the horizontal lines on the titles and letters, and asked to discuss it first.
- **Decision:** keep them, stopping short of the scroll bar (BUG-049). The line is part of Plasma's section header and comes from the theme.
- **Not chosen:** `PlasmaExtras.Heading` with no line.

## ADR-055: A test desktop in the repository

- **Status:** Accepted, 2026-12-18, for the final polish sweep.
- **Context:** animations and clicks had been checked by hand, or in one-off nested sessions set up again each time. A sweep needs to drive the pointer and keyboard and to look at animations frame by frame, without touching the user's own desktop.
- **Decision:** `scripts/nest`: a nested KWin with its own D-Bus session, home folder and runtime folder; a fake-input program; a screen capture that keeps every changed frame; and, **only in the copy it builds**, a hook that evaluates QML/JavaScript inside the dock.
- **Not chosen:** installing an input tool on the host (would drive the real desktop); a test hook in the shipped program.
- **Consequences:** a UI change can be checked in minutes. It is not a real desktop: no PipeWire (no live thumbnails), virtual screens, and smoothness cannot be judged. It is not part of `ctest`.

## ADR-056: One highlight in the launcher's lists

- **Status:** Accepted, 2026-12-18 (from BUG-057).
- **Decision:** in each list and grid the keyboard's row and the pointer's row are one highlight: the keyboard's while it has one, until the mouse really moves. Enter starts what is highlighted, and nothing that is out of view.

## ADR-057: Blur is measured after the animations and sent after the scene sync

- **Status:** Accepted, 2026-12-18. Replaces the first fix of BUG-051.
- **Context:** KWin applies a blur region with the next frame it is handed. Qt's threaded renderer lets the GUI thread run ahead of the render thread.
- **Decision:** compute in `afterAnimating`, send after `afterSynchronizing` (queued to the GUI thread when the signal comes from the render thread).
- **Not chosen:** sending from `afterAnimating` (a frame ahead, BUG-063); Qt's single-threaded render loop for the whole program (worse smoothness to fix a detail).
- **Consequence:** at the start of a zoom-out Qt can still draw two frames at once; that one frame can be a step off.

## ADR-058: Icons hand over between rows, and a departed one leaves a closing gap

- **Status:** Accepted, 2026-12-18 (BUG-058, 059, 060).
- **Context:** `TasksModel` gives an app a new row when it starts, when its window opens and when it quits. Each row is a delegate, and the model cannot be told otherwise.
- **Decision:** a new item takes over from the one it replaces (same launcher URL: a placeholder row, or one gone under 100 ms ago). A really departed icon leaves a gap of its width that closes. One animated value moves the icons, the separators and the background.
- **Not chosen:** a proxy model that keeps one row per app (more code between PowerDock and an API that is not stable); `ListView` transitions (the dock places its own items for zooming).
- **Consequence:** a shrinking ghost of the departed icon is not drawn; only its room closes. Could be added if wanted.

## ADR-059: How a folder closes

- **Status:** Accepted, 2026-12-18, from the user's report that closing a folder did not always work well (BUG-053, 054, 055, 064).
- **Decision:** 150 ms back into its tile, speeding up (the launcher's curve); while closing it takes no input and clicks reach the panel; its contents keep their colour; then 50 ms of empty, unblurred window before it is hidden.
- **Consequence:** a click within about 30 ms of the closing click does nothing.

## ADR-060: Fading things keep their contents and lose their blur early

- **Status:** Accepted, 2026-12-18 (BUG-056).
- **Decision:** anything that fades out keeps what it shows until it is gone and takes no pointer meanwhile. Blur cannot fade, so none is asked for under a quarter opacity.

## ADR-061: The Trash also looks in the home folder's trash

- **Status:** Accepted, 2026-12-18 (BUG-062). Extends [ADR-015](#adr-015-trash-state-from-trashrc).
- **Decision:** watch `~/.local/share/Trash/info` as well as `trashrc`. Empty only if both say so; a change in the folder has the last word.
- **Not chosen:** listing `trash:/` (starts a KIO worker for a yes/no answer).
- **Consequence:** trash folders on other disks are still only known through `trashrc`.

## ADR-062: A short guide for maintenance, read first

- **Status:** Accepted, 2026-12-18. The user asked for instructions that make later updates cheap in tokens and time, without losing functionality or care.
- **Decision:** `CLAUDE.md` stays short (it is read every session): rules, commands, the gotchas that cost the most, and a pointer. [MAINTAINING.md](MAINTAINING.md) is read when a change starts: which files and which documentation section belong to each feature, how much checking each kind of change needs, and the release steps. The long documents are read by section, not whole.
- **Not chosen:** putting everything in `CLAUDE.md` (paid for in every session); cutting the documentation down (the user asked for detail).
- **Consequence:** the map in `MAINTAINING.md` must be updated when files move.

## ADR-063: The launcher is built on demand and taken down when idle

- **Status:** Accepted, 2026-12-18. The user asked for as little memory as possible without losing any function.
- **Context:** the launcher with its search, the application list and the settings window were 70 MB of the dock's 133 MB after one use of each (BUG-070).
- **Decision:** the launcher window is built when first wanted. 20 s after it closes it lets go of its contents (the view, the search and the application list: `Launcher.releaseContent`); the window itself goes after five minutes (see the amendment below). KRunner's model is made with the first letter typed; the application list is built when first asked for and let go with the launcher. After the launcher or the settings window goes, caches are trimmed and freed memory is handed back (`DockApp.trimMemorySoon`).
- **Not chosen:** keeping everything and trimming only (the thirty runner threads and the plug-ins stay); a separate process for the launcher (a second Qt and Mesa, about 40 MB of its own, and a second thing to keep running); a longer or shorter delay (20 s keeps repeated use fast and frees memory soon after the last).
- **Consequences:** the first opening after a pause builds the contents again, about 20 ms before the animation starts. The libraries it loaded stay mapped; they are shared file pages the system can reclaim.
- **Amendment, 2026-12-18 (BUG-076):** the first version destroyed the whole window after 20 s. The user saw a flicker on the first opening after a pause. The window (its platform surface, render thread and graphics context) is the expensive part of building: first frame 240 ms after the click against 130 ms with the window kept. So the window stays for five minutes; the contents, which are most of the memory, still go after 20 s. Cost: about 14 MB for those five minutes (73 against 59 MB private). Five minutes is a compromise between that and the hitch.

## ADR-064: The progress bar is the Plasma Style's

- **Status:** Accepted, 2026-12-18, from the user's request that it match the theme (BUG-069). Follows [ADR-004](#adr-004-native-theming-through-plasmas-own-assets) and [ADR-052](#adr-052-no-effects-outside-plasmas-theming-system).
- **Decision:** `widgets/bar_meter_horizontal`, `bar-inactive` and `bar-active`, at the style's `hint-bar-size`, as Plasma's `ProgressBar` draws it.
- **Not chosen:** the accent colour in a plain rounded rectangle over the style's track. It would be brighter in `MacTahoe-Dark`, whose own fill is a dark tint, but the fill would then be PowerDock's drawing, not the style's.
- **Consequence:** it looks as the style makes it look. In `MacTahoe-Dark` that is subtle.

## ADR-065: Performance is measured, and what did not help is left alone

- **Status:** Accepted, 2026-12-18.
- **Decision:** every performance change is measured in the test desktop first (`nest mem`, `nest cpu`, frame timing with `QSG_RENDER_TIMING`) and its result written to [TEST-RESULTS.md](TEST-RESULTS.md). Tried and not adopted, because the gain was under 5 MB or the risk was not worth it: Qt's single-threaded render loop (`QSG_RENDER_LOOP=basic`, 2.5 MB), `MALLOC_ARENA_MAX=2` (2 MB), turning off Mesa's GL thread or shader cache (under 1 MB), Qt's software renderer (no GL driver, but zoom would be drawn on the CPU).
- **Consequence:** the dock's own start-up size, about 60 MB, is within 25 MB of an empty Qt Quick window (36 MB) and is not worth fighting for.

## ADR-066: A window always names a blur region

- **Status:** Accepted, 2026-12-18 (BUG-077).
- **Decision:** when nothing is to be blurred, a window names one pixel just outside itself instead of asking for no blur.
- **Why:** PowerDock's windows are larger than what they show. Blur effects with a "force blur" option (Better Blur and its forks, popular with the same users) blur the whole of a window that names no region. KWin's own blur treats both the same.
- **Not chosen:** telling users to exclude PowerDock in their blur effect's settings (it would also lose the rest of the effect's handling, and everyone would have to find out); a smaller launcher window (it covers the screen to notice clicks beside the card).

## ADR-067: Icon spacing is a share of the icon size

- **Status:** Accepted, 2026-12-18, at the user's request.
- **Decision:** `IconSpacing` is stored as a percentage of the icon size (default 12, what it always was) and chosen in pixels, 0 to three quarters of an icon. The separator line keeps its own room and does not widen with it.
- **Why:** the dock keeps its proportions when the icon size changes, and nobody's dock changes with the update.

## ADR-068: Session buttons: a profile button, footer shortcuts and one Power menu

- **Status:** Accepted, 2026-12-18, from the user's pick of option B (Windows 11 layout) with option E's grouped menu (mock-ups shown in an artifact first); on by default at their request. The four buttons (Lock, Log Out, Restart, Shut Down) stay as the other choice of `SessionButtons`.
- **Decision:** the footer of both launcher styles shows, in the profile-and-power style:
  - **Profile button:** the user's picture and name, opening the Users page of System Settings. No menu of its own (the Power menu holds Lock and Log Out; the user wanted none). Its highlight covers only its picture and name.
  - **Footer shortcuts** (`FooterShortcuts`): System Settings by default; Documents, Downloads, Pictures, Music, Videos and the Home folder by choice in the settings (checkboxes under "Beside the Power button"). They open the folder in the file manager or start System Settings, and close the launcher.
  - **One Power button** whose menu is Sleep, Restart…, Shut Down…, a separator, Lock Screen, Log Out…. Compact panel: above the button; full screen: below; its right edge on the button's.
- **Why:** the Windows 11 start-menu layout puts every session action in one place and needs no hovering. The menu is the same native `QMenu` as the dock's ([ADR-014](#adr-014-native-qmenu-context-menus-built-in-c)): a real popup window in the user's style.
- **Sleep:** `org.kde.Solid.PowerManagement` `SuspendSession.suspendToRam`, shown only if `isActionSupported("SuspendSession")` is true (what Plasma's own Leave menu asks; there is no `canSuspend`). Hibernate is left out: many machines cannot.
- **Confirmation:** Restart, Shut Down and Log Out still go through KDE's own confirmation screen; Lock needs none. The ellipsis says so.
- **Names:** a button's name is a label to the left of the footer row in the compact panel, over the panel's blurred background (a label over the app list would show the list through it: only a window of its own can blur it). Full screen: below the button.
- **Tried and dropped:** a Power button (then every footer button) that opened to its name on hover: about 0.12 s, 15 ms of CPU per hover, nothing at rest, approved when filmed; dropped by the user once the shortcuts existed.
- **Right-click** on an empty place of either launcher style gives **Dock Settings…** (since 2026-12-22 not outside the compact panel, where it closes the launcher as a left click does: [BUG-102](BUGS.md#bug-102-right-click-on-the-desktop-beside-the-compact-launcher-offered-dock-settings)); on an app, a search result that starts an app, or a favorite it gives that item's menu (Open, Add to Favorites, Pin to Dock, the app's actions). A result that is not an app (a file, a sum) gets "Dock Settings…" (BUG-080).

## ADR-069: Native menus follow the widget style

- **Status:** Accepted, 2026-12-18, after the user reported two borders on the Power and app menus.
- **Context:** a plain Qt test program and Dolphin draw the same extra frame under the user's translucent Kvantum theme (menus 9 px of frame plus an inner panel); Kate does not, because the theme lists it as opaque. Neither Better Blur DX, the blur regions, the menu's parent, nor the theme's `opaque=` list changed PowerDock's menus. The frame is the theme's design for translucent menus.
- **Decision:** leave PowerDock's menus to the user's widget style, as every Qt app's. Not chosen: forcing Breeze on our menus (they would stop following the user's style), or editing the user's theme.
- **Consequences:** with such a theme the menus show the frame. A menu of our own drawn with the Plasma Style would avoid it, at the cost of a lot of code (ROADMAP.md).

## ADR-070: An open launcher leaves the dock clickable

- **Status:** Accepted, 2026-12-19, from the user's request.
- **Context:** the launcher's window covers the whole screen, to close on a click outside its panel. In the compact style it was on the overlay layer, above the dock, so a click on a dock icon only closed the launcher (BUG-081).
- **Decision:** in both styles the launcher is on the top layer and its screen's dock on the overlay layer while it is open (ADR-048, now for both). Using the dock closes the launcher: a left or middle click on an icon, a click on the Trash, or choosing an entry in one of the dock's menus. Opening a dock menu leaves the launcher open. `LauncherWindow::underDock` is gone, as it was always true.
- **Not chosen:** a hole in the launcher's input region where the dock is. It would have to follow the dock as icons zoom and apps come and go.
- **Consequences:** a click on the dock does not take the keyboard from the launcher (the dock takes none), so each way of opening something from the dock has to call `closeLauncher()`. A new one must too.

## ADR-071: One installer that builds from source on every distribution

- **Status:** Accepted, 2026-12-20, from the user's request that PowerDock be available on all distributions.
- **Context:** `get.sh` knew only `pacman`. PowerDock links `libtaskmanager` and other Plasma libraries that change with each Plasma release, so a binary built on one distribution does not serve another.
- **Decision:** `get.sh` has a package list for `pacman`, `apt-get`, `dnf`, `zypper`, `xbps-install` and `apk`, and builds from source into `~/.local`. NixOS gets a flake. Every list is checked in a container of its distribution (`scripts/test-distros.sh`). The README and [INSTALL.md](INSTALL.md) claim no more than that check shows, and names what cannot run it (Plasma 5 releases, SteamOS).
- **Not chosen:** Flatpak, Snap or AppImage (they cannot use the host's Plasma libraries, and KWin does not hand sandboxed apps the window list); ready-made deb and rpm files (each release of each distribution would need its own, rebuilt after Plasma updates); package lists for Gentoo and Solus (not checked, so not claimed).
- **Consequences:** a new dependency must be added in several places. Distribution releases move on, so the check should be run before a release that touches dependencies.

## ADR-072: No lines beside scroll bars or after headings

- **Status:** Accepted, 2026-12-18, from the user's request; released in v0.2.4. Recorded on 2026-12-21, when the documents were reviewed. Supersedes [ADR-054](#adr-054-section-headings-keep-the-styles-line).
- **Context:** after using the launcher, the user wanted the line beside the scroll bars and the one after titles such as "All apps" gone. Both come from the Plasma Style: a separator in its `ScrollBar`, and `widgets/line` in `PlasmaExtras.ListSectionHeader`, which has no switch for it.
- **Decision:** the launcher's scroll bars have side insets of 0, which hides the separator. Headings are `SectionHeader.qml`: Plasma's heading without its line. Page titles ("All apps", "Favorites") are a step stronger than the letters and categories; the user chose this from three looks side by side.
- **Consequences:** a style can no longer add those lines to the launcher. Fonts, colours and the scroll bar's handle still come from the theme.

## ADR-073: A short README

- **Status:** Accepted, 2026-12-21, from the user's request to cut the README down.
- **Context:** the README had grown to 159 lines: sixteen feature rows, every way to install, and a list of every document.
- **Decision:** the README says what PowerDock is, what it does in six lines, how to install, use and remove it, and what is not tested. The other ways to install and the distribution checks are in [INSTALL.md](INSTALL.md); the list of documents is in [docs/README.md](README.md). The old settings screenshot is gone: it showed the window of v0.1.0. A copy of the licence is at the top of the repository as `LICENSE`, because GitHub does not find it in `LICENSES/`.
- **Consequences:** a new feature goes into the README only if it changes what someone would choose PowerDock for. Everything else goes into the release notes and [CONFIGURATION.md](CONFIGURATION.md).

## ADR-074: The settings window in four pages

- **Status:** Superseded by [ADR-101](#adr-101-settings-that-are-shorter-and-can-be-searched), 2026-12-23. Accepted, 2026-12-21, from the user's choice of design A among three mock-ups ([proposals/settings-window](proposals/settings-window/README.md)). Item 24 of the feature review.
- **Context:** the window was one long form of 25 settings that had to scroll on a small screen. The owner asked for a shorter, better arranged window that stays native to Plasma.
- **Decision:** `SettingsWindow.qml` has a sidebar with four pages (Dock, Size and Zoom, Apps, App Launcher) and a "Defaults" entry below them. Each page is a `Kirigami.FormLayout` in a `ScrollView`; the sidebar is a `Pane` with the View colour set and plain `ItemDelegate`s, so colours, fonts and icons come from the theme. The window is 40 × 27 grid units, so every page fits without scrolling. The settings and their bindings are the same as before; three things changed: "Distance from edge" is a slider like the others, the launcher shortcuts sit in two columns and show only with the "Profile and Power menu" footer, and **Defaults now asks for confirmation** (a `PromptDialog`) because it is one click away from the pages.
- **Alternatives:** B, one short page with groups (about 1100 px tall, so it scrolls); C, cards from `kirigami-addons` (a new dependency in every installer list, and the launcher page still scrolls).
- **Consequences:** a new setting goes on the page that matches its topic. The `.kcfg` file and CONFIGURATION.md did not change.

## ADR-075: PowerDock's own icon

- **Status:** Accepted, 2026-12-21, from the owner's choice of option A ([proposals/app-icon](proposals/app-icon/README.md)). Item 21 of the feature review.
- **Context:** the desktop file, the window and the login entry used `latte-dock`, an icon some themes draw and others lack, and which belongs to another program.
- **Decision:** the icon is a blue tile with a dock whose middle icon is zoomed (a generic symbol, [ADR-032](DECISIONS.md#adr-032-a-generic-launcher-icon)). It is installed under the app's id, `io.github.haseeb3011.powerdock`, in three files in [data/icons](../data/icons): one scalable drawing, and two drawn separately on the pixel grid for 16 and 22 px (a shelf under three bolder shapes), because the scaled-down large drawing turned into a cloud. `ecm_install_icons` puts them in the hicolor theme. The desktop file, the window icon (`main.cpp`) and both login entries (`install.sh`, `DockApp::setStartAtLogin`) use the new name.
- **Consequences:** a theme can still override it by providing an icon of that name. An existing login entry keeps `latte-dock` until it is rewritten (the installer does that; so does turning "Start when I log in" off and on). Colours are fixed, like the icons of most apps.

## ADR-076: The dragged icon lands, and its room closes when dragged off

- **Status:** Accepted, 2026-12-21, from the owner's approval of item 14 of the feature review.
- **Context:** letting go of an icon inside the dock made it jump from under the pointer into its slot. Dragging a pinned app off the dock left its empty slot in place, and the dock closed up only after the release.
- **Decision:** (1) On release inside the dock the ghost icon glides to the slot (`longDuration`, so it follows Plasma's animation speed; skipped when animations are off) and the real icon shows when it arrives. The target is read live, because the zoom can still be changing, and the icon is found again by its launcher, because the model can replace its row while the order is saved. (2) While a **pinned** app is dragged off, its slot closes (`dragClose`, same duration) and opens again if it comes back; an unpinned app keeps its room, since letting go returns it. (3) Coming back from outside does not reorder until the room has opened: otherwise the icon under the pointer was swapped at once while the dock was still widening, and the icons slid (the slide for reordering) while the background did not.
- **Alternatives:** keep the old slot until release (what the dock did); move the real icon instead of a ghost (the item is clipped to the dock's area, and the ghost already exists).
- **Consequences:** the room a departed icon leaves on release is now what is left of it, so the gap does not reopen and close again. At instant animation speed there is no landing.

## ADR-077: Music controls in the window preview

- **Status:** Accepted, 2026-12-21, from the owner's approval of item 8 of the feature review; the look (C below) chosen by the owner the same day after the first version. Started **off** (CLAUDE.md: new visual features stay off until approved); the owner tried it on their own PC ("all clear now") and asked for it **on by default** the same day.
- **Context:** the owner wanted to pause and skip from the dock without opening the player.
- **Decision:** a row under the thumbnails in the preview card with **previous, play/pause and next, centred, and no track text** (the first version had "title — artist"; the owner preferred it without). Four looks were drawn; the owner chose C: the buttons use the Plasma Style's own item frame (`widgets/viewitem`), solid (`selected`) on play/pause and `hover` under the pointer on the others, like the window thumbnails. Disabled buttons (the player says it cannot skip) are dimmed and do nothing.
  The player is found by **MPRIS over D-Bus** with a small class of our own (`MediaPlayer`, C++, QtDBus), not the private `org.kde.plasma.private.mpris` module of plasma-workspace. **Which player belongs to an app:** when the app's process (`AppPid` of its task) and the player's (`GetConnectionUnixProcessID`) are both known, they must be the same; a sandbox's proxy process counts as unknown. Otherwise the names decide: the player's `DesktopEntry` or its bus name equals the app's id, their last dotted parts are equal, or the app's id starts with the name plus `-` or `.` (Spotify's player is "spotify", its launcher "spotify-launcher"). A playing player is preferred. The lookup starts when the pointer rests on an app (so the row is there when the card opens) and stops when it leaves: nothing is watched at rest. The row's height is reserved in the card whenever the setting is on (the dock window's room for the card is constant), but the row is drawn only when the app has a player.
- **Why the process:** the owner's Brave reports the desktop entry `code-oss` (probably because it was started from VS Code), so with names alone VS Code's card showed Brave's controls too.
- **Alternatives:** the private `Mpris2Model` (less code, but a private interface that can change between Plasma versions); album art and a progress bar (more to build and keep up to date for little gain here); the track as text (tried, dropped).
- **Consequences:** a browser with several media tabs shows what its MPRIS player says (usually the last one). Apps that do not tell MPRIS their desktop entry and have a different process from their player are not matched.

## ADR-078: Super+1 to 9 open the first nine apps

- **Status:** Accepted, 2026-12-21, from the owner's approval of item 1 of the feature review. Started **off** because it takes keys from Plasma (see [ADR-030](DECISIONS.md#adr-030-kdock-takes-over-the-super-key)); the owner asked for it **on by default** on 2026-12-21, before trying it on their own PC. With a fresh config the keys are taken at the first start of the dock.
- **Context:** Plasma binds Meta+1 to Meta+9 to the "Activate Task Manager Entry N" actions of its own task manager, which act on a task manager in a panel. With PowerDock in the panel's place they do nothing useful, or act on a panel that is not the one in use.
- **Decision:** with the option on (Dock page, "Keyboard"), PowerDock registers nine global shortcuts, `Meta+1`…`Meta+9`, and takes each from its holder like the Super key: who had it is written to `powerdockrc` (`[AppKeys]`), and turning the option off, turning the dock off, or `powerdock --cleanup` gives each key back. Pressing Super+N does what a click on the Nth icon of the main screen's dock does (`Dock.openAppNumber`): start the app, bring it forward, cycle its windows, or minimise it when it is in front (with that setting), and the launcher closes. The count is of apps in the dock's order, pinned and running together, without the launcher button and the Trash.
- **Alternatives:** leave Plasma's own keys (they would work only with a task manager in a panel, in that panel's order); a separate shortcut for "bring forward, never minimise" (more to explain; not asked for).
- **Consequences:** the keys do nothing while PowerDock is not running (as with the Super key). With several screens the main screen's dock decides. The numbers change when the order does.

## ADR-079: The dock starts again after a crash, but not in a loop

- **Status:** Accepted, 2026-12-21, from the owner's approval of item 2 of the feature review. On always (no setting): a dock that stays gone after a crash is never wanted.
- **Context:** `main.cpp` called `KCrash::initialize()` only. After a crash the dock stayed gone until started by hand, and with it the Super key, the apps' minimise targets and the way to open an app. Observed in the test desktop before the change: `kill -SEGV` on the dock left no dock.
- **Decision:** `KCrash::setFlags(KCrash::AutoRestart)` after `KDBusService` is up: KCrash then starts the same command again. Against a crash at every start (a broken config, say) the starts are counted in `$XDG_RUNTIME_DIR/powerdock-starts` (falls back to the temp folder): a line with the time of the first start in the last 60 seconds and the number of starts. A start within 60 seconds of that time adds one, an older one starts a new count. From the **fourth** start in a minute the flag is not set, so the crash ends the dock and goes to DrKonqi as before. A clean exit (`aboutToQuit`, or "PowerDock is turned off" at start) deletes the file. The file is in the runtime folder, which is cleared at logout and reboot.
- **Alternatives:** an own crash handler that starts the dock (it must only call async-signal-safe functions, and KCrash already does that part); a systemd user unit with `Restart=on-failure` (the installer would have to write and enable it, and `--cleanup`, the nest and `run.sh` would have to know it); restarting without a limit (an endless loop of a dock that can never start).
- **Consequences:** a session in which the dock is being tried by hand and crashes at once, three times in a minute, gets no more restarts until a minute has passed. Quitting through SIGTERM (logout, `pkill`) is not a crash and does not restart. The restarted dock reads the same settings and launchers as before; the order of running apps and open previews start from scratch.

## ADR-080: The dock reads a minimise at once

- **Status:** Accepted, 2026-12-21, from the owner's report ([BUG-083](BUGS.md#bug-083-a-minimised-window-flew-into-an-empty-place-when-the-dock-was-hidden)). One part, below, was tried and withdrawn the same day.
- **Context:** a minimised window flies (Magic Lamp) to the place published for its app's icon. With a hidden dock that place is empty until the dock has slid in, which took about 400 ms after the minimise; Plasma's own panel is there on time.
- **Decision:** when a window is minimised or hidden, or a row leaves the dodge list, the overlap is read at once, and a hidden dock whose pointer is not on it shows with no delay (the 120 ms stays for the pointer), so it slides in while the window flies. The icon's stand-in (`minimizeTarget`) takes the slide away from its own `y`, so it always stands at the icon's place with the dock shown, also when it is published while the dock is hidden.
- **Tried and withdrawn:** when the dock would stay hidden after the minimise (auto-hide, another window still open), the stand-in was put below the screen edge so the window would sink off the screen. In dodge mode any other open window keeps the dock hidden, so it was the usual case; Magic Lamp, aimed outside the screen, swept in from the right, and the owner preferred the old flight to the icon's place. Removed.
- **Alternatives:** a ghost icon in the dock's surface falling to the edge for the hidden case (the surface covers only the lowest part of the screen, so it could show only the last part of the way; not built); always showing the dock for a moment after a minimise (against the point of hiding it).
- **Consequences:** with the dock staying hidden, the window still flies to the empty place where the icon would be, as before.

## ADR-081: An icon drops below the edge when a window is minimised with the dock hidden

- **Status:** Accepted for trial, 2026-12-21: the owner asked to try it, to see what it costs, and to keep an off switch. **Off by default** until they approved it; **on by default since 2026-12-21** ("All looks good. these settings should be on by default", ADR-085).
- **Context:** with the dock hidden and staying so (auto-hide; or another window still in the way in the dodge modes) a minimised window flies to the icon's place and vanishes there ([ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once)). The owner wanted it to feel as if the app went into the dock. Moving the lamp's target below the screen (first tried in ADR-080) swept the lamp in from the side and was withdrawn.
- **Decision:** the setting `DropIconWhenMinimized` (Dock page, "Minimising"; enabled when the dock can hide). When a window's `IsMinimized` turns on in `tasksModel` while the dock is hidden, `Dock.noteMinimized` starts a 25 ms check (60 ms at first; at a fast animation speed that was longer than the lamp); if the dock still wants to be hidden (it did not come back for this window) `dropApp` is set. A `Loader` then builds one `Kirigami.Icon` of the app at the icon's resting place, outside the slider: it fades in at once (`shortDuration` / 3; in auto-hide with no check at all, since nothing can bring the dock back), waits 0.3 × `longDuration` (more or less as KWin's minimise animation is longer or shorter than 250 ms, ADR-084) while the window funnels onto it (the first version appeared after the lamp had landed, and the owner found it late: "as if it caught the window"), then falls to the bottom of the surface, shrinking to 0.6, in `longDuration` (`InCubic`), and is destroyed. Nothing is built or running at other times; no animations (`animationsEnabled` false) means no drop.
- **Alternatives:** moving the lamp's target (withdrawn, ADR-080); drawing it in a surface of its own that covers the whole screen (a second layer surface for a quarter of a second); always on.
- **Consequences:** the icon appears only in the lowest part of the screen (the dock's surface), which is where the lamp ends. With several windows of one app, minimising one makes the icon drop (the check is on the app's row). Every dock hears of every minimise (the task model is shared by all screens), so each dock compares the window's `ScreenGeometry` with its own screen and only that screen's dock drops an icon.

## ADR-082: The icons ripple when the dock comes back

- **Status:** Withdrawn, 2026-12-21, the same day: it was not what the owner had meant by a ripple (see [ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)) and they asked to remove it. The setting `RippleWhenShown`, its checkbox and the code are gone (a `RippleWhenShown` line left in a `powerdockrc` is ignored). Kept below as it was decided.
- **Context:** a hidden dock slides in all at once. The owner suggested a ripple through all the icons when it becomes visible, in auto-hide and when it comes back from a dodged window.
- **Decision:** the setting `RippleWhenShown` (Dock page, "Showing"; enabled when the dock can hide). When `dockHidden` turns false and the setting is on (and animations are not instant), `Dock.startRipple` runs one `NumberAnimation` on `rippleClock` (milliseconds since the wave began). Every icon (apps, the launcher button, the Trash) lifts by `Dock.rippleLift(centre)`, read in the `Translate` its icon already has: a half sine of 1.4 × `longDuration`, up to 0.22 × the icon size, starting 0.8 × `longDuration` after the dock begins to return (when it is nearly up), and each icon later than its neighbour by 0.3 × `longDuration` per slot of distance from the origin. The origin is the pointer when it brought the dock back, otherwise the middle of the dock. One clock for the whole dock, not an animation in each icon: at rest `rippleClock` is -1, nothing changes, nothing is evaluated.
- **Alternatives:** an animation object in each `DockItem` (more objects, all alive at rest); starting at once with the slide (filmed first: the wave and the slide ran together and read as one bounce on arrival, the stagger between icons was about 35 ms); a ripple also at start-up or on every hover (not asked).
- **Consequences:** an attention reveal (an app asking for attention) ripples too, as it is also a hidden dock coming back. The icons rise above the dock for a moment, and in a minimise the lamp's target (the resting place) is up to 16 px below the lifted icon for the last part of the lamp. In "Always visible" mode there is nothing to come back, so no ripple.

## ADR-083: The dock ripples when a window lands in it

- **Status:** Accepted for trial, 2026-12-21: this is what the owner meant by "ripple" (ADR-082, a different effect, was withdrawn). **Off by default** until they approved it; **on by default since 2026-12-21** (ADR-085). The owner then found it slow to react and a little weak: the first reaction now comes 0.55 × `longDuration` after the minimise (it was 0.9) and the effect is stronger.
- **Context:** the owner wanted a minimise to look as if it hit the dock: the icon the window lands in is struck and a ripple runs along the other icons, whether the dock was showing or comes back for that minimise (dodge modes).
- **Decision:** the setting `RippleWhenMinimized` (Dock page, "Minimising"; works in every hide mode). A window's `IsMinimized` turning on in `tasksModel`, on this dock's screen, calls `Dock.noteImpact`: it keeps the icon's middle, and 25 ms later (the dock has been told to come back by then, if it will) starts `impactAnimation` unless the dock is still hidden (auto-hide, or a window still in the way: the icon drop of ADR-081 is for those). One clock `impactClock`; `Dock.impactLift(centre)` is read by every icon's `Translate`. `Dock.startImpact(origin, landingMs)` starts a wave for a thing that lands `landingMs` from now: the first reaction comes `landingMs` − 0.6 × the hump after the start (not before it), so the hit icon is at its lowest as the thing lands. For a window, `landingMs` is the minimise animation's length at the animation speed (ADR-084) minus about 25 ms (the dock hears of the minimise a little after the animation has started, and the check adds to it). (The launcher closing into its button rippled for a few hours, ADR-084; removed by ADR-085.) The sink and rise: the icon hit sinks 0.14 × the icon size, the others rise 0.34 × the icon size × exp(-0.45 × distance in slots), each one 0.16 × `longDuration` after the one nearer, for 1.0 × `longDuration`. Nothing exists or runs between waves.
- **Alternatives:** a wave that only rises (the hit icon is the one that should react, so it sinks); a fixed delay in milliseconds (it follows the animation speed instead); an animation in each icon (see ADR-082).
- **Consequences:** the landing time follows the animation speed and the length of the minimise animation as KWin has it set (ADR-084); with no minimise effect the wave starts at once. The closing launcher does not ripple (ADR-085).

## ADR-084: The dock reads the length of KWin's minimise animation

- **Status:** Accepted, 2026-12-21: the owner asked for it, provided it causes no trouble on other distributions.
- **Context:** the landing ripple and the icon drop are timed to the moment a minimised window lands. Plasma's animation speed already scales them, but the animation's own length is a setting of the KWin effect (Magic Lamp: "Animation duration", default 250 ms), which the dock did not know.
- **Decision:** `DockApp::minimizeAnimationMs()` reads `kwinrc` (read only, re-read on each call, only when a minimise has to be timed): Magic Lamp enabled (`[Plugins] magiclampEnabled`) gives `[Effect-magiclamp] AnimationDuration` (0 or missing means its default, 250); otherwise 250 for Squash, which is on unless `squashEnabled=false`; 0 when neither is on. `Dock.lampMs()` multiplies it by `Kirigami.Units.longDuration / 200` (the speed). Both effects use it: the ripple through `startImpact`, the icon drop through the time it waits before falling.
- **Why it is safe elsewhere:** it only reads a file that may be missing, through KConfig; every missing file, group, key or unreadable value gives the default 250 (tried: no file, no group, `0`, text), so another distribution, an older KWin or a different desktop gets the old behaviour. It does not write, and it does not watch the file.
- **Alternatives:** measuring the animation (KWin does not tell clients); watching the file (a running watcher for a setting that changes rarely); a setting in PowerDock's own window.
- **Consequences:** another minimise effect than Magic Lamp or Squash (a third-party script) is not known and is taken as 250 ms. The effect's own speed is not otherwise known to the dock; the dock's check of "when it hears of the minimise" (about 25 ms) is a measured constant.

## ADR-085: Both minimise effects on by default, and the launcher does not ripple

- **Status:** Accepted, 2026-12-21.
- **Context:** the owner tried the landing ripple (ADR-083) and the icon drop (ADR-081) on their desktop after the changes of ADR-084 and said: "All looks good. these settings should be on by default", and "let's also get rid of the launcher ripple. no need for that."
- **Decision:** `RippleWhenMinimized` and `DropIconWhenMinimized` default to true. The launcher closing into its button no longer starts a wave: `onLauncherOpenChanged` in `Dock.qml` is removed; `startImpact(originX, landingMs)` stays, as the window's `impactCheck` is its only caller. The checkbox reads "The dock ripples when a window lands in it".
- **Alternatives:** keeping the launcher ripple only for the Super key or the button (not asked for); leaving the defaults off (the owner approved them).
- **Consequences:** a new install has both on; a `powerdockrc` that already has either key keeps its value. The effects need animations, so at instant speed (factor 0) nothing happens. The owner's own `powerdockrc` is unchanged by the build.

## ADR-086: An app's recent files in its right-click menu

- **Status:** Accepted, 2026-12-22 (feature 7 of the [review](proposals/feature-review-2026-12.md)). Off while it was being tried; **on by default** the same day, after the owner had it on their desktop ("turn it on by default").
- **Context:** Plasma keeps which files each app used, and its task manager lists them in an app's menu. PowerDock's menus did not. The owner asked for it, to see it before settling it, then asked for it in both launcher styles too.
- **Decision:** a **Recent Files** submenu with up to five files, in the dock's app menu (below the window list, above the app's own actions) and in the launcher's app menu (at the top). One setting, `RecentFilesInMenu` (Settings → Apps), covers both. A file opens with that app, not the default one. The history is read only when a menu is opened.
- **Alternatives:** the files listed directly in the menu under a "Recent Files" heading (built and shown side by side in the dock and both launchers; one hover less, but it pushes the launcher's Open, Add to Favorites and Pin entries down, and the owner chose the submenu); separate settings for dock and launcher; a "Forget" entry (not asked).
- **Consequences:** only what Plasma's history holds: an app that records none shows nothing, and so does a system with history off. Apps are matched by their desktop name, so one that records under another name is missed. The first menu with the query costs about 3 MB (the history database stays open), with no growth after that.

## ADR-087: The show and hide delays are settings

- **Status:** Accepted, 2026-12-22 (feature 15 of the [review](proposals/feature-review-2026-12.md)).
- **Context:** a hidden dock showed 120 ms after the pointer asked and hid 600 ms after it left, both fixed in `Dock.qml` (ADR-010).
- **Decision:** `ShowDelay` and `HideDelay`, two spin boxes under "Visibility" on the Dock page, disabled with "Always visible". The owner tried the first build on their desktop and chose new defaults: **40 ms** to show and **400 ms** to hide. The wait for a dock that returns because the window in its way has gone stays none ([ADR-080](#adr-080-the-dock-reads-a-minimise-at-once)).
- **Alternatives:** keeping 120 and 600 as the defaults; a single "speed" slider (hides what it does).
- **Consequences:** an install that never saved the keys gets the new defaults, so it shows and hides sooner than 0.3.0. A shorter show delay makes it likelier to bring the dock up by accident when working at the bottom edge; only the 2 px strip under the dock's own width reacts, which limits it.

## ADR-088: An app playing sound can be muted from its preview

- **Status:** Accepted, 2026-12-22 (feature 9 of the [review](proposals/feature-review-2026-12.md)). The owner tested it on their desktop ("this one is good").
- **Context:** muting one app meant opening the volume applet. The feature was proposed as a speaker on the icon of an app playing sound, click to mute. The owner saw that, then asked for the control in the preview, with the media controls, and after trying the result did not want the speaker on the icon.
- **Decision:**
  - In the preview card's media row, a mute button for the app: **at the right edge**, so play/pause stays in the middle; centred when the app has no player buttons. It follows `ShowMediaControls` (on by default), and is offered while the app plays, while it is muted, and next to a paused player's buttons.
  - **Nothing on the dock's icons**, and no setting of its own.
  - The streams come from Plasma's own volume module (`org.kde.plasma.private.volume`, package plasma-pa), loaded by a `Loader` from a file of its own, so the dock starts without the package. It is loaded only while a preview with media controls is open.
  - A stream belongs to an app if, in this order: the portal names it (Flatpak and others); the process is the app's, or a child of it with the same program name all the way up; or the program's or stream's name fits the app's id. Names that many programs share (`electron`, `python`, `java`, `wine`) are not used.
- **Alternatives:** a speaker on the icon (built at the top left and at the bottom right, behind a setting that was off; removed, never committed); the preview button as a fourth button beside previous, play and next (built and shown; play moved off centre); talking to PulseAudio from C++ (a second copy of what plasma-pa does); any child process counting as the app's (a terminal would be given the sound of what runs in it).
- **Consequences:** which app is making sound shows only in its preview. Without plasma-pa there is no button. The module is private to Plasma and may change with an upgrade. A stream that names neither a process nor a fitting name is not matched. About 1.2 to 1.4 MB of private memory once a preview has been opened.

## ADR-089: Recently used apps share the section after the pinned ones

- **Status:** Accepted, 2026-12-22 (feature 13 of the [review](proposals/feature-review-2026-12.md)). The owner chose the layout from screenshots ("go with the macOS way, one shared section") and asked for a switch. **Off by default.**
- **Context:** an app that isn't pinned left the dock when it closed.
- **Decision:**
  - With `ShowRecentApps` (Settings → Apps → "Recently used apps"), up to **three** closed, unpinned apps stay after the running ones, in the same section, the latest first, with no dot. A click opens one; its right-click menu has its recent files and actions, Open, Keep in Dock and Remove from Recent Apps.
  - The dock keeps the list itself (`RecentApps` in `powerdockrc`, up to ten, one for all docks), and only while the setting is on. Switching it off in the settings window empties the list.
  - Left out: apps hidden from menus, and the dock's own settings window.
  - A dock that shows only its desktop's or screen's apps (or with several activities) keeps a second, unfiltered list of windows while the setting is on, so that an app open elsewhere isn't called closed.
- **Alternatives:** the closed apps behind a line of their own (built and shown with many apps; the owner chose one section, as macOS does); Plasma's history of used apps (it records what the dock can't see, but nothing with history off); counting running apps among the three (not done: the three are closed apps).
- **Consequences:** an app that was open before the setting was switched on is listed once it closes. These icons can't be dragged yet, so they are pinned from the menu, and files dropped on them do nothing. Super+1 to 9 count the task icons only. About 0.7 MB of private memory with three recent apps.

## ADR-090: The dock can stand on the left or right edge

- **Status:** Accepted 2026-12-22 (feature 16 of the [review](proposals/feature-review-2026-12.md)): the owner asked for the commit after installing it. The default is the bottom.
- **Context:** the dock was made for the bottom edge ([ADR-018](#adr-018-bottom-edge-only-in-v1)).
- **Decision:**
  - A setting, `ScreenEdge` (Settings → Dock → "Screen edge": Bottom, Left, Right), one for all screens.
  - The layout maths is unchanged. It runs *along* the dock; the position of everything is that plus a distance *across* it from the screen edge. `DockTile.qml` holds this for the four kinds of icon (app, recent app, launcher button, Trash).
  - On a side edge the surface is anchored to that edge, top and bottom. A surface's edge is not changed while it lives: the docks are made anew.
  - What pointed up points away from the edge: zoom, bounce, ripple, labels, menus, the preview card, dragging off. Dots sit between the icon and the edge.
  - The preview card beside a dock stacks the windows one under the other, as Plasma's task manager does on a side panel. This also keeps the surface narrow.
  - The launcher opens beside the dock: the compact panel near its button, the full screen grid clear of the dock.
- **Alternatives:** rotating the whole dock (icons and text would turn); changing the anchors of a live surface (more states to get wrong for a setting that is rarely changed); the card's windows side by side (needs a surface as wide as the screen, many times the buffer memory).
- **Consequences:** a side edge is shorter than the bottom, so its icons shrink sooner ([ADR-092](#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons)). A surface cannot ask where it is: where KWin fits a side dock between panels above and below, the dodge rectangle and the compact launcher's place can be off by up to half their height. A side edge shared by two screens lets the pointer pass through.

## ADR-091: The dock shares its edge with Plasma's panels

- **Status:** Built 2026-12-22 at the owner's request ("check how do panels behave with each other … and make the dock behave the same way"). Checked in the test desktop with real `plasmashell` panels, then installed on the owner's desktop; they asked for the commit.
- **Context:** the dock reserved its own space like any other surface, so KWin stacked it and Plasma's panels and windows lost the height of both ([BUG-089](BUGS.md#bug-089-the-dock-and-plasmas-panels-stack-and-windows-lose-the-height-of-both)). Plasma does it differently (6.8.4, `ShellCorona::shouldPanelReserveSpace`, `PanelView::updateExclusiveZone`): on each edge only the **thickest** always-visible panel reserves space; every other one, and every hiding or dodging one, takes exclusive zone -1, which puts it at the screen edge whatever else reserves there. Panels on one edge may overlap; Plasma does nothing about it.
- **Decision** (`panelspace.{h,cpp}`, one per dock):
  - While a panel reserves on the dock's edge, the dock's surface takes -1.
  - A dock thicker than the panel reserves the difference with an invisible one-pixel surface on the bottom layer, which KWin places after the panels. Windows stop above the thicker of the two, not their sum. A thinner dock reserves nothing.
  - **A panel in the middle of the edge** (full width, or centred: the free length around the middle is less than the dock needs with its smallest icons) is the exception to copying Plasma. The dock stands just inside it, by a margin, and the strip reserves the whole dock. Otherwise one of the two would cover the other.
  - With no reserving panel on the edge, everything is as before.
  - What a panel holds is found by asking `plasmashell` (`evaluateScript`: location, hiding, height, length, alignment, offset) and by measuring: a second one-pixel surface stretched across the screen gets the length that reserving surfaces leave free. The smaller of the two answers counts, which covers "windows go below", that Plasma's script calls always visible.
  - Asked only when something may have changed: the free length, `plasmashell` appearing, its settings files being saved, or the dock's own length. Nothing runs at rest.
- **Alternatives:** overlap a full-width panel as Plasma's panels would (the dock or the taskbar is buried); reserve nothing and stay at the edge always (windows would cover a dock thicker than the panel); read `plasmashellrc` alone (saved late, and not the panel's actual length); `StrutManager.availableScreenRect` over D-Bus (includes dodging panels, which reserve nothing); KWin scripting (runs code in the compositor).
- **Consequences:** `plasmashell` is asked to run a small script at those moments. With widgets locked by an administrator it refuses, and the dock behaves as before. Other bars (not Plasma's) are stacked with, as before. A panel only re-aligned is noticed when Plasma next saves or an app opens or closes. Desktop icons still don't keep clear of the dock, as before. The strips are layer surfaces with their own scope, `powerdock-space`, so that effects (Magic Lamp) don't take them for panels.

## ADR-092: A dock too long for its edge shrinks its icons

- **Status:** Built 2026-12-22, with [ADR-091](#adr-091-the-dock-shares-its-edge-with-plasmas-panels) ("incase of overflow").
- **Context:** a dock with more icons than its edge holds ran off the screen, or would lie over the panels beside it ([BUG-092](BUGS.md#bug-092-a-dock-with-more-icons-than-its-edge-holds-is-not-fitted)).
- **Decision:**
  - Icons take the set size, or the largest smaller one at which the zoomed dock fits the room: between the panels beside it, else the whole edge. Not below 24 px.
  - Between panels they shrink to no less than two thirds of the set size; beyond that the dock moves inside them and uses the whole edge.
  - The size eases over `longDuration`, as the icon that caused it grows in; a jump left one frame with a narrower dock and the old blur behind it ([BUG-093](BUGS.md#bug-093-a-full-dock-snaps-smaller-before-the-new-icon-grows)).
  - The surface and the reserved space stay at the set size, as a panel keeps its thickness: windows don't resize when an app opens.
- **Alternatives:** scrolling (hides apps); a second row (another layout everywhere); an overflow menu.
- **Consequences:** with shrunk icons there is a few pixels more space between a maximised window and the dock.

## ADR-093: Each screen can have its own icon size and visibility

- **Status:** Accepted: built 2026-12-22 (feature 17 of the [review](proposals/feature-review-2026-12.md)) and approved by the owner the same day. Nothing changes until a screen is given its own.
- **Context:** every setting applied to all screens; only the choice of which screens have a dock was per screen.
- **Decision:**
  - Two settings can differ: icon size and visibility. Each is "Default" (the setting for all) until chosen.
  - Settings → Dock, under each screen in "Show the dock on:". Hidden with one screen, where there is nothing to tell apart.
  - Stored as lists of `CONNECTOR=value` (`ScreenIconSizes`, `ScreenHideModes`), read and written by `ScreenValues.js`. A screen that is unplugged keeps its entry.
  - The size is chosen from a list (24 to 128 px), not a slider.
  - A launcher opened by the keyboard keeps clear of the largest dock, since KWin picks its screen.
- **Alternatives:** a "Settings for: screen" selector over the whole window (most settings would have nothing per screen); KConfig groups per screen (more machinery for two values); zoom, edge and the rest per screen too (not asked for; the edge would need the launcher and settings to follow).
- **Consequences:** the two controls add four rows per screen on a page that already scrolls.

## ADR-094: A seek bar in the preview card

- **Status:** Accepted: the look was approved from a mock-up (option A, with times), and the owner tried the built one on 2026-12-22.
- **Context:** the owner missed a seek bar in the media controls and remembered Plasma's panel having one. In Plasma 6.8.4 the Media Player widget has one; the task manager's hover preview does not. [ADR-077](#adr-077-music-controls-in-the-window-preview) had left a progress bar out as more to build for little gain.
- **Decision:**
  - A row between the thumbnails and the buttons: elapsed time, Plasma's slider, total time. A bar without times was shown as well.
  - Part of the music controls (`ShowMediaControls`), with no setting of its own.
  - Only for a player that says `CanSeek` and gives a length under a week (live streams give none or an enormous one).
  - A click or a drag jumps when released: `SetPosition` with the track's id, or `Seek` by the difference for a player that names no track.
  - MPRIS players don't announce their position, so it is asked every 500 ms while the card is up and the player plays, on a change of track or state, and 300 ms after a jump.
  - The row is a file of its own (`SeekBar.qml`), loaded while a card shows such a player.
  - The card stays open while the bar is held, even with the pointer outside it.
  - The mouse wheel does nothing on it ([BUG-095](BUGS.md#bug-095-scrolling-the-settings-window-changes-settings)'s lesson).
- **Alternatives:** the bar without times; estimating the position from the last answer and the clock instead of asking (wrong after jumps in players that don't send `Seeked`).
- **Consequences:** the card is one row taller for such players, and the dock window reserves that row whenever the music controls are on. About 2 MB more memory once such a card has been shown.

## ADR-095: File-copy progress comes from Plasma's job server

- **Status:** Accepted 2026-12-22 (feature 18 of the [review](proposals/feature-review-2026-12.md)): it already worked. The owner first asked to drop the number (macOS shows none), then to keep it if Plasma's panel has it, which it does.
- **Context:** the review proposed asking `org.kde.kuiserver` for running jobs through `registerService`, after a trial. In Plasma 6.8.4 that method is defunct and answers with an error. But Plasma's job server (in `plasmashell`) rebroadcasts each app's job progress as the Unity `LauncherEntry` signal, for its own task bar, and the dock has listened to that signal since 0.1 ([ADR-013](#adr-013-badges-from-unity-launcherentry-only)).
- **Decision:** a copy shows the progress bar on the app's icon, and a badge with the number of the app's running jobs (their progress averaged), as Plasma's task bar does. The job server's messages are kept apart from what the app says about itself, so its own badge count comes back when the jobs end ([BUG-097](BUGS.md#bug-097-a-file-job-replaced-and-then-cleared-an-apps-own-badge)).
- **Alternatives:** becoming the job server, or listening in on the calls to it (the first takes it from Plasma, the second needs a bus monitor).
- **Consequences:** it needs `plasmashell`. It covers whatever reports a job under its own name (Dolphin, Ark, browser downloads through Plasma's integration), not only file copies.

## ADR-096: "All apps" can be a list or a box per category

- **Status:** Accepted 2026-12-22 (feature 20 of the [review](proposals/feature-review-2026-12.md)): the owner chose options A and C from mock-ups, "with the ability to switch". The owner installed the built one and approved it for commit on 2026-12-23.
- **Context:** "All apps" was one alphabetical list (compact) or paged grid (full screen), about 90 apps on the owner's computer. Three mock-ups were shown: A, a row of categories over the list; B, a heading per category in the list; C, the category boxes of Windows 11's start menu, which the owner asked to see.
- **Decision:**
  - Two views, `AllAppsView`: `AppList` (A, the default) and `CategoryBoxes` (C). B was not chosen.
  - A "View" button in both launchers opens a two-item menu. It was also a row in Settings until 2026-12-23, when the owner had it removed: the button sits on what it changes.
  - **Categories** are the top level of KDE's start menu (`KServiceGroup`), so the user's own menu edits show. A category with fewer than three apps, and apps with none, go to "Other", which is last.
  - **A box** holds up to four apps; with more, three and the rest small, which opens the category. A large icon starts its app at once; its name is in a tooltip.
  - **Order in a box:** most used first, then by name, from KDE's activity history. So that the launcher's own launches count, `AppLauncher.launch` reports them to that history, as Plasma's launchers do.
  - **An opened category** is a popup window of its own, built like a folder of favorites ([ADR-059](#adr-059-how-a-folder-closes)), so it has the style's blur.
- **Alternatives:** the XDG `Categories` line of each app (lighter to read, but ignores the menu as the user arranged it); counting launches in PowerDock's own file (a second history, empty at first).
- **Consequences:**
  - Starting an app from the launcher now adds to KDE's history of used apps (KDE's setting for that history applies).
  - About 5 MB more private memory after the launcher has been used in list view, and about 10 MB in category view ([TEST-RESULTS](TEST-RESULTS.md)). Nothing at rest.
  - PowerDock reads the history when the category view is shown, not while it is closed.

## ADR-097: Full-screen pages turn by dragging and at their side edges

- **Status:** Accepted 2026-12-23, from the owner's request ("just like in macos"). The owner installed it and approved it for commit on 2026-12-23.
- **Context:** the full-screen grid's pages turned by the wheel, the dots and the arrow keys. The right arrow at the right-hand edge of a page went to the next line of the same page.
- **Decision:**
  - A drag anywhere on the launcher turns the pages. They follow the pointer; a tenth of the width turns one page, a quick flick needs less, and the first and last page give a little and spring back. A drag that starts on an app does not start it.
  - On release the pages finish at Plasma's animation speed, so at instant speed they jump.
  - Left and right from the edge of a page go to the page beside it, on the same row (the last row, if that page has fewer). At the first and last page they stop. With one page only, they run on to the next line as before.
  - Up and down are unchanged.
- **How:** Qt's flickable `ListView` does the following; only its glide after release is replaced (`settleOn`), because it takes the same time at every speed. A custom drag handler was not needed.
- **Consequences:** there is nothing to drag but the pages, as apps cannot be reordered there. If that is ever added, a drag on an app will have to move the app.

## ADR-098: The launcher goes whole after 20 seconds, and loads on demand

- **Status:** Accepted, 2026-12-23, from the owner's request for a heavy optimisation without loss of quality or function. Amends [ADR-063](#adr-063-the-launcher-is-built-on-demand-and-taken-down-when-idle).
- **Context:** the empty window was kept five minutes to spare the next opening a hitch. Measured again, that saved 0 to 30 ms in the compact style, made the full-screen one slower (its pages were laid out twice: 163 to 186 ms against 104 ms with a new window) and held about 60 MB of graphics memory.
- **Decision:**
  - 20 s after it closes the launcher's window is destroyed. One timer, no half-released state.
  - The code of the launcher, the settings window and the preview card is loaded when wanted, not with the dock. The launcher's is loaded in the background 4 s after start, so the first opening does not wait for it.
  - Inside the launcher only what is shown is made. The compact panel used to build the hidden list of all apps, about 70% of its 1,900 objects.
  - The application list is kept: it is a few dozen kilobytes and takes 4 ms to read.
- **Not chosen:**
  - Keeping the window but releasing its graphics: as slow as a new window, with more code.
  - Loading the launcher's code only at the first click: 4 MB less, but that opening was 0.1 to 0.15 s slower.
  - A smaller texture sheet per window (`QSG_ATLAS_WIDTH`): 12 to 26 MB less while the launcher is open, but Qt takes it only from the environment, which every app started from the dock would inherit.
  - Keeping Qt from loading every image codec when an icon theme's SVG holds a picture (59 libraries): 1.8 MB, and there is no setting for it.
- **Consequences:** a missing package that only the launcher, settings or preview needs no longer keeps the dock from starting; it is reported when that part is asked for.

## ADR-099: One pointer report a frame

- **Status:** Accepted, 2026-12-23 (BUG-107).
- **Decision:** PowerDock's windows pass on at most one pointer move per frame, the latest, as the frame is made ([ARCHITECTURE.md §7](ARCHITECTURE.md#7-pointer-input-and-hover)).
- **Why:** every move lays the dock out anew, and only the last before a frame is ever seen. Qt joins moves on X11 but not on Wayland.
- **Not chosen:** joining them in `Dock.qml` alone (the launcher's and the popups' hovering profit too); asking for a frame with every move (the still launcher would then redraw while the pointer crosses it).
- **Consequences:** the place a frame is drawn for is as fresh as before. Where nothing is being drawn, a move that follows another at once can wait half a frame.

## ADR-100: Current documents and records are kept apart

- **Status:** Accepted, 2026-12-23, from the owner's request to update and optimise all the documents.
- **Context:** `TESTING.md` had grown to 75 KB of dated results. What is still untested was spread over some forty "Not tried" notes, many of them out of date, and the checklist on top had not followed the features since 0.2. `ARCHITECTURE.md` mixed how things are with how they had been.
- **Decision:**
  - Documents that describe the present (`README`, `INSTALL`, `CONFIGURATION`, `ARCHITECTURE`, `MAINTAINING`, `DEVELOPMENT`, `TESTING`, `ROADMAP`) hold only what is true now, and each thing is said in one of them.
  - Records (`DECISIONS`, `BUGS`, `TEST-RESULTS`, `DEVLOG`) only grow. They start with an index or are found by heading, and are not for reading through.
  - `TESTING.md` is one table of what has been seen working and what still needs a try. The dated results moved to the new `TEST-RESULTS.md`, unshortened.
- **Not chosen:** cutting the records down (the owner asked for detail, [ADR-062](#adr-062-a-short-guide-for-maintenance-read-first)); a file per decision or bug (over two hundred files, and every link in them changes).
- **Consequences:** a test result is written in two places: the record, and one cell of the table.

## ADR-101: Settings that are shorter and can be searched

- **Status:** Accepted, 2026-12-23: the owner chose design A of [two mock-ups](proposals/settings-overhaul/README.md) and asked for the ripple and the icon drop to stay separate. The owner then saw the built window and said they were happy with its look. Replaces ADR-074.
- **Context:** the owner found the options too wordy and had "a lot of difficulty finding things". With one screen there were 33 rows on four pages, animations and the dock's contents each on two of them, and no search.
- **Decision:**
  - Pages: **General** (on, start at login, version, reset), **Dock** (position, hiding, contents), **Look** (size, zoom, effects), **Apps**, **Launcher**, and **Screens** only with two or more.
  - A search field over the sidebar. It also knows other words for a setting ("autohide", "thumbnails") and shows the settings themselves, ready to change, under the page they are on.
  - Every setting is one `SettingRow` in a `SettingsGroup`, written once. A page and a search only decide which rows are seen, so a setting cannot be missing from the search.
  - What belongs together is one row: launcher button, recent apps and Trash; the two bounces; ripple and icon drop; the two delays. The zoom's switch and size are one slider with "Off" at its left end.
  - A row without effect is left out of its page (the delays when the dock never hides) and greyed in a search.
  - No key in `powerdockrc` changed.
- **Not chosen:** B, one overview whose groups open in place (an open one pushes the others away and scrolls); an "About" page for the version and updates (nobody looks there, so an update would go unseen); one checkbox for ripple and icon drop; cards from `kirigami-addons` (a new package on every distribution).
- **Consequences:** a new setting is a `SettingRow` with its `words`. Zoom switched off and on again starts from the slider's new place, not from the size it had.

## ADR-102: Updating without ever being left without a dock

- **Status:** Accepted, 2026-12-23: an update was run on the owner's PC and they asked for the commit. The owner asked for "the best way for us to update without causing any problems", with a Check for Updates button on the General page. Takes the place of the update check on the branch `update-check`, which ran the installer as a child of the dock (BUG-112) and could not go back.
- **Context:** updating meant running the README's curl command again. `install.sh` wrote over the installed files and killed every `powerdock` by name; a new version that did not start left no dock.
- **Decision:**
  - **One path.** The safety is in the install scripts, so the button, the application menu and the curl command all have it.
  - **Build first.** The installed PowerDock is not touched until the new one has been built and `--version` has run.
  - **Keep the old one.** `data/update/swap.sh` copies the installed files aside, installs, stops the dock that owns PowerDock's name on this session's bus, and starts the new one. It must own that name, from the installed file, with the same process 8 s later; otherwise the files are renamed back and the old dock starts.
  - **By hand too.** The version before stays in `~/.local/share/powerdock/previous`; General offers **Go Back**, which swaps and watches the same way, so a version before that no longer starts is not kept either.
  - **Apart from the dock.** `update.sh` runs in a systemd unit of its own (a session of its own without systemd).
  - **When the program cannot start** (a Plasma upgrade, say), right-click PowerDock in the application menu → **Update or Repair**.
  - **Asking.** One request to GitHub's "latest release" for each press of the button, and once a day by itself ([ADR-103](#adr-103-looking-for-a-new-version-once-a-day)). Nothing is downloaded or built until Update is pressed.
  - The update is the release's own `get.sh`, from git, so it knows that release's packages. It builds on half the processors at low priority.
  - A copy from a package manager is told to update there.
- **Not chosen:** prebuilt downloads (they break with another Plasma, ADR-071); Flatpak or AppImage (INSTALL.md); signed releases (trust is the GitHub account, as with the curl command).
- **Consequences:** an update's state (`running`, `done`, `back`, `rolledback`, `failed`) is written to `~/.local/state/powerdock/`, which the settings window reads when it opens or gets the focus, so an update run from the application menu shows there too. `Qt6::Network` is linked. A dock that stays up but draws nothing would pass the check; Go Back is for that. The health check needs `dbus-send`; without it the new version is taken as good. `POWERDOCK_REPO` and `POWERDOCK_UPDATE_API` point it elsewhere for tests.

## ADR-103: Looking for a new version once a day

- **Status:** Accepted, 2026-12-23. The owner, asked whether PowerDock should check by itself: "yes, it should check by itself". ADR-102 had left it to them.
- **Decision:**
  - On by default, with **Check for updates automatically** on General to switch it off.
  - A minute after the dock starts, then whenever a day has passed since the last look (an hourly timer compares the clock, since a timer does not count time asleep).
  - Silent unless there is something newer: then the notice at the foot of the settings' sidebar, and one desktop notification for that version. Clicking it opens the settings.
  - Offline or refused, it says nothing and tries again within the hour.
  - Only for a copy the updater can replace (in `~/.local`). A packaged copy is the package manager's to watch, and a build run from its folder asks nothing.
  - It never installs by itself.
- **Not chosen:** installing by itself (a dock that restarts unasked); looking only when the settings open (nobody would hear of a new version); off by default.
- **Consequences:** one request a day to GitHub, which sees the computer's address. `Updater` is made in `main` and handed to QML, so the notice is there however the window is opened. Every request is made by `powerdock --latest-release`, a process that exits once answered: made inside the dock, one request left about 6 MB behind.
