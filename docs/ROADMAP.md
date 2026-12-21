# Roadmap

## Next release

Nothing is waiting: 0.3.0 has everything approved on 2026-12-21 (features 21, 24, 14, 8, 1 and 2 of the [feature review](proposals/feature-review-2026-12.md)), the minimise fixes ([ADR-080](DECISIONS.md#adr-080-the-dock-reads-a-minimise-at-once)), the landing ripple and the icon drop ([ADR-083](DECISIONS.md#adr-083-the-dock-ripples-when-a-window-lands-in-it), [ADR-081](DECISIONS.md#adr-081-an-icon-drops-below-the-edge-when-a-window-is-minimised-with-the-dock-hidden), both on by default) and the reading of KWin's minimise length ([ADR-084](DECISIONS.md#adr-084-the-dock-reads-the-length-of-kwins-minimise-animation)).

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
| 0.3.0 | A settings window in four pages, PowerDock's own icon, music controls in the preview, Super+1 to 9, a restart after a crash, smoother dragging, a dock that comes back in time for a minimise, and the landing ripple and the icon drop on minimise |

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling:** looked right at 150% in the test desktop, though blur edges step by a pixel or two, as whole-pixel blur regions must.
