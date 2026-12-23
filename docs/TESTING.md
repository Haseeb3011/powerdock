# Testing

What is covered today, and what still needs a try. The dated results behind it are in [TEST-RESULTS.md](TEST-RESULTS.md).

## Where things have been tried

- **On a real desktop:** only the development PC, with CachyOS, Plasma 6.8, Intel graphics and one 1920x1080 screen.
- **In the test desktop** ([DEVELOPMENT.md §6](DEVELOPMENT.md#6-the-test-desktop-scriptsnest)): nearly everything below. It has virtual screens, real pointer and key events and films, but no real monitor.
- **In containers:** builds, tests, installs and starts on every distribution in [INSTALL.md](INSTALL.md#distributions), without a screen. Last complete run: 2026-12-23, on the code of 0.4.0 before its number was raised; NixOS builds and starts, its tests are not run ([TEST-RESULTS](TEST-RESULTS.md#distributions-for-040-2026-12-23)).

There is no record of it being tried on:

- two or more real monitors, or a cable pulled out;
- a scaled screen, 4K, or more than 60 Hz;
- a touch screen;
- AMD or NVIDIA graphics;
- any other distribution as a desktop;
- a mouse that really reports 1000 times a second.

## Automated tests

```sh
ctest --test-dir build --output-on-failure
```

| Test | Covers |
|---|---|
| `magnifier` | Zoom: peak and edge values, symmetry, the point under the pointer staying put, continuity, easing, an empty dock |
| `previewcontroller` | When a preview opens, switches, holds and closes |
| `favoritelayout` | Favorites: merging with KDE's list, folders, every kind of drag, damaged data |
| `screenvalues` | The lists of settings per screen |
| `settingssearch` | Which settings a search finds |
| `updater` | Reading GitHub's answer and what an update left behind |
| `swap` | Swapping the installed dock, and going back |
| `categories` | Which box each app is in, and the order in it |
| `mediaplayer` | Which music player belongs to which app; how times are written |
| `soundmatch` | Which sound stream belongs to which app |
| `launcherbadges` | Badges, and file jobs kept apart from them |
| `frameshape` | The blur outline against KSvg's own, for every Plasma Style installed |
| `appstreamtest` | Added by KDE's build settings; nothing to check yet |

All thirteen passed on 2026-12-23. A container without some of the tools runs fewer.

The interface has no automated tests. It is driven and filmed by hand in the test desktop.

## What has been seen working, and what to try

"Seen" means at least in the test desktop. The right-hand column is the open list: trying any of it, on any computer, is useful. Report faults as in [CONTRIBUTING.md](../CONTRIBUTING.md); when something works, move it to the left and add a dated record to [TEST-RESULTS.md](TEST-RESULTS.md).

| Area | Seen working | Still to try |
|---|---|---|
| **Zoom, bounce, dots** | Zoom in and out, sharp icons, launch and attention bounce, badges, progress, instant animation speed | How smooth it feels on other hardware; the attention bounce repeating every 5 s |
| **Clicks** | Launch, minimise, bring back; Super+1 to 9 | Middle click for a new window; cycling through several windows; a click in the clear area above the dock reaching the window below; a click with the pointer pushed against the edge |
| **Drag and drop** | Reorder, landing, drag off with the poof; a file on an app, on the Trash and held over a running app | Order and removals after a restart; a running app dropped among the pinned ones; an app dragged in from the launcher; a pinned app dropped on the Trash; an unpinned app dragged off; file drops on a side dock |
| **Hiding** | All four modes, delays from 0 to 3 s, full-screen apps, an urgent app revealing the dock | The dodge modes with unusual delays |
| **Minimising** | Magic Lamp into the icon, ripple, icon drop; at every animation speed and on two screens | "Dodge the active window"; the ripple with the pointer on the dock |
| **Side edges** | Dock, labels, menus, previews, launchers, hiding, dragging | Between panels above and below it; instant animation speed |
| **Plasma's panels** | Beside, under and over panels of many sizes; too many icons for the edge | Scaled screens; floating panels of other themes; another dock on the same edge |
| **Several screens** | A dock on each, own sizes and hiding, unplugging (virtual screens) | Real monitors; unplugging a screen that has its own settings; Super+1 to 9; the Super key |
| **Recent apps** | Closing, reopening, pinning, removing, the switch, two virtual desktops | Two screens; several activities; each hide mode |
| **Previews** | Opening, switching, closing, live pictures, the highlight | Clicking a picture to switch to its window; closing one with a middle click; very many windows |
| **Music and sound** | Controls, seek bar and mute with real players; approved on the development PC | Flatpak players; two players of one app; a track that changes while the bar is held; a system without plasma-pa |
| **Menus, Trash** | App, recent app, launcher and Power menus; recent files; the Trash icon following KDE and GTK apps | Every entry once; right-click on an empty part of the dock; emptying the Trash from the menu; two recent files of one name |
| **File jobs** | Copying in Dolphin; one and two jobs, compared with Plasma's panel | A paused job; Ark; a browser download |
| **Launcher** | Both styles, search, favorites, folders, categories in both views, paging by drag, wheel and keys, the Super key | Tab; Super with another key (Super+E); Sleep, Restart, Shut Down and Log Out; the menu of a file result; the Downloads and System Settings shortcuts; a very long user name; a right-to-left language |
| **The dock while the launcher is open** | Clicks, right-click, Trash | Middle click, previews, dropping a file |
| **Settings** | Every page, also with two screens; the search; sliders by mouse and keys; Reset; switching the dock off and on | Every setting once; the icon picker's OK button; starting at login after a real login |
| **Theming** | Another Plasma Style and colour scheme while running, in light and dark | Another accent colour or icon theme while running; styles with very wide panel margins |
| **After a crash** | Starts again, and gives up at the fourth start in a minute | With the DrKonqi crash dialog installed; a crash during logout |
| **Memory over time** | 90 launcher rounds with no growth | A whole day of use with the current version |
| **Installing** | The one-line install, uninstalling, the Nix flake | Image-based systems; ARM; the Arch package installed with pacman |
| **Updating** | The button, with a stand-in for GitHub and once from GitHub on the development PC; a version that crashes is taken back, one that does not build changes nothing; Go Back; the daily check; Retry in Terminal; a copy outside `~/.local` is left to its package manager | **Update or Repair** chosen in the application menu; a real distribution package; updating while the dock is turned off; a system without systemd |
