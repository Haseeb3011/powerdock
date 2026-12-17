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

1. **Window previews:** done, on by default ([ADR-027](DECISIONS.md#adr-027-window-previews-and-multi-window-indicator)). The other options in the [proposal](proposals/window-previews-and-indicators.md) stay as ideas.
2. **Manual testing** by the user; fix what turns up.
3. **Improve the app launcher** (basic version built): favourites, categories, recent apps, file and calculator search (KRunner), right-click to pin, and the design review.

- **AUR:** blocked. New account registration was closed on 2026-12-17 (the user saw the notice). The recipe is ready; once an account can be made: add an SSH key, push `PKGBUILD` and `.SRCINFO`, then change the README to `paru -S powerdock`. Reopening is announced on the aur-general list and the Arch news feed.

Done since v0.1: installed to `~/.local`; old task panel removed by the user.

Built after v0.1.1, not yet released: a dock per screen, an on/off switch and a choosable launcher icon. Waiting for the user's test, including on a PC with two monitors. Next after that: the app launcher overhaul.

## Later (post-v1 ideas from the plan)

- Left and right screen edges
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
