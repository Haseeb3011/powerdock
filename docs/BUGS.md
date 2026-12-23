# Bug log

Every bug found while building PowerDock, including ones caught in review before they ever ran: how it was **found**, its **symptom**, **cause**, **fix** and **status**. Entries are never deleted. Look a bug up in the table or with `grep`; the file is not for reading through.

Entries up to 2026-12-17 use the old name, **KDock** ([ADR-035](DECISIONS.md#adr-035-the-name-powerdock-and-the-app-id)).

## Still open, or not PowerDock's to fix

| # | What | Whose |
|---|---|---|
| [094](#bug-094-a-faint-blur-edge-while-a-full-dock-eases-smaller) | Two frames of faint blur past the ends of an overfull dock as it shrinks | PowerDock's; cosmetic |
| [111](#bug-111-each-opening-of-the-settings-keeps-about-half-a-megabyte) | Each opening of the settings window keeps about 0.5 MB | Not known |
| [085](#bug-085-gwenviews-window-is-shown-as-gwenview-importer) | Gwenview is shown as "Gwenview Importer" | Plasma's; fixed upstream, workaround in the README |
| [018](#bug-018-badges-sent-before-kdock-started-are-missing) | Badges sent before the dock started are missing | The badge protocol's |
| [088](#bug-088-opening-the-full-screen-launcher-logs-a-warning), [101](#bug-101-the-full-screen-grid-logs-a-warning-for-each-page) | A harmless log line for each page dot of the full-screen launcher | Plasma's |
| [Below](#known-limitations) | Two unlucky combinations of theme settings | The themes' |

## Index

**Statuses:** Open · Fixed · Workaround · Not a bug · Known limitation

| # | Summary | Status |
|---|---|---|
| [001](#bug-001-deprecated-layershellqt-screen-api) | Deprecated LayerShellQt screen API | Fixed |
| [002](#bug-002-generated-settings-header-not-found) | Generated settings header not found | Fixed |
| [003](#bug-003-unit-test-fails-with-no-output) | Unit test fails with no output | Fixed |
| [004](#bug-004-pragma-library-warning-from-cmake) | `.pragma library` warning from CMake | Fixed |
| [005](#bug-005-duplicate-signal-handler-in-dockitem) | Duplicate signal handler in DockItem | Fixed |
| [006](#bug-006-dock-silently-fails-to-start-readonly-property-with-a-behavior) | Dock silently fails to start | Fixed |
| [007](#bug-007-qt-messages-not-visible-in-the-terminal) | Qt messages not visible in the terminal | Workaround |
| [008](#bug-008-label-says-spotify-launcher) | Label says "Spotify (Launcher)" | Fixed |
| [009](#bug-009-moc-static-assertion-on-qquickitem) | moc static assertion on `QQuickItem*` | Fixed |
| [010](#bug-010-blur-region-wider-than-the-dock-square-corner) | Blur region wider than the dock | Fixed |
| [011](#bug-011-trash-jobs-parented-to-a-temporary-object) | Trash jobs parented to a temporary object | Fixed |
| [012](#bug-012-badges-sent-with-gdbus-vanish-immediately) | Badges sent with `gdbus` vanish immediately | Not a bug |
| [013](#bug-013-qtuniqueconnection-with-a-lambda) | `Qt::UniqueConnection` with a lambda | Fixed |
| [014](#bug-014-old-plasma-task-panel-overlaps-kdock) | Old Plasma task panel overlaps KDock | Fixed |
| [015](#bug-015-spread-label-rounds-25-to-3) | "Spread" label rounds 2.5 to 3 | Fixed |
| [016](#bug-016-settings-window-shows-a-generic-icon-in-the-dock) | Settings window shows a generic icon | Fixed |
| [017](#bug-017-deprecated-kconfigsync) | Deprecated `KConfig::sync()` | Fixed |
| [018](#bug-018-badges-sent-before-kdock-started-are-missing) | Badges sent before KDock started are missing | Known limitation |
| [019](#bug-019-error-no-such-remote-origin-during-builds) | "No such remote 'origin'" during builds | Fixed |
| [020](#bug-020-portal-warning-app-info-not-found) | Portal warning "App info not found" | Fixed |
| [021](#bug-021-second-kdock-exits-silently-during-restarts) | Second `kdock` exits silently during restarts | Workaround |
| [022](#bug-022-dock-settings-hard-to-reach) | Dock Settings hard to reach | Fixed |
| [023](#bug-023-login-entry-broken-by-a-space-in-the-path) | Login entry broken by a space in the path | Fixed |
| [024](#bug-024-no-sign-of-how-many-windows-an-app-has) | No sign of how many windows an app has | Fixed |
| [025](#bug-025-build-error-incomplete-qdbuspendingcall) | Build error: incomplete `QDBusPendingCall` | Fixed |
| [026](#bug-026-whole-screen-blurred-behind-the-launcher) | Whole screen blurred behind the launcher | Fixed |
| [027](#bug-027-deprecated-sync-in-the-super-key-code) | Deprecated `sync()` in the Super key code | Fixed |
| [028](#bug-028-launcher-button-showed-an-apple-logo) | Launcher button showed an Apple logo | Fixed |
| [029](#bug-029-the-app-identified-itself-as-a-kde-project) | The app identified itself as a KDE project | Fixed |
| [030](#bug-030-removing-powerdock-could-leave-the-super-key-dead) | Removing PowerDock could leave the Super key dead | Fixed |
| [031](#bug-031-v010-does-not-build-on-kde-frameworks-older-than-633) | v0.1.0 does not build on KDE Frameworks older than 6.33 | Fixed in v0.1.1 |
| [032](#bug-032-the-dock-exits-at-once-on-qt-68) | The dock exits at once on Qt 6.8 | Fixed in v0.1.1 |
| [033](#bug-033-a-docks-app-property-refers-to-itself) | A dock's `app` property refers to itself | Fixed |
| [034](#bug-034-every-dock-lands-on-the-first-screen) | Every dock lands on the first screen | Fixed |
| [035](#bug-035-a-dock-created-later-draws-running-pinned-apps-at-the-end) | A dock created later draws running pinned apps at the end | Fixed |
| [036](#bug-036-pinning-on-one-dock-shuffles-the-other) | Pinning on one dock shuffles the other | Fixed |
| [037](#bug-037-unpinned-apps-can-be-in-a-different-order-on-each-dock) | Unpinned apps can be in a different order on each dock | Fixed |
| [038](#bug-038-search-listed-shortcuts-above-the-app) | Search listed shortcuts above the app | Fixed |
| [039](#bug-039-the-full-screen-launcher-covers-the-dock) | The full-screen launcher covers the dock | Fixed |
| [040](#bug-040-a-resting-pointer-takes-the-search-selection) | A resting pointer takes the search selection | Fixed |
| [041](#bug-041-list-functions-named-move-hid-a-built-in-property) | List functions named `move` hid a built-in property | Fixed |
| [042](#bug-042-blur-ignored-a-scaled-item) | Blur ignored a scaled item | Fixed |
| [043](#bug-043-the-blur-behind-a-folder-cut-off-the-search-fields-edge) | The blur behind a folder cut off the search field's edge | Fixed |
| [044](#bug-044-the-launcher-did-not-load-with-plasma-63) | The launcher did not load with Plasma 6.3 | Fixed |
| [045](#bug-045-a-scrolling-folders-scroll-bar-crowded-the-last-column) | A scrolling folder's scroll bar crowded the last column | Fixed |
| [046](#bug-046-over-a-hundred-log-warnings-on-opening-the-full-screen) | Over a hundred log warnings on opening the full screen | Fixed |
| [047](#bug-047-turning-a-page-with-the-arrow-keys-let-a-resting-pointer-take-the-selection) | Turning a page with the arrow keys let a resting pointer take the selection | Fixed |
| [048](#bug-048-a-dark-line-across-the-name-label-over-the-dock) | A dark line across the name label over the dock | Fixed |
| [049](#bug-049-heading-lines-and-highlights-ran-across-the-scroll-bar) | Heading lines and highlights ran across the scroll bar | Fixed |
| [050](#bug-050-arrow-keys-lost-their-place-in-a-scrolling-folder-or-favorites) | Arrow keys lost their place in a scrolling folder or favorites | Fixed |
| [051](#bug-051-the-blur-ran-a-frame-ahead-of-the-zooming-dock) | Blur ran a frame ahead of the zooming dock | Fixed |
| [052](#bug-052-text-broke-up-while-the-launcher-grew-or-shrank) | Text broke up while the launcher scaled | Fixed |
| [053](#bug-053-a-closed-folder-left-a-blurred-patch-over-its-tile) | Blurred patch left after closing a folder | Fixed |
| [054](#bug-054-a-double-click-on-a-folder-or-a-quick-click-as-it-closed-started-an-app) | Double-click on a folder started an app | Fixed |
| [055](#bug-055-letters-typed-as-a-folder-closed-replaced-each-other) | Letters lost typing as a folder closed | Fixed |
| [056](#bug-056-the-window-preview-was-cut-off-on-closing-blinked-between-apps-and-wore-the-name-label) | Preview card: abrupt close, blink, label across it | Fixed |
| [057](#bug-057-enter-could-start-an-app-other-than-the-one-in-view) | Enter could start an app out of view | Fixed |
| [058](#bug-058-an-app-that-was-not-pinned-flew-in-from-the-end-of-the-dock) | An unpinned app flew in from the end of the dock | Fixed |
| [059](#bug-059-icons-and-the-dock-background-moved-at-different-speeds-as-apps-opened-and-closed) | Icons and background moved apart as apps opened and closed | Fixed |
| [060](#bug-060-a-pinned-apps-icon-vanished-and-grew-back-on-every-launch-and-quit) | Pinned icons vanished and regrew on launch and quit | Fixed |
| [061](#bug-061-the-dock-stayed-zoomed-while-an-icon-was-held-off-it) | Dock stayed zoomed while dragging an icon off | Fixed |
| [062](#bug-062-the-trash-stayed-empty-after-some-apps-deleted-files) | Trash stayed empty after some apps deleted files | Fixed |
| [063](#bug-063-the-blur-ran-one-frame-ahead-of-anything-moving) | Blur a frame ahead of moving things | Fixed |
| [064](#bug-064-a-closing-folders-icons-turned-grey) | Closing folder greyed its icons | Fixed |
| [065](#bug-065-instant-animation-speed-did-not-turn-the-docks-animations-off) | "Instant" animation speed still bounced | Fixed |
| [066](#bug-066-the-first-launcher-from-a-second-screens-button-opened-on-the-first-screen) | First launcher from the second screen opened on the first | Fixed |
| [067](#bug-067-unplugging-a-screen-left-its-launcher-open-but-invisible) | Unplugging left an invisible "open" launcher | Fixed |
| [068](#bug-068-a-hidden-dock-stayed-hidden-for-an-app-that-said-it-was-urgent) | Hidden dock ignored urgent apps | Fixed |
| [069](#bug-069-the-progress-bar-did-not-match-the-plasma-style) | Progress bar did not match the Plasma Style | Fixed |
| [070](#bug-070-using-the-launcher-or-settings-once-kept-up-to-70-mb-for-the-rest-of-the-session) | Launcher or settings kept up to 70 MB after one use | Fixed |
| [071](#bug-071-every-icon-woke-the-program-four-times-a-second-while-the-dock-was-hidden-or-zoomed) | Icons woke the program four times a second | Fixed |
| [072](#bug-072-the-magic-lamp-aimed-at-the-old-place-after-an-app-came-or-went) | Magic Lamp aimed at the old place | Fixed |
| [073](#bug-073-title-changes-and-repeated-badge-updates-kept-the-dock-busy) | Title changes and repeated badge updates kept the dock busy | Fixed |
| [074](#bug-074-the-app-list-read-itself-twice-on-a-fresh-service-cache) | The app list read itself twice on a fresh service cache | Fixed |
| [075](#bug-075-the-search-selection-grew-in-slowly) | The search selection grew in slowly | Fixed |
| [076](#bug-076-the-launcher-flickered-on-its-first-opening-after-a-pause) | The launcher was late on its first opening after a pause | Fixed |
| [077](#bug-077-the-whole-desktop-flashed-blurred-when-the-launcher-opened) | The whole desktop flashed blurred when the launcher opened | Fixed |
| [078](#bug-078-the-launcher-button-looked-smaller-than-the-apps) | The launcher button looked smaller than the apps | Fixed |
| [079](#bug-079-switching-the-dock-off-crashed-the-program) | Switching the dock off crashed the program | Fixed |
| [080](#bug-080-no-menu-on-a-search-result-and-then-the-wrong-one) | No menu on a search result, and then the wrong one | Fixed |
| [081](#bug-081-the-dock-could-not-be-clicked-while-the-compact-launcher-was-open) | The dock could not be clicked while the compact launcher was open | Fixed |
| [082](#bug-082-the-installer-only-worked-properly-on-arch) | The installer only worked properly on Arch | Fixed |
| [083](#bug-083-a-minimised-window-flew-into-an-empty-place-when-the-dock-was-hidden) | A minimised window flew into an empty place when the dock was hidden | Fixed (the dock comes back in time) |
| [084](#bug-084-the-speaker-on-an-icon-had-no-symbol-and-did-not-mute) | The speaker on an icon had no symbol and did not mute | Fixed (before commit) |
| [085](#bug-085-gwenviews-window-is-shown-as-gwenview-importer) | Gwenview's window is shown as "Gwenview Importer" | Open (Plasma's; fixed upstream) |
| [086](#bug-086-closing-the-last-running-app-blinked-its-new-recent-icon) | Closing the last running app blinked its new recent icon | Fixed (before commit) |
| [087](#bug-087-recent-apps-listed-things-that-were-not-closed) | Recent apps listed things that were not closed | Fixed (before commit) |
| [088](#bug-088-opening-the-full-screen-launcher-logs-a-warning) | Opening the full-screen launcher logs a warning | Not a bug (Plasma's page dots) |
| [089](#bug-089-the-dock-and-plasmas-panels-stack-and-windows-lose-the-height-of-both) | The dock and Plasma's panels stack, and windows lose the height of both | Fixed |
| [090](#bug-090-a-change-to-the-reserving-strip-is-not-sent-while-windows-cover-it) | A change to the reserving strip is not sent while windows cover it | Fixed |
| [091](#bug-091-a-panel-made-longer-goes-unnoticed) | A panel made longer goes unnoticed | Fixed |
| [092](#bug-092-a-dock-with-more-icons-than-its-edge-holds-is-not-fitted) | A dock with more icons than its edge holds is not fitted | Fixed |
| [093](#bug-093-a-full-dock-snaps-smaller-before-the-new-icon-grows) | A full dock snaps smaller before the new icon grows | Fixed |
| [094](#bug-094-a-faint-blur-edge-while-a-full-dock-eases-smaller) | A faint blur edge while a full dock eases smaller | Open |
| [095](#bug-095-scrolling-the-settings-window-changes-settings) | Scrolling the settings window changes settings | Fixed |
| [096](#bug-096-the-seek-bar-shows-another-time-than-the-player-after-a-jump) | The seek bar shows another time than the player after a jump | Fixed |
| [097](#bug-097-a-file-job-replaced-and-then-cleared-an-apps-own-badge) | A file job replaced and then cleared an app's own badge | Fixed |
| [098](#bug-098-opening-a-category-ended-the-dock) | Opening a category ended the dock | Fixed |
| [099](#bug-099-the-scroll-bar-covered-the-right-hand-category-boxes) | The scroll bar covered the right-hand category boxes | Fixed |
| [100](#bug-100-the-full-screen-grid-was-built-twice-on-opening) | The full-screen grid was built twice on opening | Fixed |
| [101](#bug-101-the-full-screen-grid-logs-a-warning-for-each-page) | The full-screen grid logs a warning for each page | Not a bug (Plasma's page dots) |
| [102](#bug-102-right-click-on-the-desktop-beside-the-compact-launcher-offered-dock-settings) | Right-click beside the compact launcher offered "Dock Settings…" | Fixed |
| [103](#bug-103-right-arrow-at-the-edge-of-a-full-screen-page-went-to-the-next-line) | Right arrow at a page's edge went to the next line | Fixed |
| [104](#bug-104-a-drag-beside-the-full-screen-grid-closed-the-launcher) | A drag beside the full-screen grid closed the launcher | Fixed |
| [105](#bug-105-after-a-drag-the-glide-ignored-the-animation-speed-and-a-tile-flashed) | After a drag: glide ignored the speed, a tile flashed | Fixed |
| [106](#bug-106-did-not-build-on-qt-68-after-the-seek-bar) | Did not build on Qt 6.8 after the seek bar | Fixed |
| [107](#bug-107-a-fast-mouse-made-the-zoom-cost-three-times-as-much) | A fast mouse made the zoom cost three times as much | Fixed |
| [108](#bug-108-graphics-memory-stayed-after-the-launcher-was-gone) | Graphics memory stayed after the launcher was gone | Fixed |
| [109](#bug-109-a-late-frame-the-first-time-the-pointer-entered) | A late frame the first time the pointer entered | Fixed |
| [110](#bug-110-scrolling-the-settings-window-changes-its-sliders) | Scrolling the settings window changes its sliders | Fixed |
| [111](#bug-111-each-opening-of-the-settings-keeps-about-half-a-megabyte) | Each opening of the settings keeps about half a megabyte | Open |
| [112](#bug-112-an-installer-run-by-the-dock-would-be-ended-with-it) | An installer run by the dock would be ended with it | Fixed before release |
| [113](#bug-113-apps-opened-after-an-update-inherit-the-installers-variables) | Apps opened after an update inherit the installer's variables | Fixed before release |
| [114](#bug-114-the-settings-window-shows-the-wrong-update-state) | The settings window shows the wrong update state | Fixed before release |
| [115](#bug-115-after-a-failed-update-three-buttons-squeeze-the-version-line) | After a failed update, three buttons squeeze the version line | Fixed before release |
| [116](#bug-116-update-or-repair-could-put-an-older-release-over-a-newer-copy) | Update or Repair could put an older release over a newer copy | Fixed before release |
| [117](#bug-117-uninstalling-leaves-the-icons-behind) | Uninstalling leaves the icons behind | Fixed |

---

## BUG-001: Deprecated LayerShellQt screen API

- **Found:** 2026-12-17, first build (compiler warning).
- **Symptom:** `‘setScreenConfiguration’ is deprecated: Since 6.6. Use wantsToBeOnActiveScreen and screen instead`.
- **Cause:** The code was written against the older LayerShellQt API.
- **Fix:** Use `setWantsToBeOnActiveScreen(false)` and let the `QWindow`'s screen decide (`src/dockwindow.cpp`).
- **Status:** Fixed.

## BUG-002: Generated settings header not found

- **Found:** 2026-12-17, build error.
- **Symptom:** `fatal error: docksettings.h: No such file or directory`.
- **Cause:** `kconfig_target_kcfg_file` names the generated files after the **`.kcfg` file** (`kdocksettings.h`), not after `CLASS_NAME` (`DockSettings`).
- **Fix:** `#include "kdocksettings.h"`.
- **Status:** Fixed.

## BUG-003: Unit test fails with no output

- **Found:** 2026-12-17, first `ctest` run.
- **Symptom:** The `magnifier` test failed, printing nothing, even with `--output-on-failure`.
- **Cause:** `/usr/bin/qmltestrunner` on this system belongs to **qt5-declarative**. The Qt 5 runner couldn't load the Qt 6 test (`Library import requires a version`), and its messages went to the journal (see [BUG-007](#bug-007-qt-messages-not-visible-in-the-terminal)). Running `/usr/lib/qt6/bin/qmltestrunner` passed all 10 tests.
- **Fix:** `tests/CMakeLists.txt` first looks for `qmltestrunner` in Qt 6's own bin directory (`QT6_INSTALL_PREFIX/QT6_INSTALL_BINS`), then falls back to `qmltestrunner6` or `qmltestrunner`.
- **Status:** Fixed.

## BUG-004: `.pragma library` warning from CMake

- **Found:** 2026-12-17, configure warning.
- **Symptom:** `qml/Magnifier.js is not an ECMAScript module and also doesn't contain '.pragma library'`.
- **Cause:** The licence comment came before `.pragma library`. Qt's CMake check only looks at the start of the file.
- **Fix:** Move `.pragma library` to line 1. Without the fix the library would have been re-evaluated in every QML document that imports the module.
- **Status:** Fixed.

## BUG-005: Duplicate signal handler in DockItem

- **Found:** 2026-12-17, during code review, before running.
- **Symptom (would have been):** QML load error, because `onIsRunningChanged` was assigned twice in `DockItem.qml` (once to stop the launch bounce, once to publish geometry).
- **Fix:** Merged into one handler.
- **Status:** Fixed.

## BUG-006: Dock silently fails to start (readonly property with a Behavior)

- **Found:** 2026-12-17, after adding drag and drop. `pgrep kdock` showed no process and the log file was empty.
- **Symptom:** KDock exited at start-up with nothing printed.
- **Cause:** `Dock.qml:495: Invalid property assignment: "size" is a read-only property`. The drag ghost declared `readonly property real size` and a `Behavior on size`, which isn't allowed. The error went to the journal ([BUG-007](#bug-007-qt-messages-not-visible-in-the-terminal)); it only showed up when run with `QT_FORCE_STDERR_LOGGING=1`.
- **Fix:** Made it a normal property.
- **Lesson:** Always run with `QT_FORCE_STDERR_LOGGING=1` (`run.sh` does), or check `journalctl --user -t kdock`.
- **Status:** Fixed.

## BUG-007: Qt messages not visible in the terminal

- **Found:** 2026-12-17.
- **Symptom:** QML errors and warnings, `console.log` output, and qmltestrunner results never appear in the terminal.
- **Cause:** On this system (a systemd session), Qt sends its log output to the journal when stderr isn't a terminal or when journald is detected.
- **Workaround:** `run.sh` exports `QT_FORCE_STDERR_LOGGING=1`. Otherwise read `journalctl --user -t kdock`. Earlier runs were checked in the journal: no warnings besides BUG-006 and BUG-020.
- **Status:** Workaround (environment behaviour, not a KDock bug).

## BUG-008: Label says "Spotify (Launcher)"

- **Found:** 2026-12-17, first screenshot with icons.
- **Symptom:** The hover label for a pinned app that isn't running read "Spotify (Launcher)".
- **Cause:** libtaskmanager's `display` role adds " (Launcher)" for launcher rows.
- **Fix:** Use the `AppName` role, falling back to `display`.
- **Status:** Fixed.

## BUG-009: moc static assertion on `QQuickItem*`

- **Found:** 2026-12-17, building the menus.
- **Symptom:** `static assertion failed: Pointer Meta Types must either point to fully-defined types or be declared with Q_DECLARE_OPAQUE_POINTER(T *)`.
- **Cause:** `dockmenus.h` forward-declared `QQuickItem` but used `QQuickItem*` in `Q_INVOKABLE` signatures. moc needs the full type for meta-type registration.
- **Fix:** `#include <QQuickItem>` in the header.
- **Status:** Fixed.

## BUG-010: Blur region wider than the dock, square corner

- **Found:** 2026-12-17, zooming into a screenshot of the dock's right edge.
- **Symptom:** A few pixels of darker, blurred, square-cornered area stuck out past the dock's rounded right corner. The left edge was fine.
- **Cause:** The blur region came from `KSvg.FrameSvgItem.mask()`. The item's internal `FrameSvg` isn't resized when the item is; it lags at an older size, here from when the dock was wider while zoomed.
- **First attempt (didn't help):** Send the region after the next render sync (`afterSynchronizing`), assuming the item resizes its frame while rendering. The artefact remained. That change was kept, because it still coalesces updates well.
- **Fix:** As Plasma's own `PanelView` does, keep our own `KSvg::FrameSvg` for each image path and prefix, `resizeFrame()` it to the item's exact size, and use its `mask()` ([ADR-019](DECISIONS.md#adr-019-blur-shape-from-our-own-framesvg)). Verified with a zoomed-in screenshot: clean rounded corner.
- **Status:** Fixed.

## BUG-011: Trash jobs parented to a temporary object

- **Found:** 2026-12-17, during code review, before running.
- **Symptom (would have been):** "Empty Trash…" from the menu does nothing, or crashes.
- **Cause:** The menu ran `Trash().emptyTrash()` on a temporary `Trash` object, and the KIO job was created with that temporary as its parent, so the job was destroyed immediately.
- **Fix:** KIO jobs are created without a parent (`nullptr`); KJobs delete themselves when finished.
- **Status:** Fixed.

## BUG-012: Badges sent with `gdbus` vanish immediately

- **Found:** 2026-12-17, testing badges.
- **Symptom:** After `gdbus emit … LauncherEntry.Update` the badge didn't appear, although a second emit seemed to work.
- **Cause:** By design, KDock drops an app's badges when the sender's D-Bus connection disappears. `gdbus emit` disconnects right after sending.
- **Resolution:** Not a bug. Test with `scripts/test-badges.py`, which stays connected. With it, a red "7" appeared on Spotify and a progress bar on Brave.
- **Status:** Not a bug.

## BUG-013: `Qt::UniqueConnection` with a lambda

- **Found:** 2026-12-17, during code review, before running.
- **Symptom (would have been):** Qt warning at runtime and duplicate connections. `Qt::UniqueConnection` only works with pointer-to-member slots.
- **Fix:** A private member slot, `handleScreenGeometryChanged()`.
- **Status:** Fixed.

## BUG-014: Old Plasma task panel overlaps KDock

- **Found:** 2026-12-17, screenshot.
- **Symptom:** The user's old bottom panel (Kickoff plus Icons-only Task Manager, containment 23, in a dodge-style visibility mode) appeared on top of KDock, and both docks were visible at once.
- **Cause:** Both live at the bottom edge. KDock is meant to replace that panel.
- **Fix:** Pending the user's decision ([ADR-021](DECISIONS.md#adr-021-leave-the-users-existing-panel-alone-until-they-decide)): back up the Plasma config, then remove or hide containment 23. Until then, set that panel to auto-hide while testing.
- **Update, 2026-12-17:** the user removed the old panel.
- **Status:** Fixed.

## BUG-015: "Spread" label rounds 2.5 to 3

- **Found:** 2026-12-17, settings window screenshot.
- **Symptom:** The default spread of 2.5 showed as "3 icons".
- **Cause:** `i18ncp` (plural form) formats its number argument as an integer.
- **Fix:** Format with one decimal place (`toLocaleString(Qt.locale(), "f", 1)`) in a non-plural string. It now reads "2.5 icons".
- **Status:** Fixed.

## BUG-016: Settings window shows a generic icon in the dock

- **Found:** 2026-12-17, screenshot with the settings window open.
- **Symptom:** The settings window appeared in the dock as a running app with a generic "desktop" icon.
- **Cause:** The window icon was `user-desktop`, and `org.kde.kdock.desktop` isn't installed yet, so Plasma can't match the window to an app entry.
- **Fix:** The window icon is now `latte-dock` (falling back to `user-desktop`). The `.desktop` file is installed by `cmake --install`; once installed, the window should be matched to KDock.
- **Verified:** after installing, the settings window shows the installed entry's `latte-dock` icon.
- **Status:** Fixed.

## BUG-017: Deprecated `KConfig::sync()`

- **Found:** 2026-12-17, compiler warning in `dockapp.cpp`.
- **Fix:** `syncNow()` (KF 6.33+).
- **Status:** Fixed.

## BUG-018: Badges sent before KDock started are missing

- **Found:** 2026-12-17. Plasma's panel showed "47" on WhatsApp; KDock showed nothing.
- **Cause:** (1) The Unity LauncherEntry protocol has no query method, so updates sent before KDock started are lost. (2) Plasma's own task manager also counts unread notifications, which KDock doesn't ([ADR-025](DECISIONS.md#adr-025-no-notification-count-badges-for-now)).
- **Status:** Known limitation. Badges appear after the app's next update.

## BUG-019: "error: No such remote 'origin'" during builds

- **Found:** 2026-12-17, printed during CMake configure and build.
- **Cause:** KDE's `KDECMakeSettings.cmake` (from extra-cmake-modules, line 334) runs `git remote get-url --all origin`. The repository had no remote yet. The related `fatal: no such branch: 'main'` appeared because there were no commits.
- **Impact:** None; the build succeeds.
- **Fix:** Adding the GitHub remote `origin`.
- **Status:** Fixed. A configure and build after adding the remote printed neither message.

## BUG-020: Portal warning "App info not found"

- **Found:** 2026-12-17, every start-up.
- **Symptom:** `qt.qpa.services: Failed to register with host portal … App info not found for 'org.kde.kdock'`.
- **Cause:** `QApplication::setDesktopFileName("org.kde.kdock")`, but the `.desktop` file isn't installed when running from the build tree.
- **Fix:** Install KDock (`cmake --install build`), which puts `org.kde.kdock.desktop` into the applications directory.
- **Verified:** the installed instance started with an empty journal.
- **Status:** Fixed.

## BUG-021: Second `kdock` exits silently during restarts

- **Found:** 2026-12-17.
- **Symptom:** After `pkill kdock`, a new `kdock` started immediately sometimes exits at once.
- **Cause:** `KDBusService(Unique)`: if the old instance still owns the D-Bus name, the new one hands over to it (which opens the settings window) and exits.
- **Workaround:** `run.sh` waits briefly after killing the old instance.
- **Status:** Workaround (expected behaviour of a single-instance app).

## BUG-022: Dock Settings hard to reach

- **Found:** 2026-12-17, while writing instructions for the user.
- **Symptom:** "Right-click the dock → Dock Settings" was practically impossible.
- **Cause:** The dock menu only opened on empty background, but the icons' click areas cover the whole row including the gaps. Only the separators and thin edges were left.
- **Fix:** "Dock Settings…" is now also the last entry of every app menu and the Trash menu.
- **Status:** Fixed (menu not yet clicked by hand).

## BUG-023: Login entry broken by a space in the path

- **Found:** 2026-12-17, reading `~/.config/autostart/org.kde.kdock.desktop` after the user had ticked "Start KDock when I log in".
- **Symptom (would have been):** KDock not starting at the next login.
- **Cause:** `DockApp::setStartAtLogin` wrote `Exec=/…/App Projects/KDock/build/bin/kdock` unquoted, so the path would be split at the space. It also pointed at the build folder.
- **Fix:** Quote and escape the path per the Desktop Entry Specification; `install.sh` rewrites the entry to the installed binary. Verified with systemd's generator: `ExecStart=:/home/<user>/.local/bin/kdock`.
- **Not yet verified:** an actual re-login.
- **Status:** Fixed.

## BUG-024: No sign of how many windows an app has

- **Found:** 2026-12-17, reported by the user.
- **Symptom:** An app with two windows looks the same as an app with one.
- **Cause:** Only a single running dot was built. The plan's "optionally one dot per window" was left out, and the v1 summary didn't say so.
- **Fix:** One dot per window, up to 3, from the model's `ChildCount` (the user's choice, [ADR-027](DECISIONS.md#adr-027-window-previews-and-multi-window-indicator)). Verified in a screenshot: two dots under VS Code with two windows.
- **Status:** Fixed.

## BUG-025: Build error: incomplete `QDBusPendingCall`

- **Found:** 2026-12-17, first build of the preview code.
- **Symptom:** `invalid use of incomplete type 'class QDBusPendingCall'` in `dockapp.cpp`.
- **Cause:** `asyncCall()` returns a `QDBusPendingCall`, whose header wasn't included.
- **Fix:** `#include <QDBusPendingCall>`.
- **Status:** Fixed.

## BUG-026: Whole screen blurred behind the launcher

- **Found:** 2026-12-17, first launcher screenshot.
- **Symptom:** Everything behind the launcher was blurred, not just the panel.
- **Cause:** A Wayland trace showed KDock sending a correct, card-shaped blur region. The blur came from the user's third-party **Better Blur DX** KWin effect (`BlurNonMatching=true`), which forces blur on whole windows.
- **Fix:** The launcher surface uses the `dock` window type ([ADR-031](DECISIONS.md#adr-031-the-launcher-surface-uses-the-dock-window-type)). Verified by screenshot. The user's effect settings were not changed.
- **Status:** Fixed.

## BUG-027: Deprecated `sync()` in the Super key code

- **Found:** 2026-12-17, compiler warnings.
- **Fix:** `KConfig::syncNow()`.
- **Status:** Fixed.

## BUG-028: Launcher button showed an Apple logo

- **Found:** 2026-12-17, reported by the user.
- **Cause:** `start-here-kde` is replaced by the icon theme's "start" logo, which here is an Apple. The logo was noted in the hand-over but not changed before showing it.
- **Fix:** A generic app grid ([ADR-032](DECISIONS.md#adr-032-a-generic-launcher-icon)). Verified by screenshot.
- **Status:** Fixed.

## BUG-029: The app identified itself as a KDE project

- **Symptom:** none visible; found while renaming, before any release. The app ID and QML module were `org.kde.kdock`, and `KAboutData`'s defaults gave a `kde.org` domain and KDE's bug-report address.
- **Cause:** KDE's conventions were copied into a project that isn't part of KDE.
- **Fix:** the ID and module are `io.github.haseeb3011.powerdock`; `main.cpp` sets the organisation domain, homepage and bug address to the project's own.
- **Status:** Fixed.

## BUG-030: Removing PowerDock could leave the Super key dead

- **Found:** 2026-12-17, when the user asked about uninstalling.
- **Symptom:** deleting PowerDock (by hand or with `pacman -R`) without first unticking **Open it with the Super key** would leave Meta assigned to the removed program.
- **Cause:** the key was only given back from inside the running app.
- **Fix:** `powerdock --cleanup` and `uninstall.sh` (ADR-036).
- **Status:** Fixed; checked against a stand-in shortcut service, not the real one.

## BUG-031: v0.1.0 does not build on KDE Frameworks older than 6.33

- **Found:** 2026-12-17, by a user building the package on another PC.
- **Symptom:** `class KConfig has no member named 'syncNow'`, and the build stops.
- **Cause:** fixing BUG-017 and BUG-027 moved to `syncNow()`, added in 6.33, while CMake allows 6.10. Every build and test had been on 6.33. Building on Plasma 6.3 showed three more calls that are too new: `setActivateOnShow`, `setWantsToBeOnActiveScreen`, and Plasma Style colour lookups (`NegativeBackgroundColor`, `ColorSet`).
- **Fix:** `savenow.h` picks `sync()` or `syncNow()`; CMake probes for the others and the code falls back. `scripts/test-old-kde.sh` builds on Debian 13 (ADR-038).
- **Status:** Fixed in v0.1.1.

## BUG-032: The dock exits at once on Qt 6.8

- **Found:** 2026-12-17, by starting the Debian 13 build.
- **Symptom:** `Dock.qml: "io.github.haseeb3011.powerdock" is ambiguous`, and the program quits.
- **Cause:** with the QML files in `qml/`, Qt's build adds a second module description for that folder, which Qt 6.8 counts as a duplicate. Qt 6.12 does not.
- **Fix:** `QT_RESOURCE_ALIAS` places the files at the module's root.
- **Status:** Fixed in v0.1.1.

## BUG-033: A dock's `app` property refers to itself

- **Found:** 2026-12-17, first run of the two-screen work.
- **Symptom:** binding-loop warnings and `Cannot read property 'launcherOpen' of null`.
- **Cause:** `app: app` in the dock delegate: the right side means the dock's own property, not the root's id.
- **Fix:** the root's id is `application`.
- **Status:** Fixed before release.

## BUG-034: Every dock lands on the first screen

- **Found:** 2026-12-17, two virtual screens: both docks stacked on the left one.
- **Cause:** `setScreen` worked until the window was created, when Qt picked the screen again from the window's position, still (0, 0).
- **Fix:** move the window onto the screen as well (`ShellWindow::setScreenName`).
- **Status:** Fixed before release; verified with two virtual screens.

## BUG-035: A dock created later draws running pinned apps at the end

- **Found:** 2026-12-17, after unplugging and replugging a virtual screen.
- **Cause:** the pin list was applied after the new dock's task model had already loaded the running windows. The saved order was intact.
- **Fix:** bind `launcherList` where the model is declared, so it is set first.
- **Status:** Fixed before release; verified.

## BUG-036: Pinning on one dock shuffles the other

- **Found:** 2026-12-17, two virtual screens.
- **Symptom:** after "pin" on one dock, running apps on the other moved.
- **Cause:** replacing `launcherList` on a loaded task model does not put running apps back in the list's order.
- **Fix:** the receiving dock moves its pinned icons into the list's order (`Dock.arrangePins`).
- **Status:** Fixed before release; verified for pin, unpin and reorder.

## BUG-037: Unpinned apps can be in a different order on each dock

- **Found:** 2026-12-17, while building one dock per screen.
- **Symptom (expected from the design, not reproduced before fixing):** dragging a running app that isn't pinned reorders it on that dock only, because only the pinned order is saved.
- **Fix:** after a drag, pin or unpin, the other docks take the same order (`Main.shareOrder`), and so does a newly plugged screen's dock. Not done while each dock shows only its own screen's apps; turning that off again gives every dock the main screen's order.
- **Status:** Fixed before release; verified with two virtual screens.

## BUG-038: Search listed shortcuts above the app

- **Found:** 2026-12-17, testing the new launcher.
- **Symptom:** typing "kon" put "Open New Window - Konsole" above Konsole itself.
- **Cause:** KRunner ranks kinds of result by score unless told which come first; Kickoff reads that list from `krunnerrc`.
- **Fix:** `SearchModel` reads the same list (apps by default).
- **Status:** Fixed before release; verified.

## BUG-039: The full-screen launcher covers the dock

- **Found:** 2026-12-17, testing the full-screen style.
- **Symptom:** the dock was hidden, although its window had moved to the overlay layer.
- **Cause:** two windows in one layer are stacked by KWin, which kept the focused launcher on top.
- **Fix:** ADR-048, two different layers.
- **Status:** Fixed before release; verified.

## BUG-040: A resting pointer takes the search selection

- **Found:** 2026-12-17, testing arrow keys in the new launcher.
- **Symptom:** with the pointer resting over the results, two presses of Down ended far below the third result, so Enter could open the wrong thing.
- **Cause:** results appearing under a still pointer send it "moved" events. Results arriving late could also push the selected row down.
- **Fix:** select on hover only when the pointer's screen position changes; keep the best result selected until the user picks one.
- **Status:** Fixed before release; verified.

## BUG-041: List functions named `move` hid a built-in property

- **Found:** 2026-12-17, by `qmllint`, before it caused a visible problem.
- **Cause:** `ListView` already has a `move` transition property.
- **Fix:** renamed to `step`.
- **Status:** Fixed.

## BUG-042: Blur ignored a scaled item

- **Found:** 2026-12-17, reading `ShellWindow` before writing the opening animation; not seen on screen.
- **Cause:** the blur region used the item's position and unscaled size, so a panel growing from a button would have had a full-size blurred rectangle around it.
- **Fix:** map the frame's shape through the item's transform.
- **Status:** Fixed; in a test session the window around the half-grown panel stays sharp.

## BUG-043: The blur behind a folder cut off the search field's edge

- **Found:** 2026-12-17, in the first screenshot of the folder popup.
- **Cause:** the blurred layer ended at the content's edge, and the search field's focus ring reaches past it.
- **Fix:** blur an item covering the card's whole inside.
- **Status:** Fixed before release; verified.

## BUG-044: The launcher did not load with Plasma 6.3

- **Found:** 2026-12-17, by the Debian 13 check.
- **Symptom:** `Cannot assign to non-existent property "focusSequences"`; no launcher at all.
- **Cause:** `PlasmaExtras.SearchField` got that property after Plasma 6.3.
- **Fix:** removed it (it only hid a shortcut hint).
- **Status:** Fixed before release; the check passes.

## BUG-045: A scrolling folder's scroll bar crowded the last column

- **Found:** 2026-12-17, testing a folder of 13.
- **Fix:** the popup is wider by the scroll bar's width when it scrolls.
- **Status:** Fixed before release; verified.

## BUG-046: Over a hundred log warnings on opening the full screen

- **Found:** 2026-12-17, reading the journal after installing the Plasma page dots.
- **Symptom:** `QQmlContext: Cannot set property on internal context.`, 113 times in the test session and 130 on the development PC. Nothing visibly wrong.
- **Cause:** two things. Plasma's `PageIndicator` logs that line once for each dot it creates (it is compiled with bound components, and Qt's template writes into the delegate's context). And before the view had its size, the full screen made one page, so one dot, for every app; the old hand-drawn dots did this silently.
- **Fix:** no pages until the view has a size.
- **Status:** Fixed in the test session: 5 lines, one per dot. Those 5 come from Plasma's component and stay.

## BUG-047: Turning a page with the arrow keys let a resting pointer take the selection

- **Found:** 2026-12-17, testing the new grid: after arrowing on to page 2 the highlight was on an app the keys could not have reached. The layout before did the same.
- **Symptom:** with the pointer resting on the full screen, moving past the end of a page jumped the selection to whatever slid under the pointer.
- **Cause:** the check from BUG-040 compared the pointer's screen position exactly, and under a still pointer the positions reported by sliding items differ by rounding.
- **Fix:** a difference of a pixel or less is not a move. The same check in search results changed too.
- **Status:** Fixed; verified in the test session, and moving the mouse still selects.

## BUG-048: A dark line across the name label over the dock

- **Found:** 2026-12-17, reported by the user with a screenshot.
- **Symptom:** a darker line across the middle of the label.
- **Cause:** the label was 43 px tall; `MacTahoe-Dark`'s tooltip frame has 24 px corners, so it needs 48. Shorter, the top and bottom halves are drawn over each other.
- **Fix:** `HoverLabel` is never smaller than the frame's `minimumDrawingHeight` and `minimumDrawingWidth`. The label is a little taller under this style; styles with smaller corners are unaffected.
- **Status:** Fixed; checked in the test session. No other frame was too small in the compact launcher and dock.

## BUG-049: Heading lines and highlights ran across the scroll bar

- **Found:** 2026-12-17, reported by the user with a screenshot.
- **Symptom:** in "All apps", the lines of the letter headings crossed the scroll bar.
- **Cause:** rows and headings were as wide as the list, under the scroll bar. Search results had the same.
- **Fix:** both lists keep their rows and headings short of the scroll bar while it shows.
- **Status:** Fixed; checked in "All apps" in the test session.

## BUG-050: Arrow keys lost their place in a scrolling folder or favorites

- **Found:** 2026-12-18, checking a folder of 14 before the release.
- **Symptom:** with the pointer resting over the tiles, Down did not scroll: the list stayed at the top with nothing selected.
- **Cause:** a favorite tile treated any change under the pointer as the mouse moving (the fault of BUG-040 and BUG-047), so tiles sliding past cancelled the keyboard selection.
- **Fix:** the tiles use the same check as the other lists, shared by the grid and its folder. While the keyboard has a selection, it is the only highlight.
- **Status:** Fixed before v0.2.0; checked in the test session, and moving the mouse still selects.

## BUG-051: The blur ran a frame ahead of the zooming dock

- **Found:** 2026-12-18, filming the zoom frame by frame.
- **Symptom:** while the icons grew, a darker edge showed past both ends of the dock; while they shrank, a pale edge with no blur behind it.
- **Cause:** the blur region was sent after the scene sync, queued, so it reached KWin with the frame before the one it was measured for.
- **Fix:** it is computed and sent from `afterAnimating`, just before the frame is drawn.
- **Status:** Fixed; the zoom-in shows no edges. As a zoom-out starts, Qt can draw two frames at once, and that one frame (16 ms) can still be a step off.

## BUG-052: Text broke up while the launcher grew or shrank

- **Found:** 2026-12-18, filming the launcher opening.
- **Symptom:** letters squeezed and split ("Rig:it-click") for the length of the animation.
- **Cause:** text is drawn natively, which snaps glyphs to whole pixels; scaled every frame, it snaps differently every frame.
- **Fix:** what is being scaled (the compact panel's contents, the full-screen grid, the folder popup's name and tiles, arriving favorites) is drawn once into a layer and the layer is scaled. The layer is off once the animation ends, so resting text is as before.
- **Status:** Fixed; checked frame by frame for the compact panel.

## BUG-053: A closed folder left a blurred patch over its tile

- **Found:** 2026-12-18, filming the folder closing. The user had reported that closing a folder "sometimes doesn't work perfectly".
- **Symptom:** for about 0.1 s after the popup shrank away, a small blurred box covered the folder's icon. Whether it showed depended on timing.
- **Cause:** the popup window was hidden before the frame that withdrew its blur, and KWin fades a closed popup out as it last looked. Separately, the close used the opening curve backwards, losing half its size in the first frame.
- **Fix:** the window stays 50 ms after shrinking, empty and unblurred. The close now speeds up into the tile (`InCubic`), like the launcher's.
- **Status:** Fixed; checked frame by frame.

## BUG-054: A double-click on a folder, or a quick click as it closed, started an app

- **Found:** 2026-12-18, stress-testing the folder.
- **Symptom:** double-clicking a folder started whichever app appeared under the pointer. A click while the folder was closing could do the same. A click on the panel's outer rim left the folder open.
- **Cause:** the popup grows under the pointer and took the second click as a click on its tile; closing, it still took input. The popup's click catcher stopped at the panel's frame margins.
- **Fix:** a second click within the double-click time at the same spot is ignored; a closing popup's tiles are disabled (replaced by a cover in BUG-064) and it lets input through; the rim closes the folder.
- **Status:** Fixed; checked with double clicks 40 and 150 ms apart and closes 0 to 400 ms after opening. A click within about 30 ms of the closing click does nothing.

## BUG-055: Letters typed as a folder closed replaced each other

- **Found:** 2026-12-18: typing "ka" with a folder open searched for "a".
- **Symptom:** the first letters were lost. Backspace could also put an invisible character in the search.
- **Cause:** the popup has the keyboard until it has shrunk away, and passed each key on as the whole search text. Backspace's text is a control character, which was passed on too.
- **Fix:** typed text is added to the search; control characters are left alone.
- **Status:** Fixed; "kate" arrives whole.

## BUG-056: The window preview was cut off on closing, blinked between apps, and wore the name label

- **Found:** 2026-12-18, filming the preview card.
- **Symptom:** the card faded in but vanished at once; moving to another app it blinked out and faded back; the next app's name label lay across it.
- **Cause:** closing cleared the card's contents, so there was nothing to fade; every change of app restarted the fade from nothing; the label showed whenever the hovered app was not the card's.
- **Fix:** the card keeps its contents while it fades out (and takes no pointer), stays solid when its app changes, and labels wait until it is gone. Blur is no longer asked for anything under a quarter visible, as it cannot fade with it.
- **Status:** Fixed; checked frame by frame.

## BUG-057: Enter could start an app other than the one in view

- **Found:** 2026-12-18, reading the launcher's keyboard handling.
- **Symptom:** in "All apps" the keyboard's row and the pointer's row could be lit at once, and Enter started the keyboard's. On the full screen, after choosing an app with the arrow keys and turning the page with the wheel or a dot, Enter started the app left behind on the other page.
- **Cause:** the list drew a highlight for both; the grid kept its choice when the page changed.
- **Fix:** one highlight, the keyboard's while it has one, and moving the mouse takes over. Turning a page drops a choice that is no longer shown. The "has the mouse really moved" check, copied in three lists, is now one component (`PointerWatch`).
- **Status:** Fixed; both reproduced first, then checked.

## BUG-058: An app that was not pinned flew in from the end of the dock

- **Found:** 2026-12-18, filming an app starting.
- **Symptom:** its icon appeared at the left end of the dock and slid across the other icons to its place.
- **Cause:** adding a row turned on the sliding animation for every icon, including the new one, which is created before the dock has given it a slot.
- **Fix:** a new icon grows where it belongs; only reordering slides icons.
- **Status:** Fixed; checked frame by frame.

## BUG-059: Icons and the dock background moved at different speeds as apps opened and closed

- **Found:** 2026-12-18, filming an app starting and quitting.
- **Symptom:** on quitting, the background shrank at once while the Trash was still sliding, so it sat outside the dock for about a tenth of a second; on starting, the growing icon overlapped the Trash.
- **Cause:** the background follows the layout directly, while each icon had a second animation of its own on top, which lagged behind.
- **Fix:** one value drives both: a departed icon leaves a gap that closes, and the separator opens with its first app. Sliding animations are left for reordering.
- **Status:** Fixed; checked frame by frame and by tracing the background's width. The blur left a little ahead of it is BUG-063.

## BUG-060: A pinned app's icon vanished and grew back on every launch and quit

- **Found:** 2026-12-18, filming the launch bounce.
- **Symptom:** clicking a pinned app made its icon shrink to nothing and grow back twice, cutting off the bounce; quitting it did the same once. Unpinned apps did it when their window opened. The name label jumped to the left, and the label and window preview for the icon under the pointer could stay dead until the pointer moved to another icon.
- **Cause:** the task model gives an app a new row when it starts, when its window opens and when it quits (traced: add then remove, or remove then add, within a millisecond). Each new row was a new icon that grew from nothing, and the hovered item still pointed at the discarded one.
- **Fix:** a new icon for an app that is just leaving takes over from it: full size, same place, same point of the bounce. The hovered item is worked out again whenever rows change.
- **Status:** Fixed; launch, quit, start from outside the dock and an unpinned launch checked frame by frame.

## BUG-061: The dock stayed zoomed while an icon was held off it

- **Found:** 2026-12-18, filming drag-to-remove.
- **Symptom:** with the icon dragged away and "Remove" showing, the other icons stayed magnified around where the pointer had been.
- **Cause:** the rule meant to let the dock rest was overridden by the hover check, which stays true while the button is held and the pointer is over the (tall, clear) window.
- **Fix:** an icon dragged off the dock ends the zoom; bringing it back zooms again.
- **Status:** Fixed; checked.

## BUG-062: The Trash stayed empty after some apps deleted files

- **Found:** 2026-12-18, filling the trash from the command line.
- **Symptom:** a file trashed with `gio trash` (which GTK and Electron apps use) left the dock showing an empty Trash.
- **Cause:** the dock read only the setting that KDE's own trash code writes (`trashrc`).
- **Fix:** the home folder's trash is watched too, and has the last word when it changes.
- **Status:** Fixed; filled and emptied both ways. Trash folders on other disks are still only known through `trashrc`.

## BUG-063: The blur ran one frame ahead of anything moving

- **Found:** 2026-12-18, filming auto-hide.
- **Symptom:** while the dock slid in, a faint blurred copy of it and of the name label showed a little way ahead. A smaller version of it showed at the sides as apps opened and closed.
- **Cause:** the fix for BUG-051 sent the region before the frame was drawn. During a continuous animation Qt starts the next frame while the render thread has not yet handed over the last one, so the region arrived with that last one.
- **Fix:** the region is still measured when the frame's animations have run, but sent after the scene sync, when the previous frame is certainly gone. With Qt's single-threaded renderer it is sent directly.
- **Status:** Fixed; reveal, hide, zoom and launcher filmed frame by frame. This replaces the known one-frame limit noted under BUG-059.

## BUG-064: A closing folder's icons turned grey

- **Found:** 2026-12-18, filming the folder closing. Introduced by the fix for BUG-054, not released.
- **Symptom:** as the folder shrank away its icons lost their colour, and dark ones almost vanished.
- **Cause:** the contents were disabled to stop clicks, and disabled icons are drawn greyed.
- **Fix:** an unseen cover takes the clicks while the folder closes.
- **Status:** Fixed; checked frame by frame, and the click stress test passes.

## BUG-065: "Instant" animation speed did not turn the dock's animations off

- **Found:** 2026-12-18, running the dock with Plasma's animation speed set to instant.
- **Symptom:** the dock still counted animations as on, so a starting app's icon would jitter in an endless bounce a few milliseconds long, using CPU.
- **Cause:** the check was "duration above 0", but Kirigami reports 1 ms at instant, never 0.
- **Fix:** animations are off at 1 ms. The name label also no longer blinks as an app's row is swapped, which only showed without its fade.
- **Status:** Fixed; checked with `AnimationDurationFactor=0`: launch, launcher and folder.

## BUG-066: The first launcher from a second screen's button opened on the first screen

- **Found:** 2026-12-18, clicking the button on the second of two screens.
- **Symptom:** just after the dock started, the Applications button on the second screen opened the launcher on the first. Later clicks were right.
- **Cause:** a new window is empty, and Qt picks its screen from the middle of its rectangle. The window was placed at the screen's top-left corner, where the middle of an empty rectangle falls just outside, on the neighbouring screen. The earlier two-screen check called the functions directly and had already opened the launcher once.
- **Fix:** place the new window at the middle of its screen.
- **Status:** Fixed; both launcher styles, on a virtual second screen. Not tried on two real monitors.

## BUG-067: Unplugging a screen left its launcher "open" but invisible

- **Found:** 2026-12-18, disabling a virtual screen with the launcher up on it.
- **Symptom:** the launcher vanished with the screen, but PowerDock still counted it as open: the next Super key press or button click only "closed" it.
- **Cause:** the compositor takes the window down; nothing told the launcher.
- **Fix:** a launcher that is hidden from outside is marked closed.
- **Status:** Fixed; unplug and replug checked on virtual screens.

## BUG-068: A hidden dock stayed hidden for an app that said it was urgent

- **Found:** 2026-12-18, testing attention while dodging windows.
- **Symptom:** an app marked "urgent" over D-Bus bounced its icon while the dock was hidden, so nothing showed. Windows demanding attention revealed the dock as intended.
- **Cause:** only the task model's window attention revealed it.
- **Fix:** any icon asking for attention reveals the dock.
- **Status:** Fixed; checked with auto-hide.

## BUG-069: The progress bar did not match the Plasma Style

- **Found:** 2026-12-18, the user's report: while an app downloads, the bar "looks so bad".
- **Symptom:** a black pill with a white outline and an accent-coloured fill, drawn by PowerDock itself, on the icon.
- **Cause:** it was a plain rectangle, not the Plasma Style's progress bar.
- **Fix:** it is the style's own `widgets/bar_meter_horizontal` (the track `bar-inactive`, the fill `bar-active`, the height from `hint-bar-size`), drawn the way Plasma's own progress bars draw it. It is not scaled with the icon, so the style's frames keep their size; it follows the icon's bounce and size. It is only built while there is progress to show ([ADR-064](DECISIONS.md#adr-064-the-progress-bar-is-the-plasma-styles)). The first version showed no fill because QML's `progress` inside a `Loader` is the loader's own property (always 1): the value is now `progressValue`.
- **Status:** Fixed; checked at rest and zoomed with 40% and 80% in the test desktop. With `MacTahoe-Dark` the style draws the filled part as a dark tint of the accent colour with a bright 1 px edge, which is also how Plasma's own bars look in that style (compared in a plain window).

## BUG-070: Using the launcher or settings once kept up to 70 MB for the rest of the session

- **Found:** 2026-12-18, the performance review, by measuring the test desktop's dock after each feature.
- **Symptom:** 62 MB (PSS) at start; 97 MB after opening the compact launcher once; 105 MB after a search; 117 MB after the full-screen launcher; 133 MB after the settings window. None came back. The installed dock, after 16 minutes of use, was at 157 MB with 47 threads.
- **Cause:** the launcher was built on first use and kept; KRunner's model, made with it, starts about thirty runner threads and loads their plug-ins; the application list was built at start-up and kept; memory freed by a deleted window stays with the program unless asked back.
- **Fix:** [ADR-063](DECISIONS.md#adr-063-the-launcher-is-built-on-demand-and-taken-down-when-idle): the launcher is taken down 20 s after it closes; its KRunner model is made with the first letter typed; the application list is built when first asked for and released with the launcher; the settings window already destroyed itself. After either goes, the QML component cache is trimmed, the garbage collector runs, Qt's pixmap cache is emptied and `malloc_trim` hands the freed memory back. One trim also runs 8 s after start.
- **Status:** Fixed; the same sequence now ends at 82 to 88 MB after the launcher has gone (see [§20](ARCHITECTURE.md#20-performance-and-memory)). The rest is code that stays loaded (runner and Kirigami libraries) and cannot be unloaded. Reopening the launcher after it was taken down takes about 50 ms longer; typing the first letter shows results as fast as a second search (checked frame by frame).

## BUG-071: Every icon woke the program four times a second while the dock was hidden or zoomed

- **Found:** 2026-12-18, reading the code for the performance review.
- **Symptom:** none visible. Cause for concern: with the dock slid away (always the case in "Dodge windows" under a maximised window) every icon's timer fired every 250 ms and started itself again, for as long as the dock stayed hidden.
- **Cause:** the timer that publishes the Magic Lamp target only does so for a resting, shown dock, and polled until that was true.
- **Fix:** the icon waits for the dock to say it is resting and shown (`Dock.restingShown`), and the timer starts then.
- **Status:** Fixed; the geometry still publishes at start-up, after an app arrives and after the dock returns from hiding (counted in the test desktop).

## BUG-072: The Magic Lamp aimed at the old place after an app came or went

- **Found:** 2026-12-18, while checking BUG-071: the other icons were not published again when an app arrived.
- **Symptom:** after an app was added or removed, minimising another window flew to where its icon used to be, about half an icon off, because the row is centred and shifts.
- **Cause:** the target is published when the icon's own slot changes; the shift moves the whole row.
- **Fix:** it is published again when the start of the row moves (`Dock.contentX`).
- **Status:** Fixed; the other icons publish again after an app arrives. The flight itself was not filmed (the test desktop has no Magic Lamp).

## BUG-073: Title changes and repeated badge updates kept the dock busy

- **Found:** 2026-12-18, the performance review.
- **Symptom:** none visible. An app whose window title changes all the time (a browser, a player, a terminal) restarted the overlap check, which reads every window's geometry, after every change; an app reporting the same progress again and again made every icon read its badge again; a dock in "Always visible" or "Auto-hide" kept a second copy of the window list for nothing.
- **Fix:** the overlap check only runs for changes of a window's geometry, minimised, hidden or active state; that second window list exists only in the two dodging modes; badge updates that change nothing are dropped and the rest are passed on at most every 80 ms.
- **Status:** Fixed; dodging checked in all four modes with a window moved over the dock; a burst of 150 badge updates a second costs the dock about 3% of one core.

## BUG-074: The app list read itself twice on a fresh service cache

- **Found:** 2026-12-18, the Debian 13 check after the performance changes. Not seen in the test desktop, where the cache already exists.
- **Symptom:** "Binding loop detected for property apps" in the launcher's app list, in the container only.
- **Cause:** the list is built when first read (ADR-063). The first service query can rebuild the cache and announce it, `reload()` took the list as already built (the flag was set at the start) and announced a change while the binding was still reading it.
- **Fix:** the flag is set after the list is built, so an announcement during the read is ignored.
- **Status:** Fixed; the Debian 13 check passes without the warning.

## BUG-075: The search selection grew in slowly

- **Found:** 2026-12-18, by the user, in the compact launcher: when searching, the highlighted result slid in very slowly.
- **Symptom:** the highlight bar grew from the left edge to the full width over about 0.7 s when the first results arrived.
- **Cause:** `SearchResults` turned off the highlight's move animation (`highlightMoveDuration: 0`) but not its resize animation, and a new highlight starts at no width. Older than the performance work.
- **Fix:** `highlightResizeDuration: 0`.
- **Status:** Fixed; filmed before and after (the bar grew over about 14 frames, now it is there at once).

## BUG-076: The launcher flickered on its first opening after a pause

- **Found:** 2026-12-18, by the user on the PC: a slight flicker the first time the compact launcher opens after 20 to 30 seconds, not when it is opened again straight away. Caused by the performance work (ADR-063), which destroyed the window after 20 s.
- **Cause (as far as the test desktop shows):** building a window costs 100 ms or more on the GUI thread (surface, render thread, graphics context, first sync): the first frame appeared 240 ms after the click against 130 ms with a window that already existed. The opening animation runs from the click, so the card popped in part-way through. The flicker itself was not seen in the test desktop; this is the difference that could be measured.
- **Fix:** the window stays for five minutes; only its contents are let go after 20 s (ADR-063, amended).
- **Status:** The delay is fixed (first frame at 128 ms, as when just used; the first opening after the dock starts, and after five minutes, still builds the window). Since [ADR-098](DECISIONS.md#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand) the window goes after 20 s after all, and a new one shows sooner than this. It was not the flicker the user saw: that was BUG-077, found when the user reported it again, also with quick presses of the Super key.

## BUG-077: The whole desktop flashed blurred when the launcher opened

- **Found:** 2026-12-18, by the user on the PC: on opening the launcher, the whole desktop is blurred for an instant. First after a pause, then also with quick presses of the Super key, and after the first fix below every time.
- **Cause:** the PC runs Better Blur DX instead of KWin's blur, set to "force blur" (it also blurs windows that ask for none). A window without a blur region is then blurred whole, and the launcher's window is invisible but covers the screen. In its first frame it had no region yet: `ShellWindow` measures one only once a frame is being drawn, and "nothing to blur" was sent as "no blur".
- **Why it came and went:** KWindowSystem remembers a window's last region and puts it on the next surface as it appears. After most closings that stale region hid the fault (and showed as a blurred box the size of the open card instead, also with KWin's own blur). A rebuilt window, or a closing that ended faded out, had none.
- **First fix, wrong:** clearing the blur on hide. It removed the stale box, and with it the only region the first frame had: the flash then came every time. The test desktop had KWin's own blur, so it did not show there.
- **Fix:** a window always has a region. `ShellWindow::blurNothing()` names one pixel just outside the window, before the first show, on every hide and whenever nothing is to be blurred ([ADR-066](DECISIONS.md#adr-066-a-window-always-names-a-blur-region)).
- **Status:** Fixed. With the user's effect and settings loaded in the test desktop: one blurred frame in each of 3 openings before; none in 137 frames after (first opening, normal, quick Super presses, after an instant hide). The same with KWin's own blur.

## BUG-078: The launcher button looked smaller than the apps

- **Found:** 2026-12-18, by the user.
- **Cause:** icon themes draw symbolic icons with a wide empty margin: the app grid fills 62% of its square in the user's theme and 80% in Breeze, where app icons fill about 85 to 95%.
- **Fix:** the button measures how much of its square its icon fills (`DockApp.iconFill`) and draws it larger, up to 78%, at most 1.8 times. It was 90% at first, as wide as the app icons; the user found that too big, because a square out to its corners looks larger than a circle, shield or diamond of the same width. 78% was picked from 90, 82, 78 and 74% side by side with the user's pinned apps. Also for an icon the user chose; one that fills its square stays as it is. Measured again when the icon theme changes.
- **Status:** Fixed; seen at rest and zoomed with the user's icon theme. Switching the icon theme while running was not tried.

## BUG-079: Switching the dock off crashed the program

- **Found:** 2026-12-18, by the user: turning the dock off in the settings also closed the settings window. Reproduced in the test desktop (the log ends with `malloc(): unaligned tcache chunk detected`); found with a backtrace and by trying each commit since 0.2.0.
- **Cause:** from BUG-077's first fix (`5d6bc2f`). `ShellWindow` cleared a window's blur whenever it became hidden, and wrote to its own members as it did. Deleting a window hides it, and that signal is sent from the base class's destructor, after `ShellWindow`'s members are gone: the handler wrote to freed memory. Every dock window taken down (the on/off switch, a screen unplugged) and the launcher window let go after five minutes idle ran it. It only broke when the freed memory was reused, so it crashed one time in two to every time; 0.2.1 had it.
- **Fix:** the handler is disconnected in `~ShellWindow()`.
- **Status:** Fixed; the dock switched off and on again 5 times, and the launcher window destroyed 3 times, without a crash; the settings window stays open. An AddressSanitizer build did not flag it (the memory was released by code it does not cover), so the commit search was what found it. Released versions with it: 0.2.1 (and nothing else).

## BUG-080: No menu on a search result, and then the wrong one

- **Found:** 2026-12-18, by the user: right-clicking an app in the search results (to pin it) showed only "Dock Settings…".
- **Cause:** search results never had a right-click menu; the click fell to the panel behind, which did nothing. Release 0.2.2 gave empty places of the launcher the "Dock Settings…" menu, so the results then showed that.
- **Fix:** a result is a button for left and right: right-click gives the app's menu (Open, Add to Favorites, Pin to Dock, plus the app's own actions) for a result that starts an app (its desktop file is in the results' `urls` role); other results (files, calculator) get the "Dock Settings…" menu. Both launcher styles.
- **Status:** Fixed; in the test desktop a result's menu opened, Pin to Dock added the app to the dock's launchers, and a System Settings result also offers the app menu (its page is a desktop file, so it can be pinned). A file result and the full-screen style were not tried.

## BUG-081: The dock could not be clicked while the compact launcher was open

- **Found:** 2026-12-19, reported by the user over a full-screen app; it happened with or without one.
- **Symptom:** the dock was in view beside the open launcher, but a click on an icon only closed the launcher.
- **Cause:** the launcher's window covers the screen and was on the overlay layer, above the dock. Its click-outside area took the click.
- **Fix:** the dock is raised above the launcher in both styles ([ADR-070](DECISIONS.md#adr-070-an-open-launcher-leaves-the-dock-clickable)), and closes it when used.
- **Status:** Fixed; reproduced in the test desktop first, then checked there (see [TEST-RESULTS.md](TEST-RESULTS.md)). Not yet tried with the real Super key on the owner's desktop.

## BUG-082: The installer only worked properly on Arch

- **Found:** 2026-12-20, preparing support for other distributions; the last three points by running each distribution's list in a container.
- **Symptom:** elsewhere `get.sh` installed no dependencies. `install.sh` would have stopped at the end without `kstart`, and with Makefiles built every file at once. In the first version of the new lists: Void had no `libkscreen-devel` and no `msgfmt`, and Fedora's configure step could not find `KF6ItemModels`. The new code also chose the package manager by which command existed, which would take Debian's `pacman` game for Arch's package manager (seen on reading it through; the family now comes from `/etc/os-release`, checked against each image's file).
- **Cause:** only `pacman` was handled; `kstart` was assumed; a bare `cmake --build --parallel` has no job limit under Make; distributions name and split their packages differently.
- **Fix:** a list per package manager; a fallback that starts the dock directly; `--parallel "$(nproc)"`; `libkf6screen-devel`, `gettext` and `kf6-kitemmodels-devel` ([ADR-071](DECISIONS.md#adr-071-one-installer-that-builds-from-source-on-every-distribution)).
- **Status:** Fixed; all lists pass in containers ([TEST-RESULTS.md](TEST-RESULTS.md)).

## BUG-083: A minimised window flew into an empty place when the dock was hidden

- **Found:** 2026-12-21, by the owner: with one app open (the others minimised) and the dock dodging it, minimising that app made the window fly towards the icon's place while the dock was still away; the dock came back only as the animation ended, so the window seemed to go into nothing.
- **Symptom:** filmed in the test desktop with Magic Lamp (dodge mode, one maximised window): the lamp ran about 250 ms toward the empty place; the dock began to slide in near its end. (With auto-hide, or with other windows still in the way, the dock does not come back at all; the window flies to the icon's place anyway, which the owner prefers, see below.)
- **Cause:** (1) the dock learned that the window was gone after a 50 ms timer, then waited 120 ms before showing, then slid for `longDuration`: about 400 ms after the minimise. (2) The Magic Lamp target is published only at rest and kept as it was, so it always pointed at the shown dock, also when the dock would stay hidden.
- **Fix:** ([ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once)) the dock reads a minimise at once (no 50 ms timer, no 120 ms wait unless the pointer asks for it), so it slides in while the window flies. Found on the way: libtaskmanager reads the stand-in item's own place when it is published; the rectangle passed in is ignored, so a republish while the dock was hidden (a layout change) sent the window to the hidden place. The stand-in's `y` now takes the slide away, so it always stands at the icon's place with the dock shown.
- **A first fix that was wrong:** the stand-in was put below the screen edge when the dock would stay hidden, so the window "sank" off the screen. In dodge mode the dock stays hidden whenever another window is open (not minimised), so this was the usual case, and Magic Lamp swept in from the right towards a target outside the screen. The owner saw it after installing and wanted the old look; it was removed the same day.
- **Status:** Fixed; the owner confirmed on their desktop that the dock comes in time (2026-12-21). Filmed in the test desktop: one window; after a republish while hidden; two maximised windows, one minimised (funnel to the icon's place).

## BUG-084: The speaker on an icon had no symbol and did not mute

- **Found:** 2026-12-22, while building the sound indicator (ADR-088), in the test desktop. Never committed or released: the speaker on the icon was later removed.
- **Symptom:** an empty circle on the icon; a click on it did nothing. The log had `TypeError: Cannot read property 'muted' of undefined`.
- **Cause:** inside the `Loader`'s `sourceComponent`, `item` meant the Loader's own `item` property, not the `DockItem` whose id is `item`.
- **Fix:** what the component needs is read on the Loader (`id: speaker`), and the component refers to `speaker`.
- **Status:** Fixed; the symbol was seen, and the click muted and unmuted a playing app.

## BUG-085: Gwenview's window is shown as "Gwenview Importer"

- **Found:** 2026-12-22, in the test desktop, while building recent apps: a closed Gwenview was recorded as the importer.
- **Symptom:** a running Gwenview's icon is named "Gwenview Importer", its launcher is `org.kde.gwenview_importer.desktop`, and so "Keep in Dock" would pin the importer. With Gwenview pinned properly and then opened there are two icons: the pinned one and a running one (seen 2026-12-23).
- **Cause:** Plasma's library, not PowerDock. In plasma-workspace 6.8.4, `windowUrlFromMetadata` compares the window's class (`gwenview`) with `StartupWMClass` before it looks at the app id (`org.kde.gwenview`). The importer's hidden entry has `StartupWMClass=gwenview`. Called directly, the installed library returns the importer for that pair, and Gwenview when no class is given.
- **Upstream:** the development branch of plasma-workspace looks for the app id first (read 2026-12-23; most likely commit `47b52acb`, "Rewrite desktop file mapping to be more precise", bug 447845). Which release first has it was not checked.
- **Fix:** none in PowerDock: the task model decides which windows belong to which pin, so renaming the icon alone would still leave two. On an affected system, a copy of `org.kde.gwenview_importer.desktop` without the `StartupWMClass` line, in `~/.local/share/applications`, gives one icon (tried in the test desktop, then removed). Recent apps leave out entries hidden from menus, so a click there cannot open the importer (Gwenview is then not listed).
- **Status:** Open: a Plasma bug, fixed upstream. Plasma's own task manager does the same: seen on a real Plasma panel in the test desktop on 2026-12-23, two icons, the running one named "Gwenview Importer". Listed under Known issues in the README.

## BUG-086: Closing the last running app blinked its new recent icon

- **Found:** 2026-12-22, filming recent apps in the test desktop. Never committed or released.
- **Symptom:** the icon that should stay where it is vanished for about 35 ms.
- **Cause:** two things. A new `Kirigami.Icon` given a theme name loads it in the background (its status was "loading" for 20 to 30 ms). And the recent icon was added with `Qt.callLater`, a frame after the running one had gone.
- **Fix:** the recent icon is given a ready `QIcon` (`DockApp.icon`), with `animated: false`, and `syncRecent` is called at once when a task's row is removed.
- **Status:** Fixed; three films show only the dot going. Closing an app that isn't last, and reopening by a click, were filmed too.

## BUG-087: Recent apps listed things that were not closed

- **Found:** 2026-12-22, while testing recent apps. Never committed or released.
- **Symptom:** with "Only apps on the current desktop", an app open on another desktop would be listed as closed (seen in the code, not on screen); the dock's own settings window, once closed, would be listed.
- **Cause:** "not in this dock's task list" was taken to mean closed.
- **Fix:** a second, unfiltered task list while a filter is on; the dock's own desktop file is left out.
- **Status:** Fixed; with two virtual desktops, an app open on the other one was not listed and appeared once closed. The settings window exclusion is in the code and was not watched on screen. Screen filtering was not tried with two screens.

## BUG-088: Opening the full-screen launcher logs a warning

- **Found:** 2026-12-22, in the test desktop's log, while checking the side edges.
- **Symptom:** `QQmlContext: Cannot set property on internal context.`, four or five times, when the full screen launcher's view is made. Nothing is seen on screen.
- **Cause:** Plasma's `PageIndicator`, once for each page dot, as found for [BUG-046](#bug-046-over-a-hundred-log-warnings-on-opening-the-full-screen). A window with nothing but that component logs it too ([TEST-RESULTS.md](TEST-RESULTS.md#the-full-screen-launchers-log-warnings-2026-12-23)).
- **Fix:** none needed here.
- **Status:** Not a bug of PowerDock's; harmless. Settled 2026-12-23.

## BUG-089: The dock and Plasma's panels stack, and windows lose the height of both

- **Found:** 2026-12-22, by the owner: "The dock is not getting along well with other panels", with a screenshot of the dock floating above two corner panels.
- **Symptom:** dock and panels don't share a line, although their lengths leave room; maximised windows stop above the sum of both (124 px for 68 and 56 in the test desktop). Which of them was pushed up depended on which KWin placed first.
- **Cause:** the dock reserved with an exclusive zone like any surface, and KWin adds reservations up. Plasma's panels avoid this among themselves: only the thickest reserves, the rest take -1.
- **Fix:** [ADR-091](DECISIONS.md#adr-091-the-dock-shares-its-edge-with-plasmas-panels), `panelspace.cpp`.
- **Status:** Fixed; checked in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#sharing-the-edge-with-plasmas-panels-and-fitting-2026-12-22)), then installed on the owner's desktop, and they asked for the commit.

## BUG-090: A change to the reserving strip is not sent while windows cover it

- **Found:** 2026-12-22, testing ADR-091: panels made taller and shorter again left windows 16 px too short.
- **Symptom:** the space the strip reserves stays at its old size.
- **Cause:** the strip is on the bottom layer. Covered, it gets no frame callback, so Qt never commits the new exclusive zone.
- **Fix:** a new strip for every change; the first commit of a surface needs no frame.
- **Status:** Fixed; the same changes then gave the expected area each time.

## BUG-091: A panel made longer goes unnoticed

- **Found:** 2026-12-22, testing ADR-091 on two screens.
- **Symptom:** corner panels changed to full width; the dock stayed at the edge, over them.
- **Cause:** a panel's length doesn't change what it reserves, so the free height the dock watches didn't change.
- **Fix:** also ask when `plasmashellrc` or the panels' `appletsrc` is saved (`KDirWatch`), and when the dock's own length changes.
- **Status:** Fixed; full width and back were noticed within 14 s. Plasma doesn't save a changed alignment at once: seen noticed when an app opened.

## BUG-092: A dock with more icons than its edge holds is not fitted

- **Found:** 2026-12-22, known from the side edges ([ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge)); the owner asked about overflow. From the code; not run before the fix.
- **Symptom:** the ends of the dock would be off the screen, or over the panels beside it.
- **Cause:** the icon size was always the set one.
- **Fix:** [ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons).
- **Status:** Fixed; checked in the test desktop up to 60 pinned apps, and on the left edge with 24.

## BUG-093: A full dock snaps smaller before the new icon grows

- **Found:** 2026-12-22, filming an app opening in a full dock.
- **Symptom:** for a frame all icons are smaller, the dock is narrower and the old blur shows around it.
- **Cause:** the new icon counts for the size at once, but takes its room by growing.
- **Fix:** the size eases over the same time (`shownSize` in `Dock.qml`).
- **Status:** Fixed; filmed again.

## BUG-094: A faint blur edge while a full dock eases smaller

- **Found:** 2026-12-22, in the film of BUG-093's fix.
- **Symptom:** in two frames the blur reaches some 20 px past each end of the dock.
- **Cause:** not looked for. Each whole step of icon size changes a full dock's length by about 25 px.
- **Fix:** none yet.
- **Status:** Open. Only while a dock already too long for its edge changes size; seen in the test desktop's film, not on a real screen.

## BUG-095: Scrolling the settings window changes settings

- **Found:** 2026-12-22, testing ADR-093: scrolling the Dock page down had set the first screen to "Dodge the active window".
- **Symptom:** the mouse wheel, passing over a drop-down or number box on its way down the page, changes its value, and it is saved. Over "Screen edge" it would move the dock.
- **Cause:** Plasma's controls (`qqc2-desktop-style`) have `wheelEnabled: true`.
- **Fix:** `wheelEnabled: false` on the nine drop-downs and number boxes of `SettingsWindow.qml`. Sliders not looked at.
- **Status:** Fixed; the Dock page scrolled to its end left every setting alone.

## BUG-096: The seek bar shows another time than the player after a jump

- **Found:** 2026-12-22, testing [ADR-094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card) with Haruna, before the owner had it.
- **Symptom:** paused, after a click on the bar, the card showed 1:07 and the player 1:08.
- **Cause:** the card showed the position it asked for; Haruna moved to a whole second, and a paused player is not asked again.
- **Fix:** ask the player 300 ms after a jump.
- **Status:** Fixed; both showed 1:08.

## BUG-097: A file job replaced and then cleared an app's own badge

- **Found:** 2026-12-22, reading `LauncherBadges` for [ADR-095](DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server). Not seen with a real app.
- **Symptom (from the code):** an app showing an unread count that also ran a job would show the number of jobs instead, and nothing once the job ended, until the app spoke again. Since 0.1.
- **Cause:** one entry per app, written by both the app and Plasma's job server, whose last message says `count-visible` false.
- **Fix:** the job server's messages (`proxied-for` = `kuiserver`) go into their own table, which overrides the app's entry only while jobs run.
- **Status:** Fixed; `tst_launcherbadges`.

## BUG-098: Opening a category ended the dock

- **Found:** 2026-12-22, first click on a category box in the test desktop, before the owner had it.
- **Symptom:** the dock exited; the log said `width and height must be positive and non-zero`, a Wayland protocol error.
- **Cause:** `CategoryPopup` is made when a category is first opened, so it was wanted from the start: its window was shown before its size had been worked out.
- **Fix:** the window waits until the item is complete and placed (`ready`). `FolderPopup` is not affected: it exists before it is wanted.
- **Status:** Fixed; categories open in both launchers.

## BUG-099: The scroll bar covered the right-hand category boxes

- **Found:** 2026-12-22, a screenshot in the test desktop.
- **Symptom:** in the compact panel the scroll bar lay over the edge of the fourth box of each row.
- **Cause:** the boxes were sized to the full width.
- **Fix:** their size leaves room for the bar.
- **Status:** Fixed.

## BUG-100: The full-screen grid was built twice on opening

- **Found:** 2026-12-22: the log had eight of BUG-101's warnings on opening where the last commit had three. Before the owner had it.
- **Symptom:** the list view made five pages and then, at once, the three it keeps.
- **Cause:** the category row was as wide as its chips. While they were being made, and before the screen's size was known, it was narrow, its chips stood one to a line (324 px high), and the grid below was worked out from that.
- **Fix:** the row has the full width (endless until the screen's width is known) and centres its chips by padding. The app list is also no longer read through the categories while "All" is chosen.
- **Status:** Fixed; one build, three warnings, and a search does not rebuild the pages.

## BUG-101: The full-screen grid logs a warning for each page

- **Found:** 2026-12-22, in the log of the last commit as well as of the new build.
- **Symptom:** `QQmlContext: Cannot set property on internal context.` once for every page of the full-screen grid as it is made. No visible fault.
- **Cause:** the same as [BUG-088](#bug-088-opening-the-full-screen-launcher-logs-a-warning): one line per page dot, from Plasma's `PageIndicator`.
- **Status:** Not a bug of PowerDock's; harmless. Settled 2026-12-23.

## BUG-102: Right-click on the desktop beside the compact launcher offered "Dock Settings…"

- **Found:** 2026-12-22, by the owner.
- **Symptom:** with the compact launcher open, a right click anywhere on the screen opened the "Dock Settings…" menu.
- **Cause:** the launcher's window covers the screen, to catch clicks outside the panel. Its handler gave a right click there the menu of the launcher's empty places (ADR-068), and only other buttons closed the launcher. It was tested and recorded as intended.
- **Fix:** any click outside the panel closes the launcher (`Launcher.qml`). Empty places inside the panel and the full-screen background keep the menu. The click is not passed on to what is underneath: the desktop's own menu needs a second click.
- **Status:** Fixed; checked in the test desktop, also with a category popup and a favorites folder open. Not yet tried by the owner.

## BUG-103: Right arrow at the edge of a full-screen page went to the next line

- **Found:** 2026-12-23, by the owner.
- **Symptom:** on the right-hand app of a row, the right arrow chose the first app of the next line, on the same page.
- **Cause:** left and right moved through the apps as one long list; only the last app of a page led on to the next page.
- **Fix:** the side edges of a page lead to the neighbouring pages (`step` in `FullScreenLauncher.qml`, ADR-097).
- **Status:** Fixed; checked in the test desktop.

## BUG-104: A drag beside the full-screen grid closed the launcher

- **Found:** 2026-12-23, while testing the dragging, before the owner had it.
- **Symptom:** a drag above or below the pages (beside the search field or the dots) closed the launcher.
- **Cause:** that area's handler counted a press and release anywhere as a click, however far the pointer had moved.
- **Fix:** a press that moves further than the drag distance closes nothing, and turns a page if it went sideways.
- **Status:** Fixed.

## BUG-105: After a drag the glide ignored the animation speed, and a tile flashed

- **Found:** 2026-12-23, in films and logs while testing, before the owner had it.
- **Symptom:** (a) at instant and at slow animation speeds the pages still took the same quarter second to finish after release; (b) a tile under the pointer lit up for a moment at release.
- **Cause:** (a) a flickable's snap has its own fixed time; (b) tiles get no hover reports during the drag, so the first one after it looked like a mouse that had moved.
- **Fix:** (a) the glide is replaced by an animation timed with `Kirigami.Units.longDuration`; (b) `PointerWatch.forget()` when a drag ends.
- **Status:** Fixed; measured and filmed.

## BUG-106: Did not build on Qt 6.8 after the seek bar

- **Found:** 2026-12-23, by the Debian 13 check before the next release. Never released.
- **Symptom:** `mediaplayer.cpp`: "call of overloaded 'arg(long long int, int, int, char16_t)' is ambiguous".
- **Cause:** `MediaPlayer::timeText` (since `6147672`) gave the fill character as `u'0'`. Qt 6.12 accepts it for a 64-bit number; Qt 6.8 cannot choose an `arg()`.
- **Fix:** the fill character is a `QChar`.
- **Status:** Fixed; the Debian 13 check passes.

## BUG-107: A fast mouse made the zoom cost three times as much

- **Found:** 2026-12-23, measuring for the performance overhaul.
- **Symptom:** zooming took 42% of a core with a mouse reporting 1000 times a second, 12 to 15% with one at 60 to 125.
- **Cause:** each report laid the whole dock out, though a screen shows 60 of them. In every one, each icon also restarted a timer and asked for a ripple that wasn't running.
- **Fix:** one report a frame ([ADR-099](DECISIONS.md#adr-099-one-pointer-report-a-frame)); less recalculated per icon.
- **Status:** Fixed; 15% at 1000 a second, 11% at 125. A click at the end of a fast sweep, reordering and dragging off at 1000 a second checked in the test desktop.

## BUG-108: Graphics memory stayed after the launcher was gone

- **Found:** 2026-12-23. The 94 MB of [TEST-RESULTS.md](TEST-RESULTS.md#memory-with-graphics-memory-counted-2026-12-23), then not looked into.
- **Symptom:** minutes after the launcher's window was destroyed its graphics memory was still held.
- **Cause:** not a leak. Mesa keeps freed buffers for reuse and looks for old ones only when another is freed; a dock at rest draws nothing. It went as soon as the dock was zoomed. The hidden window held about 60 MB more for five minutes.
- **Fix:** `ShellWindow::drainGraphicsCache` after each trim, and [ADR-098](DECISIONS.md#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand).
- **Status:** Fixed on Intel graphics: 25 MB 30 s after closing (24 at start), where it was 126. Other drivers not tried.

## BUG-109: A late frame the first time the pointer entered

- **Found:** 2026-12-23, in the frame times.
- **Symptom:** the first frame of the first zoom took 18 to 20 ms to prepare; at 60 Hz there are 16.7.
- **Cause:** every icon was drawn from its SVG at the zoomed size in that frame.
- **Fix:** drawn ahead of time (`IconAhead.qml`). Calling `QIcon::pixmap` for it did not help: Kirigami asks in the theme's colours, which the cache keeps apart.
- **Status:** Fixed; 4 to 9 ms.

## BUG-110: Scrolling the settings window changes its sliders

- **Found:** 2026-12-23, reading Plasma's `Slider.qml` for ADR-101; BUG-095 had left sliders unchecked. Reproduced in the window of before: the wheel over the Size and Zoom page took the icon size from 48 to 36 and the spacing from 12% to 3%.
- **Symptom:** the mouse wheel, passing over a slider on its way down the page, changes its value, and it is saved.
- **Cause:** Plasma's slider handles the wheel in a `MouseArea` of its own, so `wheelEnabled: false` does nothing.
- **Fix:** a `MouseArea` over each slider takes the wheel and scrolls the page (`SliderRow` in `SettingsWindow.qml`).
- **Status:** Fixed; the wheel over a slider left its value alone, and scrolled the page in a window too short for it.

## BUG-111: Each opening of the settings keeps about half a megabyte

- **Found:** 2026-12-23, `nest mem` while checking ADR-101.
- **Symptom:** ten more openings of the settings window, then 20 s of waiting: 4.8 MB more (PSS). The window of before ADR-101, measured the same way: 3.8 MB more. Threads and open files stay level.
- **Cause:** not looked for. It is older than ADR-101.
- **Status:** Open. Small: it takes dozens of openings to matter.

## BUG-112: An installer run by the dock would be ended with it

- **Found:** 2026-12-23, reviewing the branch `update-check` against how the dock really runs: in a systemd service (`app-…powerdock@….service`). It had only been tried in the test desktop, which has no systemd.
- **Symptom:** (would be) pressing Update would stop the dock and not start it again.
- **Cause:** the installer was a child of the dock, so part of its service. When the dock, the service's main process, is stopped, systemd ends everything left in the service, the installer included. Shown with a throwaway service: the child was killed, a command in a unit of its own survived.
- **Fix:** `Updater` starts `update.sh` with `systemd-run` in its own unit, with `KillMode=process` (ADR-102).
- **Status:** Fixed; the same throwaway test with the updater's flags survived.

## BUG-113: Apps opened after an update inherit the installer's variables

- **Found:** 2026-12-23, reading the environment of the dock an update had started, in the test desktop.
- **Symptom:** the new dock had `POWERDOCK_REF=v0.4.8` and `POWERDOCK_JOBS=3`, so every app opened from it did too. `get.sh` installs what `POWERDOCK_REF` names: run later from such a terminal, the README's command would have put that old version back.
- **Cause:** `update.sh` sets them for the new release's installer, and the dock the installer starts is its child. `update.sh` also set `POWERDOCK_REPO`, whether or not the user had.
- **Fix:** `start_dock` unsets the two; `update.sh` no longer sets the repository. `tst_swap.sh` checks what the started dock gets.
- **Status:** Fixed.

## BUG-114: The settings window shows the wrong update state

- **Found:** 2026-12-23, trying a failed update with the window left open.
- **Symptom:** an update run from the application menu did not show in an open window. Reopening the window after a check could also replace "0.4.5 is available", and its Update button, with "The update is installed."
- **Cause:** the record was read only when the window was made, and reading it again applied an old outcome over the newer answer.
- **Fix:** the window asks again when it gets the focus, and `refresh()` acts only on a record it has not read. `tst_updater` has the case.
- **Status:** Fixed.

## BUG-115: After a failed update, three buttons squeeze the version line

- **Found:** 2026-12-23, in a screenshot.
- **Symptom:** "Version 0.4.6" broke over two lines and the note over four.
- **Cause:** Check for Updates, Details and Retry in Terminal shared one row.
- **Fix:** Details and Retry in Terminal have a row of their own, "What went wrong".
- **Status:** Fixed.

## BUG-116: Update or Repair could put an older release over a newer copy

- **Found:** 2026-12-23, after the update on the owner's PC, which left a copy newer than the newest real release.
- **Symptom:** (would be) "Update or Repair" installs the newest tag, here 0.3.0 over 0.3.0.1, with its old installer and no updater.
- **Cause:** `update.sh` with no version took the newest tag without comparing it with what is installed.
- **Fix:** it leaves a newer copy alone and says so (`older` in `swap.sh`, checked by `tst_swap.sh`).
- **Status:** Fixed for released versions. A build that is not released yet, still carrying the last release's number (the owner's, until the number is raised), is replaced by that release.

## BUG-117: Uninstalling leaves the icons behind

- **Found:** 2026-12-23, running `uninstall.sh` in a Debian 13 container for the release checks and listing what was left.
- **Symptom:** the three `io.github.haseeb3011.powerdock.svg` icons stayed in `~/.local/share/icons/hicolor`. 0.3.0 does the same.
- **Cause:** `install.sh` installs them; `uninstall.sh` never removed them.
- **Fix:** removed with the rest.
- **Status:** Fixed; the same run left nothing of PowerDock but the settings.

## Known limitations

### A translucent Kvantum theme frames the native menus

- With a translucent Kvantum theme (GoldenGate in the user's case) PowerDock's right-click and Power menus show an outer frame and an inner panel ("two borders"). The same appears in Dolphin and in a plain Qt test program with that theme: the theme's design for translucent menus (ADR-069). Nothing in PowerDock changes it.

### A dark Plasma Style with light application colours

- A style that ships no colour file (MacTahoe-Dark is one) takes its text colour from the application colour scheme. With a light scheme the dock's button and the launcher's text are dark on its dark background. This is the style and scheme combination, so PowerDock does not override it. Not compared with Plasma's own panel.
