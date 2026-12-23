# Configuration

Settings are in `~/.config/powerdockrc` (KConfig INI format), described by `src/powerdocksettings.kcfg`. Nearly all of them are in the settings window (right-click the dock → **Dock Settings…**), which applies and saves each change at once; the tables name the page and the label. The search field there finds a setting by its name or by other words for it.

To edit the file by hand, quit PowerDock first, because it doesn't watch the file. Values outside the allowed range are clamped. **Reset…** on the General page resets everything except the pinned apps, the arrangement of the favorites and the on/off switch.

## [General]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `DockEnabled` | true | | General: Show PowerDock | Off: no dock, the Super key goes back, and PowerDock quits when the settings close |
| `CheckForUpdates` | true | | General: Check for updates automatically (only for a copy in `~/.local`) | Once a day, ask GitHub for the newest release and say so once per version ([ADR-103](DECISIONS.md#adr-103-looking-for-a-new-version-once-a-day)) |
| `Launchers` | file manager, browser, Konsole, System Settings; or your Plasma task manager's pins on the first start | list of launcher URLs (`applications:x.desktop`, `preferred://browser`) | drag, or **Keep in Dock** | The pinned apps, in order |
| `ScreenEdge` | `BottomEdge` | `BottomEdge`, `LeftEdge`, `RightEdge` | Dock: Screen edge | The side of the screen, on every screen ([ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)) |
| `HideMode` | `DodgeWindows` | `AlwaysVisible`, `AutoHide`, `DodgeWindows`, `DodgeActiveWindow` | Dock: Hide the dock (Never; Until the pointer is at the edge; When a window covers it; When the active window covers it) | When the dock gets out of the way |
| `ShowDelay` | 40 | 0–1000 ms | Dock: Hiding delay, Show | How long the pointer rests at the screen edge before a hidden dock shows ([ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)) |
| `HideDelay` | 400 | 0–3000 ms | Dock: Hiding delay, Hide | How long the dock waits before hiding. It never waits to come back when the window in its way has gone |
| `AppsOnSuperNumber` | true | | Apps: Super+1 to 9 open the first nine apps | Super+1 to 9 do what a click on the first nine apps does. Takes those keys from Plasma while on ([ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)) |
| `RippleWhenMinimized` | true | | Look: Minimizing a window, Ripple | The icon a window lands in sinks, and a ripple runs along the others ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)). Needs animations |
| `DropIconWhenMinimized` | true | | Look: Minimizing a window, Icon drop while hidden | When the dock stays hidden, the app's icon drops off the screen edge instead ([ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden)). Needs animations |
| `IconSize` | 48 | 24–128 px | Look: Icon size | Size at rest. Smaller while the dock would not fit its edge ([ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons)) |
| `IconSpacing` | 12 | 0–100 % of the icon size | Look: Space between icons (in pixels) | Space between two icons |
| `FloatingGap` | 6 | 0–64 px | Look: Space to the screen edge | Space between the dock and the screen edge |
| `CurrentDesktopOnly` | false | | Apps: Only apps on the current desktop | Show only windows of the current virtual desktop |
| `ShowRecentApps` | false | | Dock: Show in the dock, Recent apps | Up to three closed, unpinned apps stay after the running ones ([ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones)) |
| `RecentApps` | empty | list of launcher URLs | | The dock's own record for that, the latest first, at most ten. Kept only while it is on |
| `ShowTrash` | true | | Dock: Show in the dock, Trash | Trash at the end of the dock |
| `MinimizeOnClick` | true | | Apps: Click the active app to minimize it | It is minimised |
| `RecentFilesInMenu` | true | | Apps: Recent files in right-click menus | A "Recent Files" submenu with up to five files the app used last, from Plasma's history, in the dock and the launcher ([ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)). Empty history, no submenu |

## [Magnification]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `Magnification` | true | | Look: Zoom under the pointer; Off at the left end | Enlarge icons under the pointer |
| `MaxZoom` | 1.8 | 1.0–3.0 (1.1–3.0 in the window) | Look: Zoom under the pointer | Scale of the icon under the pointer |
| `ZoomRange` | 2.5 | 1.0–6.0 icons | Look: Neighbors that grow too | How far the zoom reaches |

## [Displays]

On the Screens page, which is there only with two screens or more. Screens are known by their connector name (`HDMI-A-1`).

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `HiddenScreens` | empty | list of connectors | under the screen: Show a dock here | Screens without a dock. The main screen always has one |
| `ScreenIconSizes` | empty | `CONNECTOR=pixels`, e.g. `DP-1=64` | under the screen: Icon size | A screen's own icon size ([ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility)) |
| `ScreenHideModes` | empty | `CONNECTOR=` a `HideMode`, e.g. `DP-1=AutoHide` | under the screen: Hide the dock | A screen's own visibility |
| `ScreenAppsOnly` | false | | All screens: Each dock shows only the apps on its screen | Pinned apps stay on every dock |

## [Indicators]

| Key | Default | In the settings | Meaning |
|---|---|---|---|
| `ShowIndicators` | true | Look: Dots for open windows | At most three dots |
| `BounceOnLaunch` | true | Look: Bounce, Opening an app | |
| `BounceOnAttention` | true | Look: Bounce, Needing attention | Also shows a hidden dock for a moment |

## [Previews]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `ShowPreviews` | true | | Apps: Show when pointing at an app | Live window pictures on hover |
| `PreviewDelay` | 400 | 0–2000 ms | Apps: Wait before showing | How long to rest on an app first |
| `ShowMediaControls` | true | | Apps: Music and sound controls | Previous, play/pause and next; a seek bar if the player can seek; a mute button for an app that plays sound (needs plasma-pa). [ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview), [088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview), [094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card) |

## [Launcher]

| Key | Default | Values | In the settings | Meaning |
|---|---|---|---|---|
| `LauncherStyle` | `CompactPanel` | `CompactPanel`, `FullScreen` | Launcher: Style | |
| `LauncherOnSuperKey` | true | | Launcher: Open with the Super key | The Super key opens the launcher |
| `ShowLauncher` | true | | Dock: Show in the dock, Launcher button | The launcher's button in the dock |
| `LauncherIcon` | empty (app grid) | a theme icon's name or an image path | Launcher: Button icon | |
| `SessionButtons` | `ProfileAndPower` | `ProfileAndPower`, `Buttons` | Launcher: Power buttons (One menu, Four buttons) | Your name and one Power menu, or four buttons ([ADR-068](DECISIONS.md#adr-068-session-buttons-a-profile-button-footer-shortcuts-and-one-power-menu)) |
| `FooterShortcuts` | `settings` | list of `documents`, `downloads`, `pictures`, `music`, `videos`, `home`, `settings` | Launcher: Shortcuts | Icons beside the Power button, with `ProfileAndPower` |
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
| `--latest-release` | Print the tag of the newest release on GitHub and leave; the updater runs this |

## Kept elsewhere

- **Start at login** (General page): `~/.config/autostart/io.github.haseeb3011.powerdock.desktop`.
- **When it last looked for an update**, what it found and what it has told of: `~/.local/state/powerdock/check.ini`.
- **How the last update went:** `update` and `update.log` beside it.
- **The version before an update,** for Go Back: `~/.local/share/powerdock/previous/`. The downloaded source: `~/.cache/powerdock/source/`.
- **Animation speed, theme, icons, colours:** System Settings. PowerDock follows them.
- **Can't be set:** a different edge or zoom per screen, and the top edge.
