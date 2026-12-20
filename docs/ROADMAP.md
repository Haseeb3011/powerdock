# Roadmap

## Done (v0.1, 2026-12-17)

| Phase | Contents | State |
|---|---|---|
| 0. Scaffold | CMake/ECM project, layer-shell window, Plasma background, shadow, blur, `run.sh` | ✅ |
| 1. Tasks | TasksModel icons, click actions, dots, hover label, Magic Lamp geometry, pinned apps, first-run import | ✅ implemented |
| 2. Zoom and motion | Magnifier maths and tests, sharp scaling, launch and attention bounce | ✅ implemented |
| 3. Pinning and drag | Reorder, separator, drag-off with puff, drop to pin/open/trash | ✅ implemented |
| 4. Visibility | Four hide modes, exclusive zone, input masks, reveal strip | ✅ implemented |
| 5. Badges, menus, Trash | LauncherEntry badges, native menus, Trash item | ✅ implemented |
| 6. Settings and integration | Settings window, autostart, single instance, desktop file | ✅ implemented |

"Implemented" doesn't mean verified; [TESTING.md](TESTING.md) lists what's been checked.

## Next

**Waiting for the owner's choices:** 23 numbered ideas, with sizes and what each needs, in [proposals/feature-review-2026-12.md](proposals/feature-review-2026-12.md). None is approved.

1. **Window previews:** done, on by default ([ADR-027](DECISIONS.md#adr-027-window-previews-and-multi-window-indicator)). The other options in the [proposal](proposals/window-previews-and-indicators.md) stay as ideas.
2. **Manual testing** by the user; fix what turns up. A sweep in the test desktop was done on 2026-12-18; [TESTING.md](TESTING.md) says what only real hardware can show.
3. **App launcher:** overhaul in v0.2.0; v0.2.2 and 0.2.3 added the Windows 11-style footer (profile, footer shortcuts, one Power menu) and the right-click menus on search results and empty places. More feedback on the compact panel and "All apps" may come. Possible later: categories, recent apps.
4. **Native menus with Kvantum:** translucent Kvantum themes draw a frame round PowerDock's menus (as in Dolphin). Left alone ([ADR-069](DECISIONS.md#adr-069-native-menus-follow-the-widget-style)); a Plasma-styled menu of our own is the way out if it matters.

- **AUR: on hold, the owner has decided not to pursue it for now.** New account registration was closed on 2026-12-17 and is still closed. Releases keep the recipe (`packaging/aur/PKGBUILD`) current; nothing is uploaded. When an account can be made: add an SSH key, push `PKGBUILD` and `.SRCINFO` (DEVELOPMENT.md §10), then change the README to `paru -S powerdock`.

Done since v0.1: installed to `~/.local`; old task panel removed by the user.

Released: **v0.2.0** a dock per screen, an on/off switch, a choosable launcher icon and the rebuilt app launcher. **v0.2.1** Plasma Style progress bar, much lighter memory and idle use, no blur flash, icon spacing. **v0.2.2** the crash fix (BUG-079), the profile-and-power footer with footer shortcuts, right-click "Dock Settings…". **v0.2.3** the search-result right-click menu with Pin to Dock (BUG-080). **v0.2.4** no lines beside scroll bars or after list headings, a stronger page title. **v0.2.5** the dock stays clickable while the launcher is open (BUG-081). **v0.2.6** installs on every distribution with Plasma 6 (ADR-071). More than one real monitor is still untested.

## Possible polish, noticed in the sweep (not asked for)

Each is a new effect, so it needs a yes and a look first:

- A reordered icon settling into its slot when dropped (it snaps).
- A leaving app's icon shrinking away (today its room closes; the icon goes at once).
- The gap closing while a pinned icon is dragged off (it closes on release).

## Later (post-v1 ideas from the plan)

- Left and right screen edges
- Folder stacks
- Recent apps section
- Minimised windows as separate tiles
- A System Settings module (KCM)
- Notification-count badges ([ADR-025](DECISIONS.md#adr-025-no-notification-count-badges-for-now))
- AppStream metadata, translations
- Ready-made packages (deb, rpm, the AUR, nixpkgs). Every distribution builds from source today ([ADR-071](DECISIONS.md#adr-071-one-installer-that-builds-from-source-on-every-distribution))
- Try the dock on real desktops other than CachyOS; a package list for Gentoo and Solus
- A GitHub Actions build

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling:** looked right at 150% in the test desktop (blur edges step by a pixel or two, as whole-pixel blur regions must); untried on a real screen.
