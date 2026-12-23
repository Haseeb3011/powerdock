# Development log

A dated journal of the work: what was asked, what was done, what was left. Newest at the bottom; `grep "^## "` lists the entries. What is current is in the other documents.

Entries up to the rename on 2026-12-17 use the old name, **KDock** ([ADR-035](DECISIONS.md#adr-035-the-name-powerdock-and-the-app-id)). Where an entry says TESTING, the results are now in [TEST-RESULTS.md](TEST-RESULTS.md).

## 2026-12-17: Planning

**Request:** A dock for KDE Plasma. The user liked Plasma's native panels but wanted a few macOS behaviours they lack (parabolic zoom, specific animations), with full native integration rather than a new look. Plan first, then build on this machine.

**Investigation:**
- Plasma 6.8.4 / Wayland, Qt 6.12.1, KF6 6.33, one 1080p screen, Intel graphics.
- LibTaskManager, layer-shell-qt and libplasma headers present; `extra-cmake-modules` missing.
- KWin's Magic Lamp effect already enabled.
- Existing panels: a bottom task panel (Kickoff + icon tasks), a system tray panel and a system-monitor panel.

**Decisions with the user:** a standalone dock rather than a panel widget ([ADR-001](DECISIONS.md#adr-001-standalone-dock-instead-of-a-panel-widget)); v1 includes all four feature groups (zoom, bounce and dots; pinning and drag; auto-hide and dodge; badges, menus and Trash). The plan was approved with six implementation phases.

## 2026-12-17: Implementation, phases 0–6

**Phase 0 (scaffold).** `sudo` needs a password, so the user installed `extra-cmake-modules` and `ninja`. Built the layer-shell window with the Plasma panel background, shadow and blur. Fixed a deprecated API (BUG-001).

**Phases 1–2 (tasks, zoom, bounce).** Added the settings schema, `DockTheme` (ADR-005), `Magnifier.js` and `DockItem`. Added the first-run import of pinned apps (it brought over the file manager, Brave, Spotify and Stremio). Fixed the header name (BUG-002), the Qt 5 test runner (BUG-003), the pragma warning (BUG-004), a duplicate handler (BUG-005) and the "(Launcher)" label (BUG-008). All magnifier tests passed. First screenshot with zoom and label.

**Phase 3 (drag and drop).** Added the slot model with a separator, live reordering, drag-off with the puff, and external drops. The dock failed to start silently (BUG-006); found through forced stderr logging (BUG-007), and `run.sh` now always enables it.

**Phase 4 (visibility).** Added hide modes (default: dodge windows), overlap detection with a second tasks model, the reveal strip and the exclusive zone. Screen geometry is exposed from C++ (BUG-013 caught in review).

**Phase 5 (badges, menus, Trash).** Added the Unity LauncherEntry listener, native QMenus, the Trash item and its separator. Fixed the moc type error (BUG-009) and a job lifetime bug (BUG-011). Badge testing showed that senders must stay connected (BUG-012). Zooming into screenshots showed blur sticking out at the right corner (BUG-010), fixed the way PanelView does it.

**Phase 6 (settings and integration).** Added the Kirigami settings window, `DockApp` (autostart, reset), opening settings on a second launch, and the desktop file. Fixed the rounded "3 icons" (BUG-015), the window icon (BUG-016) and a deprecated `sync()` (BUG-017).

**State at the end:** v0.1 running; not committed; the old task panel still present (BUG-014, waiting for the user).

## 2026-12-17: Documentation and GitHub

**Request:** Document the project in great detail (decisions, everything done, every bug) in Markdown, put it under git, push it to the user's GitHub, then the user will review.

- The user chose the name `kdock`, a private repository, and a no-reply commit email (ADR-024).
- The settings file showed the user had already changed icon size (40) and max zoom (1.5) through the settings window.
- Traced BUG-019 to KDE's CMake settings asking git for `origin`.
- Wrote `README.md`, `docs/` (architecture, decisions, bugs, development, testing, configuration, roadmap, this log), `CLAUDE.md` and the licence; added `scripts/test-badges.py` and cropped screenshots (no desktop contents beyond the dock and settings window).
- Committed in two commits (code, then docs), checked that a fresh clone builds and passes its tests, and pushed to the private repository `Haseeb3011/kdock`. Confirmed BUG-019 is gone.

## 2026-12-17: Install, and planning previews

**Request:** Install KDock, explain how to manage its settings, then work out native window previews and a multi-window indicator together. The user had removed the old bottom panel.

- Found the login entry the user had enabled was broken (BUG-023) and that settings were hard to reach from the dock (BUG-022); fixed both.
- Added `install.sh` and the generated desktop file (ADR-026); installed and started from `~/.local`.
- Tested live window thumbnails with a throwaway QML program: all streams drew, including minimised windows.
- Logged the missing multi-window indicator (BUG-024), rendered the four styles, and wrote the proposal (ADR-027). Waiting for the user's choices.
- Noted that the removed panel also held the Application Launcher.

## 2026-12-17: Window dots, and a preview for review

- The user chose "A". **I read this as approving both** the dot indicator and hover thumbnails, and built the two together.
- While I was building, the user clarified: only the dots were approved, and they had not seen any thumbnails. Previews were switched off by default, the screen-capture permission was taken out of the desktop file, and screenshots were sent for review (ADR-028).
- Installed the dock with one dot per window (BUG-024 fixed).
- The preview code stays in the repository, disabled, with timing tests; `kdock --preview <app>` was added to take screenshots without a mouse.
- User preference recorded: visual changes are reviewed as screenshots or Claude artifacts.

## 2026-12-17: A basic app launcher

**Request:** The dock has no launcher and the Super key does nothing; make a very basic one now and improve it later.

- Split the layer-shell and blur code into `ShellWindow`; added the launcher surface, panel, button, search ranking with tests, and the settings.
- Moved the Super key from Plasma's launcher action to KDock, after backing up the shortcuts file.
- Found the whole screen blurred (BUG-026), traced it to the Better Blur DX effect, fixed it with the `dock` window type.
- Installed; opened and closed it through the shortcut service; sent a screenshot for review. The physical key and typing still need the user.
- The user rejected the launcher button's Apple logo (from the icon theme's "start" icon); replaced it with a generic 3×3 grid (ADR-032, BUG-028).

## 2026-12-17: Tidying up for open source

**Request:** Do the tidying up, then say when KDock is ready to be open-sourced.

- Added the missing SPDX headers, `CONTRIBUTING.md`, and README notes on cloning, uninstalling and the Super key.
- Checked the name: other projects already use "KDock" (ADR-033).
- Retook both screenshots. Capturing the dock meant minimising the open windows with a temporary KWin script. **Its timed restore never ran** (cause not determined), so seven windows stayed minimised until a second script restored them. Windows that had been minimised beforehand were restored too.
- The first settings capture found the user using that window, and the script closed it. It was retaken when the window was closed.
- Checked that a fresh clone builds without warnings and passes its tests, and that the documentation links resolve.

## 2026-12-17: Install script and package recipe

**Request:** Add an update system and a one-line install (both approaches), and suggest more names.

- Wrote `get.sh` and `packaging/aur/PKGBUILD` (ADR-034), and tested both from a scratch copy without installing anything on the machine (see TESTING).
- No release is tagged yet: the name comes first.
- Checked names by exact repository name on GitHub, and on the AUR and pacman repositories. Nothing found for SwellDock, CrestDock, RippleDock, TideDock, BerthDock, SurgeDock, PierDock and QuayDock. Slipway, LensDock, WaveDock and ArcDock are taken. Trademarks and websites were not checked.

## 2026-12-17: Renamed to PowerDock

**Request:** Rename to MagniDock; during the work, the user chose PowerDock instead.

- Renamed through the code, build, install script, package recipe and current docs, and moved off the `org.kde` app ID (ADR-035, BUG-029). Rebuilt from scratch.
- Moved the installed copy: copied `kdockrc` to `powerdockrc`, released the old Super-key shortcut so the saved previous owner was kept, installed, and removed the old files. A backup of the shortcuts file is at `~/.config/kglobalshortcutsrc.before-powerdock`.
- The dock was not seen on screen afterwards: Visibility had been set back to Dodge windows and it was hidden behind windows. KWin reports its surface, and the log shows no QML errors.
- Retook the settings screenshot. Renamed the GitHub repository. The local folder is still called `KDock`.

## 2026-12-17: Uninstaller, and previews approved in principle

**Request:** Make it possible to uninstall. Window previews are approved, but show all the options before locking them in.

- Added `--cleanup` and `uninstall.sh` (ADR-036, BUG-030). Tested on a private D-Bus session with a stand-in shortcut service and temporary homes.
- Previews stay off by default until the user picks from the options.

- Updated the installed copy so that it has `--cleanup`.
- Made an interactive mock-up of every preview option for the user to choose from. It uses generic icons and invented window contents.

## 2026-12-17: Previews locked in, v0.1.0 released

**Request:** Keep the current preview design, turn it on by default, and release.

- Turned `ShowPreviews` on by default and added the screen-capture interface to the desktop file. Checked in KWin's source that it reads `Exec` with `QProcess::splitCommand`, so the quoted path matches.
- Released publicly (ADR-037).
- Audited the history before publishing: only the no-reply address; no home path, token or private link. Creating the GitHub release with `gh release create` was refused (it asked for the `workflow` scope); creating it through the API worked.
- Verified the public install and package recipe from GitHub, then updated the installed copy.

## 2026-12-17: Preparing the AUR package

**Request:** Walk me through putting it on the AUR.

- Added the maintainer line (no-reply address) and pinned the checksum of `v0.1.0`. The account, SSH key and push are the user's steps.
- AUR registration turned out to be closed, so publishing there waits.

## 2026-12-17: Build failure on another PC

**Request:** one PC failed while installing the package.

- The released code used calls newer than it claimed to need (BUG-031). Reproduced in a Debian 13 container, which also showed that the dock quit at start on Qt 6.8 (BUG-032).
- Fixed both on `main`, added `scripts/test-old-kde.sh` (ADR-038), and rechecked on the development machine. A release with the fix waits for the user.

## 2026-12-17: v0.1.1 released

**Request:** release the fix.

- Ran the tests here and on the older KDE, built the package from the release commit, then tagged and published `v0.1.1`.

## 2026-12-17: The install script offers to install packages

**Request:** have `get.sh` ask, then install what is missing.

- Added the prompt (ADR-039) and checked it with stand-ins (TESTING). No new release: the `curl` line takes the script from `main`.

## 2026-12-17: A dock per screen, on/off, launcher icon

**Request:** show the dock on every screen with a choice per screen, both modes for which apps to show, an on/off option, and a choosable icon for the start menu button. The user approved the plan first.

- Built ADR-040 to ADR-043; found and fixed BUG-033 to BUG-036 in a two-screen test session (TESTING).
- New dependency: libkscreen (in `get.sh`, the package recipe and the Debian check).
- Installed on the development PC. Not released: the user tests first, then on a two-monitor PC.

## 2026-12-17: One order on every dock

**Request:** fix unpinned apps reordering on one dock only, without affecting the per-screen option.

- Docks now share the whole order, only while every dock shows every app (BUG-037). Checked with the option off and on.

## 2026-12-17: Folder renamed

**Request:** rename the local folder to match.

- `KDock` is now `PowerDock`, with a `KDock` link left so the open session keeps working. Build folders were recreated, as they recorded the old path.

## 2026-12-17: App launcher overhaul

**Request:** build mockups A (compact panel) and B (full screen) with a choice between them; favorites aligned with KDE's; folders in favorites like Windows 10's.

- Studied how Kickoff stores favorites; chose the public activity-statistics library over Kickoff's private model (ADR-045).
- Built both layouts, folders with drag and drop, recent files, All apps, KRunner search and right-click actions (ADR-044, ADR-046, ADR-047). Removed `LauncherSearch.js`; added `FavoriteLayout.js` with tests.
- Added three library dependencies to `get.sh`, the package recipe and the Debian check.
- Tested in a nested session with a small tool that sends real clicks, drags and keys to it. Found and fixed BUG-038 and BUG-039.
- **For review:** the folders' look and the All apps list, which the mockups did not show.

## 2026-12-17: Folder pop-ups and opening animations, options for review

**Feedback on the overhaul:** the compact panel looks good so far (more comments to come), and search and All apps look good. The folder tiles look right, but an open folder takes too much space as a separate panel below its row: it should be a pop-up, with a slight animation. Opening the launcher should be animated too, in both styles.

- Made interactive mock-ups, outside the repository: three folder pop-ups (grows out of the tile; centered with the panel blurred; small bubble under the tile) and three opening animations (rise from the dock; grow from the launcher button; icons arriving one after another).
- Nothing changed in the program yet. Waiting for the user's choice.

## 2026-12-17: Opening animation and folder popup

**Choice:** popup "grows out of the folder" with blur; the opening animation as a mix of "grow from the button" and "icons one after another"; everything should follow the theme as if native.

- Built both (ADR-049, ADR-050), and moved the launcher's remaining home-made parts to the Plasma Style's (ADR-051). `ShellWindow` now handles scaled items.
- Found and fixed BUG-042 to BUG-045. The Debian 13 check caught BUG-044.
- A mistake while working: a stray command started `run.sh` in the background, which would have replaced the installed dock with a development build. It was stopped before it got that far; the running dock was not touched.
- Added `qml6-module-qtquick-effects` to the Debian check's package list (it was already installed there as a dependency).
- **For review:** the feel of the animations on real hardware, and the folder size rule.

## 2026-12-17: Folder name without a standing highlight

- **Feedback:** the folder name should not be highlighted unless it is being renamed.
- The name field's frame is now hidden until the field has the keyboard. Checked in the test session: plain before, framed after a click, plain again after Enter with the new name saved.

## 2026-12-17: The folder popup gets its own blur

- **Feedback:** the popup should have its own blur, not blur the whole panel; show both side by side; nothing that doesn't fit Plasma's theming system.
- Made the popup a window of its own, blurred by KWin (ADR-050, ADR-052). Removed the panel blur and the Qt Quick Effects line from the Debian check. Showed the two versions side by side.
- **For review:** the new blur; whether to replace the three remaining home-made bits listed in ADR-052.

## 2026-12-17: The last three home-made parts

- **Choice:** replace the three listed in ADR-052 with Plasma's; leave the faint blur, to be tuned through themes.
- Full-screen background, page dots and section headings now come from the Plasma Style and its components. Build and tests passed; checked in the test session (TESTING.md).
- The journal showed Plasma's page dots logging a warning per dot, and the full screen briefly making a page per app: fixed the second (BUG-046).
- While retesting, a test click landed on the compact panel and opened a sample file inside the test session; that app was closed and the check repeated.
- Noticed that the list in ADR-052 had missed the "Favorites", "All apps" and "Recent" titles and the drag drop line. Recorded there, not changed.

## 2026-12-17: Titles in Plasma's header style; full-screen grid options

- "Favorites", "All apps" and "Recent" now use the Plasma section header (ADR-052). Shown before and after on the development PC.
- **Feedback:** on a bigger screen the full screen stays a small block in the middle; it should spread out and adapt, as on macOS. Today's grid is at most 7 by 4 with 64 px icons, whatever the screen.
- Made two alternatives in the test copy only and rendered them with today's at 1366x768, 1920x1080 and 2560x1440: **A**, like the classic Launchpad (7 across, up to 5 down, spread over the screen, icons about 96 to 128 px); **B**, icons as now and more of them (up to 9 by 5 at 1920x1080, 12 by 7 at 2560x1440). Nothing changed in the program. Waiting for the user's choice.

## 2026-12-17: Full screen like Launchpad

- **Choice:** option A from the comparison, then push.
- Built it (ADR-053) and checked five screen sizes. The keyboard test showed an older fault in the resting-pointer check, fixed (BUG-047).
- Ran the Debian 13 check, as `main` is what a second PC installs from, then pushed everything since the three-screen test.

## 2026-12-17: Label line and heading lines

- **Feedback:** a black line across the name label; heading lines overlapping the scroll bar. Also: perhaps no lines on the titles and letters at all, to be discussed first.
- Fixed the two faults (BUG-048, BUG-049). Showed the headings with and without lines, from a change made only in the test copy. The user chose to keep the lines, as fixed (ADR-054).

## 2026-12-18: v0.2.0

**Request:** release it.

- Checked the one thing not retried since the popup became a window, a scrolling folder, and found BUG-050; fixed.
- Release as in DEVELOPMENT.md: tests here and on the older KDE, the package built from the release commit, `get.sh` tried in a temporary home, tag, checksum, GitHub release.
- Two or more real monitors are still untested as far as recorded; the release notes say so.

## 2026-12-18: Final polish sweep

**Request:** check the whole build, every animation and pop-up, closing as much as opening, fix what is wrong, document it, and leave instructions that make later updates cheap without losing care. The user had noticed that closing a folder by clicking beside it did not always work well.

- Built a test desktop, `scripts/nest` (ADR-055), and filmed everything in it frame by frame.
- Found and fixed 18 faults, BUG-051 to BUG-068. The folder complaint was three of them: a blurred patch left over the tile (053), a click while it closed starting an app (054), and typed letters lost (055). One, grey icons while closing (064), came from the sweep's own fix for 054 and was caught by filming again.
- One commit per fix, so each can be read or undone on its own.
- New decisions ADR-055 to ADR-062. New [MAINTAINING.md](MAINTAINING.md); `CLAUDE.md` rewritten as the short entry point; architecture brought up to date with a table of all animations.
- Debian 13 check passed. It downloaded a Debian image, removed again afterwards with the test image.

Then installed on the development PC at the user's request.

**Left:** nothing pushed or released. Optional polish, each a new effect needing a yes, is in [ROADMAP.md](ROADMAP.md). What only real hardware can show is listed in [TEST-RESULTS.md](TEST-RESULTS.md).

## 2026-12-18: Progress bar and performance review

**Request:** the progress bar on a dock icon looked bad and should match the theme; then a very extensive performance review: as little memory, as fast and as light as possible, with nothing lost.

- Progress bar: now the Plasma Style's own `bar_meter_horizontal` track and fill, under the icon, sized by the style's `hint-bar-size` (BUG-069, ADR-064). First try drew no fill: inside a `Loader` the name `progress` is the loader's own property (always 1). In MacTahoe-Dark the style's bar is subtle (a bright rim and a dark tinted fill, as Plasma's own bars); an accent-coloured fill was left as an option for the owner.
- Measured first, with new `nest mem` and `nest cpu` (`scripts/nest/usage.py`), then changed only what the numbers showed (ADR-065).
- Memory: launcher, its search and the app list are built when used and let go after 20 s idle; settings window memory returns after a trim; trim of the QML cache, JS heap, pixmap cache and C library heap (BUG-070, ADR-063). Fresh 62 MB, launcher used and closed 82–88 MB, where it stayed at 105–133 MB.
- Wakeups: icons no longer poll 4 times a second while the dock is hidden or zoomed (BUG-071); the dodge window list exists only in the dodge modes and ignores title changes (BUG-073); badge updates that change nothing are dropped and the rest merged over 80 ms (BUG-073).
- Found on the way: Magic Lamp aimed at an old place after icons shifted (BUG-072).
- Tried and not adopted: render loop, malloc arenas, Mesa settings, software renderer: too little gained (ADR-065).
- Debian 13 check found a binding loop on a fresh service cache from the lazy app list (BUG-074); fixed, passes. Its images were removed again.

**Left:** nothing committed to the remote; the installed copy on the development PC is still the sweep's build; no real-hardware measurement of this one. Ask before installing.

## 2026-12-18: Two things the user saw after installing

**Report:** a slight flicker on the first opening of the compact launcher after 20 to 30 s idle (not on a quick reopening), and a very slow slide of the highlight when searching.

- The slide was a resize animation of the search highlight that was never turned off (BUG-075); filmed before and after.
- The flicker was not visible in the test desktop. What differs is the first frame: 240 ms after the click when the window is rebuilt, 130 ms when it exists (BUG-076). The window now stays five minutes, the contents go after 20 s (ADR-063, amended), at about 14 MB for those five minutes.
- The user then said the flicker was still there, also with quick Super presses, and looked like the whole screen blurred for an instant. Reading KWindowSystem's blur code showed it reapplies a window's last blur region on the next show; filming the launcher after an instant hide showed a blurred box the size of the open card in the first frame (BUG-077). A hiding window now clears its effects. The 100 ms first-frame delay (BUG-076) was real but a different thing.
- That fix made it worse on the PC: the flash now came every time. The user asked to look at their own machine. It runs Better Blur DX with force blur, which blurs a window whole when it names no region; loading that effect into the test desktop showed the flash at once. Windows now always name a region (BUG-077 rewritten, ADR-066). Lesson: the user's effects should have been compared first.
- Also asked for: the launcher button as large as the apps (BUG-078; first as wide as them, which looked too big, then 78% of its square), and a slider for the space between icons (ADR-067).
- A mistake on the way: a key name the test input did not know (`escape`, it is `esc`) ended its helper and made later `nest input` calls hang; the nest was restarted.

## 2026-12-18: Session buttons overhaul (option chosen)

**Request:** overhaul the session/power buttons, with a few options and a Windows 11 one. Five mock-ups went to the owner in an artifact; they chose B (Windows 11 layout) with E's grouped menu as the popup.

- Built as the `SessionButtons` setting (ADR-068), off by default: a profile button (account settings) and one Power button with the native menu. Added `AppLauncher.sleep/canSleep/accountSettings` and `DockMenus.showActionsMenu` (right-aligned above or below the anchor).
- Checked in the test desktop in both launcher styles (TESTING.md). Sleep and the confirmation screens are not exercised there.

**Then:** the owner approved it, wanted no menu on the profile button, and asked for it on by default: `SessionButtons` now defaults to `ProfileAndPower` (the four buttons remain a choice). Installed on the owner's PC at their request; checking the real session's D-Bus showed `canSuspend` does not exist on the power service, so Sleep would never have appeared: now `isActionSupported("SuspendSession")` (true there). Nothing pushed or released.

## 2026-12-18: A crash on switching the dock off, and two menu reports

**Reports:** the Power menu and the app right-click menu show a double border; the "Power" label looks unblurred; and switching the dock off in the settings closed the settings window too.

- The double border is the user's Kvantum theme (GoldenGate, rewritten at 17:24 that day): with its files in the test desktop, Dolphin and a plain Qt program show the same frame. Nothing changed in PowerDock; the user is to choose (leave it, force PowerDock's menus to another style, or change the theme).
- The settings window closing was the program crashing (BUG-079), introduced by my own blur change in 0.2.1: a handler ran while a window was being deleted. Found by backtrace and by building each commit since 0.2.0. Fixed.
- The "Power" label now sits beside the button in the compact panel, over the panel's blurred background, because a label in the same window as the app list cannot blur it (ADR-068).
- The Debian 13 check had passed for 5f68986; it is to be run again before the release, as the code changed.

**Then:** the user asked for the profile highlight to cover only its own area, and for the Power button to open to its name on hover if that cost nothing. Measured first (ADR-068), filmed, approved, kept. The fix for BUG-079 was installed on the user's PC before this.

**Left:** v0.2.2 not yet made; the Debian check is to be run again on the final code.

## 2026-12-18: Footer shortcuts

**Request:** Windows-style icons beside the Power button (Documents, Downloads, Settings); only System Settings on by default, the rest a choice; a right-click on the launcher's empty space with Dock Settings; and the Power button's hover animation removed.

- Built, measured (cost is a fraction of a megabyte and nothing at rest), shown, then changed by the owner's choices (ADR-068). Shortcuts are chosen with checkboxes in the settings. The expanding button was dropped, so names are labels beside the row.
- Right-click on an empty place in either launcher style opens "Dock Settings…".
- Not pushed or released; the Debian 13 check is still to be run again on the final code for v0.2.2.

## 2026-12-18: Release 0.2.2

- Debian 13 check passed on the final code (3/3 tests, dock starts, both launcher styles); its images were removed. Version set in `CMakeLists.txt` and the package recipe, tag `v0.2.2` pushed, checksum pinned, GitHub release created. The AUR was not updated (needs the owner's AUR account and key).
- Contents: the BUG-079 crash fix (0.2.1 has it), the profile-and-power session buttons on by default, footer shortcuts, right-click Dock Settings in the launcher, the profile highlight.
- Not changed: the double frame on native menus with the owner's Kvantum theme (it appears in other Qt apps too); noted in the release text.

## 2026-12-18: After 0.2.2

**Reports:** the owner asked whether the footer icons use the system icon pack (they do: themed `-symbolic` names such as `folder-documents-symbolic` and `preferences-system-symbolic`, looked up in the owner's icon theme and falling back through its parents), and found that right-clicking a search result to pin it showed only "Dock Settings…" (BUG-080): results had no menu of their own. They now have the app's menu.

**Left:** not pushed, installed or released.

## 2026-12-18: Release 0.2.3

- Debian 13 check passed; tag `v0.2.3`, checksum pinned, GitHub release made. Contents: the search-result right-click menu (BUG-080). The AUR was not updated (needs the owner's account and key).

## 2026-12-18: Documentation pass and the AUR put on hold

**Request:** the AUR no longer accepts registrations, so drop it for now; bring `CLAUDE.md` and all the docs up to date; make them leaner to use.

**Done:**

- AUR marked "on hold" in `ROADMAP.md`, `DEVELOPMENT.md` §10, `ARCHITECTURE.md` and `README.md`; `CLAUDE.md` tells future sessions not to prepare a package.
- ADR-068 rewritten as one record of the session buttons (profile, footer shortcuts, one Power menu); new ADR-069 for the Kvantum menu borders (left as they are).
- `BUGS.md`: a "known limitation" entry for the Kvantum frame; 18 missing rows (BUG-033 to 050) added to the index table. Statuses in those rows were copied from each entry and not re-checked.
- `MAINTAINING.md`: feature map has the launcher footer; traps for Kvantum menus, bisecting a crash and KRunner result urls; notes on indexes and releases.
- `DEVELOPMENT.md`: how to bisect a regression in the test desktop, and input quirks of the test tools.
- `CLAUDE.md`: current state, ask-before rules, commit scan.

**Left:** nothing was run for this pass; only the text changed. The AUR package can be revisited when registration reopens.

## 2026-12-18: No hairline beside the scroll bars

**Request:** remove the vertical line next to the scroll bar.

**Cause:** Plasma's `ScrollBar` draws a 1 px separator (10 % text colour) when the Plasma Style asks for one (`private-hint-show-separator`) and the bar has a side inset. The line belongs to the theme (MacTahoe has it), not to the launcher.

**Done:** `leftInset: 0` and `rightInset: 0` on the four scroll bars (`AppList`, `SearchResults`, `CompactLauncher` favorites, `FolderPopup`). The separator is hidden and the handle is unchanged. First try, `background: null`, did nothing: the line is not the background.

**Checked:** the All apps list in the test desktop, before and after: line gone, handle still there. The search list, favorites and folder popup were not looked at; they use the same two lines.

## 2026-12-18: No lines after the list headings

**Request:** remove the horizontal line after titles such as "All apps".

**Cause:** `PlasmaExtras.ListSectionHeader` always draws the theme's `widgets/line` after the text; it has no switch for it.

**Done:** new `SectionHeader.qml` (Kirigami heading, level 5, bold, 75 % opacity, same top padding as Plasma's; no line; items placed inside sit at the trailing side). Used for "All apps"/"Favorites" with its button, the letters, "Recent" and the search categories. Registered in `src/CMakeLists.txt`.

**Checked** in the test desktop: Favorites, All apps and a search for "kate" (Applications, Kate Sessions, Command Line). Not looked at: "Recent" (needs recent files) and the full-screen launcher's headings (it uses the same `AppList` and `SearchResults`).

**Follow-up:** the owner compared three looks side by side and chose a stronger page title: "All apps" and "Favorites" are level 4 at full opacity (`SectionHeader` got `level` and `textOpacity`); letters, "Recent" and search categories stay level 5, 75 %. Checked in the test desktop.

## 2026-12-18: Release 0.2.4

- Debian 13 check passed; tag `v0.2.4`, checksum pinned, GitHub release made. Contents: no hairline beside the launcher scroll bars, no line after list headings (`SectionHeader.qml`), a stronger "All apps"/"Favorites" title. The AUR was not updated (on hold).

## 2026-12-19: The dock stays clickable beside the start menu

**Request:** over a full-screen app, the dock brought up by the start menu could not be clicked. The owner asked how, then said to build it.

**Done:** BUG-081, ADR-070. The compact launcher now sits under its dock as the full-screen one did; `Dock.closeLauncher()` is called from icon clicks, the Trash and the dock's menu entries (new `DockMenus::actionTriggered`); `LauncherWindow::underDock` removed. Checked in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md)).

**Left:** try it with the Super key on the real desktop.

## 2026-12-19: Release 0.2.5

- Debian 13 check passed; tag `v0.2.5`, checksum pinned, GitHub release made. Contents: the dock stays clickable while the launcher is open (BUG-081, ADR-070). The AUR was not updated (on hold).

## 2026-12-20: Every distribution with Plasma 6

**Request:** make sure PowerDock is available to all distributions; update the README and the documentation.

**Done:** ADR-071, BUG-082. `get.sh` got package lists for `pacman`, `apt-get` (with KDE neon's names), `dnf`, `zypper`, `xbps-install` and `apk`, `--print-deps`, `doas`, and messages for image-based systems, NixOS and SteamOS. `install.sh` no longer needs `kstart`. A flake for NixOS. `scripts/test-distros.sh` checks each in a container ([TEST-RESULTS.md](TEST-RESULTS.md)).

**Left:** nobody has used it on a real desktop other than CachyOS. `get.sh` is read from `main`, but it builds the newest release, so the `install.sh` changes reach users with the next release; the flake reaches them when `main` is pushed.

## 2026-12-21: Release 0.2.6

- Debian 13 check passed; `main` pushed, tag `v0.2.6`, checksum pinned, GitHub release made. Contents: installing on every distribution with Plasma 6 (ADR-071, BUG-082). The AUR was not updated (on hold). Not installed on the owner's PC (not asked); the program itself is unchanged.

## 2026-12-21: Feature review

**Request:** an intensive review of what the dock might still need while staying native, as a list to choose from; then to save it for later.

**Done:** [proposals/feature-review-2026-12.md](proposals/feature-review-2026-12.md): 23 ideas with sizes, findings and a suggested order. Code and the running system were only read; nothing was built.

**Left:** the owner picks later.

## 2026-12-21: Review of every document

**Request:** review all the documents, the README above all, and cut the README down.

**Done:**
- README from 159 to 59 lines ([ADR-073](DECISIONS.md#adr-073-a-short-readme)). New: [INSTALL.md](INSTALL.md) with every way to install and the distribution table, [docs/README.md](README.md) with the list of documents, and `LICENSE` at the top so GitHub finds it. The outdated settings screenshot was removed.
- Wrong or outdated statements corrected: ARCHITECTURE (screen placement, the screen filter, the dock's layer), DEVELOPMENT (where the package lists are; test-desktop tips moved to §6), TESTING (a current list of what is untested; tables that GitHub showed as plain text), two dead links to ADR-068, and the statuses of ADR-018, 024, 029 and 054. [ADR-072](DECISIONS.md#adr-072-no-lines-beside-scroll-bars-or-after-headings) records the v0.2.4 look, which had no record.
- ROADMAP rewritten: released versions in a table, ideas only in the feature review.
- MAINTAINING: two new traps. `get.sh`: two messages point to INSTALL.md instead of the README.

## 2026-12-21: Six features approved

**Request:** build items 1, 2, 8, 14 and 21 of the feature review, and tidy up the settings window (added as 24).

**Done:** recorded in the review and the roadmap; four icon options drawn ([proposals/app-icon](proposals/app-icon/README.md)).

**Left:** the owner picks an icon and reviews a settings design; everything still has to be built.

**Later the same day:** the owner chose icon A.

**Settings window:** three designs drawn and rendered as mock-ups ([proposals/settings-window](proposals/settings-window/README.md)); A (pages in a sidebar) recommended. The program is unchanged.

## 2026-12-21: The settings window in four pages

**Request:** build design A of the settings window (item 24).

**Done:** `SettingsWindow.qml` rewritten: sidebar with four pages, same settings and bindings ([ADR-074](DECISIONS.md#adr-074-the-settings-window-in-four-pages)). Checked in the test desktop (see [TEST-RESULTS.md](TEST-RESULTS.md#settings-window-in-four-pages-2026-12-21)).

**Left:** the owner reviews the screenshots; nothing is installed or pushed. Not tried: the icon dialog, the off state, a real Plasma desktop.

**Slip:** `nest input key Escape` is not a key name (`esc`); the unknown name stopped the input helper and later input hung until the nest was restarted. Already in DEVELOPMENT.md, section 6.

## 2026-12-21: PowerDock's own icon

**Request:** build the approved features one at a time, starting with the icon (item 21).

**Done:** option A in three files (scalable, 16 and 22 px; the first 16/22 px drawings looked like a face, the second ones, with a shelf, like a dock). Installed as `io.github.haseeb3011.powerdock`; desktop file, window icon and login entries changed ([ADR-075](DECISIONS.md#adr-075-powerdocks-own-icon)). Checked in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#the-app-icon-2026-12-21)).

**Left:** the owner reviews the icon sheet; nothing installed or pushed. Not tried: the icon in a light theme's launcher, Kickoff, System Settings.

## 2026-12-21: Smoother drag

**Request:** item 14, after the icon.

**Done:** the icon lands in its slot after release; a pinned app's room closes while it is dragged off ([ADR-076](DECISIONS.md#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off)). Films in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#smoother-drag-2026-12-21)).

**Slips found by filming:** (1) the first version held the dragged *row* and the icon showed twice at release, because the model had replaced the row while the order was saved; the landing now finds the icon again by its launcher. (2) Coming back from outside reordered at once while the dock was widening, and the trash and the line before it lagged behind the background; reordering now waits until the room is open.

**Left:** the owner watches it on the real dock. Not tried: dragging with several screens, at instant animation speed.

## 2026-12-21: Music controls in the preview

**Request:** item 8, after the smoother drag.

**Done:** `MediaPlayer` (MPRIS by D-Bus), a row in `WindowPreview.qml`, the setting `ShowMediaControls` (off) and its checkbox on the Apps page ([ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview)). Tried in the test desktop with a made-up player ([TEST-RESULTS.md](TEST-RESULTS.md#music-controls-in-the-preview-2026-12-21)).

**Slip:** the first row cut the track off ("Shape Reality — …") in the narrow card of a single window; the card is now wider when it has a row.

**Left:** the owner looks at it on the real dock with Spotify or a browser, and turns it on if it should be on. Not tried: a real player.

## 2026-12-21: Music row, after the owner tried it

**Request:** the owner installed it: Spotify showed nothing; VS Code's card and Brave's card showed the same controls though the music was in Brave. They preferred controls without the title, centred, and asked for a few looks; they chose C.

**Done:** (1) Matching by names alone failed both ways: Spotify's launcher is `spotify-launcher` and its player `spotify`; Brave reports the desktop entry `code-oss`. It now compares processes when both are known and is more tolerant with names ([ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview)); new C++ test `tst_mediaplayer`. (2) The row is centred, with no text, in look C; the other three looks were removed.

**Left:** the owner tries Spotify and Brave again (needs an install, which they must ask for). Not tried: their real Spotify and Brave, a Flatpak player.

## 2026-12-21: Super+1 to 9

**Request:** item 1, after the music row.

**Done:** `AppKeys` (nine global shortcuts, taken from and given back to Plasma), `Dock.openAppNumber`, the setting `AppsOnSuperNumber` (off) with a checkbox on the Dock page, and `--cleanup` ([ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps)). Tried in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#super1-to-9-2026-12-21)).

**Note:** my first test of taking the keys from a made-up Plasma holder did nothing, because I had written the holder into the test desktop's shortcut file after PowerDock had already stored the same keys there, a state that cannot happen on a real desktop. With a clean sequence it worked.

**Left:** the owner turns it on and tries it on the real desktop, where the holder is the real plasmashell. Not tried: several screens.

## 2026-12-21: Music controls on by default

**Request:** the owner, after trying the row on their own PC ("all clear now"): "music control should be on by default".

**Done:** `ShowMediaControls` now defaults to true in `powerdocksettings.kcfg`; ADR-077, CONFIGURATION, ROADMAP and the feature review say so. The checkbox on the Apps page stays, so it can be turned off. Someone who already saved the setting keeps their value.

**Left:** reinstall so the owner's dock has the new default (their config may already hold an explicit value from when they ticked it).

## 2026-12-21: Restart after a crash

**Request:** item 2, the last of the six.

**Done:** `KCrash::AutoRestart` with a count of starts in the runtime folder, so that a crash at every start gives up at the fourth start in a minute ([ADR-079](DECISIONS.md#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop)). Tried in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#restart-after-a-crash-2026-12-21)). Also corrected the feature review, where my last edit had marked item 1 as on by default instead of item 8.

**Note:** testing with `kill -SEGV` misled me for a while: the process stayed alive after the handler (see TESTING). `kill -ABRT` ends it like a crash.

**Left:** the owner installs it; DrKonqi could not be tried here.

## 2026-12-21: Super+1 to 9 on by default

**Request:** the owner: "the super + numbers should be on by default", and to install the crash-restart build.

**Done:** `AppsOnSuperNumber` defaults to true; ADR-078, CONFIGURATION, ROADMAP and the feature review say so. The owner's `powerdockrc` already holds `AppsOnSuperNumber=true` (their own setting, so they had turned it on) and `[AppKeys]` records; their shortcut file shows Meta+1 to 9 held by PowerDock and "none" for plasmashell's entries, so on the real desktop the keys were taken. Turning the checkbox off or `powerdock --cleanup` gives them back. Installed.

**Left:** their report of how it behaves on the real desktop. Not tried: several screens.

## 2026-12-21: Minimising when the dock is hidden

**Request:** the owner saw the dock return only after a minimise animation, with the window flying into nothing, and asked for the dock to come back sooner and, when it stays hidden, for an animation that goes below. They later said it was only the waiting they meant (Plasma's panel is on time).

**Done:** [BUG-083](BUGS.md#bug-083-a-minimised-window-flew-into-an-empty-place-when-the-dock-was-hidden), [ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once); filmed in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#minimising-with-a-hidden-dock-2026-12-21)). The nest seeds Magic Lamp now.

**Mistake:** I read the second request as a change of the lamp's target and put it below the screen edge when the dock would stay hidden, then installed it. In dodge mode that is nearly always, and the lamp swept in from the right. The owner noticed at once ("the animation we had previously was good"); the target is back at the icon's place. I should have filmed the usual two-apps case before installing.

**Note:** the backend reads the item's own place, not the rectangle given to `requestPublishDelegateGeometry`; a `Qt.callLater` in an item that had been destroyed logged a QML error (replaced during the first version, the code is gone now).

**Left:** the owner installs the corrected version. "Closing" was read as minimising. Not tried: several screens, dodge active window.

## 2026-12-21: Icon drop when minimising (trial)

**Request:** the owner wanted to try the icon animation for a hidden dock that stays hidden, to see whether it costs resources, with an off switch.

**Done:** [ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden): the setting `DropIconWhenMinimized` (off), the check and the `Loader` in `Dock.qml`, a checkbox on the Dock page. Filmed and measured in the test desktop ([TEST-RESULTS.md](TEST-RESULTS.md#icon-drop-when-minimising-2026-12-21)): the same memory and CPU with it on and off.

**Left:** the owner turns it on and judges the look and the timing. Not tried: the owner's desktop, several screens.

**Timing change (same day):** the owner found the icon late and wanted it to arrive before the window, "as if it caught the window". It now fades in at once and waits 0.3 × `longDuration`; filmed in the test desktop. Not installed yet; other animation speeds not tried.

**Animation speeds (same day):** filmed at factors 0.25, 1, 3 and 0 ([TEST-RESULTS.md](TEST-RESULTS.md#icon-drop-at-other-animation-speeds-2026-12-21)). Normal and slow: the icon is there before the window. Fast: it came after the window, because of a fixed 60 ms check; now 25 ms, and it appears as the window lands. Instant: no drop. Installed the version before the 25 ms change.

**Several screens (same day):** the owner asked for the check because PowerDock supports several screens. Each dock now compares the minimised window's screen with its own and only that screen's dock drops the icon; filmed with two screens in the test desktop, both directions ([TEST-RESULTS.md](TEST-RESULTS.md#icon-drop-with-two-screens-2026-12-21)). The owner also asked whether the timing already shortened can cause trouble and said no further shortening is wanted: I had started to shorten it again and put it back before testing. Not installed yet.

**Earlier icon (same day):** the owner asked for the icon a bit earlier still. Auto-hide skips the check and the fade is shorter; the gain is about 25 to 40 ms and close to the floor set by when the dock is told of the minimise.

## 2026-12-21: Ripple when the dock comes back (trial)

**Request:** the owner suggested the icons ripple when the dock becomes visible, in auto-hide and when it returns from a dodged window, and asked to have it checked, with the resources it takes, before deciding.

**Done:** [ADR-082](DECISIONS.md#adr-082-the-icons-ripple-when-the-dock-comes-back): the setting `RippleWhenShown` (off), a clock in `Dock.qml` and a lift in each icon's `Translate`; a checkbox on the Dock page. Filmed and measured ([TEST-RESULTS.md](TEST-RESULTS.md#ripple-when-the-dock-comes-back-2026-12-21)): the same memory within noise, about 20 ms of CPU per wave at most, nothing running at rest.

**First version:** the wave started with the slide and the icons were 35 ms apart: it read as one bounce. Now it starts when the dock is nearly up and the icons are 75 ms apart.

**Same day, screens and timing:** I started to shorten the icon drop's timing again by mistake and put it back before testing (the owner had only asked whether the shortened timing is safe).

**Left:** the owner turns it on and judges it. Not installed. Not tried: the owner's desktop, several screens.

## 2026-12-21: Ripple when a window lands (trial)

**Request:** the owner said the first ripple (ADR-082) was not what they meant, but to keep it for now. They wanted a minimise to look like an impact on the dock, with a ripple along the other icons, with the dock showing or coming back in dodge mode.

**Done:** [ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it): setting `RippleWhenMinimized` (off), `Dock.noteImpact` and `impactLift`, one clock; all icons read `Dock.iconLift`. Filmed in both cases and measured ([TEST-RESULTS.md](TEST-RESULTS.md#ripple-when-a-window-lands-2026-12-21)): the first strengths were weak (neighbours rose 7 px) and were raised.

**Left:** not installed; the owner judges the look. Not tried: their desktop, several screens, other lamp durations.

**Faster, stronger, and the first ripple removed (same day):** the owner found the landing ripple slow to react and a bit weak, and asked to get rid of the earlier "icons ripple when the dock comes back". The first reaction now comes earlier (0.55 × `longDuration`), the effect is stronger ([TEST-RESULTS.md](TEST-RESULTS.md#ripple-when-a-window-lands-faster-and-stronger-2026-12-21)); `RippleWhenShown`, its checkbox and its code are removed ([ADR-082](DECISIONS.md#adr-082-the-icons-ripple-when-the-dock-comes-back) withdrawn). Not installed yet.

## 2026-12-21: Both minimise effects at other animation speeds

**Request:** make the landing ripple and the icon drop behave properly at any animation speed.

**Done:** nothing needed changing: both take their times from `Kirigami.Units` (which follows the animation speed) and keep their proportions to the lamp. Filmed at 0.25, 0.5, 1, 2, 3 and 0 ([TEST-RESULTS.md](TEST-RESULTS.md#landing-ripple-and-icon-drop-at-other-animation-speeds-2026-12-21)): the ripple's peak stays within about 30 ms of the window landing, the icon falls with the funnel, and at 0 neither runs.

**Left:** Magic Lamp's own duration setting is not read; the owner has not changed it (kwinrc has only the effect enabled). Asked whether to follow it too.

## 2026-12-21: KWin's minimise animation length, and the launcher

**Request:** read the Magic Lamp length from KWin's config if it causes no trouble elsewhere; and make the launcher closing (the button again, the Super key) ripple too, since it also goes into the dock.

**Done:** [ADR-084](DECISIONS.md#adr-084-the-dock-reads-the-length-of-kwins-minimise-animation): `DockApp::minimizeAnimationMs()`; the ripple's start is now computed from when the thing lands (`startImpact`), for windows and for the closing launcher ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it)); the icon drop's wait follows the lamp too. Filmed with the lamp at 600 ms and with the launcher closing ([TEST-RESULTS.md](TEST-RESULTS.md#minimise-animation-length-and-the-launcher-2026-12-21)).

**Left:** not installed; not tried on the owner's desktop, on another distribution, with the full-screen launcher, or on a second screen. Every close of the launcher ripples, including choosing an app.

## 2026-12-21: Defaults on, no launcher ripple, release 0.3.0

**Request:** "All looks good. these settings should be on by default. and go ahead and push and release. let's also get rid of the launcher ripple. no need for that."

**Done:** [ADR-085](DECISIONS.md#adr-085-both-minimise-effects-on-by-default-and-the-launcher-does-not-ripple): `RippleWhenMinimized` and `DropIconWhenMinimized` default to true; the launcher's ripple (`onLauncherOpenChanged` in `Dock.qml`) is removed; the checkbox text and the documents follow. Version 0.3.0.

**Left:** see the release steps in [DEVELOPMENT.md §10](DEVELOPMENT.md#10-releasing) and [TEST-RESULTS.md](TEST-RESULTS.md) for what was run.

**Release 0.3.0:** Debian 13 check and all eight container distributions passed (NixOS not run); `main` pushed, tag `v0.3.0`, checksum pinned, GitHub release made. The AUR was not updated (on hold). Results in [TEST-RESULTS.md](TEST-RESULTS.md#before-030-2026-12-21).

## 2026-12-22: Recent files in the right-click menu

**Request:** start with recent files and show everything before settling it; then the same in both launchers, both layouts side by side.

**Done:** [ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu): `DockMenus::addRecentFiles`, the setting `RecentFilesInMenu` (off), the checkbox on the Apps page (first put on the Dock page, which then had to scroll further). Built with both layouts behind a temporary environment variable, photographed in the dock and both launcher styles; the owner chose the submenu and the other layout was removed.

**Then:** installed on the owner's PC at their request, and made on by default when they asked.

**Left:** not pushed or released. Not confirmed against history that Plasma records itself: in the test desktop neither sample events sent over D-Bus nor opening a file in KWrite added an entry, so the entries were written into its database by hand.

## 2026-12-22: Show and hide delays

**Request:** feature 15; then "looks fine, commit it", with 40 ms to show and 400 ms to hide by default.

**Done:** [ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings): settings `ShowDelay` and `HideDelay`, two spin boxes under Visibility. Installed on the owner's PC at their request before the commit.

**Left:** not pushed or released. ADR-086 is taken by recent files, so the update check on the branch `update-check` needs another number when it is merged.

## 2026-12-22: Sound indicator and mute button

**Request:** feature 9; first the speaker at the top left of the icon and off by default, and "it would show in preview of media control"; of the two preview layouts, B; "install it and I'll test it". After testing: "this one is good", and they did not like the speaker on the icon.

**Done:** [ADR-088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview): `SoundStreams.qml`, `soundmatch.cpp` and its test, the mute button in the preview. The speaker on the icon and its setting were built and then removed before the commit. [BUG-084](BUGS.md#bug-084-the-speaker-on-an-icon-had-no-symbol-and-did-not-mute) was found on the way. Also moved `RecentFilesInMenu` to `[General]` in [CONFIGURATION.md](CONFIGURATION.md), where the file has it.

**For the next test:** `nest input down up` with no `sleep` between is not always taken as a click; use `down sleep 150 up`.

**Left:** not pushed or released. Before a release: the distribution check.

## 2026-12-22: Recently used apps

**Request:** feature 13; "how does macos do it?", both layouts "while having many things open", then "go with the macOS way, one shared section", "with the ability to turn on or off the recent apps".

**Done:** [ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones): `RecentItem.qml`, the settings `ShowRecentApps` and `RecentApps`, the menu in `dockmenus.cpp`. The two layouts were built behind a temporary environment variable and the other one removed. [BUG-085](BUGS.md#bug-085-gwenviews-window-is-shown-as-gwenview-importer) (open), BUG-086 and BUG-087 found on the way.

**For the next test:** a film can miss what a `sh` command does if it acts before the camera is up; start the command with `sleep 0.6`. `nest js` runs in `Main.qml`: a dock is `dockList()[0]`, and ids inside `Dock.qml` are out of reach.

Then installed on the development PC at the owner's request; the owner asked for the commit, with the setting staying off by default.

**Left:** dragging these icons. Not pushed or released.

## 2026-12-22: Left and right edges

**Request:** "start on 16".

**Done:** [ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge): the setting `ScreenEdge`, `DockTile.qml`, `edge` and `thickness` in `DockWindow`, the stacked preview card, the launcher beside the dock. [BUG-088](BUGS.md#bug-088-opening-the-full-screen-launcher-logs-a-warning) (open, older than this) found on the way.

**For the next test:** `nest input` releases the button and the pointer when it exits, so a drag is one call (film it), and a click needs its `move` in the same call. A window can be minimised or maximised with `qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut "Window Minimize"` (or `"Window Maximize"`).

**Left:** committed with the next entry, where icons also learnt to shrink to fit.

## 2026-12-22: Panels and overflow

**Request:** with a screenshot of the dock floating above two corner panels: "check how do panels behave with each other, incase of overflow and conflicts as well and make the dock behave the same way". Before trying the side edges.

**Done:** read `plasma-workspace` and KWin 6.8.4; [ADR-091](DECISIONS.md#adr-091-the-dock-shares-its-edge-with-plasmas-panels) (`panelspace.{h,cpp}`) and [ADR-092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons). BUG-089 to 094. One departure from Plasma: the dock does not overlap a panel in the middle of its edge.

**For the next test:** `plasmashell` runs inside the nest (`nest sh 'plasmashell > … 2>&1 &'`) and takes panels by script. Remove its `plasmashellrc` and `appletsrc` from the nest's home afterwards. Konsole remembers being maximised, so "Window Maximize" may restore it.

Then installed on the development PC at the owner's request, with the side edges. There, at rest: 0.1% of a core or less over 30 s; `plasmashell` was asked only in bursts while the dock was in use (up to 5 times in 30 s, none in others).

The owner then asked for the commit, side edges and panels together.

**Left:** not pushed or released. Before a release: the distribution check, and the README's line about removing the bottom panel.

## 2026-12-22: A screen's own size and visibility

**Request:** "commit it and move to the next one": feature 17.

**Done:** [ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility): `ScreenValues.js` and its test, two settings, the controls under each screen. BUG-095 found and fixed on the way.

**For the next test:** `nest start 1280x720 2`. A shot then holds both screens side by side. The mouse wheel over a KDE drop-down changes it: scroll from an empty spot, or check the config afterwards.

**Left:** approved and committed the same day, after the seek bar below was added. Judged from the test desktop: the owner has one screen. Not pushed or released.

## 2026-12-22: A seek bar in the preview

**Request:** "the media control preview doesnt have a seek bar … plasma panel had that. check if that is true and give me a visualization on it", then "A is good."

**Done:** checked Plasma 6.8.4's source (the Media Player widget has one, the task manager's preview doesn't), showed two layouts on the test desktop, built the approved one ([ADR-094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card)). BUG-096 found and fixed on the way.

**For the next test:** a fake MPRIS player is a short python-gobject script that owns a window, so that the dock matches it by process.

**Then:** installed on the owner's PC ("install it on my pc"): "it works, commit both and start 18". Not pushed or released.

## 2026-12-22: File-copy progress (feature 18)

**Request:** "commit both and start 18".

**Done:** 17 and the seek bar committed. The trial showed there is nothing to build ([ADR-095](DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server)): Plasma already sends job progress over the signal the dock reads for badges.

**Noticed:** unlike Plasma's task bar, the dock shows badges and progress during Do Not Disturb and ignores Plasma's "badges in task manager" setting. Told to the owner; unchanged.

**For the next test:** a copy of 30,000 small files takes about eight seconds. Shift+F5 in Dolphin copies to the other pane, though the files show up a moment later.

**Then:** "remove the 1 and keep the bar", changed to keeping the number "if plasma panel have that". Compared side by side: it does. The number stays; the fix that keeps an app's own count apart came out of the work (BUG-097).

**Left:** 20 is next. Not committed.

## 2026-12-22: Categories in "All apps" (feature 20)

**Request:** "commit it and start 20"; after mock-ups A and B, "Make a C option as well. Like how windows 11 do it.", then "Let's do A and C. with the ability to swithc if wanted."

**Done:** both views in both launchers, the switch and the setting ([ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category)). BUG-098 to 100 found and fixed in the test desktop; BUG-101, older than this work, recorded.

**Choices made without asking:** the list is the default; "Other" holds categories of fewer than three apps; launches from the launcher are added to KDE's history so that "most used" works.

**For the next test:** the test input tool's buttons are `down left` / `down right`; `down sleep 100` presses the left button and skips the pause.

**Then:** installed on the owner's PC ("install it on my pc"); it started with nothing in the journal.

**Left:** the owner to try it. Not committed, pushed or released.

## 2026-12-22: Right-click beside the compact launcher

**Request:** with the compact launcher open, a right click anywhere on the screen showed "Dock Settings"; work on it while the owner tries the categories.

- Cause and fix: BUG-102; ADR-068 amended. A click outside the panel now only closes the launcher, with any button.
- The full-screen launcher is left as it was: its background is the launcher itself.
- Checked in the test desktop (TESTING.md). The running dock was not touched.

**Then:** installed on the owner's PC ("install it on my pc"); it started, with no errors in the journal.

**Noticed, not looked into:** systemd reported a memory peak of 556 MB (177 MB of swap) for the copy just stopped, which had the categories and ran 2 h 14 min; the copy before it, 1 h 24 min, reported 230 MB (150 MB). It is the service's figure, which counts file cache too, and what was done in each run is not known.

**Left:** the owner to try both. Not committed or pushed.

## 2026-12-23: Dragging the full-screen pages

**Request:** remove the "All apps" row from Settings (asked first whether it was needed; recommended removing it); in full screen, drag between pages as macOS does; the right arrow at the edge of a page should turn to the next page, not drop to the next line.

- All three built: ADR-097, ADR-096 amended. BUG-103 (the owner's), BUG-104 and 105 (found in testing).
- Qt's own flickable was enough for the dragging; only its glide after release had to be replaced.
- Checked in the test desktop (TESTING.md).

**For the next test:** `scroll N` in the test input tool is N notches. A temporary log of `contentX` showed the glide better than films, whose frames are too far apart.

**Then:** installed on the owner's PC ("install it on my pc"); it started, with only BUG-101's warning in the journal.

**Still to look into:** the copy stopped by this install reported a memory peak of 465 MB (200 MB of swap) after 48 min, as high as the one noted on 2026-12-22.

**Left:** the owner to try it. Not committed or pushed.

## 2026-12-23: Memory check

**Request:** check the memory while the owner tries the dragging.

- No leak found for opening, paging and category popups; the categories cost 35 to 40 MB more at the highest point and about 20 MB afterwards (TESTING.md).
- The 465 and 556 MB peaks were not reproduced and their cause is not known.

## 2026-12-23: Gwenview shown as the importer (BUG-085)

- Traced to Plasma's window matching in 6.8.4, which the development branch has since changed. No change to PowerDock's code.
- Worse than recorded: a pinned Gwenview gets a second icon when opened.
- A local copy of the importer's entry without `StartupWMClass` gives one icon in the test desktop. Not applied to the owner's computer.
- Seen on a Plasma panel too (two icons, "Gwenview Importer"). Added to the README as a known issue, with the workaround; its commands were run in the test desktop.

## 2026-12-23: Release checks started, then stopped

- The Debian 13 check found that the dock did not build on Qt 6.8 (BUG-106); fixed.
- README feature list brought up to date, including that Plasma panels can stay.
- Container checks stopped partway: the owner wants a performance pass first. Results are in TESTING.md.

## 2026-12-23: Performance overhaul

**Request:** go through the whole app, measure every aspect and optimise heavily, with no loss of quality, function or looks.

- Measured first: CPU per thread, graphics memory, opening and start-up times, frame times, QML evaluations, loaded libraries.
- Found and fixed: BUG-107 (fast mice), BUG-108 (graphics memory kept), BUG-109 (late first frame). Decided: ADR-098, ADR-099.
- Caught by comparing pictures: inside a `Loader` the name `item` is the loader's own, so dots and badges had broken. The icon's id is `tile` now.
- Caught on the owner's PC after installing: a binding loop warning from the tooltips of the category boxes, which the tests had not hovered over. No visible fault; the tooltip is now made at the first hover and kept.
- Caught in review: Qt's settings for buffers were first given as environment variables, which every app started from the dock would have inherited. They are set on the windows instead.
- The test desktop builds only what changed and with optimisation (it had been unoptimised), no longer repeats the last `nest js` when the dock restarts, and can move the pointer at a mouse's rate.

**Left:** installed on the owner's PC on their request, tooltip fix included, then committed. The release checks again before the release.

## 2026-12-23: Every document updated

**Request:** update and optimise all the documents thoroughly.

- Read all of them, and compared them with the code by script: every setting's default and range, every name in backticks, the files, the commands, the links and the index tables. Then the labels of the settings window by hand.
- **Wrong and corrected:** labels in the README that the settings window has not had since 0.3.0; CONFIGURATION saying the dock is at the bottom only and the same on every screen; names and files in ARCHITECTURE that had moved; the settings proposal still "waiting for a choice"; the statuses of ADR-010, 018, 019, 039 and 046.
- **New shape** ([ADR-100](DECISIONS.md#adr-100-current-documents-and-records-are-kept-apart)): TESTING is one table of what works and what still needs a try; the dated results are in TEST-RESULTS. BUGS starts with what is still open. ROADMAP lists the next release as it will be announced. The feature review starts with the undecided ideas. ARCHITECTURE has an overview of its sections, §8 and §17 are divided, and the figures from before the performance work moved to the results. The traps in MAINTAINING are grouped, and the tips for the test desktop that were scattered here are in DEVELOPMENT §6.
- **Settled on the way:** BUG-088 and BUG-101, the log warnings of the full-screen launcher, come from Plasma's page dots.

**Left:** only documents changed; nothing was built or installed. For the release: the checks from the start, and the version number.

## 2026-12-23: The settings window, shorter and searchable

**Request:** two things before 0.4.0: a proper overhaul of the settings window, and a reliable update system. The settings first. The owner's complaints: options not concise, things hard to find.

- Two mock-ups with real Kirigami controls ([proposal](proposals/settings-overhaul/README.md)). The owner chose A, the sidebar with search, and kept ripple and icon drop separate.
- The owner asked whether updates belong in "About". Answer: no, nobody looks there. The page is General and comes first; a notice at the foot of the sidebar is suggested for the updater.
- Built ([ADR-101](DECISIONS.md#adr-101-settings-that-are-shorter-and-can-be-searched)); found on the way: BUG-110 (fixed) and BUG-111 (older, open).
- The test desktop's input helper knows Home and End now.

**Left:** the owner to look at it. Not committed, installed or pushed. Then the updater.

## 2026-12-23: Updating from the settings window

**Request:** the best way to update without causing problems, a Check for Updates button on the General page, and an explanation of the approach. The owner is happy with the look of the new settings window.

- Looked at the parked branch against the running dock: its installer would have been ended with the dock's service (BUG-112).
- Built [ADR-102](DECISIONS.md#adr-102-updating-without-ever-being-left-without-a-dock): `Updater`, `update.sh`, `swap.sh`, a safer `install.sh`, "Update or Repair" in the application menu, the rows on General and a notice at the foot of the sidebar.
- `install.sh` no longer stops docks by name, only this session's.
- Trying it in the test desktop with local releases (one that crashes, one that does not build) found more: the progress line stayed blank while `notify-send` hung; after a failed update there was no way to check again; Go Back had no safety net and then said "installed"; an update run from the application menu did not show in the window. All fixed; results in [TEST-RESULTS](TEST-RESULTS.md#updating-2026-12-23).
- Then: an open window missed an update run elsewhere, and reopening it could hide a newer version found (BUG-114); the failed state squeezed the version line (BUG-115); the dock an update started handed `POWERDOCK_REF` to every app opened from it (BUG-113).

**Left:** the settings window and the updater are not committed, installed or pushed. Whether to check for updates by itself is the owner's to decide.

## 2026-12-23: The daily check, and a real update

**Request:** install it on the owner's PC and update from a local test release; "yes, it should check by itself".

- Built [ADR-103](DECISIONS.md#adr-103-looking-for-a-new-version-once-a-day). The first version left about 6 MB in the dock, so the request moved to a helper process.
- Installed on the owner's PC, with their yes. It found the test release by itself; the owner pressed Update; 0.3.0.1 is running.
- Then restarted the dock without the test settings, stopped the stand-in server and removed the downloaded test copy.
- Found that "Update or Repair" would have put 0.3.0 back over it (BUG-116).

- Then, at the owner's asking: installed once more with the BUG-116 fix, and committed the settings window and the updater as two commits.

**Left:** not pushed or released.

## 2026-12-23: Release checks for 0.4.0

**Request:** run the checks still owed before the release.

- Tested an update with a package missing, the uninstaller and a packaged copy. The uninstaller left the icons behind, as 0.3.0 does (BUG-117, fixed).
- All eight distributions and NixOS passed ([TEST-RESULTS](TEST-RESULTS.md#distributions-for-040-2026-12-23)).

**Left for 0.4.0:** the version number, push and release, each when the owner says.

## 2026-12-23: Release of 0.4.0

**Request:** "release and push".

- Scanned the commits to be pushed: no personal details, attribution lines or new author address.
- Version 0.4.0 in `CMakeLists.txt`, the recipe, the README and `CLAUDE.md`; the roadmap's next release moved to "Released".
- Tested updating a running 0.3.0 with the install command, then pushed `v0.4.0`, pinned the recipe's checksum and published the GitHub release. The public command installs 0.4.0.

**Left:** the owner's dock, still numbered 0.3.0, to update itself from GitHub.
- The owner then updated their dock to 0.4.0 from GitHub with the button: the first update from a real release.

## 2026-12-23: Documents brought up to date after 0.4.0

**Request:** update and optimise all the documents before closing the session.

- Checked the current documents against the code and scripts: links, index tables, setting names and labels, and whether every source file is named.
- **Wrong and corrected:** the idea list still called 0.4.0's features "next release" and the update check undecided; DEVELOPMENT said a temporary `HOME` and a stand-in `pkill` were enough to try `get.sh`, but `install.sh` now stops the dock that is running on the session.
- **Added** for the updater: its place in ARCHITECTURE's overview, an Updating row in TESTING, how to try an update in the test desktop, a release check that updates from the last release, its traps in MAINTAINING, and where it keeps its files.

**Left:** only documents changed; nothing was built or installed.
