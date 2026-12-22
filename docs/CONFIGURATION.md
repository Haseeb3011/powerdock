# Configuration

Settings are in `~/.config/powerdockrc` (KConfig INI format), described by `src/powerdocksettings.kcfg`. Nearly all of them are in the settings window (right-click the dock → **Dock Settings…**), which applies and saves each change at once; the tables name the page and the label.

To edit the file by hand, quit PowerDock first, because it doesn't watch the file. Values outside the allowed range are clamped. **Defaults** in the settings window resets everything except the pinned apps, the arrangement of the favorites and the on/off switch.

## [General]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `DockEnabled` | true | | Dock: PowerDock | Off: no dock, the Super key goes back, and PowerDock quits when the settings close |
| `Launchers` | file manager, browser, Konsole, System Settings; or your Plasma task manager's pins on the first start | list of launcher URLs (`applications:x.desktop`, `preferred://browser`) | drag, or **Keep in Dock** | The pinned apps, in order |
| `ScreenEdge` | `BottomEdge` | `BottomEdge`, `LeftEdge`, `RightEdge` | Dock: Screen edge | The side of the screen, on every screen ([ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)) |
| `HideMode` | `DodgeWindows` | `AlwaysVisible`, `AutoHide`, `DodgeWindows`, `DodgeActiveWindow` | Dock: Visibility | When the dock gets out of the way |
| `ShowDelay` | 40 | 0–1000 ms | Dock: Show after | How long the pointer rests at the screen edge before a hidden dock shows ([ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)) |
| `HideDelay` | 400 | 0–3000 ms | Dock: Hide after | How long the dock waits before hiding. It never waits to come back when the window in its way has gone |
| `AppsOnSuperNumber` | true | | Dock: Keyboard | Super+1 to 9 do what a click on the first nine apps does. Takes those keys from Plasma while on ([ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)) |
| `RippleWhenMinimized` | true | | Dock: Minimising | The icon a window lands in sinks, and a ripple runs along the others ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)). Needs animations |
| `DropIconWhenMinimized` | true | | Dock: Minimising | When the dock stays hidden, the app's icon drops off the screen edge instead ([ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden)). Needs animations |
| `IconSize` | 48 | 24–128 px | Size and Zoom: Icon size | Size at rest. Smaller while the dock would not fit its edge ([ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons)) |
| `IconSpacing` | 12 | 0–100 % of the icon size | Size and Zoom: Spacing (in pixels) | Space between two icons |
| `FloatingGap` | 6 | 0–64 px | Size and Zoom: Distance from edge | Space between the dock and the screen edge |
| `CurrentDesktopOnly` | false | | Apps: Only apps on the current desktop | Show only windows of the current virtual desktop |
| `ShowRecentApps` | false | | Apps: Recently used apps | Up to three closed, unpinned apps stay after the running ones ([ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones)) |
| `RecentApps` | empty | list of launcher URLs | | The dock's own record for that, the latest first, at most ten. Kept only while it is on |
| `ShowTrash` | true | | Apps: Trash | Trash at the end of the dock |
| `MinimizeOnClick` | true | | Apps: Clicking the active app | It is minimised |
| `RecentFilesInMenu` | true | | Apps: Right-click menu | A "Recent Files" submenu with up to five files the app used last, from Plasma's history, in the dock and the launcher ([ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)). Empty history, no submenu |

## [Magnification]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `Magnification` | true | | Size and Zoom: Zoom | Enlarge icons under the pointer |
| `MaxZoom` | 1.8 | 1.0–3.0 (1.2–3.0 in the window) | Size and Zoom: Largest size | Scale of the icon under the pointer |
| `ZoomRange` | 2.5 | 1.0–6.0 icons | Size and Zoom: Spread | How far the zoom reaches |

## [Displays]

On the Dock page. Screens are known by their connector name (`HDMI-A-1`). A screen's own size and visibility are offered only with two screens or more.

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `HiddenScreens` | empty | list of connectors | Show the dock on | Screens without a dock. The main screen always has one |
| `ScreenIconSizes` | empty | `CONNECTOR=pixels`, e.g. `DP-1=64` | under the screen: Icon size | A screen's own icon size ([ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility)) |
| `ScreenHideModes` | empty | `CONNECTOR=` a `HideMode`, e.g. `DP-1=AutoHide` | under the screen: Visibility | A screen's own visibility |
| `ScreenAppsOnly` | false | | Each dock shows only the apps on its screen | Pinned apps stay on every dock |

## [Indicators]

| Key | Default | In the settings | Meaning |
|---|---|---|---|
| `ShowIndicators` | true | Apps: A dot for each open window | At most three dots |
| `BounceOnLaunch` | true | Apps: Bounce, while an app opens | |
| `BounceOnAttention` | true | Apps: Bounce, when an app needs attention | Also shows a hidden dock for a moment |

## [Previews]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `ShowPreviews` | true | | Apps: Window previews | Live window pictures on hover |
| `PreviewDelay` | 400 | 0–2000 ms | Apps: After | How long to rest on an app first |
| `ShowMediaControls` | true | | Apps: Music controls in the previews of players | Previous, play/pause and next; a seek bar if the player can seek; a mute button for an app that plays sound (needs plasma-pa). [ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview), [088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview), [094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card) |

## [Launcher]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `LauncherStyle` | `CompactPanel` | `CompactPanel`, `FullScreen` | App Launcher: Style | |
| `LauncherOnSuperKey` | true | | App Launcher: Open with | The Super key opens the launcher |
| `ShowLauncher` | true | | App Launcher: Button | The launcher's button in the dock |
| `LauncherIcon` | empty (app grid) | a theme icon's name or an image path | App Launcher: Button icon | |
| `SessionButtons` | `ProfileAndPower` | `ProfileAndPower`, `Buttons` | App Launcher: Footer | Your name and one Power menu, or four buttons ([ADR-068](DECISIONS.md#adr-068-session-buttons-a-profile-button-footer-shortcuts-and-one-power-menu)) |
| `FooterShortcuts` | `settings` | list of `documents`, `downloads`, `pictures`, `music`, `videos`, `home`, `settings` | App Launcher: Shortcuts | Icons beside the Power button, with `ProfileAndPower` |
| `AllAppsView` | `AppList` | `AppList`, `CategoryBoxes` | the launcher's **View** button | "All apps" as a list, or a box per category ([ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category)) |
| `FavoriteLayout` | empty | JSON | drag in the launcher | Order and folders of the favorites. Which apps are favorites is KDE's own list |

## [SuperKey] and [AppKeys]

Who had the Super key and Super+1 to 9 before PowerDock took them, so that they can be given back. Don't edit these.

## Command line

| Option | Effect |
|---|---|
| none | Start the dock; if it is running, open the settings |
| `--settings` | Open the settings, also when PowerDock is turned off (the application menu's entry) |
| `--launcher` | Open or close the app launcher |
| `--preview <name>` | Show a running app's window preview |
| `--cleanup` | Give back the Super key and Super+1 to 9, and remove the login entry, before uninstalling |

## Kept elsewhere

- **Start when I log in** (Dock page): `~/.config/autostart/io.github.haseeb3011.powerdock.desktop`.
- **Animation speed, theme, icons, colours:** System Settings. PowerDock follows them.
- **Can't be set:** a different edge or zoom per screen, and the top edge.
