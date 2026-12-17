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

1. **Review and manual testing** by the user; fix what turns up.
2. **Decide on the old task panel** (containment 23): back up the config, then remove or hide it ([ADR-021](DECISIONS.md#adr-021-leave-the-users-existing-panel-alone-until-they-decide)).
3. **Install to `~/.local`** and verify the app launcher entry, window matching and autostart.

## Later (post-v1 ideas from the plan)

- Left and right screen edges
- Multiple monitors (choose a screen, or a dock per screen)
- Hover window previews (PipeWire `ScreencastingRequest`)
- Folder stacks
- Recent apps section
- Minimised windows as separate tiles
- A System Settings module (KCM)
- Notification-count badges ([ADR-025](DECISIONS.md#adr-025-no-notification-count-badges-for-now))
- Packaging (AUR `PKGBUILD`), AppStream metadata, translations
- A GitHub Actions build

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling** and HiDPI are untested.
