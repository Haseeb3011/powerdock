# Proposal: PowerDock's own icon

- **Status:** waiting for the owner's choice (2026-12-21). Nothing in the program uses these yet; the desktop file still has `Icon=latte-dock`.
- **Rules:** a generic symbol, no brand or distribution logo ([ADR-032](../../DECISIONS.md#adr-032-a-generic-launcher-icon)); readable at 16 px, on light and dark.

| | Icon | Idea | Weak point |
|---|---|---|---|
| **A** | ![A](a-zoom-tile.svg) | A dock with its middle icon zoomed, on a blue tile | Blue tiles are common |
| **B** | ![B](b-zoom-curve.svg) | The zoom curve as five dots on a line | The tile disappears on dark backgrounds |
| **C** | ![C](c-shelf.svg) | The dock itself, without a tile, in colour | Wide and low, so it looks smaller at 16 px |
| **D** | ![D](d-bounce.svg) | An icon leaping out of the dock | Says "bounce" more than "dock" |

**Recommendation: C.** It is the only one that shows a dock at first sight, works on light and dark, and does without a tile, as many KDE icons do.
