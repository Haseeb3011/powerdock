# Roadmap

## Next release

Version **0.4.0** (the owner's choice, 2026-12-23). Built, committed and approved on `main` unless the table says otherwise, but not pushed or released.


| New | Default | Decision |
|---|---|---|
| An app's recent files in its right-click menu | on | [ADR-086](DECISIONS.md#adr-086-an-apps-recent-files-in-its-right-click-menu) |
| Show and hide delays | 40 and 400 ms | [ADR-087](DECISIONS.md#adr-087-the-show-and-hide-delays-are-settings) |
| A mute button in the preview of an app playing sound | on | [ADR-088](DECISIONS.md#adr-088-an-app-playing-sound-can-be-muted-from-its-preview) |
| A seek bar beside the music controls | on | [ADR-094](DECISIONS.md#adr-094-a-seek-bar-in-the-preview-card) |
| Recently used apps stay on the dock | off | [ADR-089](DECISIONS.md#adr-089-recently-used-apps-share-the-section-after-the-pinned-ones) |
| The dock on the left or right edge | bottom | [ADR-090](DECISIONS.md#adr-090-the-dock-can-stand-on-the-left-or-right-edge) |
| Works beside Plasma's panels, and shrinks to fit its edge | always | [ADR-091](DECISIONS.md#adr-091-the-dock-shares-its-edge-with-plasmas-panels), [092](DECISIONS.md#adr-092-a-dock-too-long-for-its-edge-shrinks-its-icons) |
| Each screen's own icon size and visibility | as the rest | [ADR-093](DECISIONS.md#adr-093-each-screen-can-have-its-own-icon-size-and-visibility) |
| "All apps" with categories, as a list or boxes | list | [ADR-096](DECISIONS.md#adr-096-all-apps-can-be-a-list-or-a-box-per-category) |
| Full-screen pages turn by dragging, and from their edges with the arrow keys | always | [ADR-097](DECISIONS.md#adr-097-full-screen-pages-turn-by-dragging-and-at-their-side-edges) |
| A settings window with fewer rows, clearer groups and a search | always | [ADR-101](DECISIONS.md#adr-101-settings-that-are-shorter-and-can-be-searched) |
| Check for updates (also daily), update and go back from the settings window | when asked | [ADR-102](DECISIONS.md#adr-102-updating-without-ever-being-left-without-a-dock) |
| Lighter: a third of the CPU with a fast mouse, far less memory after the launcher, quicker to open and start | always | [ADR-098](DECISIONS.md#adr-098-the-launcher-goes-whole-after-20-seconds-and-loads-on-demand), [099](DECISIONS.md#adr-099-one-pointer-report-a-frame) |

Faults of 0.3.0 that it fixes: BUG-089, 092, 095, 097, 102, 103, 107, 108, 109 and 110 ([BUGS.md](BUGS.md)).

**Before it goes out:** all the checks of [DEVELOPMENT.md §10](DEVELOPMENT.md#10-releasing), from the start: Debian 13, every distribution, NixOS.

## Waiting for a choice

[The feature review](proposals/feature-review-2026-12.md) lists eleven ideas nobody has decided on yet, with sizes and what each needs: folders on the dock, unread counts from notifications, more window actions, translations, an update check and more. They are undecided, not rejected. New ideas go there, so that there is one list.

One question is open besides: Plasma's task bar hides badges during Do Not Disturb and has a switch for them. The dock does neither. Should it?

## Open

- **Testing on real hardware:** see [TESTING.md](TESTING.md).
- **BUG-094:** a faint blur edge for two frames, only while an overfull dock shrinks.
- **BUG-111:** each opening of the settings window keeps about 0.5 MB.
- **Dragging a recently used app** to pin it: only its menu can do that now.
- **Package lists** for Gentoo and Solus ([ADR-071](DECISIONS.md#adr-071-one-installer-that-builds-from-source-on-every-distribution)), and an AppStream file for software centres.

## On hold

- **The AUR.** New accounts are closed, and the owner decided on 2026-12-18 not to pursue it for now. Releases keep the recipe (`packaging/aur/PKGBUILD`) current; nothing is uploaded. When an account can be made: [DEVELOPMENT.md §10](DEVELOPMENT.md#10-releasing), then add `paru -S powerdock` to [INSTALL.md](INSTALL.md).
- **Menus with translucent Kvantum themes** have a second frame, in PowerDock as in Dolphin. Left alone ([ADR-069](DECISIONS.md#adr-069-native-menus-follow-the-widget-style)); menus of our own drawn with the Plasma Style would avoid it.

## Released

| Version | Date | What it brought |
|---|---|---|
| 0.3.0 | 2026-12-21 | A settings window in four pages, PowerDock's own icon, music controls in the preview, Super+1 to 9, a restart after a crash, smoother dragging, a dock that comes back in time for a minimise, the landing ripple and the icon drop |
| 0.2.6 | 2026-12-21 | Installs on every major distribution with Plasma 6 |
| 0.2.5 | 2026-12-19 | The dock stays clickable while the launcher is open |
| 0.2.4 | 2026-12-18 | No lines beside scroll bars or after headings |
| 0.2.3 | 2026-12-18 | Right-click on a search result, with Pin to Dock |
| 0.2.2 | 2026-12-18 | A crash fix (BUG-079), the launcher's profile, shortcuts and Power menu |
| 0.2.1 | 2026-12-18 | Much less memory and no work at rest, no flash of blur, icon spacing, the Plasma Style's progress bar |
| 0.2.0 | 2026-12-18 | A dock per screen, the rebuilt app launcher, an on/off switch, a choice of launcher icon |
| 0.1.1 | 2026-12-17 | Builds and starts on older Plasma 6 |
| 0.1.0 | 2026-12-17 | The dock: zoom, bounce, dots, window previews, pinning and dragging, hiding, badges, menus, Trash, a basic launcher, settings |

## Risks to watch

- **libtaskmanager's API isn't stable.** Plasma upgrades may need small fixes. The same goes for the volume module behind the mute button.
- **Very different Plasma Styles** (large panel margins, no blur) haven't been tried.
- **Fractional scaling:** looked right at 150% in the test desktop, though blur edges step by a pixel or two, as whole-pixel blur regions must.
