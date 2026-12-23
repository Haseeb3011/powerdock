# Proposal: settings that are shorter and easy to find (0.4.0)

- **Status:** **A chosen** by the owner, 2026-12-23, and built ([ADR-101](../../DECISIONS.md#adr-101-settings-that-are-shorter-and-can-be-searched)) with two changes: the ripple and the icon drop stay separate, and **General** replaces About. It also takes over the on/off switch and start at login from Dock. Below is the proposal as it was made.
- **Request:** the options should be more concise, and things are hard to find.
- **Today** ([ADR-074](../../DECISIONS.md#adr-074-the-settings-window-in-four-pages)): 33 rows on four pages with one screen, no search. Animations are on two pages, and what the dock contains is on two.
- **What is shown:** real Kirigami controls with made-up values, drawn with the owner's theme. Nothing is connected. No new package.

## In both

- 25 rows instead of 33, worded as what they do ("Hide the dock: when a window covers it" for "Visibility: Dodge windows").
- A search field that also knows other words for a setting ("autohide", "bounce", "thumbnails") and shows the settings themselves, ready to change.
- Five groups: **Dock** (on, position, hiding, contents), **Look** (size, zoom, effects), **Apps**, **Launcher**, **About** (version, updates, reset). **Screens** appears only with two screens or more.
- Settings without effect are left out: the delay when the dock never hides, the preview's when previews are off.

## What is merged

| Today | Proposed |
|---|---|
| Bounce (two), ripple, icon drop | one row, "Animate"; ripple and icon drop share **Minimizing** |
| Trash, Recently used apps, launcher button | one row, "Show in the dock" |
| Enlarge icons, Largest size | one slider; its left end is off |
| Show after, Hide after | one row |

Only one choice goes: the ripple and the icon drop could no longer be switched separately.

## A. Sidebar with search

![A](option-a.png)

One click from any page to any other, as in System Settings.

## B. One overview

![B](option-b.png)

Each group says how it is set now and opens in place. No sidebar, but an open group pushes the others down and scrolls.

## Recommendation

**A.** Every page fits without scrolling, and the groups stay in sight.
