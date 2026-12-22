# What PowerDock could add next

The one list of ideas. **Undecided is not rejected.** The numbers never change; to decide, name them.

- **Made:** 2026-12-21, at v0.2.6, from a read through the code and records, a comparison with Plasma's own task manager and the macOS dock, and read-only checks of a running Plasma 6.8.4.
- **Sizes:** S small, M medium, L large.
- **When one is approved:** follow [MAINTAINING.md](../MAINTAINING.md), show what it looks like before switching it on ([ADR-028](../DECISIONS.md#adr-028-visual-changes-are-reviewed-before-they-are-switched-on)), and move it to the second table.

## Undecided

"Seen" was observed on the running system or in the code. "To check" is an assumption to test before building.

| # | What | Size | Seen | To check |
|---|---|---|---|---|
| 3 | Screen reader names and keyboard control: dock icons have no accessible names and can't be reached by keyboard | M | The only `Accessible` use in the QML is in `SectionHeader.qml`; the dock surface takes no keyboard | How a layer-shell surface can take the keyboard for a moment only |
| 4 | Long-press for the menu on touch screens, where there is no right-click | S | No long-press or touch handler in the QML | A real touch screen |
| 5 | Unread counts for apps that only send notifications | M | Plasma's notification service has `org.kde.NotificationManager.RegisterWatcher`, the route [ADR-025](../DECISIONS.md#adr-025-no-notification-count-badges-for-now) was missing. `libnotificationmanager` exports `WatchedNotificationsModel` but installs no header for it, so speak the D-Bus protocol directly | What a watcher is sent, and when a notification counts as read (perhaps: when the app is activated). An internal interface: it may change with Plasma. Plasma's `badgesInTaskManager` setting to respect. Memory and idle CPU: it listens all the time |
| 6 | Folders on the dock: drop one on it, click to see its files | L | `handleDrop` ignores a folder dropped on an empty part of the dock. `FolderPopup.qml` exists for the launcher | List files with KIO. Plasma's own `FolderModel` is in a private module; avoid it |
| 10 | More window actions in the menu: maximise, keep above, move to another desktop | S | `requestToggleMaximized`, `requestToggleKeepAbove`, `requestVirtualDesktops` and others are in the library in use; go in `dockmenus.cpp` | |
| 11 | Show All Windows of an app | S | KWin has `org.kde.KWin.Effect.WindowView1.activate` (a list of windows). Offered once before and not taken up ([ADR-027](../DECISIONS.md#adr-027-window-previews-and-multi-window-indicator)) | That it accepts the window ids we have; hide the entry when the effect is off |
| 12 | Scroll on an icon to switch between its windows | S | No wheel handler on the dock; `requestActivate` is enough | Touchpads send many small steps: one switch per notch |
| 19 | Minimised windows as their own small tiles | M | | |
| 22 | Translations | M | Every text is translatable and has a text domain; no `po/` folder, nothing installs catalogues | |
| 23 | Automatic build checks on GitHub | S | No `.github/` folder. `scripts/test-distros.sh` could be reused | Pushing workflow files needs a GitHub permission the sign-in lacks ([ADR-038](../DECISIONS.md#adr-038-support-older-plasma-and-check-it-in-a-container)) |
| 25 | Check for updates in the settings window, with an Update button that runs the installer | M | Built on the local branch `update-check`, not in `main`; put off by the owner on 2026-12-21: "for later if we want it or not". Its decision record needs a new number | Which: as built; a check, with a button that opens the update in a terminal; a check only; or drop it |

**Suggested order:** 10, 11 and 12 together (small, used daily, no background work); then 5 and 6 (the biggest difference).

## Approved and built

| # | What | Outcome |
|---|---|---|
| 1 | Super+1 to 9 open the first nine apps | 0.3.0, on by default ([ADR-078](../DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)) |
| 2 | Restart after a crash | 0.3.0 ([ADR-079](../DECISIONS.md#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop)) |
| 7 | Recent files in an app's menu | Next release: a submenu, on by default ([ADR-086](../DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu)) |
| 8 | Music controls in the preview | 0.3.0, on by default ([ADR-077](../DECISIONS.md#adr-077-music-controls-in-the-window-preview)); a seek bar in the next release ([ADR-094](../DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card)) |
| 9 | Mute an app playing sound | Next release: a button in the preview; a speaker on the icon was tried and not wanted ([ADR-088](../DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview)) |
| 13 | Recent apps after the pinned ones | Next release: one section with the running apps, off by default ([ADR-089](../DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones)) |
| 14 | Smoother drag | 0.3.0 ([ADR-076](../DECISIONS.md#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off)) |
| 15 | Show and hide delays | Next release, 40 and 400 ms ([ADR-087](../DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings)) |
| 16 | The dock on the left or right edge | Next release ([ADR-090](../DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)) |
| 17 | A size and hide mode per screen | Next release ([ADR-093](../DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility)) |
| 18 | File-copy progress on the file manager's icon | Already worked; nothing to build ([ADR-095](../DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server)) |
| 20 | Categories in "All apps" | Next release: a list or category boxes ([ADR-096](../DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category)) |
| 21 | Its own app icon | 0.3.0 ([ADR-075](../DECISIONS.md#adr-075-powerdocks-own-icon), [the four options](app-icon/README.md)) |
| 24 | A tidier settings window | 0.3.0 ([ADR-074](../DECISIONS.md#adr-074-the-settings-window-in-four-pages), [the three designs](settings-window/README.md)) |

## Suggested to leave out

- **Plasma widgets inside the dock:** they need Plasma's own shell; it would mean rebuilding a panel.
- **Custom skins, 3D shelves, glow:** against [ADR-052](../DECISIONS.md#adr-052-no-effects-outside-plasmas-theming-system).
- **A System Settings module:** much work to repeat the settings window.
