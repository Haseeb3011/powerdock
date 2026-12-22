# Roadmap

## Next release

Approved on 2026-12-22, with their numbers in the [feature review](proposals/feature-review-2026-12.md). Built so far: 7, 9, 13, 15, 16, 17 and 20; 18 already worked (not released).

- 7: recent files in an app's right-click menu (built, on by default, [ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu))
- 9: mute an app playing sound, from its preview (built; no speaker on the icons, [ADR-088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview))
- 13: a recent apps section after the pinned ones (built, off by default, [ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones))
- 15: settings for the show and hide delays (built, [ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings))
- 16: the dock on the left or right edge ([ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge))
- 17: a different size or hide mode per screen (approved 2026-12-22, not released, [ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility))
- 18: file-copy progress on the file manager's icon (already worked, [ADR-095](DECISIONS.md#adr-095-file-copy-progress-comes-from-plasmas-job-server))
- Performance: a fast mouse, memory after the launcher, opening and start-up times (built, [ADR-098](DECISIONS.md#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand), [ADR-099](DECISIONS.md#adr-099-one-pointer-report-a-frame))
- 20: categories in "All apps" (built, list view by default, [ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category))

## Waiting for a choice

[proposals/feature-review-2026-12.md](proposals/feature-review-2026-12.md) lists 25 ideas, with sizes and what each needs: other screen edges, folders on the dock, notification counts, translations and more. Those not named above are undecided, not rejected. New ideas go there, so that there is one list.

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
