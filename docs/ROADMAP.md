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

1. **Window previews:** approved in principle; waiting for the user's choice among the options ([proposal](proposals/window-previews-and-indicators.md)). Then build the choices, turn previews on by default and declare the screen-capture permission.
2. **Manual testing** by the user; fix what turns up.
3. **Improve the app launcher** (basic version built): favourites, categories, recent apps, file and calculator search (KRunner), right-click to pin, and the design review.

- **Release:** once the repository is public: tag `v0.1.0`, try the one-line install from GitHub, and publish the package on the AUR (needs the user's account).

Done since v0.1: installed to `~/.local`; old task panel removed by the user.

## Later (post-v1 ideas from the plan)

- Left and right screen edges
- Multiple monitors (choose a screen, or a dock per screen)
- Folder stacks
- Recent apps section
- Minimised windows as separate tiles
- A System Settings module (KCM)
- Notification-count badges ([ADR-025](DECISIONS.md#adr-025-no-notification-count-badges-for-now))
- AppStream metadata, translations, packages for other distributions
- A GitHub Actions build

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling** and HiDPI are untested.
