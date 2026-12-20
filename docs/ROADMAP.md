# Roadmap

## Next release

Approved on 2026-12-21, with their numbers in the [feature review](proposals/feature-review-2026-12.md). Built so far: 21, 24, 14, 8 and 1.

- 21: PowerDock's own icon (built, [ADR-075](DECISIONS.md#adr-075-powerdocks-own-icon); not released yet)
- 24: a tidier settings window (design A chosen and built, [ADR-074](DECISIONS.md#adr-074-the-settings-window-in-four-pages); not released yet)
- 14: smoother dragging (built, [ADR-076](DECISIONS.md#adr-076-the-dragged-icon-lands-and-its-room-closes-when-dragged-off); not released yet)
- 8: music controls in the hover preview (built, on by default, [ADR-077](DECISIONS.md#adr-077-music-controls-in-the-window-preview); not released yet)
- 1: Super+1 to 9 (built, off by default, [ADR-078](DECISIONS.md#adr-078-super1-to-9-open-the-first-nine-apps); not released yet)
- 2: restart after a crash (built, [ADR-079](DECISIONS.md#adr-079-the-dock-starts-again-after-a-crash-but-not-in-a-loop); not released yet)

## Waiting for a choice

[proposals/feature-review-2026-12.md](proposals/feature-review-2026-12.md) lists 24 ideas, with sizes and what each needs: other screen edges, folders on the dock, notification counts, translations and more. Those not named above are not approved. New ideas go there, so that there is one list.

## Open

- **Testing on real hardware:** two monitors, scaling, touch, and desktops other than CachyOS. The list is at the top of [TESTING.md](TESTING.md).
- **More feedback on the launcher:** its compact panel and "All apps" may still change.
- **Package lists** for Gentoo and Solus ([ADR-071](DECISIONS.md#adr-071-one-installer-that-builds-from-source-on-every-distribution)), and an AppStream file for software centres.

## On hold

- **The AUR.** The owner decided on 2026-12-18 not to pursue it for now, because new accounts were closed. Releases keep the recipe (`packaging/aur/PKGBUILD`) current; nothing is uploaded. When an account can be made: [DEVELOPMENT.md §10](DEVELOPMENT.md#10-releasing), then add `paru -S powerdock` to [INSTALL.md](INSTALL.md).
- **Menus with translucent Kvantum themes** have a second frame, in PowerDock as in Dolphin. Left alone ([ADR-069](DECISIONS.md#adr-069-native-menus-follow-the-widget-style)); menus of our own drawn with the Plasma Style would avoid it.

## Released

| Version | What it brought |
|---|---|
| 0.1.0 | The dock: zoom, bounce, dots, window previews, pinning and dragging, hiding, badges, menus, Trash, a basic launcher, settings |
| 0.1.1 | Builds and starts on older Plasma 6 |
| 0.2.0 | A dock per screen, the rebuilt app launcher, an on/off switch, a choice of launcher icon |
| 0.2.1 | Much less memory and no work at rest, no flash of blur, icon spacing, the Plasma Style's progress bar |
| 0.2.2 | A crash fix (BUG-079), the launcher's profile, shortcuts and Power menu |
| 0.2.3 | Right-click on a search result, with Pin to Dock |
| 0.2.4 | No lines beside scroll bars or after headings |
| 0.2.5 | The dock stays clickable while the launcher is open |
| 0.2.6 | Installs on every major distribution with Plasma 6 |

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling:** looked right at 150% in the test desktop, though blur edges step by a pixel or two, as whole-pixel blur regions must.
