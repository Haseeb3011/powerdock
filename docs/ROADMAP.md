# Roadmap

## Next release

Nothing built is waiting for a release.

## Waiting for a choice

[The feature review](proposals/feature-review-2026-12.md) lists ten ideas nobody has decided on yet, with sizes and what each needs: folders on the dock, unread counts from notifications, more window actions, translations and more. They are undecided, not rejected. New ideas go there, so that there is one list.

One question is open besides: Plasma's task bar hides badges during Do Not Disturb and has a switch for them. The dock does neither. Should it?

## Open

- **Testing on real hardware:** see [TESTING.md](TESTING.md).
- **A limit of updating:** a new version that stays up but draws nothing passes the update's check; **Go Back** is for that ([ADR-102](DECISIONS.md#adr-102-updating-without-ever-being-left-without-a-dock)).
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
| 0.4.0 | 2026-12-23 | A shorter settings window with a search; updates from it, checked daily; the dock on the left or right edge, beside Plasma's panels; each screen's own size and visibility; categories in the launcher; recent files, a seek bar and a mute button; far less CPU and memory. Fixes BUG-089, 092, 095, 097, 102, 103, 107–110 and 117 |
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
