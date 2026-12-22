# Configuration

PowerDock stores its settings in `~/.config/powerdockrc` (KConfig INI format), generated from `src/powerdocksettings.kcfg`. Every setting marked "UI" can be changed in the settings window, which applies changes immediately. Values outside the allowed range are clamped.

Editing the file by hand: quit PowerDock first, because it doesn't watch the file.

## [General]

| Key | Type | Default | Range | UI | Meaning |
|---|---|---|---|---|---|
| `DockEnabled` | bool | true | | ✅ | Off: no dock, the Super key goes back, and PowerDock quits when the settings close |
| `Launchers` | string list | file manager, browser, Konsole, System Settings (or imported from Plasma on first run) | | by dragging or menus | Pinned apps, in order, as launcher URLs (`applications:x.desktop`, `preferred://browser`, …) |
| `IconSize` | int | 48 | 24–128 | ✅ | Resting icon size in pixels. Smaller while the dock would not fit its edge ([ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons)) |
| `IconSpacing` | double | 12 | 0–100 | ✅ | Space between two icons, in percent of the icon size. The settings window shows it in pixels |
| `ScreenEdge` | enum | `BottomEdge` | `BottomEdge`, `LeftEdge`, `RightEdge` | ✅ | The side of the screen the dock stands on, on every screen. Settings → Dock → "Screen edge" ([ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)) |
| `FloatingGap` | int | 6 | 0–64 | ✅ | Space between the dock and the screen edge |
| `HideMode` | enum | `DodgeWindows` | `AlwaysVisible`, `AutoHide`, `DodgeWindows`, `DodgeActiveWindow` | ✅ | When the dock gets out of the way |
| `ShowDelay` | int | **40** | 0 to 1000 | ✅ | Milliseconds the pointer rests at the screen edge before a hidden dock shows. Settings → Dock → "Show after" ([ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)) |
| `HideDelay` | int | **400** | 0 to 3000 | ✅ | Milliseconds before the dock hides, after the pointer leaves it or a window gets in the way. "Hide after". A dock coming back because the window in its way has gone never waits |
| `ShowTrash` | bool | true | | ✅ | Trash item at the end |
| `CurrentDesktopOnly` | bool | false | | ✅ | Only show windows of the current virtual desktop |
| `MinimizeOnClick` | bool | true | | ✅ | Clicking the active app minimises it |
| `AppsOnSuperNumber` | bool | **true** | | ✅ | Super+1 to Super+9 open the first nine apps of the dock (the same as a click). Takes those keys from Plasma's "Activate Task Manager Entry" actions while on ([ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)) |
| `RippleWhenMinimized` | bool | **true** | | ✅ | A window landing in the dock (minimise) makes the icon hit sink and a ripple run along the other icons; also when the dock comes back for it. On since 0.3.0 (approved by the owner); needs animations ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)) |
| `DropIconWhenMinimized` | bool | **true** | | ✅ | With the dock out of sight and staying so, the app's icon drops below the screen edge at the end of the minimise animation. On since 0.3.0 (approved by the owner); needs animations ([ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden)) |
| `ShowRecentApps` | bool | **false** | | ✅ | Up to three closed, unpinned apps stay after the running ones. Settings → Apps → "Recently used apps" ([ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones)) |
| `RecentApps` | string list | empty | | | The dock's own record for it: launcher addresses, the latest first, at most ten. Written only while `ShowRecentApps` is on; switching that off in the settings window empties it |
| `RecentFilesInMenu` | bool | **true** | | ✅ | An app's right-click menu (dock and launcher) has a "Recent Files" submenu with up to five files it used last, from Plasma's history. Settings → Apps → "Right-click menu". Nothing is listed for an app that records no history, or with history off in System Settings ([ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)) |

## [Displays]

| Key | Type | Default | UI | Meaning |
|---|---|---|---|---|
| `HiddenScreens` | string list | empty | ✅ | Screens without a dock, by connector name (`HDMI-A-1`). The main screen ignores this and always has one |
| `ScreenIconSizes` | string list | empty | ✅ | Icon size on a screen that has its own, as `CONNECTOR=pixels`, e.g. `DP-1=64`. Settings → Dock, under the screen (shown with two screens or more). ([ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility)) |
| `ScreenHideModes` | string list | empty | ✅ | Visibility on a screen that has its own, as `CONNECTOR=` a `HideMode` name, e.g. `DP-1=AutoHide` |
| `ScreenAppsOnly` | bool | false | ✅ | Each dock shows only the apps with windows on its screen; pinned apps stay |

## [Magnification]

| Key | Type | Default | Range | UI | Meaning |
|---|---|---|---|---|---|
| `Magnification` | bool | true | | ✅ | Zoom icons under the pointer |
| `MaxZoom` | double | 1.8 | 1.0–3.0 (UI: 1.2–3.0) | ✅ | Scale of the icon under the pointer |
| `ZoomRange` | double | 2.5 | 1.0–6.0 | ✅ | How far zoom spreads, in icon slots |

## [Launcher]

| Key | Type | Default | UI | Meaning |
|---|---|---|---|---|
| `LauncherStyle` | enum | `CompactPanel` | ✅ | `CompactPanel` or `FullScreen` |
| `AllAppsView` | enum | `AppList` | ✅ | How "All apps" looks, in both styles: `AppList` (every app, under a row of categories to narrow it) or `CategoryBoxes` (a box per category). Set with the "View" button over the apps; it has no row in the settings window. [ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category) |
| `SessionButtons` | enum | `ProfileAndPower` | ✅ | `Buttons` (four icon buttons) or `ProfileAndPower` (your name opens the account settings; one Power button opens a menu with Sleep, Restart, Shut Down, Lock Screen, Log Out). [ADR-068](DECISIONS.md#adr-068-session-buttons-a-profile-button-footer-shortcuts-and-one-power-menu) |
| `FooterShortcuts` | string list | `settings` | ✅ | With `ProfileAndPower`: icons beside the Power button, in this order of the choices: `documents`, `downloads`, `pictures`, `music`, `videos`, `home`, `settings` |
| `FavoriteLayout` | string (JSON) | empty | by dragging | Order and folders of the favorites. Which apps are favorites is KDE's list, not stored here. Kept by Reset to Defaults |
| `ShowLauncher` | bool | true | ✅ | App launcher button in the dock |
| `LauncherOnSuperKey` | bool | true | ✅ | The Super key opens the launcher |
| `LauncherIcon` | string | empty (app grid) | ✅ | The button's icon: a theme icon name or an image path |

`[SuperKey]` holds `PreviousAction` and `PreviousKeys`, the earlier owner of the key, so it can be given back. Don't edit it.

`[AppKeys]` in `powerdockrc` does the same for Super+1 to 9 (`PreviousAction1`…`9` and `PreviousKeys1`…`9`). Don't edit it.

## [Previews]

| Key | Type | Default | Range | UI | Meaning |
|---|---|---|---|---|---|
| `ShowPreviews` | bool | true | | ✅ | Live window thumbnails on hover |
| `ShowMediaControls` | bool | **true** | | ✅ | Previous, play/pause and next in the preview card of an app that has an MPRIS player, a seek bar with times for a player that can seek ([ADR-094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card)), and a mute button for an app that plays sound (with plasma-pa; [ADR-088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview)). On by default, approved by the owner ([ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview)) |
| `PreviewDelay` | int | 400 | 0–2000 ms | ✅ | How long to rest on an app before its windows show |

## [Indicators]

| Key | Type | Default | UI | Meaning |
|---|---|---|---|---|
| `ShowIndicators` | bool | true | ✅ | One dot per window under running apps (at most 3) |
| `BounceOnLaunch` | bool | true | ✅ | Bounce while an app is opening |
| `BounceOnAttention` | bool | true | ✅ | Bounce (and briefly reveal the dock) when an app wants attention |

## Command line

| Option | Effect |
|---|---|
| `--settings` | Open the settings, also when PowerDock is turned off (the application-menu entry uses this) |
| `--launcher` | Open or close the app launcher |
| `--preview <name>` | Show an app's window preview |
| `--cleanup` | Give back the Super key and remove the login entry, before uninstalling |

## Settings stored elsewhere

- **Start at login:** `~/.config/autostart/io.github.haseeb3011.powerdock.desktop`, created by the settings checkbox.
- **Animation speed, theme, icons, colours:** System Settings. PowerDock follows them.

## Not configurable yet

Dock edge (bottom only), different settings per screen, and zoom-on-drag.
