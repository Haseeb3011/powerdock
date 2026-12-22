# Proposal: what PowerDock could add next

- **Status:** 1, 2, 8, 14, 21 and 24 were approved on 2026-12-21 and released in 0.3.0. 7, 9, 13, 15, 16, 17, 18 and 20 were approved on 2026-12-22; 7, 9, 13, 15, 16 and 17 are built, and 18 already worked. The rest are **undecided, not rejected**. What an approved item looks like is shown to the owner before it is switched on.
- **Date:** 2026-12-21, at v0.2.6.
- **How it was made:** a read through the code and records, a comparison with Plasma's own task manager and the macOS dock, and read-only checks of a running Plasma 6.8.4 for what each idea would need.

Sizes: S small, M medium, L large. To decide, name the numbers; they stay fixed. Fill in the Decision column, then follow [MAINTAINING.md](../MAINTAINING.md) for each.

## 1. Gaps in what exists

| # | What | Why | Size | Decision |
|---|---|---|---|---|
| 1 | Super+1…9 opens the first nine apps | Plasma keeps these keys for its own task manager. Without one in a panel they probably do nothing | S | Approved; built, on by default ([ADR-078](../DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)) |
| 2 | Restart after a crash | After a crash the dock stays gone until started by hand | S | Approved; built ([ADR-079](../DECISIONS.md#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop)) |
| 3 | Screen reader names and keyboard control | Dock icons have no accessible names and can't be reached by keyboard | M | |
| 4 | Long-press for the menu on touch screens | There is no touch equivalent of right-click | S | |

## 2. Worth adding

| # | What | Size | Decision |
|---|---|---|---|
| 5 | Unread counts for apps that only send notifications | M | |
| 6 | Folders on the dock: drop one on it, click to see its files | L | |
| 7 | Recent files in an app's right-click menu | S | Approved 2026-12-22; built as a submenu, on by default ([ADR-086](../DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)) |
| 8 | Music controls in the hover preview | M | Approved; built, on by default ([ADR-077](../DECISIONS.md#adr-077-music-controls-in-the-window-preview)) |
| 9 | Speaker icon on apps playing sound, click to mute | M | Approved 2026-12-22; built as a mute button in previews; the speaker on the icon was tried and not wanted ([ADR-088](../DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview)) |
| 10 | More window actions in the menu: maximise, keep above, move to another desktop | S | |
| 11 | Show All Windows of an app | S | |
| 12 | Scroll on an icon to switch between its windows | S | |

## 3. Nice to have

| # | What | Size | Decision |
|---|---|---|---|
| 13 | Recent apps section after the pinned ones | M | Approved 2026-12-22; built, one section with the running apps, off by default ([ADR-089](../DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones)) |
| 14 | Smoother drag: the icon settles into place; the gap closes while dragging off | S | Approved; built ([ADR-076](../DECISIONS.md#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off)) |
| 15 | Settings for the show and hide delays | S | Approved 2026-12-22; built, 40 ms and 400 ms by default ([ADR-087](../DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)) |
| 16 | Dock on the left or right edge | L | Approved 2026-12-22; built ([ADR-090](../DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)) |
| 17 | Different size or hide mode per screen | M | Approved 2026-12-22; built, and approved as built ([ADR-093](../DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility)) |
| 18 | File-copy progress on the file manager's icon | M, trial first | Approved 2026-12-22; already worked, nothing to build ([ADR-095](../DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server)) |
| 19 | Minimised windows as their own small tiles | M | |
| 20 | Categories in "All apps" | M | Built 2026-12-22: a list or category boxes ([ADR-096](../DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category)); approved and committed 2026-12-23; not released |

## 4. For other people using it

| # | What | Size | Decision |
|---|---|---|---|
| 21 | Its own app icon | S | Approved |
| 22 | Translations | M | |
| 23 | Automatic build checks on GitHub | S | |

**Added by the owner on 2026-12-21:**

| # | What | Size | Decision |
|---|---|---|---|
| 24 | A tidier settings window: shorter and better arranged, still native to Plasma | M | Approved; design A chosen and built ([ADR-074](../DECISIONS.md#adr-074-the-settings-window-in-four-pages)) |
| 25 | Check for updates in the settings window, with an Update button that runs the installer | M | Built on the local branch `update-check` (not in `main`); the owner put it off on 2026-12-21: "for later if we want it or not". Options: keep as built; check plus a button that opens the update in a terminal; check only; drop it |

## 5. Suggested order

1. 1, 2, 7, 10, 11, 12: small, used daily, almost no background work.
2. 5 and 6: the biggest difference.
3. 8 and 9 together.

Items 5, 8 and 9 listen for changes while the dock runs: measure memory and idle CPU (`nest mem`, `nest cpu`) before they are approved. Show anything visible to the owner first ([ADR-028](../DECISIONS.md#adr-028-visual-changes-are-reviewed-before-they-are-switched-on)).

## 6. Suggested to leave out

- **Plasma widgets inside the dock:** they need Plasma's own shell; it would mean rebuilding a panel.
- **Custom skins, 3D shelves, glow:** against [ADR-052](../DECISIONS.md#adr-052-no-effects-outside-plasmas-theming-system).
- **A System Settings module:** much work to repeat the settings window.

## 7. What was found for each

"Seen" was observed on the running system or in the code. "To check" is an assumption to test before building.

| # | Seen | To check |
|---|---|---|
| 1 | `kglobalshortcutsrc` gives Meta+1…9 to `plasmashell` ("activate task manager entry N"); no task manager in the development PC's panels | The keys were not pressed. Take them over and give them back like the Super key ([ADR-030](../DECISIONS.md#adr-030-kdock-takes-over-the-super-key)), only when no Plasma task manager uses them |
| 2 | `main.cpp` calls `KCrash::initialize()` and sets no auto-restart flag | That `KCrash::AutoRestart` works with the single-instance service, and does not loop on a crash at start |
| 3 | The only `Accessible` use in the QML is in `SectionHeader.qml`; the dock surface takes no keyboard | How a layer-shell surface can take the keyboard for a moment only |
| 4 | No long-press or touch handler in the QML | A real touch screen |
| 5 | Plasma's notification service has `org.kde.NotificationManager.RegisterWatcher`, the route [ADR-025](../DECISIONS.md#adr-025-no-notification-count-badges-for-now) was missing. `libnotificationmanager` exports `WatchedNotificationsModel` but installs no header for it, so speak the D-Bus protocol directly | What a watcher is sent, and when a notification counts as read (perhaps: clear when the app is activated). Internal interface: it may change with Plasma. Plasma has a `badgesInTaskManager` setting to respect |
| 6 | `handleDrop` ignores a folder dropped on an empty part of the dock. `FolderPopup.qml` exists for the launcher | List files with KIO. Plasma's own `FolderModel` is in a private module; avoid it |
| 7 | `recentfiles.cpp` already queries PlasmaActivities Stats, for any app | The same query limited to one app's id |
| 8 | `org.kde.plasma.private.mpris` has `Mpris2Model` with `desktopEntry` and `instancePid` | Private module, may change; plain MPRIS over D-Bus is the alternative |
| 9 | `org.kde.plasma.private.volume` offers streams with `muted`, `corked` and `client` | Matching streams to apps (Plasma has had bugs here); private module |
| 10 | `requestToggleMaximized`, `requestToggleKeepAbove`, `requestVirtualDesktops` and others are in the library in use; go in `dockmenus.cpp` | |
| 11 | KWin has `org.kde.KWin.Effect.WindowView1.activate` (a list of windows). Offered once before and not taken up ([ADR-027](../DECISIONS.md#adr-027-window-previews-and-multi-window-indicator)) | That it accepts the window ids we have; hide the entry when the effect is off |
| 12 | No wheel handler on the dock; `requestActivate` is enough | Touchpads send many small steps: one switch per notch |
| 13 | | Which list to use, and how it sits beside running apps |
| 14 | The icon jumps into its slot on release; the gap closes only then | |
| 15 | Fixed at 600 ms and 120 ms | |
| 16 | The surface is anchored to the bottom edge ([ADR-018](../DECISIONS.md#adr-018-bottom-edge-only-in-v1)) | Zoom, labels, previews, menus and Magic Lamp all assume the bottom |
| 17 | Settings are global apart from which screens have a dock | |
| 18 | `org.kde.kuiserver` has `registerService`, which might hand over running jobs | Whether it does; the least certain item here |
| 19, 20 | | |
| 21 | Four options in [app-icon](app-icon/README.md); A chosen. Built: [ADR-075](../DECISIONS.md#adr-075-powerdocks-own-icon) | Generic symbol only, no brand logo |
| 22 | 126 translatable strings and a text domain; no `po/` folder, nothing installs catalogues | |
| 23 | No `.github/` folder. `scripts/test-distros.sh` could be reused | |
| 24 | One long page with seven groups and over 25 controls (`SettingsWindow.qml`) | How to divide it: pages in a sidebar as in System Settings, or fewer controls on one page |
