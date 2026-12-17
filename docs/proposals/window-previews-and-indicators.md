# Proposal: window previews and multi-window indicator

- **Status (2026-12-17):**
  - **Indicator: A approved** (one dot per window, at most 3). Built and installed.
  - **Previews: approved in principle, choices open.** The owner wants to see every option before locking it in; a mock-up page of all of them (nine choices plus a menu extra) was made for that. A first version of option A is built and still **off by default**. Options C and D are not built.
- **Requested:** a native-looking preview of an app's open windows, and a mark that shows when an app has more than one window.

## 1. Where PowerDock is today

- A running app has **one dot**, however many windows it has.
- The only ways to see an app's windows are the right-click menu (titles only) and clicking the app, which raises or cycles them.
- The original plan mentioned "optionally one dot per window, up to 3". It was never built ([BUG-024](../BUGS.md#bug-024-no-sign-of-how-many-windows-an-app-has)).

## 2. Feasibility (tested on this machine)

A throwaway QML test used the same parts Plasma's own task manager uses for its thumbnails:

- `TaskManager.ScreencastingRequest { uuid: windowId }` asks KWin for a video stream of one window;
- `org.kde.pipewire` `PipeWireSourceItem { nodeId }` draws that stream.

**Result:** four windows out of four streamed and drew live content, including **minimised** ones.

Also available from KWin over D-Bus:

- `org.kde.KWin.HighlightWindow.highlightWindows(ids)`: fades other windows, so the hovered thumbnail's window stands out;
- `org.kde.KWin.Effect.WindowView1.activate(ids)`: KWin's full-screen overview of just the given windows.

**Permission:** window streams use KWin's `zkde_screencast_unstable_v1` interface, which lets a program see window contents. PowerDock must declare it in its desktop file (`X-KDE-Wayland-Interfaces`), as Plasma does. This machine currently doesn't enforce the restriction, but other systems do.

**Limit:** previews show **windows**. Browser tabs inside one window are not visible to any dock; Plasma's panel has the same limit.

## 3. Indicator options

![Indicator styles A to D](../images/indicator-options.png)

| | Style | For | Against |
|---|---|---|---|
| **A** | One dot per window, at most 3 | Readable at a glance; fits the dots already there; macOS-like | 3 and 7 windows look the same |
| **B** | Dot for one window, pill for several | Very clean; easy to see | Says "several", not how many |
| **C** | Dot plus number | Exact | Busy; can be confused with unread badges |
| **D** | Green "+" on the icon (Plasma's) | Familiar from the old panel | Covers part of the icon; competes with badges |

**Recommendation: A.**

## 4. Preview options

### A. Hover thumbnails (recommended)

Rest the pointer on a running app for a moment and a card opens above its icon:

```
        ┌─ Code ──────────────────────────────┐
        │  main.cpp — PowerDock   ✕   BUGS.md   ✕ │
        │  ┌──────────────┐    ┌────────────┐ │
        │  │ live picture │    │live picture│ │
        │  └──────────────┘    └────────────┘ │
        └─────────────────▲───────────────────┘
                        [icon]
```

- Click a picture to switch to that window; ✕ or middle-click closes it.
- Hovering a picture highlights the real window (KWin highlight).
- Drawn with the Plasma Style's frame, blur and colours.
- Replaces the name label for running apps; apps that aren't running keep the label.
- Streams run only while the card is open.

This is how Plasma's own task manager behaves.

### B. Click to open thumbnails

The same card, but opened by clicking an app that has two or more windows, instead of raising them all. It never appears by accident, but it changes what a click does and needs a second click to reach a window.

### C. KWin's Window View

Full screen, showing only that app's windows (like macOS App Exposé). Very native and little code, but it takes over the screen and isn't a small preview.

**Recommendation: A, plus C as "Show All Windows" in the right-click menu.** Clicking stays as it is.

## 5. Implementation outline (for A)

1. `WindowPreview.qml`: the card; one `ScreencastingRequest` and `PipeWireSourceItem` per group child, with title and close button. Icon fallback if a stream fails.
2. Open after about 400 ms of hover, close about 300 ms after the pointer leaves both icon and card; moving to another icon switches at once.
3. Window: it must be taller to hold the card, or the card becomes its own popup. To be decided by prototype; the in-window approach matches [ADR-008](../DECISIONS.md#adr-008-in-window-hover-label-instead-of-plasma-tooltips).
4. Add the card to the input region and blur list; keep the dock from hiding while it is open.
5. Many windows: shrink the thumbnails to fit the screen width, then scroll.
6. Settings: previews on or off, and the hover delay.
7. Add `zkde_screencast_unstable_v1` to the desktop file.
8. Indicator: count `IsGroupParent` rows' children in `DockItem.qml`.

## 6. Questions for the owner

1. Indicator: A, B, C or D?
2. Preview: A, B or C (or A plus C)?
3. Should a card also appear for apps with only **one** window? (Recommended: yes, as Plasma does.)
