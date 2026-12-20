# Proposal: a tidier settings window (idea 24)

- **Status:** design waiting for the owner's choice (2026-12-21). Nothing is changed in the program. The owner approved the idea (it must stay native to Plasma) and will review the design before it is built.
- **Today:** one page, seven groups, 25 settings, about 1900 px tall at the default width: you scroll to find anything. Labels repeat ("Launcher:", "Show:", "Bounce:"), and the footer shortcuts are a tall column of seven checkboxes.
- **What is shown:** real Kirigami windows with made-up values, drawn by the same Qt as the dock. They are mock-ups: no setting is connected, and the sidebar in A is a stand-in for the real one.
- **Rule for all three:** every setting stays; nothing is cut. Changes still apply and save at once.

## A. Pages in a sidebar (recommended)

![A](option-a.png)

Four pages (Dock, Size and Zoom, Apps, App Launcher) in a sidebar like System Settings'. Each page fits in the default window without scrolling.

- Shorter labels, grouped by what they are about: "Spacing", "Distance from edge" and "Spread" lose their "Icon" and "Dock" prefixes because the page says it.
- "Window previews" and their delay are one row. The two bounce settings sit under one "Bounce" label.
- The seven footer shortcuts are a two-column grid.
- "Defaults" is at the bottom of the sidebar (today "Reset to Defaults" is at the end of a long page).
- **Cost:** a sidebar made from Kirigami parts that PowerDock already uses; no new package.
- **Weak point:** four clicks to see everything, instead of one scroll.

## B. One short page

![B and C](options-b-and-c.png)

The same settings in one column with the labels shortened, as on the left of the picture. About 1100 px instead of 1900, so it still scrolls, but it is one place and needs no sidebar.

## C. Pages and cards, as in KDE apps such as Kate and NeoChat

The right of the same picture: the `ConfigurationView` and `FormCard` parts of the `kirigami-addons` package, with a search box at the top.

- **Weak points:** a new dependency for every distribution list, the PKGBUILD, the Nix package and the Debian check (a lot of work for a settings window; ADR-071 shows what it costs). Its launcher page scrolls and the checkboxes take more room, so it is no shorter than A.
- **Strength:** the look of newer KDE apps, and a search box.

## Recommendation

**A.** It is the shortest to use (nothing scrolls), it looks like System Settings, which is what a Plasma user expects, and it needs nothing new installed. B if the owner would rather have no sidebar. C only if the search box is wanted; it costs a package.

## If A is chosen

- Rebuild `SettingsWindow.qml` with the same controls and the same `DockSettings` bindings; settings, `CONFIGURATION.md` and the kcfg file do not change.
- Show the real window, with the owner's own settings, before it is installed.
- Check that the window still opens from the dock's right-click menu and by starting PowerDock again, and that it is released when closed (memory, `nest mem`).
- Record it in DECISIONS.md and ARCHITECTURE.md §15.
